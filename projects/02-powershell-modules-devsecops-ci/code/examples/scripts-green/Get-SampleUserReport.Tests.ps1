BeforeAll {
    function Get-MgUser { param([switch]$All, [string[]]$Property) }
    . (Join-Path $PSScriptRoot 'Get-SampleUserReport.ps1')
}

Describe 'Get-SampleUserReport' {
    It 'sorts by display name' {
        Mock Get-MgUser {
            [pscustomobject]@{ DisplayName = 'Zoe Sample'; Department = 'B' }
            [pscustomobject]@{ DisplayName = 'Adam Sample'; Department = 'A' }
        }
        (Get-SampleUserReport)[0].DisplayName | Should -Be 'Adam Sample'
    }
}
