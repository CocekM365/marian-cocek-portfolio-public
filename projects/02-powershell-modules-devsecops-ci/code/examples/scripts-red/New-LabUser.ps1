function New-LabUser {
    # Writes through Microsoft Graph. The gate keeps this script blocked until it is on the allowlist.
    [CmdletBinding()]
    param([Parameter(Mandatory)] [string]$DisplayName)
    New-MgUser -DisplayName $DisplayName -AccountEnabled:$false
}
