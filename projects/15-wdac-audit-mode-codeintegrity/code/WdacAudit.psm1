#requires -Version 7.0
<#
    WdacAudit: reference version of an evaluation for App Control (WDAC) running in audit mode.

    Decisions:
      - events are parsed from their XML, a missing field stays $null instead of becoming an empty string
      - 3076 (audit: would have been blocked) and 3077 (enforced: blocked) stay separate
      - signer data comes from separate signature events and is joined by activity ID
      - a device without any event is "no data", never "clean"
      - rule suggestions never trust a path in a user-writable folder
      - the upload request is built and checked here, the transport is injected
#>

Set-StrictMode -Version Latest

$script:BroadGraphRoles = @('Sites.ReadWrite.All', 'Sites.FullControl.All', 'Files.ReadWrite.All')

function Get-EventDataValue {
    [CmdletBinding()]
    param([Parameter(Mandatory)] [xml]$Xml, [Parameter(Mandatory)] [string]$Name)
    $node = $Xml.SelectSingleNode("//*[local-name()='EventData']/*[local-name()='Data'][@Name='$Name']")
    if ($null -eq $node -or [string]::IsNullOrWhiteSpace($node.InnerText)) { return $null }
    $node.InnerText.Trim()
}

function ConvertFrom-CodeIntegrityEvent {
    <#
    .SYNOPSIS
        Parses one CodeIntegrity event given as XML. Field names follow the event schema of the
        operational log, unknown fields are ignored. Signature events (3089) are returned with
        the signer fields only, the join happens in Join-SignerInfo.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory, ValueFromPipeline)] [string]$EventXml)
    process {
        $xml = [xml]$EventXml
        $id = [int]$xml.SelectSingleNode("//*[local-name()='EventID']").InnerText
        $time = [datetime]::Parse(
            $xml.SelectSingleNode("//*[local-name()='TimeCreated']").GetAttribute('SystemTime'),
            [cultureinfo]::InvariantCulture, [Globalization.DateTimeStyles]::AdjustToUniversal -bor [Globalization.DateTimeStyles]::AssumeUniversal)
        $activity = $xml.SelectSingleNode("//*[local-name()='Correlation']")
        $activityId = if ($activity) { $activity.GetAttribute('ActivityID') } else { $null }
        $base = [ordered]@{
            EventId    = $id
            Time       = $time
            Device     = $xml.SelectSingleNode("//*[local-name()='Computer']").InnerText
            ActivityId = if ([string]::IsNullOrWhiteSpace($activityId)) { $null } else { $activityId }
        }
        switch ($id) {
            { $_ -in 3076, 3077 } {
                $writeable = Get-EventDataValue -Xml $xml -Name 'UserWriteable'
                [pscustomobject]($base + [ordered]@{
                        Kind            = 'Block'
                        Mode            = if ($id -eq 3076) { 'Audit' } else { 'Enforced' }
                        File            = Get-EventDataValue -Xml $xml -Name 'File Name'
                        Process         = Get-EventDataValue -Xml $xml -Name 'Process Name'
                        PolicyName      = Get-EventDataValue -Xml $xml -Name 'PolicyName'
                        Sha256          = Get-EventDataValue -Xml $xml -Name 'SHA256 Hash'
                        ProductName     = Get-EventDataValue -Xml $xml -Name 'ProductName'
                        OriginalFile    = Get-EventDataValue -Xml $xml -Name 'OriginalFileName'
                        UserWriteable   = if ($null -eq $writeable) { $null } else { $writeable -match '^(?i)(1|true)$' }
                        Publisher       = $null
                    })
            }
            3089 {
                [pscustomobject]($base + [ordered]@{
                        Kind      = 'Signature'
                        Publisher = Get-EventDataValue -Xml $xml -Name 'PublisherName'
                        Issuer    = Get-EventDataValue -Xml $xml -Name 'IssuerName'
                    })
            }
            default { Write-Verbose "Event id $id is not handled" }
        }
    }
}

function Join-SignerInfo {
    <#
    .SYNOPSIS
        Adds the publisher of a signature event to the block event with the same activity ID.
        Block events without a match keep Publisher = $null and are treated as unsigned or unknown.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory)] [AllowEmptyCollection()] [object[]]$Events)
    $signer = @{}
    foreach ($e in @($Events | Where-Object { $_.Kind -eq 'Signature' -and $_.ActivityId -and $_.Publisher })) {
        $key = "$($e.Device)|$($e.ActivityId)"
        if (-not $signer.ContainsKey($key)) { $signer[$key] = $e.Publisher }
    }
    foreach ($b in @($Events | Where-Object Kind -EQ 'Block')) {
        $copy = $b.PSObject.Copy()
        $key = "$($b.Device)|$($b.ActivityId)"
        if ($b.ActivityId -and $signer.ContainsKey($key)) { $copy.Publisher = $signer[$key] }
        $copy
    }
}

function Group-AuditSoftware {
    <#
    .SYNOPSIS
        Groups block events by publisher and product. Events without both fall into one visible
        group "Unknown", so nothing disappears from the list.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory)] [AllowEmptyCollection()] [object[]]$Events)
    $rows = @($Events | Where-Object Kind -EQ 'Block')
    $groups = $rows | Group-Object {
        if ($_.Publisher -and $_.ProductName) { "$($_.Publisher)|$($_.ProductName)" }
        elseif ($_.Publisher) { "$($_.Publisher)|(no product)" }
        else { 'Unknown' }
    }
    foreach ($g in $groups) {
        $items = @($g.Group)
        $first = $items[0]
        [pscustomobject]@{
            Software      = $g.Name
            Publisher     = $first.Publisher
            Events        = $items.Count
            Blocked       = @($items | Where-Object Mode -EQ 'Enforced').Count
            Devices       = @($items.Device | Sort-Object -Unique).Count
            Files         = @($items.File | Where-Object { $_ } | Sort-Object -Unique).Count
            UserWriteable = @($items | Where-Object { $_.UserWriteable -eq $true }).Count
            FirstSeen     = ($items.Time | Measure-Object -Minimum).Minimum
            LastSeen      = ($items.Time | Measure-Object -Maximum).Maximum
        }
    }
}

function Get-AllowRuleSuggestion {
    <#
    .SYNOPSIS
        Proposes a rule level per software group. A suggestion is a starting point for a human
        decision, the module never writes a policy.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory, ValueFromPipeline)] [psobject]$Software)
    process {
        if ($Software.Software -eq 'Unknown') {
            return [pscustomobject]@{ Software = $Software.Software; Rule = 'ManualReview'; Reason = 'No signer and no product name, identify the file first' }
        }
        if ($Software.UserWriteable -gt 0) {
            return [pscustomobject]@{ Software = $Software.Software; Rule = 'ManualReview'; Reason = 'Files in user-writable folders, a path or publisher rule would also trust what a user can drop there' }
        }
        [pscustomobject]@{ Software = $Software.Software; Rule = 'PublisherRule'; Reason = 'Signed, product known, no user-writable location' }
    }
}

function Test-AuditCoverage {
    <#
    .SYNOPSIS
        Compares the expected devices with the devices that reported anything. A device without
        a report is NoData, which is not the same as having no would-be blocks.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)] [string[]]$ExpectedDevices,
        [Parameter(Mandatory)] [AllowEmptyCollection()] [object[]]$Events,
        [Parameter(Mandatory)] [datetime]$Since
    )
    $seen = @($Events | Where-Object { $_.Time -ge $Since } | ForEach-Object Device | Sort-Object -Unique)
    foreach ($d in $ExpectedDevices) {
        $has = $seen -contains $d
        [pscustomobject]@{ Device = $d; Status = if ($has) { 'Reported' } else { 'NoData' } }
    }
}

function ConvertTo-CollectorCsv {
    <#
    .SYNOPSIS
        Writes rows as UTF-8 CSV text. Cells that start with = + - or @ get a leading apostrophe,
        so a spreadsheet does not run a file name as a formula.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)] [AllowEmptyCollection()] [object[]]$Rows)
    $safe = foreach ($r in $Rows) {
        $o = [ordered]@{}
        foreach ($p in $r.PSObject.Properties) {
            $v = $p.Value
            if ($v -is [string] -and $v -match '^[=+\-@]') { $v = "'" + $v }
            $o[$p.Name] = $v
        }
        [pscustomobject]$o
    }
    (@($safe) | ConvertTo-Csv -NoTypeInformation) -join "`n"
}

function New-GraphUploadRequest {
    <#
    .SYNOPSIS
        Builds the Graph request for a file upload into a document library. Up to 4 MB a single
        PUT is enough, bigger files need an upload session. The name is checked and every path
        segment is escaped. An existing file is not overwritten.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)] [string]$DriveId,
        [Parameter(Mandatory)] [string]$Folder,
        [Parameter(Mandatory)] [string]$FileName,
        [Parameter(Mandatory)] [long]$ContentLength
    )
    if ($FileName -match '[\\/:*?"<>|#%]' -or $FileName.StartsWith('.') -or $FileName.EndsWith('.')) {
        throw "File name not allowed: $FileName"
    }
    $folderPath = (($Folder -split '/' | Where-Object { $_ }) | ForEach-Object { [uri]::EscapeDataString($_) }) -join '/'
    $name = [uri]::EscapeDataString($FileName)
    $item = if ($folderPath) { "$folderPath/$name" } else { $name }
    $base = "https://graph.microsoft.com/v1.0/drives/$([uri]::EscapeDataString($DriveId))/root:/$item`:"
    if ($ContentLength -le 4MB) {
        [pscustomobject]@{ Mode = 'SimplePut'; Method = 'PUT'; Uri = "$base/content?@microsoft.graph.conflictBehavior=fail"; ContentLength = $ContentLength }
    }
    else {
        [pscustomobject]@{ Mode = 'UploadSession'; Method = 'POST'; Uri = "$base/createUploadSession"; ContentLength = $ContentLength }
    }
}

function Test-UploadPermission {
    <#
    .SYNOPSIS
        Checks the application roles of the upload identity. Sites.Selected is the narrow choice,
        it needs a grant on exactly one site. Broad roles are findings, read-only roles cannot upload.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory)] [AllowEmptyCollection()] [string[]]$GrantedRoles)
    if ($GrantedRoles.Count -eq 0) {
        return [pscustomobject]@{ Status = 'NotCheckable'; Detail = 'No roles given' }
    }
    $broad = @($GrantedRoles | Where-Object { $_ -in $script:BroadGraphRoles })
    if ($broad.Count -gt 0) {
        return [pscustomobject]@{ Status = 'Finding'; Detail = "Broader than needed: $($broad -join ', '). Sites.Selected with a write grant on one site is enough." }
    }
    if ($GrantedRoles -contains 'Sites.Selected') {
        return [pscustomobject]@{ Status = 'OK'; Detail = 'Sites.Selected, the site grant itself is checked separately' }
    }
    [pscustomobject]@{ Status = 'Finding'; Detail = "No role that allows a write to one site: $($GrantedRoles -join ', ')" }
}

function New-SiteGrantRequest {
    <#
    .SYNOPSIS
        Builds the request that gives one application write access to one site. Only read and
        write are accepted, so a grant never carries more than an upload needs.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)] [string]$SiteId,
        [Parameter(Mandatory)] [string]$AppId,
        [Parameter(Mandatory)] [string]$AppDisplayName,
        [ValidateSet('read', 'write')] [string]$Role = 'write'
    )
    [pscustomobject]@{
        Method = 'POST'
        Uri    = "https://graph.microsoft.com/v1.0/sites/$([uri]::EscapeDataString($SiteId))/permissions"
        Body   = @{ roles = @($Role); grantedToIdentities = @(@{ application = @{ id = $AppId; displayName = $AppDisplayName } }) }
    }
}

function Invoke-GraphUpload {
    <#
    .SYNOPSIS
        Sends a prepared upload request through an injected transport. The HTTP status is a field of
        its own and the message never contains the content.
    #>
    [CmdletBinding(SupportsShouldProcess)]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)] [psobject]$Request,
        [Parameter(Mandatory)] [string]$Content,
        [Parameter(Mandatory)] [scriptblock]$Transport
    )
    if (-not $PSCmdlet.ShouldProcess($Request.Uri, 'Upload')) {
        return [pscustomobject]@{ Result = 'Cancelled'; HttpStatus = $null; Message = 'WhatIf' }
    }
    if ($Request.Mode -ne 'SimplePut') {
        return [pscustomobject]@{ Result = 'NotSupported'; HttpStatus = $null; Message = 'Upload sessions are not part of this module' }
    }
    try {
        $status = & $Transport $Request.Method $Request.Uri $Content
        if ($status -in 200, 201) { return [pscustomobject]@{ Result = 'Uploaded'; HttpStatus = [int]$status; Message = '' } }
        [pscustomobject]@{ Result = 'Failed'; HttpStatus = [int]$status; Message = 'Unexpected status' }
    }
    catch {
        $status = if ($_.Exception.Data.Contains('HttpStatus')) { [int]$_.Exception.Data['HttpStatus'] } else { $null }
        [pscustomobject]@{ Result = 'Failed'; HttpStatus = $status; Message = $_.Exception.GetType().Name }
    }
}

Export-ModuleMember -Function ConvertFrom-CodeIntegrityEvent, Join-SignerInfo, Group-AuditSoftware, Get-AllowRuleSuggestion,
Test-AuditCoverage, ConvertTo-CollectorCsv, New-GraphUploadRequest, Test-UploadPermission, New-SiteGrantRequest, Invoke-GraphUpload
