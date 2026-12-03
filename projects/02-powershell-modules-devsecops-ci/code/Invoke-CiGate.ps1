#requires -Version 7.0
<#
.SYNOPSIS
    CI entry point: runs tests, analyzer, secret scan and the release gate for a script folder.

.DESCRIPTION
    Writes CI-Diagnostics/gate-result.json in every case, also when a step throws. Removes an old
    CI-Approved folder before the run and copies the scripts (*.ps1, *.psm1, *.psd1) to CI-Approved
    only when the gate is green. A missing PSScriptAnalyzer keeps the gate red. Folders named
    ManualReview are never copied.

.EXAMPLE
    pwsh -NoProfile -File Invoke-CiGate.ps1 -SourcePath ./scripts -OutputPath ./out
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)] [string]$SourcePath,
    [Parameter(Mandatory)] [string]$OutputPath,
    [string]$AllowlistPath,
    [string]$BlocklistPath,
    [switch]$SkipPester
)

$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'DevSecOpsGate.psm1') -Force

$source = [IO.Path]::GetFullPath($SourcePath)
$output = [IO.Path]::GetFullPath($OutputPath)
$diagnostics = Join-Path $output 'CI-Diagnostics'
$approved = Join-Path $output 'CI-Approved'
$reportPath = Join-Path $diagnostics 'gate-result.json'
New-Item -ItemType Directory -Path $diagnostics -Force | Out-Null

# an approval from an earlier run must never survive a new run
if (Test-Path -LiteralPath $approved) { Remove-Item -LiteralPath $approved -Recurse -Force }
if (Test-Path -LiteralPath $reportPath) { Remove-Item -LiteralPath $reportPath -Force }

try {
    $allowlist = @()
    if ($AllowlistPath -and (Test-Path -LiteralPath $AllowlistPath)) {
        $allowlist = @(Get-Content -LiteralPath $AllowlistPath -Raw | ConvertFrom-Json)
    }
    $blocklist = @()
    if ($BlocklistPath -and (Test-Path -LiteralPath $BlocklistPath)) {
        $blocklist = @(Get-Content -LiteralPath $BlocklistPath | ForEach-Object { $_.Trim() } |
                Where-Object { $_ -and -not $_.StartsWith('#') })
    }

    $scripts = @(Get-ChildItem -LiteralPath $source -Recurse -File -Include '*.ps1', '*.psm1', '*.psd1' |
        Where-Object { $_.Name -notlike '*.Tests.ps1' })

    $pesterFailed = 0
    $pesterTotal = 0
    if (-not $SkipPester) {
        $config = New-PesterConfiguration
        $config.Run.Path = $source
        $config.Run.PassThru = $true
        $config.Output.Verbosity = 'None'
        $pester = Invoke-Pester -Configuration $config
        $pesterFailed = $pester.FailedCount
        $pesterTotal = $pester.TotalCount
    }

    $analyzerAvailable = [bool](Get-Module -ListAvailable PSScriptAnalyzer)
    $analyzerErrors = 0
    if ($analyzerAvailable) {
        $analyzerErrors = @($scripts | ForEach-Object { Invoke-ScriptAnalyzer -Path $_.FullName -Severity Error }).Count
    }

    $secrets = @(Find-SecretCandidate -Path $source)
    $writeScripts = @(foreach ($s in $scripts) {
            if (@(Find-GraphWriteCall -Path $s.FullName).Count -gt 0) {
                [IO.Path]::GetRelativePath($source, $s.FullName).Replace('\', '/')
            }
        })
    $blockHits = @(foreach ($s in $scripts) {
            $rel = [IO.Path]::GetRelativePath($source, $s.FullName).Replace('\', '/')
            if ($blocklist -contains $rel) { $rel }
        })

    $gate = Test-ReleaseGate -PesterFailed $pesterFailed -PesterTotal $pesterTotal -AnalyzerErrors $analyzerErrors `
        -AnalyzerAvailable $analyzerAvailable -SecretFindings $secrets.Count -SyntaxBlocklistHits $blockHits `
        -GraphWriteScripts $writeScripts -WriteAllowlist $allowlist

    $report = [ordered]@{
        TimestampUtc      = [datetime]::UtcNow.ToString('o')
        Scripts           = $scripts.Count
        PesterTotal       = $pesterTotal
        PesterFailed      = $pesterFailed
        AnalyzerAvailable = $analyzerAvailable
        AnalyzerErrors    = $analyzerErrors
        SecretFindings    = @($secrets | ForEach-Object { [ordered]@{ File = [IO.Path]::GetRelativePath($source, $_.File); Line = $_.Line; Rule = $_.Rule } })
        GraphWriteScript  = $writeScripts
        Approved          = $gate.Approved
        Reasons           = $gate.Reasons
    }
    $report | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $reportPath -Encoding utf8
}
catch {
    # a crashing step is a red gate with a diagnosis, never a missing report
    [ordered]@{
        TimestampUtc = [datetime]::UtcNow.ToString('o')
        Approved     = $false
        Reasons      = @('Gate step failed: ' + $_.Exception.Message)
    } | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $reportPath -Encoding utf8
    Write-Host 'Gate red: a gate step failed, CI-Approved NOT published.'
    Write-Host "  - $($_.Exception.Message)"
    exit 1
}

if ($gate.Approved) {
    New-Item -ItemType Directory -Path $approved -Force | Out-Null
    foreach ($s in $scripts) {
        $rel = [IO.Path]::GetRelativePath($source, $s.FullName)
        if ($rel -match '(^|[\\/])ManualReview([\\/]|$)') { continue }
        $target = Join-Path $approved $rel
        New-Item -ItemType Directory -Path (Split-Path -Parent $target) -Force | Out-Null
        Copy-Item -LiteralPath $s.FullName -Destination $target
    }
    Write-Host 'Gate green: CI-Approved published.'
    exit 0
}

Write-Host 'Gate red: CI-Approved NOT published.'
$gate.Reasons | ForEach-Object { Write-Host "  - $_" }
exit 1
