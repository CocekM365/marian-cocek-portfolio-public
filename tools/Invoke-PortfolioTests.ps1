#requires -Version 7.0
<#
.SYNOPSIS
    Runs all Pester tests and PSScriptAnalyzer for the lab code under projects/*/code and tools/.

.DESCRIPTION
    Exit code 0 only when every Pester test passes and PSScriptAnalyzer reports
    no findings with severity Error. Warnings are printed but do not fail the run.

.EXAMPLE
    pwsh -NoProfile -File tools/Invoke-PortfolioTests.ps1 -ResultPath out/testresults.xml
#>
[CmdletBinding()]
param(
    [string]$Root = (Split-Path -Parent $PSScriptRoot),
    [string]$ResultPath
)

$ErrorActionPreference = 'Stop'
Import-Module Pester -MinimumVersion 5.5
Import-Module PSScriptAnalyzer

$projectsRoot = Join-Path $Root 'projects'
$testPaths = @(Get-ChildItem -Path @($projectsRoot, (Join-Path $Root 'tools')) -Recurse -Filter '*.Tests.ps1' | Select-Object -ExpandProperty FullName)
$scripts = @(Get-ChildItem -Path @($projectsRoot, (Join-Path $Root 'tools')) -Recurse -Include '*.ps1', '*.psm1' |
    Select-Object -ExpandProperty FullName)

$config = New-PesterConfiguration
$config.Run.Path = $testPaths
$config.Run.PassThru = $true
$config.Output.Verbosity = 'Normal'
if ($ResultPath) {
    $config.TestResult.Enabled = $true
    $config.TestResult.OutputPath = [IO.Path]::GetFullPath($ResultPath)
}
$result = Invoke-Pester -Configuration $config

$analyzer = foreach ($file in $scripts) {
    Invoke-ScriptAnalyzer -Path $file -Severity Error, Warning
}
$analyzer = @($analyzer)
$errors = @($analyzer | Where-Object Severity -EQ 'Error')
$warnings = @($analyzer | Where-Object Severity -EQ 'Warning')

if ($analyzer.Count -gt 0) {
    $analyzer | Select-Object Severity, RuleName, ScriptName, Line, Message |
        Format-Table -AutoSize | Out-String -Width 220 | Write-Host
}

Write-Host ('Pester: {0} passed, {1} failed, {2} skipped, {3} total ({4} files)' -f
    $result.PassedCount, $result.FailedCount, $result.SkippedCount, $result.TotalCount, $testPaths.Count)
Write-Host ('PSScriptAnalyzer: {0} errors, {1} warnings in {2} files' -f $errors.Count, $warnings.Count, $scripts.Count)

if ($result.FailedCount -gt 0 -or $errors.Count -gt 0) { exit 1 }
exit 0
