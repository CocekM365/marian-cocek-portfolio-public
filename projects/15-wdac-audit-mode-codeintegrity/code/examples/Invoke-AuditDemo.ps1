#requires -Version 7.0
<#
.SYNOPSIS
    Sample run with neutral test events: parse, join signers, group, suggest rules, check coverage.

.DESCRIPTION
    No event log is read and nothing is uploaded. The events are generated XML strings, the
    names are made up.

.EXAMPLE
    pwsh -NoProfile -File ./examples/Invoke-AuditDemo.ps1
#>
[CmdletBinding()]
param()

Import-Module (Join-Path $PSScriptRoot '..' 'WdacAudit.psm1') -Force

function New-DemoEvent {
    param([int]$Id, [string]$Device, [string]$Activity, [hashtable]$Data = @{}, [string]$Time = '2026-11-20T08:15:00Z')
    $items = ($Data.GetEnumerator() | ForEach-Object { "<Data Name=""$($_.Key)"">$($_.Value)</Data>" }) -join ''
    "<Event xmlns=""http://schemas.microsoft.com/win/2004/08/events/event""><System><EventID>$Id</EventID><TimeCreated SystemTime=""$Time""/><Correlation ActivityID=""{$Activity}""/><Computer>$Device</Computer></System><EventData>$items</EventData></Event>"
}

$xml = @(
    New-DemoEvent 3076 'PC-EXAMPLE01' 'act-0001' @{ 'File Name' = 'viewer.exe'; ProductName = 'Sample Viewer'; UserWriteable = '0' }
    New-DemoEvent 3089 'PC-EXAMPLE01' 'act-0001' @{ PublisherName = 'Contoso Software' }
    New-DemoEvent 3076 'PC-EXAMPLE02' 'act-0002' @{ 'File Name' = 'viewer.dll'; ProductName = 'Sample Viewer'; UserWriteable = '0' }
    New-DemoEvent 3089 'PC-EXAMPLE02' 'act-0002' @{ PublisherName = 'Contoso Software' }
    New-DemoEvent 3076 'PC-EXAMPLE02' 'act-0003' @{ 'File Name' = 'helper.exe'; ProductName = 'Sample Helper'; UserWriteable = '1' }
    New-DemoEvent 3089 'PC-EXAMPLE02' 'act-0003' @{ PublisherName = 'Fabrikam Tools' }
    New-DemoEvent 3076 'PC-EXAMPLE01' 'act-0004' @{ 'File Name' = 'unknown.exe' }
)
$events = @($xml | ConvertFrom-CodeIntegrityEvent)
$joined = @(Join-SignerInfo -Events $events)

'1. Software list from audit events'
$groups = @(Group-AuditSoftware -Events $joined)
$groups | Sort-Object Software | Format-Table Software, Events, Devices, Files, UserWriteable | Out-String -Width 120

'2. Rule suggestions'
$groups | Sort-Object Software | Get-AllowRuleSuggestion | Format-Table Software, Rule | Out-String -Width 120

'3. Coverage, three devices expected'
Test-AuditCoverage -ExpectedDevices 'PC-EXAMPLE01', 'PC-EXAMPLE02', 'PC-EXAMPLE03' -Events $joined -Since ([datetime]'2026-11-01') |
    Format-Table Device, Status | Out-String -Width 120
