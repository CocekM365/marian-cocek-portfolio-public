#requires -Version 7.0
<#
    ExchangeHygiene: reference version of spam/quarantine exports and Tenant Allow/Block List planning.

      Resolve-ExportPath       absolute target folder, never relative to an unknown working directory
      Split-TimeWindow         splits a period into windows of at most N days (message trace limit)
      Read-AllPage             reads a paged source until a short page arrives, with a page guard
      Export-QuarantineReport  one CSV per mailbox + master + release-request file, UTF-8 with BOM
      Get-BlockCandidate       groups senders by domain, protects own and partner domains
      Invoke-TablPlan          applies a reviewed plan, dry run unless -Apply is given
#>

Set-StrictMode -Version Latest

function Resolve-ExportPath {
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)] [string]$Path,
        [Parameter(Mandatory)] [string]$BaseDirectory
    )
    if (-not [IO.Path]::IsPathRooted($BaseDirectory)) { throw 'BaseDirectory must be an absolute path.' }
    $full = if ([IO.Path]::IsPathRooted($Path)) { $Path } else { Join-Path $BaseDirectory $Path }
    $full = [IO.Path]::GetFullPath($full)
    $systemFolder = '(?i)([\\/]system32([\\/]|$))|((^|[\\/])[A-Za-z]:[\\/](Windows|Program Files|Program Files \(x86\)|ProgramData[\\/]Microsoft)([\\/]|$))'
    if ($full -match $systemFolder) { throw "Refusing to export into a system folder: $full" }
    if ($full -match '^([A-Za-z]:[\\/]?|/)$') { throw "Refusing to export into a drive root: $full" }
    $full
}

function Split-TimeWindow {
    <#
    .SYNOPSIS
        Splits [Start, End) into consecutive windows of at most MaxDays days. Message trace V2
        answers only a limited period per query, so a 30 day export needs several windows.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)] [datetime]$Start,
        [Parameter(Mandatory)] [datetime]$End,
        [ValidateRange(1, 365)] [int]$MaxDays = 10
    )
    if ($End -le $Start) { throw 'End must be later than Start.' }
    $cursor = $Start
    while ($cursor -lt $End) {
        $next = $cursor.AddDays($MaxDays)
        if ($next -gt $End) { $next = $End }
        [pscustomobject]@{ Start = $cursor; End = $next }
        $cursor = $next
    }
}

function Read-AllPage {
    <#
    .SYNOPSIS
        Calls -Fetch with page numbers 1, 2, ... until a page holds fewer than PageSize items.
        MaxPages stops a source that never ends. A truncated run is reported in the Truncated
        field instead of being treated as complete.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [scriptblock]$Fetch,
        [ValidateRange(1, 5000)] [int]$PageSize = 1000,
        [ValidateRange(1, 10000)] [int]$MaxPages = 100
    )
    $items = [System.Collections.Generic.List[object]]::new()
    $truncated = $true
    for ($page = 1; $page -le $MaxPages; $page++) {
        $batch = @(& $Fetch $page)
        foreach ($row in $batch) { $items.Add($row) }
        if ($batch.Count -lt $PageSize) { $truncated = $false; break }
    }
    [pscustomobject]@{ Items = $items.ToArray(); Pages = [Math]::Min($page, $MaxPages); Truncated = $truncated }
}

function ConvertTo-SafeFileName {
    <#
    .SYNOPSIS
        File-system safe name. When characters had to be replaced, a short hash of the original
        name is appended, so user+a@ and user_a@ never end up in the same file.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)] [string]$Name)
    $safe = ($Name -replace '[^A-Za-z0-9._@-]', '_')
    if ($safe -ceq $Name) { return $safe }
    $bytes = [Text.Encoding]::UTF8.GetBytes($Name.ToLowerInvariant())
    $hash = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($bytes)).Substring(0, 8).ToLowerInvariant()
    "${safe}_$hash"
}

function Export-QuarantineReport {
    <#
    .SYNOPSIS
        Writes the quarantine rows as one CSV per recipient, a master CSV and always a separate
        Released_Requested_Denied.csv. Recipients without rows get no file.
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory)] [AllowEmptyCollection()] [object[]]$Rows,
        [Parameter(Mandatory)] [string]$OutputDirectory
    )

    if (-not [IO.Path]::IsPathRooted($OutputDirectory)) { throw 'OutputDirectory must be absolute (use Resolve-ExportPath).' }
    if (-not $PSCmdlet.ShouldProcess($OutputDirectory, 'Write quarantine report')) { return }
    New-Item -ItemType Directory -Path $OutputDirectory -Force | Out-Null

    $written = New-Object System.Collections.Generic.List[string]
    $columns = 'ReceivedTime', 'Recipient', 'SenderAddress', 'Subject', 'Type', 'ReleaseStatus'
    $all = @($Rows | Select-Object -Property $columns)

    $master = Join-Path $OutputDirectory 'Quarantine_Master.csv'
    $all | Export-Csv -LiteralPath $master -NoTypeInformation -Encoding utf8BOM
    $written.Add($master)

    foreach ($group in ($all | Group-Object Recipient)) {
        if (-not $group.Name) { continue }
        $file = Join-Path $OutputDirectory ('Quarantine_' + (ConvertTo-SafeFileName -Name $group.Name) + '.csv')
        $group.Group | Export-Csv -LiteralPath $file -NoTypeInformation -Encoding utf8BOM
        $written.Add($file)
    }

    $releaseFile = Join-Path $OutputDirectory 'Released_Requested_Denied.csv'
    $release = @($all | Where-Object { $_.ReleaseStatus -in 'RELEASED', 'REQUESTED', 'DENIED' })
    if ($release.Count -gt 0) { $release | Export-Csv -LiteralPath $releaseFile -NoTypeInformation -Encoding utf8BOM }
    else { [IO.File]::WriteAllText($releaseFile, ('"' + ($columns -join '","') + '"' + "`r`n"), [Text.UTF8Encoding]::new($true)) }
    $written.Add($releaseFile)

    [string[]]$written
}

function Get-BlockCandidate {
    <#
    .SYNOPSIS
        Groups spam/phish rows by sender domain and proposes domain blocks (dry run).
    .PARAMETER PhishShareThreshold
        Share of phish verdicts from which a domain is rated HighPhish. The value is a policy
        decision and must be set consciously, 0.8 is only the sample default.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [AllowEmptyCollection()] [object[]]$Rows,
        [string[]]$ProtectedDomains = @(),
        [ValidateRange(0.0, 1.0)] [double]$PhishShareThreshold = 0.8,
        [ValidateRange(1, 100000)] [int]$MinimumMessages = 3
    )

    $protected = @($ProtectedDomains | ForEach-Object { $_.ToLowerInvariant() })
    $byDomain = $Rows | Where-Object { $_.SenderAddress -match '@' } |
        Group-Object { ($_.SenderAddress -split '@')[-1].ToLowerInvariant() }

    foreach ($group in $byDomain) {
        $domain = $group.Name
        $total = $group.Count
        $phish = @($group.Group | Where-Object { $_.Verdict -match '(?i)phish' }).Count
        $share = if ($total -gt 0) { [math]::Round($phish / $total, 2) } else { 0 }
        $isProtected = @($protected | Where-Object { $domain -eq $_ -or $domain.EndsWith('.' + $_) }).Count -gt 0
        $addresses = @($group.Group.SenderAddress | Sort-Object -Unique)

        $action = 'None'
        $reason = "Below $MinimumMessages messages"
        if ($isProtected) { $action = 'ReviewOnly'; $reason = 'Own or partner domain, never block automatically' }
        elseif ($total -ge $MinimumMessages -and $share -ge $PhishShareThreshold) { $action = 'BlockDomain'; $reason = 'HighPhish' }
        elseif ($total -ge $MinimumMessages) { $action = 'BlockDomain'; $reason = 'Spam volume' }

        [pscustomobject]@{
            Domain        = $domain
            Messages      = $total
            PhishShare    = $share
            Addresses     = $addresses.Count
            Action        = $action
            Reason        = $reason
            ReplacesEntry = if ($action -eq 'BlockDomain' -and $addresses.Count -gt 1) { $addresses } else { @() }
        }
    }
}

function Invoke-TablPlan {
    <#
    .SYNOPSIS
        Applies BlockDomain entries of a reviewed plan. Without -Apply nothing is changed.
    .PARAMETER Writer
        Script block (Domain, Notes) that creates the block entry, e.g. New-TenantAllowBlockListItems.
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory)] [AllowEmptyCollection()] [object[]]$Plan,
        [switch]$Apply,
        [ValidateRange(1, 90)] [int]$ExpirationDays = 30,
        [scriptblock]$Writer = {
            param($Domain, $Notes, $ExpirationDate)
            New-TenantAllowBlockListItems -ListType Sender -Block -Entries $Domain -Notes $Notes -ExpirationDate $ExpirationDate -ErrorAction Stop
        }
    )

    foreach ($entry in @($Plan | Where-Object Action -EQ 'BlockDomain')) {
        $status = 'DryRun'
        $message = $null
        if ($Apply -and $PSCmdlet.ShouldProcess($entry.Domain, 'Block sender domain')) {
            try {
                & $Writer $entry.Domain ("Planned: $($entry.Reason)") ((Get-Date).AddDays($ExpirationDays)) | Out-Null
                $status = 'Applied'
            }
            catch {
                $status = 'Failed'
                $message = $_.Exception.Message
            }
        }
        [pscustomobject]@{ Domain = $entry.Domain; Status = $status; Message = $message }
    }
}

Export-ModuleMember -Function Resolve-ExportPath, Split-TimeWindow, Read-AllPage, Export-QuarantineReport, Get-BlockCandidate, Invoke-TablPlan
