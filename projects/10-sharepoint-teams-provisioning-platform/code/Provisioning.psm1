#requires -Version 7.0
<#
    Provisioning: reference version of the request validation and planning behind a SharePoint/Teams
    provisioning platform (request form, Azure Function, queue, worker).

      Test-ProvisioningRequest  validates a request against templates and naming rules
      ConvertTo-UrlAlias        site alias without umlauts, spaces or special characters
      New-ProvisioningPlan      ordered, idempotent steps for the worker
      Get-NextProvisioningStep  resumes after a failure at the first step that is not Done
#>

Set-StrictMode -Version Latest

$script:Templates = @{
    'project'    = @{ Teams = $true; Channels = @('General', 'Planning', 'Documents'); GuestsAllowed = $true; Libraries = @('Plans', 'Contracts') }
    'department' = @{ Teams = $true; Channels = @('General', 'Announcements'); GuestsAllowed = $false; Libraries = @('Documents') }
    'archive'    = @{ Teams = $false; Channels = @(); GuestsAllowed = $false; Libraries = @('Archive') }
}

function Get-ProvisioningTemplate {
    [CmdletBinding()]
    param([string]$Name)
    if ($Name) { return $script:Templates[$Name] }
    $script:Templates.Keys | Sort-Object
}

function ConvertTo-UrlAlias {
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)] [string]$Text,
        [ValidateRange(10, 64)] [int]$MaxLength = 40
    )
    # pairs, not a hashtable: hashtable keys are case-insensitive, so 'ä' and 'Ä' would collide
    $pairs = @(@('ä', 'ae'), @('ö', 'oe'), @('ü', 'ue'), @('Ä', 'Ae'), @('Ö', 'Oe'), @('Ü', 'Ue'), @('ß', 'ss'))
    $alias = $Text
    foreach ($pair in $pairs) { $alias = $alias.Replace($pair[0], $pair[1]) }
    $alias = $alias.Normalize([Text.NormalizationForm]::FormD) -replace '\p{Mn}', ''
    $alias = ($alias -replace '[^A-Za-z0-9]+', '-').Trim('-').ToLowerInvariant()
    if ($alias.Length -gt $MaxLength) { $alias = $alias.Substring(0, $MaxLength).TrimEnd('-') }
    $alias
}

function Get-RequestField {
    [CmdletBinding()]
    param([Parameter(Mandatory)] [psobject]$Request, [Parameter(Mandatory)] [string]$Name)
    if ($Request -is [System.Collections.IDictionary]) { if ($Request.Contains($Name)) { return $Request[$Name] }; return $null }
    if ($Request.PSObject.Properties[$Name]) { return $Request.$Name }
    $null
}

function Get-ProvisioningAlias {
    <#
    .SYNOPSIS
        The one alias rule used by validation AND plan: project sites carry the project number as prefix.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)] [psobject]$Request)
    $template = [string](Get-RequestField $Request 'Template')
    $prefix = if ($template -eq 'project') { ([string](Get-RequestField $Request 'ProjectNumber')).ToLowerInvariant() + '-' } else { '' }
    $titleAlias = ConvertTo-UrlAlias -Text ([string](Get-RequestField $Request 'Title')) -MaxLength 50
    # a title made only of special characters must not leave just the prefix (or nothing) as alias
    if ([string]::IsNullOrEmpty($titleAlias)) { return '' }
    ConvertTo-UrlAlias -Text ($prefix + [string](Get-RequestField $Request 'Title')) -MaxLength 50
}

function Test-ProvisioningRequest {
    <#
    .OUTPUTS
        Valid (bool) and Errors (string[]).
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [psobject]$Request,
        [string]$ProjectNumberPattern = '^P-\d{4}-\d{3}$',
        [string[]]$ExistingAliases = @()
    )

    $errors = New-Object System.Collections.Generic.List[string]
    $request = $Request
    $get = { param($n) if ($request.PSObject.Properties[$n]) { $request.$n } else { $null } }

    $template = [string](& $get 'Template')
    if (-not $script:Templates.ContainsKey($template)) { $errors.Add("Unknown template '$template'") }

    $title = [string](& $get 'Title')
    if ($title.Trim().Length -lt 3) { $errors.Add('Title must have at least 3 characters') }

    if ($template -eq 'project') {
        $number = [string](& $get 'ProjectNumber')
        if ($number -notmatch $ProjectNumberPattern) { $errors.Add('Project number does not match the pattern') }
    }

    $owners = @(& $get 'Owners' | Where-Object { $_ })
    if ($owners.Count -lt 2) { $errors.Add('At least two owners are required') }
    if (@($owners | Where-Object { $_ -notmatch '^[^@\s]+@[^@\s]+$' }).Count -gt 0) { $errors.Add('Owners must be user principal names') }

    if ((& $get 'AllowGuests') -and $script:Templates.ContainsKey($template) -and -not $script:Templates[$template].GuestsAllowed) {
        $errors.Add("Template '$template' does not allow guests")
    }

    if ($title) {
        $alias = Get-ProvisioningAlias -Request $request
        if ([string]::IsNullOrEmpty($alias)) { $errors.Add('Title yields no usable site alias') }
        elseif ($ExistingAliases -contains $alias) { $errors.Add("Site alias '$alias' already exists") }
    }

    [pscustomobject]@{ Valid = ($errors.Count -eq 0); Errors = [string[]]$errors }
}

function New-ProvisioningPlan {
    <#
    .SYNOPSIS
        Builds the ordered steps for the worker. Every step is idempotent: the worker checks
        whether the target already exists before creating it.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [psobject]$Request,
        [string]$TenantRootUrl = 'https://contoso.sharepoint.com'
    )

    $templateName = [string](Get-RequestField $Request 'Template')
    $template = if ($script:Templates.ContainsKey($templateName)) { $script:Templates[$templateName] } else { $null }
    if (-not $template) { throw "Unknown template '$templateName'" }
    $alias = Get-ProvisioningAlias -Request $Request
    if ([string]::IsNullOrEmpty($alias)) { throw 'Title yields no usable site alias' }

    $steps = New-Object System.Collections.Generic.List[object]
    $steps.Add([pscustomobject]@{ Order = 1; Step = 'CreateGroupSite'; Target = "$TenantRootUrl/sites/$alias"; Status = 'Pending' })
    $steps.Add([pscustomobject]@{ Order = 2; Step = 'SetOwners'; Target = (@(Get-RequestField $Request 'Owners') -join ';'); Status = 'Pending' })
    $order = 3
    foreach ($lib in $template.Libraries) {
        $steps.Add([pscustomobject]@{ Order = $order++; Step = 'CreateLibrary'; Target = $lib; Status = 'Pending' })
    }
    if ($template.Teams) {
        $steps.Add([pscustomobject]@{ Order = $order++; Step = 'EnableTeam'; Target = $alias; Status = 'Pending' })
        foreach ($ch in $template.Channels | Where-Object { $_ -ne 'General' }) {
            $steps.Add([pscustomobject]@{ Order = $order++; Step = 'CreateChannel'; Target = $ch; Status = 'Pending' })
        }
    }
    # the template rule wins in the plan as well: a template without guests never gets guest sharing
    $guestSetting = if ((Get-RequestField $Request 'AllowGuests') -and $template.GuestsAllowed) { 'ExistingExternalUserSharingOnly' } else { 'Disabled' }
    $steps.Add([pscustomobject]@{ Order = $order++; Step = 'SetSharing'; Target = $guestSetting; Status = 'Pending' })
    $steps.Add([pscustomobject]@{ Order = $order; Step = 'NotifyRequester'; Target = [string](Get-RequestField $Request 'RequestedBy'); Status = 'Pending' })

    [pscustomobject]@{ Alias = $alias; Url = "$TenantRootUrl/sites/$alias"; Steps = $steps.ToArray() }
}

function Get-NextProvisioningStep {
    [CmdletBinding()]
    param([Parameter(Mandatory)] [AllowEmptyCollection()] [object[]]$Steps)
    $Steps | Sort-Object Order | Where-Object Status -NE 'Done' | Select-Object -First 1
}

Export-ModuleMember -Function Get-ProvisioningTemplate, ConvertTo-UrlAlias, Test-ProvisioningRequest, New-ProvisioningPlan, Get-NextProvisioningStep
