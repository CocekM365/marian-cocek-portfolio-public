BeforeAll {
    Get-Module AutopilotRename | Remove-Module -Force
    $script:module = Import-Module (Join-Path $PSScriptRoot '..' 'AutopilotRename.psm1') -Force -PassThru
    $script:work = Join-Path ([IO.Path]::GetTempPath()) ('ap-' + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $script:work | Out-Null
    $script:devices = @(
        [pscustomobject]@{ SerialNumber = 'SN-0003'; GroupTag = 'Standard' }
        [pscustomobject]@{ SerialNumber = 'SN-0001'; GroupTag = 'Standard' }
        [pscustomobject]@{ SerialNumber = 'SN-0002'; GroupTag = 'SampleTag' }
        [pscustomobject]@{ SerialNumber = ''; GroupTag = 'Standard' }
    )
}

AfterAll {
    Remove-Item -LiteralPath $script:work -Recurse -Force -ErrorAction SilentlyContinue
    $script:module | Remove-Module -Force
}

Describe 'New-RenameMapping' {
    It 'numbers sorted serials, skips empty serials and excluded tags' {
        $m = @(New-RenameMapping -Devices $devices -NamePrefix 'NB' -StartNumber 7 -ExcludeGroupTag 'SampleTag')
        $m | Should -HaveCount 2
        $m[0].SerialNumber | Should -Be 'SN-0001'
        $m[0].ComputerName | Should -Be 'NB0007'
        $m[1].ComputerName | Should -Be 'NB0008'
    }

    It 'rejects duplicate serial numbers' {
        $dup = @([pscustomobject]@{ SerialNumber = 'X1'; GroupTag = '' }, [pscustomobject]@{ SerialNumber = 'X1'; GroupTag = '' })
        { New-RenameMapping -Devices $dup -NamePrefix 'NB' } | Should -Throw '*Duplicate*'
    }

    It 'rejects names longer than 15 characters' {
        { New-RenameMapping -Devices $devices -NamePrefix 'ABCDEFGHIJ' -PadLength 6 } | Should -Throw '*15*'
    }
}

Describe 'Export-RenameMapping' {
    It 'writes UTF-8 with BOM and keeps umlauts readable' {
        $path = Join-Path $work 'map.csv'
        $rows = @([pscustomobject]@{ SerialNumber = 'SN-Ä1'; ComputerName = 'NB0001' })
        Export-RenameMapping -Mapping $rows -Path $path | Out-Null
        $bytes = [IO.File]::ReadAllBytes($path)
        $bytes[0..2] | Should -Be @(239, 187, 191)
        (Get-Content -LiteralPath $path -Encoding UTF8 | ConvertFrom-Csv).SerialNumber | Should -Be 'SN-Ä1'
        Test-Path ($path + '.tmp') | Should -BeFalse
    }
}

Describe 'Get-TargetComputerName' {
    BeforeAll {
        $script:map = @(
            [pscustomobject]@{ SerialNumber = 'SN-0001'; ComputerName = 'nb0001' }
            [pscustomobject]@{ SerialNumber = 'SN-0009'; ComputerName = 'NB0009' }
            [pscustomobject]@{ SerialNumber = 'SN-0009'; ComputerName = 'NB0010' }
        )
    }
    It 'returns the normalised name for an exact serial' {
        Get-TargetComputerName -Mapping $map -SerialNumber ' sn-0001 ' | Should -Be 'NB0001'
    }
    It 'throws for an unknown serial' {
        { Get-TargetComputerName -Mapping $map -SerialNumber 'SN-0000' } | Should -Throw '*not in mapping*'
    }
    It 'throws for a duplicated serial instead of picking one' {
        { Get-TargetComputerName -Mapping $map -SerialNumber 'SN-0009' } | Should -Throw '*not unique*'
    }
}

Describe 'Invoke-AutopilotRename (entry point)' {
    BeforeAll {
        $script:mapPath = Join-Path $work 'entry.csv'
        Export-RenameMapping -Mapping @([pscustomobject]@{ SerialNumber = 'SN-0001'; ComputerName = 'NB0001' }) -Path $mapPath | Out-Null
    }

    It 'renames and writes the marker only after success' {
        $marker = Join-Path $work 'ok/rename.marker'
        $script:renamedTo = $null
        $r = Invoke-AutopilotRename -MappingPath $mapPath -MarkerPath $marker `
            -GetSerial { 'SN-0001' } -GetComputerName { 'DESKTOP-RANDOM' } `
            -RenameAction { param($NewName) $script:renamedTo = $NewName }
        $r.Status | Should -Be 'SUCCESS'
        $script:renamedTo | Should -Be 'NB0001'
        Test-Path $marker | Should -BeTrue
    }

    It 'writes no marker when the rename fails' {
        $marker = Join-Path $work 'fail/rename.marker'
        $r = Invoke-AutopilotRename -MappingPath $mapPath -MarkerPath $marker `
            -GetSerial { 'SN-0001' } -GetComputerName { 'DESKTOP-RANDOM' } `
            -RenameAction { param($NewName) throw "Access denied for $NewName" }
        $r.Status | Should -Be 'FAILURE'
        Test-Path $marker | Should -BeFalse
    }

    It 'removes a marker from an earlier run when the new rename fails' {
        $marker = Join-Path $work 'stale/rename.marker'
        New-Item -ItemType Directory -Path (Split-Path -Parent $marker) -Force | Out-Null
        Set-Content -LiteralPath $marker -Value 'NB-OLD;2026-01-01T00:00:00'
        $r = Invoke-AutopilotRename -MappingPath $mapPath -MarkerPath $marker `
            -GetSerial { 'SN-0001' } -GetComputerName { 'DESKTOP-RANDOM' } `
            -RenameAction { param($NewName) throw "Access denied for $NewName" }
        $r.Status | Should -Be 'FAILURE'
        Test-Path $marker | Should -BeFalse
    }

    It 'keeps an existing marker untouched with -WhatIf' {
        $marker = Join-Path $work 'stale-whatif/rename.marker'
        New-Item -ItemType Directory -Path (Split-Path -Parent $marker) -Force | Out-Null
        Set-Content -LiteralPath $marker -Value 'NB0001;2026-01-01T00:00:00'
        $null = Invoke-AutopilotRename -MappingPath $mapPath -MarkerPath $marker -WhatIf `
            -GetSerial { 'SN-0001' } -GetComputerName { 'DESKTOP-RANDOM' } -RenameAction { param($NewName) $null = $NewName }
        Test-Path $marker | Should -BeTrue
    }

    It 'writes no marker for an unknown serial' {
        $marker = Join-Path $work 'unknown/rename.marker'
        $r = Invoke-AutopilotRename -MappingPath $mapPath -MarkerPath $marker `
            -GetSerial { 'SN-9999' } -GetComputerName { 'DESKTOP-RANDOM' } -RenameAction { param($NewName) $null = $NewName }
        $r.Status | Should -Be 'FAILURE'
        Test-Path $marker | Should -BeFalse
    }

    It 'changes nothing with -WhatIf' {
        $marker = Join-Path $work 'whatif/rename.marker'
        $script:called = $false
        $r = Invoke-AutopilotRename -MappingPath $mapPath -MarkerPath $marker -WhatIf `
            -GetSerial { 'SN-0001' } -GetComputerName { 'DESKTOP-RANDOM' } -RenameAction { param($NewName) $null = $NewName; $script:called = $true }
        $r.Status | Should -Be 'CANCELLED'
        $script:called | Should -BeFalse
        Test-Path $marker | Should -BeFalse
    }
}

Describe 'Get-DeviceCleanupPlan' {
    It 'never plans to remove a device linked to the Autopilot identity' {
        $now = [datetime]'2026-11-01'
        $entra = @(
            [pscustomobject]@{ DeviceId = 'e-1'; DisplayName = 'NB0001'; ApproximateLastSignInDateTime = [datetime]'2025-01-01' }
            [pscustomobject]@{ DeviceId = 'e-2'; DisplayName = 'OLD-PC'; ApproximateLastSignInDateTime = [datetime]'2025-01-01' }
            [pscustomobject]@{ DeviceId = 'e-3'; DisplayName = 'NEW-PC'; ApproximateLastSignInDateTime = [datetime]'2026-10-30' }
            [pscustomobject]@{ DeviceId = 'e-4'; DisplayName = 'NO-DATE'; ApproximateLastSignInDateTime = $null }
        )
        $ap = @([pscustomobject]@{ SerialNumber = 'SN-1'; GroupTag = 'Standard'; AzureAdDeviceId = 'e-1' })
        $plan = @(Get-DeviceCleanupPlan -EntraDevices $entra -AutopilotDevices $ap -Now $now)
        ($plan | Where-Object DeviceId -EQ 'e-1').Action | Should -Be 'Keep'
        ($plan | Where-Object DeviceId -EQ 'e-2').Action | Should -Be 'Remove (dry run)'
        ($plan | Where-Object DeviceId -EQ 'e-3').Action | Should -Be 'Keep'
        ($plan | Where-Object DeviceId -EQ 'e-4').Reason | Should -Match 'cannot judge'
    }
}

Describe 'Sample run' {
    It 'shows the documented result with neutral test devices' {
        $text = (& pwsh -NoProfile -File (Join-Path $PSScriptRoot '..' 'examples' 'Invoke-SampleRun.ps1')) -join "`n"
        $LASTEXITCODE | Should -Be 0
        $text | Should -Match 'Status SUCCESS, DESKTOP-TEST01 to NB0003, marker present: True'
        $text | Should -Match 'marker present: False, message: Serial number not in mapping'
        $text | Should -Match 'OLD-NB-07\s+Remove \(dry run\)'
        $text | Should -Match 'NB0009\s+Keep\s+Linked to Autopilot identity'
    }
}
