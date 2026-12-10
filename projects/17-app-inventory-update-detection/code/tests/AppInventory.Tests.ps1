BeforeAll {
    Get-Module AppInventory | Remove-Module -Force
    $script:module = Import-Module (Join-Path $PSScriptRoot '..' 'AppInventory.psm1') -Force -PassThru
    $script:rows = @(
        [pscustomobject]@{ DeviceId = 'd1'; Name = 'Sample Viewer (x64)'; Publisher = 'Contoso Software'; Version = '2.1.0' }
        [pscustomobject]@{ DeviceId = 'd2'; Name = 'Sample Viewer'; Publisher = 'contoso software'; Version = '1.9.4' }
        [pscustomobject]@{ DeviceId = 'd2'; Name = 'Sample Viewer'; Publisher = 'contoso software'; Version = '1.9.4' }
        [pscustomobject]@{ DeviceId = 'd3'; Name = 'Sample Notes'; Publisher = 'Fabrikam Tools'; Version = 'preview' }
        [pscustomobject]@{ DeviceId = 'd3'; Name = ''; Publisher = 'Fabrikam Tools'; Version = '1.0' }
    )
}

AfterAll { $script:module | Remove-Module -Force }

Describe 'ConvertTo-AppVersion' {
    It 'parses lenient versions and returns null for text' {
        ConvertTo-AppVersion -Text 'v2.1' | Should -Be ([version]'2.1')
        ConvertTo-AppVersion -Text '3' | Should -Be ([version]'3.0')
        ConvertTo-AppVersion -Text '1.2.3 build 7' | Should -Be ([version]'1.2.3')
        $null -eq (ConvertTo-AppVersion -Text 'preview') | Should -BeTrue
        $null -eq (ConvertTo-AppVersion -Text $null) | Should -BeTrue
    }
}

Describe 'Merge-AppInventory' {
    It 'groups spelling variants and counts each device once' {
        $inv = @(Merge-AppInventory -Rows $rows)
        $v = $inv | Where-Object Key -EQ 'contoso software|sample viewer'
        $v.Devices | Should -Be 2
        $v.Versions | Should -Be @('1.9.4', '2.1.0')
    }

    It 'drops rows without a name instead of grouping them under an empty key' {
        @(Merge-AppInventory -Rows $rows) | Should -HaveCount 2
    }
}

Describe 'Get-AppUpdateStatus' {
    BeforeAll {
        $script:catalog = @{
            'contoso software|sample viewer' = @{ MinimumVersion = '2.0'; Installer = 'viewer-setup.exe'; SilentSwitch = '/quiet' }
            'fabrikam tools|sample notes'    = @{ MinimumVersion = '1.0'; Installer = 'notes.msi'; SilentSwitch = $null }
        }
        $script:inv = @(Merge-AppInventory -Rows $rows)
    }

    It 'marks an app with an older version as outdated' {
        $r = Get-AppUpdateStatus -Inventory $inv -Catalog $catalog
        ($r | Where-Object Key -EQ 'contoso software|sample viewer').Status | Should -Be 'Outdated'
    }

    It 'does not call an unparseable version current' {
        $r = Get-AppUpdateStatus -Inventory $inv -Catalog $catalog
        ($r | Where-Object Key -EQ 'fabrikam tools|sample notes').Status | Should -Be 'NotCheckable'
    }

    It 'reports an app without a catalog entry' {
        $x = [pscustomobject]@{ Key = 'other|app'; Versions = @('1.0') }
        (Get-AppUpdateStatus -Inventory @($x) -Catalog $catalog).Status | Should -Be 'NotInCatalog'
    }
}

Describe 'New-PackagingSuggestion' {
    BeforeAll {
        $script:catalog = @{
            'contoso software|sample viewer' = @{ MinimumVersion = '2.0'; Installer = 'viewer-setup.exe'; SilentSwitch = '/quiet' }
            'fabrikam tools|sample notes'    = @{ MinimumVersion = '1.0'; Installer = 'notes.msi'; SilentSwitch = $null }
        }
    }

    It 'suggests an install command only from catalog data' {
        $s = New-PackagingSuggestion -App ([pscustomobject]@{ Key = 'contoso software|sample viewer' }) -Catalog $catalog
        $s.Decision | Should -Be 'Suggest'
        $s.InstallCommand | Should -Be 'viewer-setup.exe /quiet'
    }

    It 'sends an entry without silent switch and an unknown app to manual review' {
        (New-PackagingSuggestion -App ([pscustomobject]@{ Key = 'fabrikam tools|sample notes' }) -Catalog $catalog).Decision | Should -Be 'ManualReview'
        (New-PackagingSuggestion -App ([pscustomobject]@{ Key = 'x|y' }) -Catalog $catalog).InstallCommand | Should -BeNullOrEmpty
    }
}

Describe 'New-GraphBatchRequest' {
    It 'splits 45 requests into batches of at most 20' {
        $req = 1..45 | ForEach-Object { [pscustomobject]@{ Method = 'GET'; Url = "/deviceManagement/detectedApps/$_" } }
        $b = @(New-GraphBatchRequest -Requests $req)
        $b | Should -HaveCount 3
        $b[0].Body.requests | Should -HaveCount 20
        $b[2].Body.requests | Should -HaveCount 5
    }

    It 'refuses a request that is not GET' {
        { New-GraphBatchRequest -Requests @([pscustomobject]@{ Method = 'DELETE'; Url = '/x' }) } | Should -Throw '*Only GET*'
    }

    It 'returns no batch for no request' {
        @(New-GraphBatchRequest -Requests @()) | Should -HaveCount 0
    }
}
