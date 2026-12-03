BeforeAll {
    function New-MgUser { param($DisplayName, [switch]$AccountEnabled) }
    . (Join-Path $PSScriptRoot 'New-LabUser.ps1')
}

Describe 'New-LabUser' {
    It 'passes the display name to Graph' {
        Mock New-MgUser { 'called' }
        New-LabUser -DisplayName 'Lab User' | Should -Be 'called'
        Should -Invoke New-MgUser -Times 1 -ParameterFilter { $DisplayName -eq 'Lab User' }
    }
}
