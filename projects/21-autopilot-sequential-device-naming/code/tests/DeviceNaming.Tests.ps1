BeforeAll {
    Get-Module DeviceNaming | Remove-Module -Force
    $moduleFile = Join-Path (Split-Path -Parent $PSScriptRoot) 'DeviceNaming.psm1'
    Import-Module $moduleFile -Force
    $script:work = Join-Path ([IO.Path]::GetTempPath()) ('naming-' + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $script:work | Out-Null

    function New-Ap { param($Serial, $Tag = 'Standard', $EntraId = '') [pscustomobject]@{ SerialNumber = $Serial; GroupTag = $Tag; AzureAdDeviceId = $EntraId } }
    function New-Row { param($Serial, $Name) [pscustomobject]@{ SerialNumber = $Serial; ComputerName = $Name } }
}

AfterAll {
    Remove-Item -LiteralPath $script:work -Recurse -Force -ErrorAction SilentlyContinue
    Get-Module DeviceNaming | Remove-Module -Force
}

Describe 'ConvertTo-DeviceNumber' {
    It 'reads the number from a name that follows the scheme' {
        ConvertTo-DeviceNumber -Name 'PC-0042' -Prefix 'PC-' | Should -Be 42
    }

    It 'ignores case and a trailing dollar sign' {
        ConvertTo-DeviceNumber -Name 'pc-0007$' -Prefix 'PC-' | Should -Be 7
    }

    It 'returns null for names outside the scheme' {
        ConvertTo-DeviceNumber -Name 'DESKTOP-ABC123' -Prefix 'PC-' | Should -BeNullOrEmpty
        ConvertTo-DeviceNumber -Name 'PC-12' -Prefix 'PC-' | Should -BeNullOrEmpty
        ConvertTo-DeviceNumber -Name 'PC-00012' -Prefix 'PC-' | Should -BeNullOrEmpty
        ConvertTo-DeviceNumber -Name 'PC-0000' -Prefix 'PC-' | Should -BeNullOrEmpty
        ConvertTo-DeviceNumber -Name $null -Prefix 'PC-' | Should -BeNullOrEmpty
    }

    It 'does not treat the prefix as a pattern' {
        ConvertTo-DeviceNumber -Name 'PCX0001' -Prefix 'PC.' | Should -BeNullOrEmpty
    }
}

Describe 'Get-UsedDeviceNumber' {
    It 'builds the union of CSV, Entra ID and Intune' {
        $used = @(Get-UsedDeviceNumber -Prefix 'PC-' `
                -Mapping @(New-Row 'A' 'PC-0001') `
                -EntraDevice @([pscustomobject]@{ DisplayName = 'PC-0004$' }) `
                -IntuneDevice @([pscustomobject]@{ DeviceName = 'PC-0002' }, [pscustomobject]@{ DeviceName = 'PC-0004' }))
        $used | Should -Be @(1, 2, 4)
    }

    It 'returns nothing when no name follows the scheme' {
        @(Get-UsedDeviceNumber -Prefix 'PC-' -Mapping @(New-Row 'A' 'OTHER-1')).Count | Should -Be 0
    }
}

Describe 'New-NumberingPlan' {
    It 'starts at the start number when nothing is in use' {
        $plan = @(New-NumberingPlan -AutopilotDevice @((New-Ap 'S2'), (New-Ap 'S1')) -Prefix 'PC-')
        $plan[0].SerialNumber | Should -Be 'S1'
        $plan[0].ComputerName | Should -Be 'PC-0001'
        $plan[1].ComputerName | Should -Be 'PC-0002'
        $plan.Action | Should -Not -Contain 'Keep'
    }

    It 'keeps an existing row unchanged' {
        $plan = @(New-NumberingPlan -Mapping @(New-Row 'S1' 'PC-0005') -AutopilotDevice @(New-Ap 'S1') -Prefix 'PC-')
        $plan[0].Action | Should -Be 'Keep'
        $plan[0].ComputerName | Should -Be 'PC-0005'
    }

    It 'gives new devices the number after the highest and does not fill gaps' {
        $plan = @(New-NumberingPlan -Mapping @((New-Row 'S1' 'PC-0001'), (New-Row 'S2' 'PC-0005')) `
                -AutopilotDevice @((New-Ap 'S1'), (New-Ap 'S2'), (New-Ap 'S3')) -Prefix 'PC-')
        ($plan | Where-Object SerialNumber -EQ 'S3').ComputerName | Should -Be 'PC-0006'
    }

    It 'counts a number held only in Entra ID as used' {
        $entra = @([pscustomobject]@{ DeviceId = 'e-old'; DisplayName = 'PC-0009$' })
        $plan = @(New-NumberingPlan -AutopilotDevice @(New-Ap 'S1') -EntraDevice $entra -Prefix 'PC-')
        $plan[0].ComputerName | Should -Be 'PC-0010'
    }

    It 'adopts the Entra ID name first and reports the source' {
        $entra = @([pscustomobject]@{ DeviceId = 'e1'; DisplayName = 'PC-0003$' })
        $intune = @([pscustomobject]@{ SerialNumber = 'S1'; DeviceName = 'PC-0004' })
        $plan = @(New-NumberingPlan -AutopilotDevice @(New-Ap 'S1' 'Standard' 'e1') -EntraDevice $entra -IntuneDevice $intune -Prefix 'PC-')
        $plan[0].Action | Should -Be 'Adopt'
        $plan[0].ComputerName | Should -Be 'PC-0003'
        $plan[0].Source | Should -Be 'Entra ID'
    }

    It 'falls back to the Intune name when Entra ID has none' {
        $intune = @([pscustomobject]@{ SerialNumber = 'S1'; DeviceName = 'PC-0004' })
        $plan = @(New-NumberingPlan -AutopilotDevice @(New-Ap 'S1') -IntuneDevice $intune -Prefix 'PC-')
        $plan[0].Source | Should -Be 'Intune'
        $plan[0].ComputerName | Should -Be 'PC-0004'
    }

    It 'ignores names outside the scheme and assigns a new number' {
        $intune = @([pscustomobject]@{ SerialNumber = 'S1'; DeviceName = 'DESKTOP-LAB01' })
        $plan = @(New-NumberingPlan -AutopilotDevice @(New-Ap 'S1') -IntuneDevice $intune -Prefix 'PC-')
        $plan[0].Action | Should -Be 'New'
    }

    It 'marks two devices that claim one number as a conflict' {
        $entra = @([pscustomobject]@{ DeviceId = 'e1'; DisplayName = 'PC-0003$' }, [pscustomobject]@{ DeviceId = 'e2'; DisplayName = 'PC-0003$' })
        $plan = @(New-NumberingPlan -AutopilotDevice @((New-Ap 'S1' 'Standard' 'e1'), (New-Ap 'S2' 'Standard' 'e2')) -EntraDevice $entra -Prefix 'PC-')
        ($plan | Where-Object Action -EQ 'Conflict').Count | Should -Be 1
    }

    It 'only handles the chosen group tag' {
        $plan = @(New-NumberingPlan -AutopilotDevice @((New-Ap 'S1'), (New-Ap 'S2' 'Other')) -Prefix 'PC-' -GroupTag 'Standard')
        $plan.Count | Should -Be 1
        $plan[0].SerialNumber | Should -Be 'S1'
    }

    It 'stops on an empty Autopilot list instead of doing nothing' {
        { New-NumberingPlan -AutopilotDevice @() -Prefix 'PC-' } | Should -Throw '*empty*'
    }

    It 'stops on duplicate serial numbers in the CSV and in the Autopilot list' {
        { New-NumberingPlan -Mapping @((New-Row 'S1' 'PC-0001'), (New-Row 'S1' 'PC-0002')) -AutopilotDevice @(New-Ap 'S1') -Prefix 'PC-' } | Should -Throw '*Duplicate*CSV*'
        { New-NumberingPlan -AutopilotDevice @((New-Ap 'S1'), (New-Ap 'S1')) -Prefix 'PC-' } | Should -Throw '*Duplicate*Autopilot*'
    }

    It 'rejects a serial number with odd characters and an invalid prefix' {
        { New-NumberingPlan -AutopilotDevice @(New-Ap 'S1,evil') -Prefix 'PC-' } | Should -Throw '*characters*'
        { New-NumberingPlan -AutopilotDevice @(New-Ap 'S1') -Prefix 'pc' } | Should -Throw '*Prefix*'
    }

    It 'stops when the scheme is full' {
        { New-NumberingPlan -Mapping @(New-Row 'S0' 'PC-9999') -AutopilotDevice @((New-Ap 'S0'), (New-Ap 'S1')) -Prefix 'PC-' } | Should -Throw '*No free number*'
    }

    It 'gives the same result when run again on the written data' {
        $path = Join-Path $script:work 'again.csv'
        $devices = @((New-Ap 'S1'), (New-Ap 'S2'))
        $first = @(New-NumberingPlan -AutopilotDevice $devices -Prefix 'PC-')
        Export-NamingCsv -Plan $first -Path $path -Apply | Out-Null
        $second = @(New-NumberingPlan -Mapping (Read-NamingCsv -Path $path) -AutopilotDevice $devices -Prefix 'PC-')
        $second.Action | Should -Not -Contain 'New'
        @($second | Where-Object Action -EQ 'Keep').Count | Should -Be 2
    }
}

Describe 'Export-NamingCsv' {
    It 'writes nothing without Apply' {
        $path = Join-Path $script:work 'plan-only.csv'
        $plan = @(New-NumberingPlan -AutopilotDevice @(New-Ap 'S1') -Prefix 'PC-')
        $info = Export-NamingCsv -Plan $plan -Path $path
        $info.Applied | Should -BeFalse
        $info.Added | Should -Be 1
        Test-Path -LiteralPath $path | Should -BeFalse
    }

    It 'creates the file with a BOM and a header' {
        $path = Join-Path $script:work 'new.csv'
        $plan = @(New-NumberingPlan -AutopilotDevice @(New-Ap 'S1') -Prefix 'PC-')
        Export-NamingCsv -Plan $plan -Path $path -Apply | Out-Null
        $bytes = [IO.File]::ReadAllBytes($path)
        $bytes[0..2] | Should -Be @(0xEF, 0xBB, 0xBF)
        (Read-NamingCsv -Path $path)[0].ComputerName | Should -Be 'PC-0001'
    }

    It 'backs up an existing file and leaves its lines as they are' {
        $path = Join-Path $script:work 'existing.csv'
        [IO.File]::WriteAllText($path, "SerialNumber,ComputerName`r`nS1,PC-0001`r`n", (New-Object System.Text.UTF8Encoding($true)))
        $before = [IO.File]::ReadAllText($path)
        $plan = @(New-NumberingPlan -Mapping (Read-NamingCsv -Path $path) -AutopilotDevice @((New-Ap 'S1'), (New-Ap 'S2')) -Prefix 'PC-')
        $info = Export-NamingCsv -Plan $plan -Path $path -Apply
        $info.Backup | Should -Not -BeNullOrEmpty
        [IO.File]::ReadAllText($info.Backup) | Should -Be $before
        [IO.File]::ReadAllText($path).StartsWith($before) | Should -BeTrue
        (Read-NamingCsv -Path $path).Count | Should -Be 2
    }

    It 'refuses to write a plan with conflicts' {
        $plan = @([pscustomobject]@{ SerialNumber = 'S1'; ComputerName = 'PC-0001'; Action = 'Conflict'; Source = 'x' })
        { Export-NamingCsv -Plan $plan -Path (Join-Path $script:work 'c.csv') -Apply } | Should -Throw '*conflicts*'
    }
}

Describe 'Get-DeviceInventory' {
    BeforeAll {
        $script:graph = {
            param($Uri)
            switch -Wildcard ($Uri) {
                '*windowsAutopilotDeviceIdentities' { [pscustomobject]@{ value = @([pscustomobject]@{ serialNumber = 'S1'; groupTag = 'Standard'; azureActiveDirectoryDeviceId = 'e1' }); '@odata.nextLink' = '/page2' } }
                '/page2' { [pscustomobject]@{ value = @([pscustomobject]@{ serialNumber = 'S2'; groupTag = 'Standard'; azureActiveDirectoryDeviceId = '' }) } }
                '/v1.0/devices*' { [pscustomobject]@{ value = @([pscustomobject]@{ deviceId = 'e1'; displayName = 'PC-0001$' }) } }
                '*managedDevices*' { [pscustomobject]@{ value = @() } }
            }
        }
    }

    It 'follows paging and maps the fields' {
        $inv = Get-DeviceInventory -GraphGet $script:graph
        @($inv.AutopilotDevice).Count | Should -Be 2
        $inv.AutopilotDevice[0].AzureAdDeviceId | Should -Be 'e1'
        $inv.EntraDevice[0].DisplayName | Should -Be 'PC-0001$'
        @($inv.IntuneDevice).Count | Should -Be 0
    }

    It 'stops when Graph gives no answer' {
        { Get-DeviceInventory -GraphGet { param($Uri) $null } } | Should -Throw '*No answer*'
    }

    It 'stops when the Autopilot list is empty' {
        { Get-DeviceInventory -GraphGet { param($Uri) [pscustomobject]@{ value = @() } } } | Should -Throw '*0 Autopilot*'
    }

    It 'calls the transport once per list and page' {
        $script:seen = @()
        Get-DeviceInventory -GraphGet { param($Uri) $script:seen += $Uri; & $script:graph $Uri } | Out-Null
        $script:seen.Count | Should -Be 4
    }
}

Describe 'Offline demo' {
    It 'matches the stored output' {
        $demo = Join-Path (Join-Path (Split-Path -Parent $PSScriptRoot) 'examples') 'Invoke-NamingDemo.ps1'
        $expected = Join-Path (Join-Path (Split-Path -Parent $PSScriptRoot) 'examples') 'expected-output.txt'
        $actual = (& pwsh -NoProfile -File $demo) -join "`n"
        $actual.Trim() | Should -Be ([IO.File]::ReadAllText($expected).Replace("`r`n", "`n").Trim())
    }
}
