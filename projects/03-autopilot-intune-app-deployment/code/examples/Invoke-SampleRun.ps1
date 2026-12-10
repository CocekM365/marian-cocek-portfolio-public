#requires -Version 7.0
<#
.SYNOPSIS
    Sample run with neutral test devices: mapping, rename with injected actions, cleanup plan.

.DESCRIPTION
    Nothing is renamed and no tenant is contacted. The serial number, the computer name and the
    rename action are injected. Marker and CSV go to a temporary folder that is removed at the end.
    The cleanup plan shows one stale Entra device that is removed in the dry run and one device
    linked to an Autopilot identity that is kept.

.EXAMPLE
    pwsh -NoProfile -File ./examples/Invoke-SampleRun.ps1
#>
[CmdletBinding()]
param()

Import-Module (Join-Path $PSScriptRoot '..' 'AutopilotRename.psm1') -Force

$work = Join-Path ([IO.Path]::GetTempPath()) ('autopilot-demo-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $work | Out-Null
try {
    $devices = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'sample-devices.json') -Raw | ConvertFrom-Json

    Write-Output '1. Mapping, device with group tag SampleTag is left out'
    $map = New-RenameMapping -Devices $devices -NamePrefix 'NB' -StartNumber 1 -ExcludeGroupTag 'SampleTag'
    $csv = Export-RenameMapping -Mapping $map -Path (Join-Path $work 'rename-mapping.csv')
    $map | Format-Table SerialNumber, ComputerName | Out-String | ForEach-Object { $_.TrimEnd() }

    Write-Output ''
    Write-Output '2. Rename for serial SN-TEST-0004, rename action is a stand-in'
    $marker = Join-Path $work 'rename.marker'
    $r = Invoke-AutopilotRename -MappingPath $csv.FullName -MarkerPath $marker `
        -GetSerial { 'SN-TEST-0004' } -GetComputerName { 'DESKTOP-TEST01' } -RenameAction { param($NewName) }
    Write-Output ('Status {0}, {1} to {2}, marker present: {3}' -f $r.Status, $r.From, $r.To, (Test-Path -LiteralPath $marker))

    Write-Output ''
    Write-Output '3. Rename for serial SN-TEST-0002 (excluded device)'
    $r = Invoke-AutopilotRename -MappingPath $csv.FullName -MarkerPath $marker `
        -GetSerial { 'SN-TEST-0002' } -GetComputerName { 'DESKTOP-TEST02' } -RenameAction { param($NewName) }
    Write-Output ('Status {0}, marker present: {1}, message: {2}' -f $r.Status, (Test-Path -LiteralPath $marker), $r.Message)

    Write-Output ''
    Write-Output '4. Cleanup plan (dry run)'
    $now = [datetime]'2026-12-01'
    $entra = @(
        [pscustomobject]@{ DeviceId = 'entra-1'; DisplayName = 'NB0001'; ApproximateLastSignInDateTime = '2026-11-28' }
        [pscustomobject]@{ DeviceId = 'entra-2'; DisplayName = 'OLD-NB-07'; ApproximateLastSignInDateTime = '2026-05-01' }
        [pscustomobject]@{ DeviceId = 'entra-3'; DisplayName = 'NB0009'; ApproximateLastSignInDateTime = '2026-04-01' }
    )
    $autopilot = @([pscustomobject]@{ SerialNumber = 'SN-TEST-0009'; GroupTag = 'Standard'; AzureAdDeviceId = 'entra-3' })
    Get-DeviceCleanupPlan -EntraDevices $entra -AutopilotDevices $autopilot -Now $now |
        Format-Table DisplayName, Action, Reason | Out-String | ForEach-Object { $_.TrimEnd() }
}
finally { Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue }
