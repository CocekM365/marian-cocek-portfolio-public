#requires -Version 7.0
<#
    HelloCloudTrust: reference version of a readiness check for Windows Hello for Business with
    cloud Kerberos trust on hybrid joined devices.

    Decisions:
      - the device state is read from the text output of dsregcmd /status, a missing line stays unknown
      - unknown or not reachable is NotCheckable, never OK
      - a missing on-premises ticket is only a finding when the device is known to be on the corporate network
      - the module reads and evaluates, it changes nothing on a device or in a tenant
#>

Set-StrictMode -Version Latest

function New-HelloFinding {
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)] [string]$Scope,
        [Parameter(Mandatory)] [string]$Check,
        [Parameter(Mandatory)] [ValidateSet('OK', 'Finding', 'NotCheckable')] [string]$Status,
        [string]$Detail = ''
    )
    [pscustomobject]@{ Scope = $Scope; Check = $Check; Status = $Status; Detail = $Detail }
}

function ConvertFrom-DsregStatus {
    <#
    .SYNOPSIS
        Reads the fields this check needs from the text of dsregcmd /status. A field that is not
        in the text is $null, YES and NO become booleans.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory)] [AllowEmptyString()] [string]$Text)
    $wanted = 'DomainJoined', 'AzureAdJoined', 'NgcSet', 'AzureAdPrt', 'OnPremTgt', 'CloudTgt'
    $result = [ordered]@{}
    foreach ($name in $wanted) {
        $m = [regex]::Match($Text, "(?im)^\s*$name\s*:\s*(YES|NO)\s*$")
        $result[$name] = if ($m.Success) { $m.Groups[1].Value.ToUpperInvariant() -eq 'YES' } else { $null }
    }
    [pscustomobject]$result
}

function Get-JoinType {
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)] [psobject]$State)
    if ($null -eq $State.DomainJoined -or $null -eq $State.AzureAdJoined) { return 'Unknown' }
    if ($State.DomainJoined -and $State.AzureAdJoined) { return 'Hybrid' }
    if ($State.AzureAdJoined) { return 'CloudOnly' }
    if ($State.DomainJoined) { return 'OnPremOnly' }
    'None'
}

function Test-DeviceCloudTrust {
    <#
    .SYNOPSIS
        Evaluates one device. OnNetwork says whether the device can reach a domain controller,
        $null means not known.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)] [string]$Device,
        [Parameter(Mandatory)] [psobject]$State,
        [Nullable[bool]]$OnNetwork = $null
    )
    $join = Get-JoinType -State $State
    if ($join -eq 'Unknown') { New-HelloFinding $Device 'Join type' NotCheckable 'dsregcmd output incomplete' }
    elseif ($join -eq 'Hybrid') { New-HelloFinding $Device 'Join type' OK 'Hybrid joined' }
    else { New-HelloFinding $Device 'Join type' Finding "Join type is $join, cloud Kerberos trust needs hybrid join" }

    if ($null -eq $State.NgcSet) { New-HelloFinding $Device 'Hello provisioned' NotCheckable 'NgcSet not in the output' }
    elseif ($State.NgcSet) { New-HelloFinding $Device 'Hello provisioned' OK }
    else { New-HelloFinding $Device 'Hello provisioned' Finding 'No Hello container for the signed-in user' }

    if ($null -eq $State.AzureAdPrt) { New-HelloFinding $Device 'Primary refresh token' NotCheckable 'AzureAdPrt not in the output' }
    elseif ($State.AzureAdPrt) { New-HelloFinding $Device 'Primary refresh token' OK }
    else { New-HelloFinding $Device 'Primary refresh token' Finding 'No primary refresh token' }

    if ($null -eq $State.CloudTgt -or $null -eq $State.OnPremTgt) {
        New-HelloFinding $Device 'Kerberos tickets' NotCheckable 'CloudTgt or OnPremTgt not in the output'
    }
    elseif ($State.CloudTgt -and $State.OnPremTgt) { New-HelloFinding $Device 'Kerberos tickets' OK 'Cloud and on-premises TGT present' }
    elseif (-not $State.CloudTgt) { New-HelloFinding $Device 'Kerberos tickets' Finding 'No cloud TGT, the Kerberos server object or the policy is the first thing to check' }
    elseif ($null -eq $OnNetwork) { New-HelloFinding $Device 'Kerberos tickets' NotCheckable 'Cloud TGT present, no on-premises TGT, network position not known' }
    elseif ($OnNetwork) { New-HelloFinding $Device 'Kerberos tickets' Finding 'Cloud TGT but no on-premises TGT although a domain controller is reachable' }
    else { New-HelloFinding $Device 'Kerberos tickets' NotCheckable 'No on-premises TGT while off the corporate network is expected' }
}

function Test-CloudTrustTenant {
    <#
    .SYNOPSIS
        Evaluates tenant and domain facts that the caller collected. A value of $null means the
        caller could not read it.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory)] [psobject]$Facts)
    $checks = @(
        @{ Name = 'KerberosServerObjectPresent'; Label = 'Kerberos server object for the domain'; Bad = 'No Kerberos server object, cloud TGTs cannot be issued' }
        @{ Name = 'DomainControllersSupported'; Label = 'Domain controllers on a supported Windows Server version'; Bad = 'At least one domain controller is below the supported version' }
        @{ Name = 'CloudTrustPolicyEnabled'; Label = 'Policy "use cloud trust for on-premises authentication"'; Bad = 'The policy is not enabled for the target devices' }
        @{ Name = 'HelloPolicyEnabled'; Label = 'Windows Hello for Business enabled by policy'; Bad = 'Windows Hello for Business is not enabled by policy' }
    )
    foreach ($c in $checks) {
        $value = if ($Facts.PSObject.Properties[$c.Name]) { $Facts.($c.Name) } else { $null }
        if ($null -eq $value) { New-HelloFinding 'Tenant' $c.Label NotCheckable 'Value not collected' }
        elseif ($value) { New-HelloFinding 'Tenant' $c.Label OK }
        else { New-HelloFinding 'Tenant' $c.Label Finding $c.Bad }
    }
}

function Get-HelloRolloutSummary {
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory)] [AllowEmptyCollection()] [object[]]$Findings)
    $byDevice = @($Findings | Where-Object Scope -NE 'Tenant' | Group-Object Scope)
    $ready = 0; $open = 0; $unknown = 0
    foreach ($d in $byDevice) {
        if (@($d.Group | Where-Object Status -EQ 'Finding').Count -gt 0) { $open++ }
        elseif (@($d.Group | Where-Object Status -EQ 'NotCheckable').Count -gt 0) { $unknown++ }
        else { $ready++ }
    }
    [pscustomobject]@{ Devices = $byDevice.Count; Ready = $ready; WithFindings = $open; NotCheckable = $unknown }
}

Export-ModuleMember -Function ConvertFrom-DsregStatus, Get-JoinType, Test-DeviceCloudTrust, Test-CloudTrustTenant, Get-HelloRolloutSummary
