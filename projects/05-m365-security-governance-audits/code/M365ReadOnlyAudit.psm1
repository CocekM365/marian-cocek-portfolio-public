#requires -Version 7.0
<#
    M365ReadOnlyAudit: reference version of a read-only Microsoft 365 security audit on an E3 baseline.

    Rules of the audit:
      - read only: the module contains no writing cmdlet or request
      - run status (did the script finish?) and evaluation (what was found?) are separate fields
      - service configuration and public DNS publication are checked and reported separately
      - what a source does not deliver is "NotCheckable", never "OK"
#>

Set-StrictMode -Version Latest

function New-AuditFinding {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [string]$Area,
        [Parameter(Mandatory)] [string]$Check,
        [Parameter(Mandatory)] [ValidateSet('OK', 'Finding', 'NotCheckable')] [string]$Status,
        [string]$Detail = '',
        [ValidateSet('High', 'Medium', 'Low', 'Info')] [string]$Severity = 'Info',
        [string]$Reference = ''
    )
    [pscustomobject]@{ Area = $Area; Check = $Check; Status = $Status; Severity = $Severity; Detail = $Detail; Reference = $Reference }
}

function Get-ResponseField {
    # Graph answers may be hashtables or objects, and optional fields may be missing (StrictMode-safe).
    [CmdletBinding()]
    param([AllowNull()] [object]$InputObject, [Parameter(Mandatory)] [string]$Path)
    $current = $InputObject
    foreach ($name in $Path.Split('.')) {
        if ($null -eq $current) { return $null }
        if ($current -is [System.Collections.IDictionary]) {
            $current = if ($current.Contains($name)) { $current[$name] } else { $null }
        }
        elseif ($current.PSObject.Properties[$name]) { $current = $current.$name }
        else { return $null }
    }
    $current
}

function Get-SpfLookupTerm {
    # Terms that cost a DNS lookup under RFC 7208 section 4.6.4: include, a, mx, ptr, exists, redirect.
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory)] [string]$Record)
    foreach ($term in ($Record -split '\s+' | Select-Object -Skip 1)) {
        $t = $term.TrimStart('+', '-', '~', '?')
        if ($t -match '^(?i)(include):(.+)$') { [pscustomobject]@{ Kind = 'include'; Target = $Matches[2] }; continue }
        if ($t -match '^(?i)redirect=(.+)$') { [pscustomobject]@{ Kind = 'redirect'; Target = $Matches[1] }; continue }
        if ($t -match '^(?i)exists:') { [pscustomobject]@{ Kind = 'exists'; Target = $null }; continue }
        if ($t -match '^(?i)(a|mx|ptr)(:|/|$)') { [pscustomobject]@{ Kind = $Matches[1].ToLowerInvariant(); Target = $null } }
    }
}

function Measure-SpfLookup {
    <#
    .SYNOPSIS
        Counts DNS-querying SPF terms. With a resolver, include and redirect targets are followed
        recursively (cycle-safe), so the result is the total that counts against the limit of 10.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [string]$Record,
        [scriptblock]$ResolveTxt,
        [int]$MaxDepth = 10
    )
    $state = @{ Count = 0; Unresolved = [System.Collections.Generic.List[string]]::new(); Seen = @{}; MaxDepth = $MaxDepth }
    $walk = {
        param($rec, $depth)
        foreach ($term in @(Get-SpfLookupTerm -Record $rec)) {
            $state.Count++
            if ($null -eq $ResolveTxt -or $term.Kind -notin 'include', 'redirect') { continue }
            $target = $term.Target.ToLowerInvariant()
            if ($target -match '%\{') { $state.Unresolved.Add("$target (macro)"); continue }
            if ($state.Seen.ContainsKey($target)) { continue }
            $state.Seen[$target] = $true
            if ($depth -ge $state.MaxDepth) { $state.Unresolved.Add("$target (depth)"); continue }
            $child = $null
            try { $child = @(& $ResolveTxt $target | Where-Object { $_ -match '^(?i)v=spf1(\s|$)' }) | Select-Object -First 1 }
            catch { $child = $null }
            if (-not $child) { $state.Unresolved.Add($target); continue }
            & $walk $child ($depth + 1)
        }
    }
    & $walk $Record 0
    [pscustomobject]@{ Lookups = $state.Count; Recursive = ($null -ne $ResolveTxt); Unresolved = [string[]]$state.Unresolved }
}

function Test-SpfRecord {
    <#
    .SYNOPSIS
        Evaluates one SPF record. Without -ResolveTxt only the DNS-querying terms of the record itself
        are counted (nested includes not followed), with -ResolveTxt include/redirect are followed.
    #>
    [CmdletBinding()]
    param(
        [AllowNull()] [string]$Record,
        [scriptblock]$ResolveTxt
    )

    if ([string]::IsNullOrWhiteSpace($Record)) {
        return New-AuditFinding -Area 'Mail' -Check 'SPF' -Status 'Finding' -Severity 'High' -Detail 'No SPF record published'
    }
    if ($Record -notmatch '^(?i)v=spf1(\s|$)') {
        return New-AuditFinding -Area 'Mail' -Check 'SPF' -Status 'Finding' -Severity 'High' -Detail 'Record does not start with v=spf1'
    }
    $measure = Measure-SpfLookup -Record $Record -ResolveTxt $ResolveTxt
    $lookups = $measure.Lookups
    $noun = if ($lookups -eq 1) { 'DNS lookup' } else { 'DNS lookups' }
    $scope = if ($measure.Recursive) { "$noun in total" } else { "$noun in the record itself (nested includes not followed)" }
    if ($lookups -gt 10) {
        return New-AuditFinding -Area 'Mail' -Check 'SPF' -Status 'Finding' -Severity 'High' -Detail "$lookups $scope (limit 10)"
    }
    if ($Record -match '(?i)(^|\s)\+?all\b') {
        return New-AuditFinding -Area 'Mail' -Check 'SPF' -Status 'Finding' -Severity 'High' -Detail '+all allows every sender'
    }
    if ($measure.Unresolved.Count -gt 0) {
        return New-AuditFinding -Area 'Mail' -Check 'SPF' -Status 'NotCheckable' -Detail ("$lookups $scope so far; not resolvable: " + ($measure.Unresolved -join ', '))
    }
    if ($Record -match '(?i)~all\b') {
        return New-AuditFinding -Area 'Mail' -Check 'SPF' -Status 'Finding' -Severity 'Low' -Detail 'Soft fail (~all); -all is stricter once all senders are known'
    }
    if ($Record -notmatch '(?i)-all\b' -and $Record -notmatch '(?i)redirect=') {
        return New-AuditFinding -Area 'Mail' -Check 'SPF' -Status 'Finding' -Severity 'Medium' -Detail 'No all mechanism at the end'
    }
    New-AuditFinding -Area 'Mail' -Check 'SPF' -Status 'OK' -Detail "$lookups $scope"
}

function Test-DmarcRecord {
    [CmdletBinding()]
    param([AllowNull()] [string]$Record)

    if ([string]::IsNullOrWhiteSpace($Record)) {
        return New-AuditFinding -Area 'Mail' -Check 'DMARC' -Status 'Finding' -Severity 'High' -Detail 'No DMARC record published'
    }
    $tags = @{}
    foreach ($part in ($Record -split ';')) {
        $kv = $part.Trim() -split '=', 2
        if ($kv.Count -eq 2) { $tags[$kv[0].Trim().ToLowerInvariant()] = $kv[1].Trim() }
    }
    if ($tags['v'] -ne 'DMARC1') {
        return New-AuditFinding -Area 'Mail' -Check 'DMARC' -Status 'Finding' -Severity 'High' -Detail 'v=DMARC1 missing'
    }
    $policy = [string]$tags['p']
    # rua must name at least one mailto: URI (RFC 7489 section 6.3), anything else delivers no reports
    $hasReports = $tags.ContainsKey('rua') -and
        @(([string]$tags['rua']) -split ',' | Where-Object { $_.Trim() -match '^(?i)mailto:[^@\s]+@[^@\s]+$' }).Count -gt 0
    switch ($policy.ToLowerInvariant()) {
        'reject' { if ($hasReports) { return New-AuditFinding -Area 'Mail' -Check 'DMARC' -Status 'OK' -Detail 'p=reject with reports' } }
        'quarantine' { return New-AuditFinding -Area 'Mail' -Check 'DMARC' -Status 'Finding' -Severity 'Low' -Detail 'p=quarantine, next step reject after sender inventory' }
        'none' { return New-AuditFinding -Area 'Mail' -Check 'DMARC' -Status 'Finding' -Severity 'Medium' -Detail 'p=none is monitoring only' }
        default { return New-AuditFinding -Area 'Mail' -Check 'DMARC' -Status 'Finding' -Severity 'High' -Detail "Unknown policy '$policy'" }
    }
    # the policy is enforced, only the visibility is missing
    New-AuditFinding -Area 'Mail' -Check 'DMARC' -Status 'Finding' -Severity 'Low' -Detail 'p=reject without rua reports (no valid mailto: URI)'
}

function Test-MailDomainAuthentication {
    <#
    .SYNOPSIS
        Checks SPF, DMARC and DKIM for one domain. DKIM is reported twice: service configuration
        and public DNS publication of the selector records.
    .PARAMETER ResolveTxt
        Script block (Name) returning TXT strings. Throwing means "lookup failed".
    .PARAMETER ResolveCname
        Optional script block (Name) returning the CNAME target or nothing. Exchange Online publishes
        DKIM as selector CNAMEs that point to the key in the onmicrosoft domain, with this resolver the
        CNAME is checked first and the key is read at its target.
    .PARAMETER DkimConfig
        Object with Enabled (bool) from the service, or $null when it could not be read.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [string]$Domain,
        [Parameter(Mandatory)] [scriptblock]$ResolveTxt,
        [scriptblock]$ResolveCname,
        [AllowNull()] [psobject]$DkimConfig,
        [string[]]$DkimSelectors = @('selector1', 'selector2')
    )

    $resolveTxt = $ResolveTxt
    $txt = {
        param($Name)
        try { , @(& $resolveTxt $Name) } catch { $null }
    }

    $root = & $txt $Domain
    if ($null -eq $root) { New-AuditFinding -Area 'Mail' -Check 'SPF' -Status 'NotCheckable' -Detail "DNS lookup failed for $Domain" }
    else {
        $spf = @($root | Where-Object { $_ -match '^(?i)v=spf1(\s|$)' })
        if ($spf.Count -gt 1) {
            New-AuditFinding -Area 'Mail' -Check 'SPF' -Status 'Finding' -Severity 'High' -Detail "$($spf.Count) SPF records published, receivers return permerror (RFC 7208 section 4.5)"
        }
        else { Test-SpfRecord -Record ($spf | Select-Object -First 1) -ResolveTxt $ResolveTxt }
    }

    $dmarc = & $txt "_dmarc.$Domain"
    if ($null -eq $dmarc) { New-AuditFinding -Area 'Mail' -Check 'DMARC' -Status 'NotCheckable' -Detail 'DNS lookup failed' }
    else {
        $dmarcRecords = @($dmarc | Where-Object { $_ -match '^v=DMARC1' })
        if ($dmarcRecords.Count -gt 1) {
            New-AuditFinding -Area 'Mail' -Check 'DMARC' -Status 'Finding' -Severity 'High' -Detail "$($dmarcRecords.Count) DMARC records published, receivers ignore DMARC (RFC 7489 section 6.6.3)"
        }
        else { Test-DmarcRecord -Record ($dmarcRecords | Select-Object -First 1) }
    }

    $dkimEnabled = Get-ResponseField -InputObject $DkimConfig -Path 'Enabled'
    if ($null -eq $DkimConfig -or $null -eq $dkimEnabled) { New-AuditFinding -Area 'Mail' -Check 'DKIM configuration' -Status 'NotCheckable' -Detail 'Service configuration not reported' }
    elseif ($dkimEnabled) { New-AuditFinding -Area 'Mail' -Check 'DKIM configuration' -Status 'OK' -Detail 'Signing enabled in the service' }
    else { New-AuditFinding -Area 'Mail' -Check 'DKIM configuration' -Status 'Finding' -Severity 'Medium' -Detail 'Signing disabled in the service' }

    $published = 0
    $failed = 0
    $viaCname = 0
    foreach ($selector in $DkimSelectors) {
        $name = "$selector._domainkey.$Domain"
        if ($ResolveCname) {
            $target = $null
            try { $target = @(& $ResolveCname $name) | Select-Object -First 1 } catch { $target = $null }
            if ($target) {
                $viaCname++
                $name = ([string]$target).TrimEnd('.')
            }
        }
        $rec = & $txt $name
        if ($null -eq $rec) { $failed++ }
        elseif (@($rec | Where-Object { $_ -match '(?i)\bp=[A-Za-z0-9+/=]{20,}' }).Count -gt 0) { $published++ }
    }
    $via = if ($viaCname -gt 0) { " ($viaCname via CNAME)" } else { '' }
    if ($failed -eq $DkimSelectors.Count) { New-AuditFinding -Area 'Mail' -Check 'DKIM DNS' -Status 'NotCheckable' -Detail "No selector could be resolved$via" }
    elseif ($published -eq 0) { New-AuditFinding -Area 'Mail' -Check 'DKIM DNS' -Status 'Finding' -Severity 'Medium' -Detail "No public key published$via" }
    else { New-AuditFinding -Area 'Mail' -Check 'DKIM DNS' -Status 'OK' -Detail "$published of $($DkimSelectors.Count) selectors published$via" }
}

function Test-ConditionalAccessBaseline {
    <#
    .SYNOPSIS
        Evaluates Conditional Access policies (Graph shape) against an E3/P1 baseline.
        Report-only policies do not count as enforced. Missing optional fields are read safely.
    .DESCRIPTION
        MFA for all users counts only when a policy includes All users and All cloud apps and excludes
        nothing beyond the given emergency accounts. The emergency check looks only at policies that
        apply to the account (All users or the account itself), policies scoped by group or role are
        reported as not checkable because membership is not resolved here.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [AllowEmptyCollection()] [object[]]$Policies,
        [string[]]$BreakGlassIds = @()
    )

    $field = { param($p, $path) @(Get-ResponseField -InputObject $p -Path $path | Where-Object { $null -ne $_ }) }
    $unreadable = @($Policies | Where-Object { $null -eq (Get-ResponseField -InputObject $_ -Path 'state') })
    $enabled = @($Policies | Where-Object { (Get-ResponseField -InputObject $_ -Path 'state') -eq 'enabled' })
    $reportOnly = @($Policies | Where-Object { (Get-ResponseField -InputObject $_ -Path 'state') -eq 'enabledForReportingButNotEnforced' })

    if ($unreadable.Count -gt 0) {
        New-AuditFinding -Area 'Identity' -Check 'Policy data' -Status 'NotCheckable' -Detail "$($unreadable.Count) policies without readable state"
    }

    $legacy = @($enabled | Where-Object {
            $apps = & $field $_ 'conditions.clientAppTypes'
            $apps -contains 'exchangeActiveSync' -and $apps -contains 'other' -and (& $field $_ 'grantControls.builtInControls') -contains 'block'
        })
    if ($legacy.Count -gt 0) { New-AuditFinding -Area 'Identity' -Check 'Block legacy authentication' -Status 'OK' }
    else { New-AuditFinding -Area 'Identity' -Check 'Block legacy authentication' -Status 'Finding' -Severity 'High' -Detail 'No enforced policy blocks legacy clients' }

    $mfaCandidates = @($enabled | Where-Object {
            (& $field $_ 'conditions.users.includeUsers') -contains 'All' -and
            ((& $field $_ 'grantControls.builtInControls') -contains 'mfa' -or $null -ne (Get-ResponseField -InputObject $_ -Path 'grantControls.authenticationStrength'))
        })
    $mfaAll = @($mfaCandidates | Where-Object {
            $apps = & $field $_ 'conditions.applications.includeApplications'
            $extraUsers = @(& $field $_ 'conditions.users.excludeUsers' | Where-Object { $BreakGlassIds -notcontains $_ })
            $extraOther = @(& $field $_ 'conditions.users.excludeGroups') + @(& $field $_ 'conditions.users.excludeRoles')
            $apps -contains 'All' -and $extraUsers.Count -eq 0 -and $extraOther.Count -eq 0
        })
    if ($mfaAll.Count -gt 0) { New-AuditFinding -Area 'Identity' -Check 'MFA for all users' -Status 'OK' }
    elseif ($mfaCandidates.Count -gt 0) {
        New-AuditFinding -Area 'Identity' -Check 'MFA for all users' -Status 'Finding' -Severity 'Medium' -Detail 'Enforced MFA policy for All users has exclusions beyond the emergency accounts or does not cover all cloud apps'
    }
    else { New-AuditFinding -Area 'Identity' -Check 'MFA for all users' -Status 'Finding' -Severity 'High' -Detail 'No enforced MFA policy for all users' }

    if ($BreakGlassIds.Count -eq 0) {
        New-AuditFinding -Area 'Identity' -Check 'Emergency access excluded' -Status 'NotCheckable' -Detail 'No emergency access accounts given'
    }
    elseif ($enabled.Count -eq 0) {
        New-AuditFinding -Area 'Identity' -Check 'Emergency access excluded' -Status 'NotCheckable' -Detail 'No enforced policies to check'
    }
    else {
        $missing = 0
        $unclear = 0
        foreach ($policy in $enabled) {
            $include = & $field $policy 'conditions.users.includeUsers'
            $excluded = & $field $policy 'conditions.users.excludeUsers'
            $scopedByGroup = (@(& $field $policy 'conditions.users.includeGroups') + @(& $field $policy 'conditions.users.includeRoles')).Count -gt 0
            foreach ($id in $BreakGlassIds) {
                if ($excluded -contains $id) { continue }
                if ($include -contains 'All' -or $include -contains $id) { $missing++; break }
                if ($scopedByGroup) { $unclear++; break }
            }
        }
        if ($missing -gt 0) { New-AuditFinding -Area 'Identity' -Check 'Emergency access excluded' -Status 'Finding' -Severity 'High' -Detail "$missing enforced policies apply to an emergency account without excluding it" }
        elseif ($unclear -gt 0) { New-AuditFinding -Area 'Identity' -Check 'Emergency access excluded' -Status 'NotCheckable' -Detail "$unclear enforced policies target groups or roles; membership of the emergency accounts not resolved" }
        else { New-AuditFinding -Area 'Identity' -Check 'Emergency access excluded' -Status 'OK' }
    }

    if ($reportOnly.Count -gt 0) {
        New-AuditFinding -Area 'Identity' -Check 'Report-only policies' -Status 'OK' -Detail "$($reportOnly.Count) in report-only mode (not enforced)"
    }
}

function Get-AuditRunSummary {
    <#
    .SYNOPSIS
        Run status says only whether the audit finished. Evaluation is a separate field.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [AllowEmptyCollection()] [object[]]$Findings,
        [bool]$Completed = $true,
        [string]$AbortReason
    )
    $list = @($Findings)
    [pscustomobject]@{
        RunStatus     = if ($Completed) { 'Completed' } else { 'Aborted' }
        AbortReason   = $AbortReason
        Checks        = $list.Count
        OK            = @($list | Where-Object Status -EQ 'OK').Count
        Findings      = @($list | Where-Object Status -EQ 'Finding').Count
        HighFindings  = @($list | Where-Object { $_.Status -eq 'Finding' -and $_.Severity -eq 'High' }).Count
        NotCheckable  = @($list | Where-Object Status -EQ 'NotCheckable').Count
    }
}

Export-ModuleMember -Function New-AuditFinding, Test-SpfRecord, Test-DmarcRecord, Test-MailDomainAuthentication,
    Test-ConditionalAccessBaseline, Get-AuditRunSummary
