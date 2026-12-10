#requires -Version 5.1
<#
    Win32 app detection script (reference version). Intune treats "exit 0 with output" as installed.
    The marker is written by Invoke-AutopilotRename only after a successful rename, and a marker
    from an earlier attempt is removed first, so a failed rename keeps the app "not installed"
    and visible in the app status.
    Source text is ASCII on purpose (Windows PowerShell 5.1).
#>
[CmdletBinding()]
param(
    [string]$MarkerPath = 'C:\ProgramData\SampleAutopilotRename\rename.marker'
)

if (Test-Path -LiteralPath $MarkerPath) {
    $content = Get-Content -LiteralPath $MarkerPath -Raw -Encoding UTF8
    Write-Output ('Rename marker found: ' + $content.Trim())
    exit 0
}
exit 1
