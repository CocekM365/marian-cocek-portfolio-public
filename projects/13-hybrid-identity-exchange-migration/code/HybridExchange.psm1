#requires -Version 7.0
<#
    HybridExchange: reference version of checks for Exchange hybrid mailbox moves.

      Test-AutodiscoverScp      stale or conflicting Autodiscover SCP entries in Active Directory
      New-MigrationBatchPlan    mailboxes that share permissions land in the same batch
      Get-AutomappingAdvice     Full Access granted via a group is not auto-mapped in Outlook
#>

Set-StrictMode -Version Latest

function Test-AutodiscoverScp {
    <#
    .PARAMETER Entries
        Objects with ServerName, Url, ServerExists (bool), e.g. from the SCP objects in the
        configuration partition joined with the list of existing Exchange servers.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [AllowEmptyCollection()] [object[]]$Entries,
        [Parameter(Mandatory)] [string]$ExpectedUrl
    )

    $expected = $ExpectedUrl.TrimEnd('/').ToLowerInvariant()
    $distinct = @($Entries | Where-Object { $_.ServerExists } | ForEach-Object { ([string]$_.Url).TrimEnd('/').ToLowerInvariant() } | Sort-Object -Unique)

    foreach ($e in $Entries) {
        $url = ([string]$e.Url).TrimEnd('/').ToLowerInvariant()
        $status = 'OK'
        $detail = 'Points to the expected URL'
        if (-not $e.ServerExists) { $status = 'Stale'; $detail = 'SCP of a server that no longer exists, clients may still query it' }
        elseif ([string]::IsNullOrWhiteSpace($url)) { $status = 'Finding'; $detail = 'SCP without URL' }
        elseif ($url -ne $expected) { $status = 'Finding'; $detail = "Points to $url instead of $expected" }
        [pscustomobject]@{ ServerName = $e.ServerName; Url = $e.Url; Status = $status; Detail = $detail }
    }
    if ($distinct.Count -gt 1) {
        [pscustomobject]@{ ServerName = '*'; Url = ($distinct -join ' | '); Status = 'Finding'; Detail = 'Active servers publish different Autodiscover URLs' }
    }
}

function New-MigrationBatchPlan {
    <#
    .SYNOPSIS
        Groups mailboxes into batches so that mailboxes linked by Full Access, Send As or delegate
        rights move together (connected components). Oversized groups get their own batch and a warning.
    .PARAMETER Permissions
        Objects with Mailbox and Trustee (both identities of mailboxes in scope).
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [AllowEmptyCollection()] [string[]]$Mailboxes,
        [Parameter(Mandatory)] [AllowEmptyCollection()] [object[]]$Permissions,
        [ValidateRange(1, 1000)] [int]$MaxBatchSize = 20
    )

    $all = @($Mailboxes | ForEach-Object { $_.ToLowerInvariant() } | Sort-Object -Unique)
    $parent = @{}
    foreach ($m in $all) { $parent[$m] = $m }
    $find = {
        param($x)
        while ($parent[$x] -ne $x) { $parent[$x] = $parent[$parent[$x]]; $x = $parent[$x] }
        $x
    }
    foreach ($p in $Permissions) {
        $a = ([string]$p.Mailbox).ToLowerInvariant()
        $b = ([string]$p.Trustee).ToLowerInvariant()
        if (-not $parent.ContainsKey($a) -or -not $parent.ContainsKey($b)) { continue }
        $ra = & $find $a
        $rb = & $find $b
        if ($ra -ne $rb) { $parent[$ra] = $rb }
    }

    # collect into a list: a pipeline would unroll a single group into loose strings
    $groupList = New-Object System.Collections.Generic.List[object]
    foreach ($grp in ($all | Group-Object { & $find $_ })) { $groupList.Add([string[]]@($grp.Group | Sort-Object)) }
    $groupList.Sort([Comparison[object]] { param($x, $y) $y.Count.CompareTo($x.Count) })
    $groups = $groupList

    $batches = New-Object System.Collections.Generic.List[object]
    foreach ($g in $groups) {
        if ($g.Count -gt $MaxBatchSize) {
            $batches.Add([pscustomobject]@{ Members = $g; Warning = "Permission group of $($g.Count) exceeds batch size $MaxBatchSize, move together in a dedicated batch" })
            continue
        }
        $slot = $batches | Where-Object { -not $_.Warning -and ($_.Members.Count + $g.Count) -le $MaxBatchSize } | Select-Object -First 1
        if ($slot) { $slot.Members = @($slot.Members) + $g }
        else { $batches.Add([pscustomobject]@{ Members = $g; Warning = $null }) }
    }

    $i = 1
    foreach ($b in $batches) {
        [pscustomobject]@{ Batch = ('Batch-{0:D2}' -f $i++); Count = @($b.Members).Count; Members = [string[]]$b.Members; Warning = $b.Warning }
    }
}

function Get-AutomappingAdvice {
    <#
    .PARAMETER Permissions
        Objects with Mailbox, Trustee, AccessRight, GrantedViaGroup (bool) and, for direct grants,
        AutoMapping (bool) as read from the source (e.g. the mailbox's delegate list). A direct grant
        without AutoMapping is reported as unknown ($null), never assumed to be mapped.
    #>
    [CmdletBinding()]
    param([Parameter(Mandatory)] [AllowEmptyCollection()] [object[]]$Permissions)

    $field = { param($o, $n) if ($o.PSObject.Properties[$n]) { $o.$n } else { $null } }
    foreach ($p in $Permissions | Where-Object { (& $field $_ 'AccessRight') -eq 'FullAccess' }) {
        $mailbox = & $field $p 'Mailbox'
        $trustee = & $field $p 'Trustee'
        if (& $field $p 'GrantedViaGroup') {
            [pscustomobject]@{
                Mailbox = $mailbox; Trustee = $trustee; AutoMapped = $false
                Advice  = 'Granted via group: Outlook does not add the mailbox automatically. Grant directly with -AutoMapping $true or add it manually.'
            }
            continue
        }
        $rawAutoMapping = & $field $p 'AutoMapping'
        $autoMapping = if ($rawAutoMapping -is [bool]) { $rawAutoMapping }
        elseif ([string]$rawAutoMapping -match '^(?i)(true|1)$') { $true }
        elseif ([string]$rawAutoMapping -match '^(?i)(false|0)$') { $false }
        else { $null }
        if ($null -eq $autoMapping) {
            [pscustomobject]@{ Mailbox = $mailbox; Trustee = $trustee; AutoMapped = $null; Advice = 'Direct grant, automapping state not delivered by the source, check it before telling the user.' }
        }
        elseif ($autoMapping) {
            [pscustomobject]@{ Mailbox = $mailbox; Trustee = $trustee; AutoMapped = $true; Advice = 'Direct grant with automapping: Outlook adds the mailbox.' }
        }
        else {
            [pscustomobject]@{ Mailbox = $mailbox; Trustee = $trustee; AutoMapped = $false; Advice = 'Direct grant with automapping disabled: add the mailbox manually or grant again with -AutoMapping $true.' }
        }
    }
}

Export-ModuleMember -Function Test-AutodiscoverScp, New-MigrationBatchPlan, Get-AutomappingAdvice
