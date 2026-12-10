BeforeAll {
    function New-MgUser { param($DisplayName, [switch]$AccountEnabled) }
    . (Join-Path $PSScriptRoot 'New-SampleUser.ps1')
}

Describe 'New-SampleUser' {
    It 'passes the display name to Graph' {
        Mock New-MgUser { 'called' }
        New-SampleUser -DisplayName 'Sample User' | Should -Be 'called'
        Should -Invoke New-MgUser -Times 1 -ParameterFilter { $DisplayName -eq 'Sample User' }
    }
}
