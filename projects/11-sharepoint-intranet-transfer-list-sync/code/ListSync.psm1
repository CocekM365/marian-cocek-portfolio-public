#requires -Version 7.0
<#
    ListSync: reference version of a SharePoint list reconciliation and a transfer library clean-up.

      Compare-ListItem              source vs. target by a key column: Add / Update / Remove / Unchanged / Conflict
      Invoke-ListSyncPlan           applies the plan, dry run by default, Remove only with -AllowRemove
      Get-TransferCleanupPlan       files in a transfer library older than N days, except locked or on hold
#>

Set-StrictMode -Version Latest

function Get-ItemField {
    [CmdletBinding()]
    param([AllowNull()] [object]$Item, [Parameter(Mandatory)] [string]$Name)
    if ($null -eq $Item) { return $null }
    if ($Item -is [System.Collections.IDictionary]) { if ($Item.Contains($Name)) { return $Item[$Name] } else { return $null } }
    if ($Item.PSObject.Properties[$Name]) { return $Item.$Name }
    $null
}

function ConvertTo-ComparableValue {
    [CmdletBinding()]
    [OutputType([string])]
    param([AllowNull()] [object]$Value)
    if ($null -eq $Value) { return '' }
    if ($Value -is [datetime]) { return $Value.ToUniversalTime().ToString('s') }
    if ($Value -is [System.Collections.IEnumerable] -and $Value -isnot [string]) { return (@($Value | ForEach-Object { [string]$_ } | Sort-Object) -join ';') }
    ([string]$Value).Trim()
}

function Compare-ListItem {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [AllowEmptyCollection()] [object[]]$Source,
        [Parameter(Mandatory)] [AllowEmptyCollection()] [object[]]$Target,
        [Parameter(Mandatory)] [string]$Key,
        [Parameter(Mandatory)] [string[]]$Fields
    )

    $keyName = $Key
    $index = {
        param($rows)
        $map = @{}
        $dupes = New-Object System.Collections.Generic.HashSet[string]
        $missingKey = 0
        foreach ($row in $rows) {
            $k = (ConvertTo-ComparableValue (Get-ItemField $row $keyName)).ToLowerInvariant()
            if (-not $k) { $missingKey++; continue }
            if ($map.ContainsKey($k)) { [void]$dupes.Add($k) } else { $map[$k] = $row }
        }
        [pscustomobject]@{ Map = $map; Duplicates = $dupes; MissingKey = $missingKey }
    }
    $src = & $index $Source
    $dst = & $index $Target

    # rows without a key are never silently dropped: they are reported, and a source row without
    # key blocks every removal, because the matching target row would otherwise look orphaned
    if ($src.MissingKey -gt 0) {
        [pscustomobject]@{ Key = ''; Action = 'Conflict'; Changes = @(); TargetId = $null; Reason = "$($src.MissingKey) source rows without key '$keyName'" }
    }
    if ($dst.MissingKey -gt 0) {
        [pscustomobject]@{ Key = ''; Action = 'Conflict'; Changes = @(); TargetId = $null; Reason = "$($dst.MissingKey) target rows without key '$keyName'" }
    }

    $keys = @($src.Map.Keys) + @($dst.Map.Keys) | Sort-Object -Unique
    foreach ($k in $keys) {
        if ($src.Duplicates.Contains($k) -or $dst.Duplicates.Contains($k)) {
            [pscustomobject]@{ Key = $k; Action = 'Conflict'; Changes = @(); TargetId = $null; Reason = 'Key is not unique' }
            continue
        }
        $s = $src.Map[$k]
        $t = $dst.Map[$k]
        if ($null -ne $s -and $null -eq $t) {
            [pscustomobject]@{ Key = $k; Action = 'Add'; Changes = $Fields; TargetId = $null; Reason = 'Missing in target' }
        }
        elseif ($null -eq $s -and $src.MissingKey -gt 0) {
            [pscustomobject]@{ Key = $k; Action = 'Conflict'; Changes = @(); TargetId = (Get-ItemField $t 'Id'); Reason = 'Missing in source, but the source has rows without key, removal blocked' }
        }
        elseif ($null -eq $s) {
            [pscustomobject]@{ Key = $k; Action = 'Remove'; Changes = @(); TargetId = (Get-ItemField $t 'Id'); Reason = 'Missing in source' }
        }
        else {
            $changed = @($Fields | Where-Object { (ConvertTo-ComparableValue (Get-ItemField $s $_)) -cne (ConvertTo-ComparableValue (Get-ItemField $t $_)) })
            $action = if ($changed.Count -gt 0) { 'Update' } else { 'Unchanged' }
            [pscustomobject]@{ Key = $k; Action = $action; Changes = $changed; TargetId = (Get-ItemField $t 'Id'); Reason = '' }
        }
    }
}

function Invoke-ListSyncPlan {
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory)] [AllowEmptyCollection()] [object[]]$Plan,
        [Parameter(Mandatory)] [scriptblock]$Writer,
        [switch]$Apply,
        [switch]$AllowRemove,
        [ValidateRange(1, 100)] [int]$MaxRemovePercent = 10,
        [int]$TargetCount = 0
    )

    # the mass-delete guard needs the real size of the target, unknown or implausible blocks removal
    $removes = @($Plan | Where-Object Action -EQ 'Remove')
    $removeBlocked = $false
    $blockMessage = $null
    if ($removes.Count -gt 0) {
        if ($TargetCount -le 0 -or $TargetCount -lt $removes.Count) {
            $removeBlocked = $true
            $blockMessage = 'Target size unknown or smaller than the planned removals (set -TargetCount), mass-delete guard cannot be evaluated'
        }
        elseif ((100 * $removes.Count / $TargetCount) -gt $MaxRemovePercent) {
            $removeBlocked = $true
            $blockMessage = "More than $MaxRemovePercent % of the target would be removed, check the source"
        }
    }

    foreach ($entry in $Plan) {
        if ($entry.Action -in 'Unchanged') { continue }
        $status = 'DryRun'
        $message = $null
        if ($entry.Action -eq 'Conflict') { $status = 'Skipped'; $message = $entry.Reason }
        elseif ($entry.Action -eq 'Remove' -and -not $AllowRemove) { $status = 'Skipped'; $message = 'Remove not allowed (use -AllowRemove)' }
        elseif ($entry.Action -eq 'Remove' -and $removeBlocked) { $status = 'Skipped'; $message = $blockMessage }
        elseif ($Apply -and $PSCmdlet.ShouldProcess($entry.Key, $entry.Action)) {
            try { & $Writer $entry | Out-Null; $status = 'Applied' }
            catch { $status = 'Failed'; $message = $_.Exception.Message }
        }
        [pscustomobject]@{ Key = $entry.Key; Action = $entry.Action; Status = $status; Message = $message }
    }
}

function Get-TransferCleanupPlan {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [AllowEmptyCollection()] [object[]]$Files,
        [ValidateRange(1, 365)] [int]$RetentionDays = 30,
        [datetime]$Now = (Get-Date)
    )
    foreach ($file in $Files) {
        $modified = Get-ItemField $file 'Modified'
        $modifiedDate = $null
        if ($modified -is [datetime]) { $modifiedDate = $modified }
        elseif ($modified) {
            $parsed = [datetime]::MinValue
            if ([datetime]::TryParse([string]$modified, [Globalization.CultureInfo]::InvariantCulture,
                    [Globalization.DateTimeStyles]::RoundtripKind, [ref]$parsed)) { $modifiedDate = $parsed }
        }
        $reason = $null
        if (Get-ItemField $file 'OnHold') { $reason = 'Retention hold' }
        elseif (Get-ItemField $file 'CheckedOutTo') { $reason = 'Checked out' }
        elseif (-not $modified) { $reason = 'No modified date' }
        elseif ($null -eq $modifiedDate) { $reason = 'Modified date not readable' }
        elseif (($Now - $modifiedDate).TotalDays -lt $RetentionDays) { $reason = 'Within retention' }
        [pscustomobject]@{
            Name   = Get-ItemField $file 'Name'
            Action = if ($reason) { 'Keep' } else { 'Delete (dry run)' }
            Reason = if ($reason) { $reason } else { "Older than $RetentionDays days" }
        }
    }
}

Export-ModuleMember -Function Compare-ListItem, Invoke-ListSyncPlan, Get-TransferCleanupPlan
