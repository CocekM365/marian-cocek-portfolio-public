function Get-SampleUserReport {
    # Reads users and returns a small report. Only a Get-Mg* command is used, so the gate treats it as reading.
    [CmdletBinding()]
    param()
    Get-MgUser -All -Property DisplayName, Department | Sort-Object DisplayName |
        Select-Object DisplayName, Department
}
