BeforeAll {
    function Get-MgUser { param([switch]$All, [string[]]$Property) }
    . (Join-Path $PSScriptRoot 'Get-LabUserReport.ps1')
}

Describe 'Get-LabUserReport' {
    It 'sorts by display name' {
        Mock Get-MgUser {
            [pscustomobject]@{ DisplayName = 'Zoe Lab'; Department = 'B' }
            [pscustomobject]@{ DisplayName = 'Adam Lab'; Department = 'A' }
        }
        (Get-LabUserReport)[0].DisplayName | Should -Be 'Adam Lab'
    }
}
