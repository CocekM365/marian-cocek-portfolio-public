BeforeAll {
    Get-Module ListSync | Remove-Module -Force
    $script:module = Import-Module (Join-Path $PSScriptRoot '..' 'ListSync.psm1') -Force -PassThru
    $script:source = @(
        [pscustomobject]@{ Code = 'A01'; Title = 'Sample Unit Nord'; Manager = 'user01@contoso.com' }
        [pscustomobject]@{ Code = 'A02'; Title = 'Sample Unit Süd'; Manager = 'user02@contoso.com' }
        [pscustomobject]@{ Code = 'A04'; Title = 'Sample Unit Ost'; Manager = 'user04@contoso.com' }
    )
    $script:target = @(
        [pscustomobject]@{ Id = 1; Code = 'a01'; Title = 'Sample Unit Nord'; Manager = 'user01@contoso.com' }
        [pscustomobject]@{ Id = 2; Code = 'A02'; Title = 'Sample Unit Sued'; Manager = 'user02@contoso.com' }
        [pscustomobject]@{ Id = 3; Code = 'A03'; Title = 'Sample Unit West'; Manager = 'user03@contoso.com' }
    )
}

AfterAll { $script:module | Remove-Module -Force }

Describe 'Compare-ListItem' {
    It 'finds add, update, remove and unchanged by key (case-insensitive key)' {
        $plan = Compare-ListItem -Source $source -Target $target -Key 'Code' -Fields 'Title', 'Manager'
        ($plan | Where-Object Key -EQ 'a01').Action | Should -Be 'Unchanged'
        ($plan | Where-Object Key -EQ 'a02').Action | Should -Be 'Update'
        ($plan | Where-Object Key -EQ 'a02').Changes | Should -Be @('Title')
        ($plan | Where-Object Key -EQ 'a03').Action | Should -Be 'Remove'
        ($plan | Where-Object Key -EQ 'a03').TargetId | Should -Be 3
        ($plan | Where-Object Key -EQ 'a04').Action | Should -Be 'Add'
    }

    It 'marks duplicated keys as Conflict instead of picking one row' {
        $dup = $source + [pscustomobject]@{ Code = 'A01'; Title = 'Other'; Manager = 'x@contoso.com' }
        (Compare-ListItem -Source $dup -Target $target -Key 'Code' -Fields 'Title' | Where-Object Key -EQ 'a01').Action | Should -Be 'Conflict'
    }

    It 'blocks removal when source rows have no key instead of planning Remove' {
        $broken = @($source[0], $source[1], [pscustomobject]@{ Code = ''; Title = 'Sample Unit West'; Manager = 'user03@contoso.com' })
        $plan = @(Compare-ListItem -Source $broken -Target $target -Key 'Code' -Fields 'Title')
        @($plan | Where-Object Action -EQ 'Remove') | Should -HaveCount 0
        ($plan | Where-Object Key -EQ 'a03').Action | Should -Be 'Conflict'
        ($plan | Where-Object { $_.Action -eq 'Conflict' -and $_.Reason -match 'source rows without key' }) | Should -Not -BeNullOrEmpty
    }

    It 'reports target rows without key as Conflict' {
        $t = $target + [pscustomobject]@{ Id = 4; Title = 'No code' }
        $plan = @(Compare-ListItem -Source $source -Target $t -Key 'Code' -Fields 'Title')
        ($plan | Where-Object { $_.Action -eq 'Conflict' -and $_.Reason -match 'target rows without key' }) | Should -Not -BeNullOrEmpty
    }

    It 'compares multi-value fields independent of order' {
        $s = @([pscustomobject]@{ Code = 'X'; Tags = @('b', 'a') })
        $t = @([pscustomobject]@{ Id = 9; Code = 'X'; Tags = @('a', 'b') })
        (Compare-ListItem -Source $s -Target $t -Key 'Code' -Fields 'Tags').Action | Should -Be 'Unchanged'
    }
}

Describe 'Invoke-ListSyncPlan' {
    BeforeAll { $script:plan = Compare-ListItem -Source $source -Target $target -Key 'Code' -Fields 'Title', 'Manager' }

    It 'is a dry run by default and writes nothing' {
        $script:writes = 0
        $r = Invoke-ListSyncPlan -Plan $plan -Writer { $script:writes++ }
        $script:writes | Should -Be 0
        ($r | Where-Object Action -EQ 'Remove').Status | Should -Be 'Skipped'
        ($r | Where-Object Action -EQ 'Add').Status | Should -Be 'DryRun'
    }

    It 'never removes without -AllowRemove' {
        $script:written = @()
        $null = Invoke-ListSyncPlan -Plan $plan -Apply -Confirm:$false -Writer { param($e) $script:written += $e.Action }
        $script:written | Should -Not -Contain 'Remove'
        $script:written | Should -Contain 'Add'
    }

    It 'blocks mass removal above the threshold even with -AllowRemove' {
        $r = Invoke-ListSyncPlan -Plan $plan -Apply -AllowRemove -TargetCount 3 -MaxRemovePercent 10 -Confirm:$false -Writer { }
        ($r | Where-Object Action -EQ 'Remove').Message | Should -Match 'check the source'
    }

    It 'blocks removal when the target size is not given' {
        $script:written = @()
        $r = Invoke-ListSyncPlan -Plan $plan -Apply -AllowRemove -Confirm:$false -Writer { param($e) $script:written += $e.Action }
        ($r | Where-Object Action -EQ 'Remove').Status | Should -Be 'Skipped'
        ($r | Where-Object Action -EQ 'Remove').Message | Should -Match 'Target size unknown'
        $script:written | Should -Not -Contain 'Remove'
    }

    It 'removes with -AllowRemove when the share is below the threshold' {
        $script:written = @()
        $null = Invoke-ListSyncPlan -Plan $plan -Apply -AllowRemove -TargetCount 100 -Confirm:$false -Writer { param($e) $script:written += $e.Action }
        $script:written | Should -Contain 'Remove'
    }

    It 'reports a failing write per item' {
        $r = Invoke-ListSyncPlan -Plan $plan -Apply -Confirm:$false -Writer { throw 'Throttled (429)' }
        ($r | Where-Object Action -EQ 'Add').Status | Should -Be 'Failed'
    }
}

Describe 'Get-TransferCleanupPlan' {
    It 'keeps held, checked-out and recent files' {
        $now = [datetime]'2026-11-01'
        $files = @(
            [pscustomobject]@{ Name = 'old.zip'; Modified = [datetime]'2026-09-01'; OnHold = $false; CheckedOutTo = $null }
            [pscustomobject]@{ Name = 'held.zip'; Modified = [datetime]'2026-01-01'; OnHold = $true; CheckedOutTo = $null }
            [pscustomobject]@{ Name = 'busy.docx'; Modified = [datetime]'2026-01-01'; OnHold = $false; CheckedOutTo = 'user01@contoso.com' }
            [pscustomobject]@{ Name = 'new.pdf'; Modified = [datetime]'2026-10-25'; OnHold = $false; CheckedOutTo = $null }
        )
        $p = Get-TransferCleanupPlan -Files $files -RetentionDays 30 -Now $now
        ($p | Where-Object Action -EQ 'Delete (dry run)').Name | Should -Be 'old.zip'
    }

    It 'keeps a file whose modified date cannot be read' {
        $p = Get-TransferCleanupPlan -Files @([pscustomobject]@{ Name = 'odd.zip'; Modified = 'yesterday-ish' }) -Now ([datetime]'2026-11-01')
        $p.Action | Should -Be 'Keep'
        $p.Reason | Should -Be 'Modified date not readable'
    }

    It 'parses an ISO date string' {
        $p = Get-TransferCleanupPlan -Files @([pscustomobject]@{ Name = 'iso.zip'; Modified = '2026-01-01T08:00:00Z' }) -Now ([datetime]'2026-11-01')
        $p.Action | Should -Be 'Delete (dry run)'
    }
}
