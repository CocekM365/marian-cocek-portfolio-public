#requires -Version 7.0
<#
    AppInventory: reference version of an application inventory with update detection.

    Decisions:
      - names are normalised for grouping, the original text is kept for the report
      - a version that cannot be parsed is NotCheckable, never "current"
      - device counts come from one source and are not added up across sources
      - a Graph batch contains read requests only and never more than 20 requests
      - packaging suggestions use catalog data only, anything else goes to manual review
#>

Set-StrictMode -Version Latest

function ConvertTo-AppKey {
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)] [string]$Publisher, [Parameter(Mandatory)] [string]$Name)
    $clean = { param($t) ((($t -replace '\(x(86|64)\)', '') -replace '[^\p{L}\p{N}]+', ' ').Trim().ToLowerInvariant()) }
    "$(& $clean $Publisher)|$(& $clean $Name)"
}

function ConvertTo-AppVersion {
    <#
    .SYNOPSIS
        Parses a version leniently (leading v, trailing build text). Returns $null when there is
        no usable numeric version.
    #>
    [CmdletBinding()]
    [OutputType([version])]
    param([AllowNull()] [string]$Text)
    if ([string]::IsNullOrWhiteSpace($Text)) { return $null }
    $m = [regex]::Match($Text.Trim(), '^[vV]?(\d+(\.\d+){0,3})')
    if (-not $m.Success) { return $null }
    $parts = $m.Groups[1].Value.Split('.')
    if ($parts.Count -eq 1) { $parts += '0' }
    [version]($parts -join '.')
}

function Merge-AppInventory {
    <#
    .SYNOPSIS
        Groups detected-app rows (DeviceId, Name, Publisher, Version) by normalised key.
        Each device counts once per app even when it reports several versions.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory)] [AllowEmptyCollection()] [object[]]$Rows)
    $valid = @($Rows | Where-Object { $_.Name -and $_.Publisher -and $_.DeviceId })
    foreach ($g in ($valid | Group-Object { ConvertTo-AppKey -Publisher $_.Publisher -Name $_.Name })) {
        $items = @($g.Group)
        [pscustomobject]@{
            Key         = $g.Name
            Name        = $items[0].Name
            Publisher   = $items[0].Publisher
            Devices     = @($items.DeviceId | Sort-Object -Unique).Count
            Versions    = @($items.Version | Where-Object { $_ } | Sort-Object -Unique)
        }
    }
}

function Get-AppUpdateStatus {
    <#
    .SYNOPSIS
        Compares every reported version with the minimum version of a catalog entry.
        Outdated, Current, NotInCatalog, or NotCheckable when a version cannot be parsed.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)] [AllowEmptyCollection()] [object[]]$Inventory,
        [Parameter(Mandatory)] [hashtable]$Catalog
    )
    foreach ($app in $Inventory) {
        if (-not $Catalog.ContainsKey($app.Key)) {
            [pscustomobject]@{ Key = $app.Key; Status = 'NotInCatalog'; Detail = 'No minimum version known' }
            continue
        }
        $min = ConvertTo-AppVersion -Text $Catalog[$app.Key].MinimumVersion
        $parsed = [System.Collections.Generic.List[object]]::new()
        foreach ($v in $app.Versions) { $parsed.Add((ConvertTo-AppVersion -Text $v)) }
        $unparsed = @($parsed | Where-Object { $null -eq $_ })
        if ($null -eq $min -or $parsed.Count -eq 0 -or $unparsed.Count -gt 0) {
            [pscustomobject]@{ Key = $app.Key; Status = 'NotCheckable'; Detail = 'Version missing or not parseable' }
            continue
        }
        $old = @($parsed | Where-Object { $_ -lt $min })
        if ($old.Count -gt 0) { [pscustomobject]@{ Key = $app.Key; Status = 'Outdated'; Detail = "$($old.Count) of $($parsed.Count) versions below $min" } }
        else { [pscustomobject]@{ Key = $app.Key; Status = 'Current'; Detail = "all versions at or above $min" } }
    }
}

function New-PackagingSuggestion {
    <#
    .SYNOPSIS
        Builds a packaging suggestion from catalog data. Without catalog data or silent switch
        the suggestion is ManualReview and has no install command.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)] [psobject]$App,
        [Parameter(Mandatory)] [hashtable]$Catalog
    )
    $entry = if ($Catalog.ContainsKey($App.Key)) { $Catalog[$App.Key] } else { $null }
    if ($null -eq $entry -or -not $entry.SilentSwitch) {
        return [pscustomobject]@{ Key = $App.Key; Decision = 'ManualReview'; InstallCommand = $null; Detection = $null }
    }
    [pscustomobject]@{
        Key            = $App.Key
        Decision       = 'Suggest'
        InstallCommand = "$($entry.Installer) $($entry.SilentSwitch)"
        Detection      = "Installed version at or above $($entry.MinimumVersion)"
    }
}

function New-GraphBatchRequest {
    <#
    .SYNOPSIS
        Splits read requests into batches of at most 20 and refuses anything but GET.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)] [AllowEmptyCollection()] [object[]]$Requests,
        [ValidateRange(1, 20)] [int]$BatchSize = 20
    )
    foreach ($r in $Requests) {
        if ($r.Method -ne 'GET') { throw "Only GET is allowed in this batch, got $($r.Method)" }
    }
    for ($i = 0; $i -lt $Requests.Count; $i += $BatchSize) {
        $slice = @($Requests[$i..([Math]::Min($i + $BatchSize, $Requests.Count) - 1)])
        $n = 0
        [pscustomobject]@{
            Uri  = 'https://graph.microsoft.com/v1.0/$batch'
            Body = @{ requests = @($slice | ForEach-Object { $n++; @{ id = "$n"; method = 'GET'; url = $_.Url } }) }
        }
    }
}

Export-ModuleMember -Function ConvertTo-AppKey, ConvertTo-AppVersion, Merge-AppInventory, Get-AppUpdateStatus, New-PackagingSuggestion, New-GraphBatchRequest
