#requires -Version 5.1
<#
    AutopilotRename: reference version of the serial-number based device rename used as a Win32 app.

    Source text is kept ASCII on purpose: Intune runs the script with Windows PowerShell 5.1,
    which reads UTF-8 without BOM as ANSI. Generated CSV files are written UTF-8 WITH BOM.

    Functions:
      New-RenameMapping       serial number to target name, deterministic numbering
      Export-RenameMapping    CSV with BOM, written to a temp file and then moved
      Get-TargetComputerName  exact lookup, duplicates are an error
      Invoke-AutopilotRename  entry point used by the Win32 app, marker only after success
      Get-DeviceCleanupPlan   dry-run plan that never touches the Autopilot identity (hash)
#>

Set-StrictMode -Version Latest

function New-RenameMapping {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [AllowEmptyCollection()] [object[]]$Devices,
        [Parameter(Mandatory)] [ValidatePattern('^[A-Z0-9-]{2,10}$')] [string]$NamePrefix,
        [ValidateRange(0, 99999)] [int]$StartNumber = 1,
        [ValidateRange(2, 6)] [int]$PadLength = 4,
        [string[]]$ExcludeGroupTag = @()
    )

    $selected = @($Devices | Where-Object {
            -not [string]::IsNullOrWhiteSpace($_.SerialNumber) -and ($ExcludeGroupTag -notcontains $_.GroupTag)
        } | Sort-Object SerialNumber)

    $dupes = @($selected | Group-Object SerialNumber | Where-Object Count -GT 1)
    if ($dupes.Count -gt 0) {
        throw ('Duplicate serial numbers in source: ' + (($dupes | ForEach-Object Name) -join ', '))
    }

    $number = $StartNumber
    foreach ($device in $selected) {
        $name = '{0}{1}' -f $NamePrefix, $number.ToString().PadLeft($PadLength, '0')
        if ($name.Length -gt 15) { throw "Computer name '$name' is longer than 15 characters." }
        [pscustomobject]@{ SerialNumber = [string]$device.SerialNumber; ComputerName = $name }
        $number++
    }
}

function Export-RenameMapping {
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory)] [AllowEmptyCollection()] [object[]]$Mapping,
        [Parameter(Mandatory)] [string]$Path
    )

    $target = [IO.Path]::GetFullPath($Path)
    if (-not $PSCmdlet.ShouldProcess($target, 'Write rename mapping')) { return }

    $lines = @('"SerialNumber","ComputerName"')
    foreach ($row in $Mapping) {
        $lines += ('"{0}","{1}"' -f ($row.SerialNumber -replace '"', '""'), ($row.ComputerName -replace '"', '""'))
    }
    $tmp = $target + '.tmp'
    $utf8Bom = New-Object System.Text.UTF8Encoding($true)
    [IO.File]::WriteAllText($tmp, (($lines -join "`r`n") + "`r`n"), $utf8Bom)
    $check = @(Get-Content -LiteralPath $tmp -Encoding UTF8 | ConvertFrom-Csv)
    if ($check.Count -ne @($Mapping).Count) {
        Remove-Item -LiteralPath $tmp -Force
        throw 'Mapping check failed: row count differs.'
    }
    Move-Item -LiteralPath $tmp -Destination $target -Force
    Get-Item -LiteralPath $target
}

function Get-TargetComputerName {
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)] [AllowEmptyCollection()] [object[]]$Mapping,
        [Parameter(Mandatory)] [string]$SerialNumber,
        [string]$NamePattern = '^[A-Z0-9-]{1,15}$'
    )

    $hits = @($Mapping | Where-Object { [string]::Equals(([string]$_.SerialNumber).Trim(), $SerialNumber.Trim(), [StringComparison]::OrdinalIgnoreCase) })
    if ($hits.Count -eq 0) { throw "Serial number not in mapping: $SerialNumber" }
    if ($hits.Count -gt 1) { throw "Serial number is not unique in mapping: $SerialNumber" }
    $name = ([string]$hits[0].ComputerName).Trim().ToUpperInvariant()
    if ($name -notmatch $NamePattern) { throw "Target name does not match the naming pattern: $name" }
    $name
}

function Invoke-AutopilotRename {
    <#
    .SYNOPSIS
        Entry point of the Win32 app. Renames the device and writes the detection marker only on success.
    .PARAMETER GetSerial / GetComputerName / RenameAction
        Injectable script blocks. Defaults use CIM and Rename-Computer on a real device.
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory)] [string]$MappingPath,
        [Parameter(Mandatory)] [string]$MarkerPath,
        [string]$NamePattern = '^[A-Z0-9-]{1,15}$',
        [scriptblock]$GetSerial = { (Get-CimInstance -ClassName Win32_BIOS).SerialNumber },
        [scriptblock]$GetComputerName = { $env:COMPUTERNAME },
        [scriptblock]$RenameAction = { param($NewName) Rename-Computer -NewName $NewName -Force -ErrorAction Stop }
    )

    $result = [ordered]@{ Status = 'UNKNOWN'; Serial = $null; From = $null; To = $null; Message = $null }
    try {
        # a marker from an earlier run must not make a failed rename look installed
        if (-not $WhatIfPreference -and (Test-Path -LiteralPath $MarkerPath)) {
            Remove-Item -LiteralPath $MarkerPath -Force -ErrorAction Stop -WhatIf:$false -Confirm:$false
        }
        $mapping = @(Get-Content -LiteralPath $MappingPath -Encoding UTF8 -ErrorAction Stop | ConvertFrom-Csv)
        $serial = [string](& $GetSerial)
        $current = ([string](& $GetComputerName)).ToUpperInvariant()
        $result.Serial = $serial
        $result.From = $current
        $result.To = Get-TargetComputerName -Mapping $mapping -SerialNumber $serial -NamePattern $NamePattern

        if ($current -eq $result.To) {
            $result.Status = 'SUCCESS'
            $result.Message = 'Name already correct'
        }
        elseif ($PSCmdlet.ShouldProcess($current, "Rename to $($result.To)")) {
            & $RenameAction $result.To | Out-Null
            $result.Status = 'SUCCESS'
            $result.Message = 'Rename scheduled, effective after restart'
        }
        else {
            $result.Status = 'CANCELLED'
            $result.Message = 'WhatIf, nothing changed'
        }
    }
    catch {
        $result.Status = 'FAILURE'
        $result.Message = $_.Exception.Message
    }

    if ($result.Status -eq 'SUCCESS' -and -not $WhatIfPreference) {
        try {
            $markerDir = Split-Path -Parent $MarkerPath
            if ($markerDir -and -not (Test-Path -LiteralPath $markerDir)) {
                New-Item -ItemType Directory -Path $markerDir -Force -WhatIf:$false -Confirm:$false | Out-Null
            }
            $utf8Bom = New-Object System.Text.UTF8Encoding($true)
            [IO.File]::WriteAllText($MarkerPath, ('{0};{1}' -f $result.To, (Get-Date).ToString('s')), $utf8Bom)
        }
        catch {
            $result.Status = 'FAILURE'
            $result.Message = 'Rename done but marker not written: ' + $_.Exception.Message
        }
    }
    [pscustomobject]$result
}

function Get-DeviceCleanupPlan {
    <#
    .SYNOPSIS
        Builds a dry-run plan of stale records. The Autopilot identity (hardware hash) is never part
        of the plan, nor the Entra device linked to it, nor anything carrying a test group tag.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [AllowEmptyCollection()] [object[]]$EntraDevices,
        [Parameter(Mandatory)] [AllowEmptyCollection()] [object[]]$AutopilotDevices,
        [ValidateRange(30, 3650)] [int]$StaleDays = 90,
        [string[]]$ProtectedGroupTag = @(),
        [datetime]$Now = (Get-Date)
    )

    $linkedIds = @($AutopilotDevices | Where-Object { $_.AzureAdDeviceId } | ForEach-Object { [string]$_.AzureAdDeviceId })
    $protectedSerials = @($AutopilotDevices | Where-Object { $ProtectedGroupTag -contains $_.GroupTag } | ForEach-Object { [string]$_.SerialNumber })

    foreach ($device in $EntraDevices) {
        $reason = $null
        if ($linkedIds -contains [string]$device.DeviceId) { $reason = 'Linked to Autopilot identity' }
        elseif ($device.PSObject.Properties['SerialNumber'] -and $protectedSerials -contains [string]$device.SerialNumber) { $reason = 'Protected group tag' }
        elseif (-not $device.ApproximateLastSignInDateTime) { $reason = 'No sign-in date, cannot judge' }
        elseif (($Now - [datetime]$device.ApproximateLastSignInDateTime).TotalDays -lt $StaleDays) { $reason = 'Recently active' }

        [pscustomobject]@{
            DeviceId    = $device.DeviceId
            DisplayName = $device.DisplayName
            Action      = if ($reason) { 'Keep' } else { 'Remove (dry run)' }
            Reason      = if ($reason) { $reason } else { "No sign-in for $StaleDays days or more" }
        }
    }
}

Export-ModuleMember -Function New-RenameMapping, Export-RenameMapping, Get-TargetComputerName,
    Invoke-AutopilotRename, Get-DeviceCleanupPlan
