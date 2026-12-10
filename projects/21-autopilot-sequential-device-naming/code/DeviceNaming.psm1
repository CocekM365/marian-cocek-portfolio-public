#requires -Version 5.1
<#
    DeviceNaming: reference version of the numbering logic for sequential device names (PREFIX plus four digits).

    Autopilot and Intune can set a prefix with a random suffix or the serial number, but no running
    inventory number. The number is worked out outside of Intune and written to a mapping CSV
    (serial number to computer name). A rename app reads that CSV (see project 03).

    Rules:
      - The numbers in use are the union of the CSV, Intune and Entra ID.
      - A device that already has a row keeps it. Existing CSV lines are never rewritten.
      - A device that already carries a valid name in Entra ID or Intune adopts that name.
      - New devices get the next number after the highest one in use. Gaps are not filled.
      - Without -Apply only a plan is returned. With -Apply new rows are appended to the CSV.
      - An empty or missing device list stops the run, it is never treated as "nothing to do".

    All Graph access goes through an injected script block, so the module runs offline.
    Source text stays ASCII, the CSV is written as UTF-8 with BOM for Windows PowerShell 5.1.
#>

Set-StrictMode -Version Latest

$script:SerialPattern = '^[A-Za-z0-9._-]{1,64}$'

function Assert-NamePrefix {
    [CmdletBinding()]
    param([Parameter(Mandatory)] [string]$Prefix)
    if ($Prefix -cnotmatch '^[A-Z0-9-]{2,10}$') {
        throw "Prefix '$Prefix' must be 2 to 10 characters of A-Z, 0-9 and hyphen."
    }
}

function ConvertTo-DeviceNumber {
    <#
    .SYNOPSIS
        Returns the running number of a name such as PC-0042, or $null when the name does not follow
        the scheme. A trailing dollar sign (computer account notation) is ignored.
    #>
    [CmdletBinding()]
    param(
        [AllowNull()] [AllowEmptyString()] [string]$Name,
        [Parameter(Mandatory)] [string]$Prefix
    )
    if ([string]::IsNullOrWhiteSpace($Name)) { return $null }
    $clean = $Name.Trim().TrimEnd('$')
    $pattern = '^' + [regex]::Escape($Prefix) + '(\d{4})$'
    $match = [regex]::Match($clean, $pattern, [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
    if (-not $match.Success) { return $null }
    $number = [int]$match.Groups[1].Value
    if ($number -lt 1) { return $null }
    $number
}

function Format-DeviceName {
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)] [string]$Prefix,
        [Parameter(Mandatory)] [ValidateRange(1, 9999)] [int]$Number
    )
    '{0}{1}' -f $Prefix, $Number.ToString('0000')
}

function Get-UsedDeviceNumber {
    <#
    .SYNOPSIS
        Union of all numbers in use: CSV rows, Entra ID display names and Intune device names.
    #>
    [CmdletBinding()]
    param(
        [AllowEmptyCollection()] [object[]]$Mapping = @(),
        [AllowEmptyCollection()] [object[]]$EntraDevice = @(),
        [AllowEmptyCollection()] [object[]]$IntuneDevice = @(),
        [Parameter(Mandatory)] [string]$Prefix
    )
    $names = @()
    $names += @($Mapping | ForEach-Object { $_.ComputerName })
    $names += @($EntraDevice | ForEach-Object { $_.DisplayName })
    $names += @($IntuneDevice | ForEach-Object { $_.DeviceName })
    $used = @()
    foreach ($name in $names) {
        $number = ConvertTo-DeviceNumber -Name $name -Prefix $Prefix
        if ($null -ne $number) { $used += $number }
    }
    @($used | Sort-Object -Unique)
}

function New-NumberingPlan {
    <#
    .SYNOPSIS
        Works out the target name for every Autopilot device of the chosen group tag.
    .DESCRIPTION
        Action is Keep (row exists in the CSV), Adopt (name taken over from Entra ID or Intune),
        New (next free number) or Conflict (two devices claim the same number, nothing is assigned).
        Source tells where the name came from, so a result can be traced.
    #>
    [CmdletBinding()]
    param(
        [AllowEmptyCollection()] [object[]]$Mapping = @(),
        [Parameter(Mandatory)] [AllowEmptyCollection()] [object[]]$AutopilotDevice,
        [AllowEmptyCollection()] [object[]]$EntraDevice = @(),
        [AllowEmptyCollection()] [object[]]$IntuneDevice = @(),
        [Parameter(Mandatory)] [string]$Prefix,
        [string]$GroupTag,
        [ValidateRange(1, 9999)] [int]$StartNumber = 1
    )

    Assert-NamePrefix -Prefix $Prefix
    if (@($AutopilotDevice).Count -eq 0) {
        throw 'The Autopilot device list is empty. Not signed in, wrong module or wrong PowerShell version? Stopping.'
    }

    $candidates = @($AutopilotDevice | Where-Object {
            -not [string]::IsNullOrWhiteSpace($_.SerialNumber) -and
            ([string]::IsNullOrEmpty($GroupTag) -or $_.GroupTag -eq $GroupTag)
        })
    foreach ($candidate in $candidates) {
        if ([string]$candidate.SerialNumber -cnotmatch $script:SerialPattern) {
            throw "Serial number '$($candidate.SerialNumber)' has characters outside A-Z, a-z, 0-9, dot, underscore and hyphen."
        }
    }
    $dupes = @($candidates | Group-Object SerialNumber | Where-Object Count -GT 1)
    if ($dupes.Count -gt 0) { throw ('Duplicate serial numbers in the Autopilot list: ' + (($dupes | ForEach-Object Name) -join ', ')) }
    $mapDupes = @($Mapping | Group-Object SerialNumber | Where-Object Count -GT 1)
    if ($mapDupes.Count -gt 0) { throw ('Duplicate serial numbers in the CSV: ' + (($mapDupes | ForEach-Object Name) -join ', ')) }

    $used = @(Get-UsedDeviceNumber -Mapping $Mapping -EntraDevice $EntraDevice -IntuneDevice $IntuneDevice -Prefix $Prefix)
    $claimed = @{}
    foreach ($row in $Mapping) {
        $n = ConvertTo-DeviceNumber -Name $row.ComputerName -Prefix $Prefix
        if ($null -ne $n -and -not $claimed.ContainsKey($n)) { $claimed[$n] = [string]$row.SerialNumber }
    }

    $sorted = @($candidates | Sort-Object { [string]$_.SerialNumber })
    $result = New-Object System.Collections.ArrayList
    $pending = New-Object System.Collections.ArrayList

    foreach ($device in $sorted) {
        $serial = [string]$device.SerialNumber
        $row = @($Mapping | Where-Object { [string]$_.SerialNumber -eq $serial }) | Select-Object -First 1
        if ($row) {
            [void]$result.Add([pscustomobject]@{ SerialNumber = $serial; ComputerName = [string]$row.ComputerName; Action = 'Keep'; Source = 'CSV' })
            continue
        }

        $name = $null
        $source = $null
        if ($device.PSObject.Properties['AzureAdDeviceId'] -and $device.AzureAdDeviceId) {
            $entra = @($EntraDevice | Where-Object { [string]$_.DeviceId -eq [string]$device.AzureAdDeviceId }) | Select-Object -First 1
            if ($entra -and $null -ne (ConvertTo-DeviceNumber -Name $entra.DisplayName -Prefix $Prefix)) {
                $name = ([string]$entra.DisplayName).Trim().TrimEnd('$').ToUpperInvariant()
                $source = 'Entra ID'
            }
        }
        if (-not $name) {
            $intune = @($IntuneDevice | Where-Object {
                    [string]$_.SerialNumber -eq $serial -and $null -ne (ConvertTo-DeviceNumber -Name $_.DeviceName -Prefix $Prefix)
                }) | Select-Object -First 1
            if ($intune) {
                $name = ([string]$intune.DeviceName).Trim().ToUpperInvariant()
                $source = 'Intune'
            }
        }

        if ($name) {
            $n = ConvertTo-DeviceNumber -Name $name -Prefix $Prefix
            if ($claimed.ContainsKey($n) -and $claimed[$n] -ne $serial) {
                [void]$result.Add([pscustomobject]@{ SerialNumber = $serial; ComputerName = $name; Action = 'Conflict'; Source = "$source, number also used by serial $($claimed[$n])" })
            }
            else {
                $claimed[$n] = $serial
                [void]$result.Add([pscustomobject]@{ SerialNumber = $serial; ComputerName = $name; Action = 'Adopt'; Source = $source })
            }
        }
        else { [void]$pending.Add($serial) }
    }

    $highest = $StartNumber - 1
    foreach ($n in $used) { if ($n -gt $highest) { $highest = $n } }
    foreach ($n in $claimed.Keys) { if ($n -gt $highest) { $highest = $n } }
    $next = $highest + 1
    foreach ($serial in $pending) {
        if ($next -gt 9999) { throw 'No free number left, the scheme allows 9999 devices.' }
        [void]$result.Add([pscustomobject]@{ SerialNumber = $serial; ComputerName = (Format-DeviceName -Prefix $Prefix -Number $next); Action = 'New'; Source = 'Next free number' })
        $next++
    }
    @($result | Sort-Object SerialNumber)
}

function Read-NamingCsv {
    [CmdletBinding()]
    param([Parameter(Mandatory)] [string]$Path)
    if (-not (Test-Path -LiteralPath $Path)) { return , @() }
    $rows = @(Import-Csv -LiteralPath $Path)
    foreach ($row in $rows) {
        if (-not $row.PSObject.Properties['SerialNumber'] -or -not $row.PSObject.Properties['ComputerName']) {
            throw 'The CSV needs the columns SerialNumber and ComputerName.'
        }
    }
    , $rows
}

function Export-NamingCsv {
    <#
    .SYNOPSIS
        Appends the new rows of a plan to the CSV. Without -Apply nothing is written.
    .DESCRIPTION
        An existing file is copied to a time-stamped backup first. Existing lines stay as they are.
        The new content is written to a temporary file and moved over the original.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [AllowEmptyCollection()] [object[]]$Plan,
        [Parameter(Mandatory)] [string]$Path,
        [switch]$Apply
    )

    if (@($Plan | Where-Object Action -EQ 'Conflict').Count -gt 0) {
        throw 'The plan contains conflicts. Resolve them before writing.'
    }
    $add = @($Plan | Where-Object { $_.Action -eq 'Adopt' -or $_.Action -eq 'New' })
    $info = [pscustomobject]@{ Applied = $false; Added = $add.Count; Path = $Path; Backup = $null }
    if (-not $Apply -or $add.Count -eq 0) { return $info }

    $utf8Bom = New-Object System.Text.UTF8Encoding($true)
    $text = 'SerialNumber,ComputerName' + "`r`n"
    if (Test-Path -LiteralPath $Path) {
        $info.Backup = '{0}.bak-{1}' -f $Path, (Get-Date -Format 'yyyyMMddHHmmssfff')
        Copy-Item -LiteralPath $Path -Destination $info.Backup
        $text = [System.IO.File]::ReadAllText($Path)
        if ($text.Length -gt 0 -and -not $text.EndsWith("`n")) { $text += "`r`n" }
    }
    foreach ($row in $add) { $text += ('{0},{1}' -f $row.SerialNumber, $row.ComputerName) + "`r`n" }

    $temp = $Path + '.tmp'
    [System.IO.File]::WriteAllText($temp, $text, $utf8Bom)
    Move-Item -LiteralPath $temp -Destination $Path -Force
    $info.Applied = $true
    $info
}

function Invoke-GraphPaged {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [scriptblock]$GraphGet,
        [Parameter(Mandatory)] [string]$Uri
    )
    $items = @()
    $next = $Uri
    while ($next) {
        $page = & $GraphGet $next
        if ($null -eq $page) { throw "No answer from Graph for $Uri. Not signed in or module missing?" }
        if (-not $page.PSObject.Properties['value']) { throw "Unexpected Graph answer for $Uri, no value property." }
        $items += @($page.value)
        $link = $page.PSObject.Properties['@odata.nextLink']
        $next = if ($link) { [string]$link.Value } else { $null }
    }
    , $items
}

function Get-DeviceInventory {
    <#
    .SYNOPSIS
        Reads the three device lists with GET requests only, through an injected transport.
    .DESCRIPTION
        GraphGet receives a relative URI and returns the parsed JSON object, for example by wrapping
        Invoke-MgGraphRequest -Method GET. A missing answer or an empty Autopilot list stops the run.
    #>
    [CmdletBinding()]
    param([Parameter(Mandatory)] [scriptblock]$GraphGet)

    $autopilot = Invoke-GraphPaged -GraphGet $GraphGet -Uri '/v1.0/deviceManagement/windowsAutopilotDeviceIdentities'
    if ($autopilot.Count -eq 0) { throw 'Graph returned 0 Autopilot devices. Stopping instead of continuing with an empty list.' }
    $entra = Invoke-GraphPaged -GraphGet $GraphGet -Uri '/v1.0/devices?$select=deviceId,displayName'
    $intune = Invoke-GraphPaged -GraphGet $GraphGet -Uri '/v1.0/deviceManagement/managedDevices?$select=serialNumber,deviceName'

    [pscustomobject]@{
        AutopilotDevice = @($autopilot | ForEach-Object {
                [pscustomobject]@{ SerialNumber = $_.serialNumber; GroupTag = $_.groupTag; AzureAdDeviceId = $_.azureActiveDirectoryDeviceId }
            })
        EntraDevice     = @($entra | ForEach-Object { [pscustomobject]@{ DeviceId = $_.deviceId; DisplayName = $_.displayName } })
        IntuneDevice    = @($intune | ForEach-Object { [pscustomobject]@{ SerialNumber = $_.serialNumber; DeviceName = $_.deviceName } })
    }
}

Export-ModuleMember -Function ConvertTo-DeviceNumber, Format-DeviceName, Get-UsedDeviceNumber, New-NumberingPlan,
    Read-NamingCsv, Export-NamingCsv, Get-DeviceInventory
