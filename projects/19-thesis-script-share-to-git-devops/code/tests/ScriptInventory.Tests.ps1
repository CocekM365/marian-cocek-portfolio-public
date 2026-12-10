BeforeAll {
    Get-Module ScriptInventory | Remove-Module -Force
    $script:module = Import-Module (Join-Path $PSScriptRoot '..' 'ScriptInventory.psm1') -Force -PassThru
    $script:share = Join-Path ([IO.Path]::GetTempPath()) ('share-' + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path (Join-Path $script:share 'users') -Force | Out-Null
    New-Item -ItemType Directory -Path (Join-Path $script:share 'old') -Force | Out-Null

    Set-Content -LiteralPath (Join-Path $share 'users/Get-SampleUser.ps1') -Value 'param([string]$Upn) Get-MgUser -UserId $Upn'
    Set-Content -LiteralPath (Join-Path $share 'users/Get-SampleUser.Tests.ps1') -Value "Describe 'x' { It 'y' { 1 | Should -Be 1 } }"
    Set-Content -LiteralPath (Join-Path $share 'users/Get-SampleGroup.ps1') -Value 'Get-MgGroup -All'
    Set-Content -LiteralPath (Join-Path $share 'old/Legacy.ps1') -Value "Import-Module MSOnline`nConnect-MsolService`nGet-MsolUser -All"
    Set-Content -LiteralPath (Join-Path $share 'old/Broken.ps1') -Value 'try { Get-Date '
    Set-Content -LiteralPath (Join-Path $share 'old/Secret.ps1') -Value ('$samplePassword = ' + "'" + 'NotARealOne1' + "'")
    Set-Content -LiteralPath (Join-Path $share 'old/Get-SampleGroup-Copy.ps1') -Value 'Get-MgGroup -All'
}

AfterAll {
    Remove-Item -LiteralPath $script:share -Recurse -Force -ErrorAction SilentlyContinue
    $script:module | Remove-Module -Force
}

Describe 'Get-ScriptInventory' {
    BeforeAll { $script:inv = @(Get-ScriptInventory -Path $share) }

    It 'lists scripts but not test files' {
        $inv | Should -HaveCount 6
        $inv.RelativePath | Should -Not -Contain 'users/Get-SampleUser.Tests.ps1'
    }
    It 'marks a script with tests as Ready' {
        ($inv | Where-Object RelativePath -EQ 'users/Get-SampleUser.ps1').Status | Should -Be 'Ready'
    }
    It 'asks for tests where none exist' {
        ($inv | Where-Object RelativePath -EQ 'users/Get-SampleGroup.ps1').Status | Should -Be 'Ready: add tests'
    }
    It 'does not count a test with the same name in another folder' {
        $dir = Join-Path ([IO.Path]::GetTempPath()) ('share-' + [guid]::NewGuid().ToString('N'))
        try {
            New-Item -ItemType Directory -Path (Join-Path $dir 'a'), (Join-Path $dir 'b'), (Join-Path $dir 'c/tests'), (Join-Path $dir 'tests/d') -Force | Out-Null
            Set-Content -LiteralPath (Join-Path $dir 'a/Sync.ps1') -Value 'Get-Date'
            Set-Content -LiteralPath (Join-Path $dir 'b/Sync.ps1') -Value 'Get-Date'
            Set-Content -LiteralPath (Join-Path $dir 'b/Sync.Tests.ps1') -Value "Describe 'x' { It 'y' { 1 | Should -Be 1 } }"
            Set-Content -LiteralPath (Join-Path $dir 'c/Report.ps1') -Value 'Get-Date'
            Set-Content -LiteralPath (Join-Path $dir 'c/tests/Report.Tests.ps1') -Value "Describe 'x' { It 'y' { 1 | Should -Be 1 } }"
            New-Item -ItemType Directory -Path (Join-Path $dir 'd') -Force | Out-Null
            Set-Content -LiteralPath (Join-Path $dir 'd/Mirror.ps1') -Value 'Get-Date'
            Set-Content -LiteralPath (Join-Path $dir 'tests/d/Mirror.Tests.ps1') -Value "Describe 'x' { It 'y' { 1 | Should -Be 1 } }"
            $result = @(Get-ScriptInventory -Path $dir)
            ($result | Where-Object RelativePath -EQ 'a/Sync.ps1').HasTests | Should -BeFalse
            ($result | Where-Object RelativePath -EQ 'b/Sync.ps1').HasTests | Should -BeTrue
            ($result | Where-Object RelativePath -EQ 'c/Report.ps1').HasTests | Should -BeTrue
            ($result | Where-Object RelativePath -EQ 'd/Mirror.ps1').HasTests | Should -BeTrue
        }
        finally { Remove-Item -LiteralPath $dir -Recurse -Force -ErrorAction SilentlyContinue }
    }
    It 'flags deprecated MSOnline usage' {
        $legacy = $inv | Where-Object RelativePath -EQ 'old/Legacy.ps1'
        $legacy.Status | Should -Be 'Modernise: deprecated module'
        $legacy.Deprecated | Should -Contain 'MSOnline'
        $legacy.Deprecated | Should -Contain 'Get-MsolUser'
    }
    It 'blocks scripts with parse errors' {
        ($inv | Where-Object RelativePath -EQ 'old/Broken.ps1').Status | Should -Be 'Blocked: parse error'
    }
    It 'blocks scripts with a possible secret' {
        ($inv | Where-Object RelativePath -EQ 'old/Secret.ps1').Status | Should -Be 'Blocked: possible secret'
    }
}

Describe 'Get-InventorySummary' {
    It 'counts states and finds identical copies by hash' {
        $s = Get-InventorySummary -Inventory (Get-ScriptInventory -Path $share)
        $s.Scripts | Should -Be 6
        $s.Blocked | Should -Be 2
        $s.Modernise | Should -Be 1
        $s.DuplicateGroups | Should -HaveCount 1
        ($s.DuplicateGroups[0] | Sort-Object) | Should -Be @('old/Get-SampleGroup-Copy.ps1', 'users/Get-SampleGroup.ps1')
    }
}
