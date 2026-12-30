#requires -Version 7.0
<#
.SYNOPSIS
    Scans the repository for data that must not be published.

.DESCRIPTION
    Checks every tracked or untracked (not ignored) text file, any extension, binary files
    are recognised by content and skipped, for:
      - GUIDs
      - e-mail addresses (except example/contoso test domains)
      - UNC paths (\\server\share) except \\SRV-EXAMPLE01-style example names
      - drive paths below C:\ that are not generic Windows/example folders
      - domains that are neither fictitious (contoso, example, fabrikam)
        nor on the allowlist of public documentation sites
      - optional deny terms (company names, host names) from a file
        OUTSIDE the repository, so the deny list itself is never published

    Returns one object per finding. Exit code 1 when findings exist.

.EXAMPLE
    pwsh -NoProfile -File tools/Test-PortfolioHygiene.ps1 -DenyListPath ~/deny.txt
#>
[CmdletBinding()]
param(
    [string]$Root = (Split-Path -Parent $PSScriptRoot),
    [string]$DenyListPath,
    [switch]$PassThru
)

$ErrorActionPreference = 'Stop'

$allowedDomainSuffixes = @(
    'contoso.com', 'contoso.sharepoint.com', 'contoso.local', 'contoso.onmicrosoft.com', 'example.com', 'example.org', 'example.net',
    'fabrikam.com', 'www.linkedin.com', 'learn.microsoft.com', 'docs.microsoft.com', 'graph.microsoft.com', 'login.microsoftonline.com',
    'protection.outlook.com', 'git-scm.com', 'github.com', 'docs.github.com', 'pester.dev', 'mermaid.js.org', 'support.apple.com', 'business.apple.com',
    'dev.azure.com', 'dmarc.org', 'rfc-editor.org',
    'powershellgallery.com', 'azure.microsoft.com', 'microsoft.com', 'apple.com',
    'teamviewer.com', 'maester.dev', 'bsi.bund.de', 'cert-bund.de', 'nmap.org', 'greenbone.github.io', 'pingcastle.com', 'veeam.com', 'stackoverflow.com', 'owasp.org', 'owasp.github.io', 'verfassungsschutz-bw.de'
)
$genericDrivePrefixes = @(
    'C:\ProgramData', 'C:\Windows', 'C:\Program Files', 'C:\Temp', 'C:\Users\Public', 'C:\Users\<'
)
# every file is scanned unless it is binary, these extensions are skipped without reading them
$binaryExtensions = @('.png', '.jpg', '.jpeg', '.gif', '.ico', '.bmp', '.webp', '.pdf', '.zip', '.7z', '.gz', '.dll', '.exe', '.woff', '.woff2', '.ttf', '.otf', '.pptx', '.docx', '.xlsx')

function Test-BinaryFile {
    [CmdletBinding()]
    [OutputType([bool])]
    param([Parameter(Mandatory)] [string]$Path)
    $stream = [IO.File]::OpenRead($Path)
    try {
        $buffer = New-Object byte[] 8000
        $read = $stream.Read($buffer, 0, $buffer.Length)
        for ($i = 0; $i -lt $read; $i++) { if ($buffer[$i] -eq 0) { return $true } }
        return $false
    }
    finally { $stream.Dispose() }
}

function Test-PathInside {
    # true when Path is Root itself or below it, a sibling such as C:\repo-alt is outside C:\repo
    [CmdletBinding()]
    [OutputType([bool])]
    param([Parameter(Mandatory)] [string]$Path, [Parameter(Mandatory)] [string]$Root)
    $relative = [IO.Path]::GetRelativePath([IO.Path]::GetFullPath($Root), [IO.Path]::GetFullPath($Path))
    if ([IO.Path]::IsPathRooted($relative)) { return $false }
    $relative -ne '..' -and -not $relative.StartsWith('..' + [IO.Path]::DirectorySeparatorChar) -and
        -not $relative.StartsWith('../')
}

function Get-HygieneFinding {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [string]$RelativePath,
        [Parameter(Mandatory)] [AllowEmptyCollection()] [AllowEmptyString()] [string[]]$Lines,
        [string[]]$DenyTerms = @()
    )

    $rxGuid   = '\b[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}\b'
    $rxMail   = '\b[A-Za-z0-9._%+-]+@([A-Za-z0-9.-]+\.[A-Za-z]{2,})\b'
    $rxUnc    = '\\\\([A-Za-z0-9_.-]+)\\'
    $rxDrive  = '\b[C-Zc-z]:\\[^\s"''`|<>]*'
    $rxDomain = '\b((?:[a-z0-9-]+\.)+(?:com|de|net|org|local|io|eu|at|ch|info|biz|cloud|app|dev))\b(?!\.\w)'

    for ($i = 0; $i -lt $Lines.Count; $i++) {
        $line = $Lines[$i]
        $lineNo = $i + 1

        foreach ($m in [regex]::Matches($line, $rxGuid)) {
            if ($m.Value -match '^0{8}-0{4}-0{4}-0{4}-0{12}$') { continue }
            [pscustomobject]@{ File = $RelativePath; Line = $lineNo; Kind = 'GUID'; Value = $m.Value }
        }
        foreach ($m in [regex]::Matches($line, $rxMail)) {
            # a file name such as user01@contoso.com.csv carries the extension after the domain
            $domain = $m.Groups[1].Value.ToLowerInvariant() -replace '\.(csv|txt|md|json|xml|log|eml)$', ''
            if (Test-AllowedDomain -Domain $domain) { continue }
            [pscustomobject]@{ File = $RelativePath; Line = $lineNo; Kind = 'Mail'; Value = $m.Value }
        }
        foreach ($m in [regex]::Matches($line, $rxUnc)) {
            if ($m.Groups[1].Value -match '^(SRV-EXAMPLE\d+|server|<[^>]+>)$') { continue }
            [pscustomobject]@{ File = $RelativePath; Line = $lineNo; Kind = 'UNC'; Value = $m.Value }
        }
        foreach ($m in [regex]::Matches($line, $rxDrive)) {
            $value = $m.Value
            $generic = $false
            foreach ($prefix in $genericDrivePrefixes) {
                if ($value.StartsWith($prefix, [StringComparison]::OrdinalIgnoreCase)) { $generic = $true; break }
            }
            if ($generic -or $value.Length -le 3) { continue }
            [pscustomobject]@{ File = $RelativePath; Line = $lineNo; Kind = 'DrivePath'; Value = $value }
        }
        foreach ($m in [regex]::Matches($line.ToLowerInvariant(), $rxDomain)) {
            $domain = $m.Groups[1].Value
            if (Test-AllowedDomain -Domain $domain) { continue }
            [pscustomobject]@{ File = $RelativePath; Line = $lineNo; Kind = 'Domain'; Value = $domain }
        }
        foreach ($term in $DenyTerms) {
            if ([string]::IsNullOrWhiteSpace($term)) { continue }
            if ($line.IndexOf($term, [StringComparison]::OrdinalIgnoreCase) -ge 0) {
                [pscustomobject]@{ File = $RelativePath; Line = $lineNo; Kind = 'DenyTerm'; Value = '<deny term>' }
            }
        }
    }
}

function Test-AllowedDomain {
    [CmdletBinding()]
    [OutputType([bool])]
    param([Parameter(Mandatory)] [string]$Domain)
    foreach ($suffix in $allowedDomainSuffixes) {
        if ($Domain -eq $suffix -or $Domain.EndsWith('.' + $suffix)) { return $true }
    }
    return $false
}

$denyTerms = @()
if ($DenyListPath) {
    $resolvedDeny = [IO.Path]::GetFullPath($DenyListPath)
    if (Test-PathInside -Path $resolvedDeny -Root $Root) {
        throw 'The deny list must live outside the repository.'
    }
    $denyTerms = @(Get-Content -LiteralPath $resolvedDeny | Where-Object { $_ -and -not $_.StartsWith('#') })
}

$files = @(& git -C $Root ls-files --cached --others --exclude-standard)
$findings = foreach ($rel in $files) {
    if ($binaryExtensions -contains [IO.Path]::GetExtension($rel).ToLowerInvariant()) { continue }
    $full = Join-Path $Root $rel
    if (-not (Test-Path -LiteralPath $full -PathType Leaf)) { continue }
    if (Test-BinaryFile -Path $full) { continue }
    if ($rel -eq 'tools/Test-PortfolioHygiene.ps1') { continue }
    $content = @(Get-Content -LiteralPath $full)
    Get-HygieneFinding -RelativePath $rel -Lines $content -DenyTerms $denyTerms
}
$findings = @($findings)

Write-Host ('Hygiene scan: {0} files, {1} deny terms, {2} findings' -f $files.Count, $denyTerms.Count, $findings.Count)
if ($findings.Count -gt 0) {
    $findings | Format-Table -AutoSize | Out-String -Width 200 | Write-Host
}
if ($PassThru) { return $findings }
if ($findings.Count -gt 0) { exit 1 }
exit 0
