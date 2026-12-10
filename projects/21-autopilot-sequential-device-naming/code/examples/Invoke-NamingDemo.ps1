#requires -Version 5.1
<#
.SYNOPSIS
    Sample run with neutral test devices: numbering plan, CSV append and a Graph read that fails loudly.

.DESCRIPTION
    No tenant is contacted. The inventory comes from sample-inventory.json, the CSV is written to a
    temporary folder that is removed at the end.

.EXAMPLE
    pwsh -NoProfile -File ./examples/Invoke-NamingDemo.ps1
#>
[CmdletBinding()]
param()

Import-Module (Join-Path (Split-Path -Parent $PSScriptRoot) 'DeviceNaming.psm1') -Force

$work = Join-Path ([IO.Path]::GetTempPath()) ('naming-demo-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $work | Out-Null
try {
    $inventory = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'sample-inventory.json') -Raw | ConvertFrom-Json
    $csvPath = Join-Path $work 'rename-mapping.csv'
    $seed = @('SerialNumber,ComputerName') + @($inventory.csv | ForEach-Object { '{0},{1}' -f $_.SerialNumber, $_.ComputerName })
    [IO.File]::WriteAllLines($csvPath, $seed, (New-Object System.Text.UTF8Encoding($true)))
    $mapping = Read-NamingCsv -Path $csvPath

    Write-Output '1. Numbers in use (CSV, Entra ID and Intune together)'
    $used = @(Get-UsedDeviceNumber -Mapping $mapping -EntraDevice $inventory.entra -IntuneDevice $inventory.intune -Prefix 'PC-')
    Write-Output ($used -join ', ')

    Write-Output ''
    Write-Output '2. Plan for group tag Standard, nothing is written'
    $plan = New-NumberingPlan -Mapping $mapping -AutopilotDevice $inventory.autopilot -EntraDevice $inventory.entra `
        -IntuneDevice $inventory.intune -Prefix 'PC-' -GroupTag 'Standard'
    $plan | Format-Table SerialNumber, ComputerName, Action, Source | Out-String | ForEach-Object { $_.TrimEnd() }

    Write-Output ''
    Write-Output '3. Apply, existing lines stay and new rows are appended'
    $info = Export-NamingCsv -Plan $plan -Path $csvPath -Apply
    Write-Output ('Rows added: {0}, backup written: {1}' -f $info.Added, [bool]$info.Backup)
    Get-Content -LiteralPath $csvPath | Where-Object { $_ }

    Write-Output ''
    Write-Output '4. Second run on the same data changes nothing'
    $again = New-NumberingPlan -Mapping (Read-NamingCsv -Path $csvPath) -AutopilotDevice $inventory.autopilot -EntraDevice $inventory.entra `
        -IntuneDevice $inventory.intune -Prefix 'PC-' -GroupTag 'Standard'
    Write-Output ('Rows to add: {0}' -f @($again | Where-Object { $_.Action -in 'Adopt', 'New' }).Count)

    Write-Output ''
    Write-Output '5. Graph without a session'
    try { Get-DeviceInventory -GraphGet { param($Uri) $null } | Out-Null }
    catch { Write-Output ('Stopped: ' + $_.Exception.Message) }
}
finally { Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue }
