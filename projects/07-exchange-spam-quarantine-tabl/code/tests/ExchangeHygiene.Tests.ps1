BeforeAll {
    Get-Module ExchangeHygiene | Remove-Module -Force
    $script:module = Import-Module (Join-Path $PSScriptRoot '..' 'ExchangeHygiene.psm1') -Force -PassThru
    $script:work = Join-Path ([IO.Path]::GetTempPath()) ('exo-' + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $script:work | Out-Null
}

AfterAll {
    Remove-Item -LiteralPath $script:work -Recurse -Force -ErrorAction SilentlyContinue
    $script:module | Remove-Module -Force
}

Describe 'Resolve-ExportPath' {
    It 'resolves a relative path against the given absolute base' {
        $r = Resolve-ExportPath -Path 'out' -BaseDirectory $work
        [IO.Path]::IsPathRooted($r) | Should -BeTrue
        $r | Should -BeLike "$work*"
    }
    It 'refuses a relative base directory' {
        { Resolve-ExportPath -Path 'out' -BaseDirectory 'relative' } | Should -Throw '*absolute*'
    }
    It 'refuses a system folder' {
        { Resolve-ExportPath -Path 'C:\Windows\System32\out' -BaseDirectory $work } | Should -Throw '*system folder*'
    }
    It 'refuses the Windows folder and Microsoft program data as well' {
        { Resolve-ExportPath -Path 'C:\Windows\Temp\out' -BaseDirectory $work } | Should -Throw '*system folder*'
        { Resolve-ExportPath -Path 'C:\ProgramData\Microsoft\out' -BaseDirectory $work } | Should -Throw '*system folder*'
    }
}

Describe 'Export-QuarantineReport' {
    BeforeAll {
        $script:rows = @(
            [pscustomobject]@{ ReceivedTime = '2026-10-01T08:00:00Z'; Recipient = 'user01@contoso.com'; SenderAddress = 'a@spam.example.com'; Subject = 'Grüße'; Type = 'Spam'; ReleaseStatus = 'NOTRELEASED' }
            [pscustomobject]@{ ReceivedTime = '2026-10-01T09:00:00Z'; Recipient = 'user02@contoso.com'; SenderAddress = 'b@spam.example.com'; Subject = 'Invoice'; Type = 'Phish'; ReleaseStatus = 'REQUESTED' }
        )
    }

    It 'writes master, per-recipient and release files with BOM' {
        $out = Join-Path $work 'q1'
        $files = Export-QuarantineReport -Rows $rows -OutputDirectory $out
        $files | Should -HaveCount 4
        foreach ($f in $files) { [IO.File]::ReadAllBytes($f)[0..2] | Should -Be @(239, 187, 191) }
        (Import-Csv (Join-Path $out 'Released_Requested_Denied.csv')).ReleaseStatus | Should -Be 'REQUESTED'
        (Import-Csv (Join-Path $out 'Quarantine_user01@contoso.com.csv')).Subject | Should -Be 'Grüße'
    }

    It 'always writes the release file, even without release requests' {
        $out = Join-Path $work 'q2'
        Export-QuarantineReport -Rows @($rows[0]) -OutputDirectory $out | Out-Null
        Test-Path (Join-Path $out 'Released_Requested_Denied.csv') | Should -BeTrue
        @(Import-Csv (Join-Path $out 'Released_Requested_Denied.csv')) | Should -HaveCount 0
    }

    It 'keeps recipients apart whose names only differ in replaced characters' {
        $out = Join-Path $work 'q3'
        $collide = @(
            [pscustomobject]@{ ReceivedTime = '2026-10-01T08:00:00Z'; Recipient = 'user+a@contoso.com'; SenderAddress = 'a@spam.example.com'; Subject = 'One'; Type = 'Spam'; ReleaseStatus = 'NOTRELEASED' }
            [pscustomobject]@{ ReceivedTime = '2026-10-01T09:00:00Z'; Recipient = 'user_a@contoso.com'; SenderAddress = 'b@spam.example.com'; Subject = 'Two'; Type = 'Spam'; ReleaseStatus = 'NOTRELEASED' }
        )
        $files = Export-QuarantineReport -Rows $collide -OutputDirectory $out
        $perRecipient = @($files | Where-Object { (Split-Path -Leaf $_) -like 'Quarantine_user*' })
        $perRecipient | Should -HaveCount 2
        @($perRecipient | Sort-Object -Unique) | Should -HaveCount 2
        (Import-Csv (Join-Path $out 'Quarantine_user_a@contoso.com.csv')).Subject | Should -Be 'Two'
    }

    It 'refuses a relative output directory' {
        { Export-QuarantineReport -Rows $rows -OutputDirectory 'relative' } | Should -Throw '*absolute*'
    }
}

Describe 'Get-BlockCandidate' {
    BeforeAll {
        $script:traffic = @(
            1..4 | ForEach-Object { [pscustomobject]@{ SenderAddress = "x$_@phish.example.net"; Verdict = 'HighConfPhish' } }
            1..3 | ForEach-Object { [pscustomobject]@{ SenderAddress = "news@bulk.example.org"; Verdict = 'Spam' } }
            1..5 | ForEach-Object { [pscustomobject]@{ SenderAddress = "invoice@partner.example.com"; Verdict = 'Phish' } }
            [pscustomobject]@{ SenderAddress = 'one@rare.example.com'; Verdict = 'Spam' }
        )
    }

    It 'groups single addresses into one domain block' {
        $c = Get-BlockCandidate -Rows $traffic -ProtectedDomains 'partner.example.com'
        $p = $c | Where-Object Domain -EQ 'phish.example.net'
        $p.Action | Should -Be 'BlockDomain'
        $p.Reason | Should -Be 'HighPhish'
        $p.ReplacesEntry | Should -HaveCount 4
    }

    It 'never proposes to block a protected partner domain' {
        $c = Get-BlockCandidate -Rows $traffic -ProtectedDomains 'example.com'
        ($c | Where-Object Domain -EQ 'partner.example.com').Action | Should -Be 'ReviewOnly'
    }

    It 'does nothing below the minimum volume' {
        (Get-BlockCandidate -Rows $traffic | Where-Object Domain -EQ 'rare.example.com').Action | Should -Be 'None'
    }
}

Describe 'Invoke-TablPlan' {
    BeforeAll {
        $script:plan = @(
            [pscustomobject]@{ Domain = 'phish.example.net'; Action = 'BlockDomain'; Reason = 'HighPhish' }
            [pscustomobject]@{ Domain = 'partner.example.com'; Action = 'ReviewOnly'; Reason = 'Partner' }
        )
    }

    It 'is a dry run by default' {
        $script:written = @()
        $r = Invoke-TablPlan -Plan $plan -Writer { param($Domain) $script:written += $Domain }
        $r.Status | Should -Be 'DryRun'
        $script:written | Should -HaveCount 0
    }

    It 'applies only BlockDomain entries with -Apply' {
        $script:written = @()
        $r = @(Invoke-TablPlan -Plan $plan -Apply -Confirm:$false -Writer { param($Domain) $script:written += $Domain })
        $r | Should -HaveCount 1
        $r[0].Status | Should -Be 'Applied'
        $script:written | Should -Be @('phish.example.net')
    }

    It 'reports Failed per entry instead of stopping silently' {
        $r = Invoke-TablPlan -Plan $plan -Apply -Confirm:$false -Writer { throw 'Entry limit reached' }
        $r.Status | Should -Be 'Failed'
        $r.Message | Should -Match 'limit'
    }
}

Describe 'Split-TimeWindow' {
    It 'covers 30 days with three windows of at most 10 days' {
        $w = @(Split-TimeWindow -Start ([datetime]'2026-01-01') -End ([datetime]'2026-01-31'))
        $w.Count | Should -Be 3
        $w[0].Start | Should -Be ([datetime]'2026-01-01')
        $w[2].End | Should -Be ([datetime]'2026-01-31')
        $w[0].End | Should -Be $w[1].Start
    }
    It 'shortens the last window' {
        $w = @(Split-TimeWindow -Start ([datetime]'2026-01-01') -End ([datetime]'2026-01-13'))
        $w.Count | Should -Be 2
        ($w[1].End - $w[1].Start).Days | Should -Be 2
    }
    It 'rejects an empty period' {
        { Split-TimeWindow -Start ([datetime]'2026-01-02') -End ([datetime]'2026-01-01') } | Should -Throw '*later*'
    }
}

Describe 'Read-AllPage' {
    It 'reads until a short page arrives' {
        $data = 1..25
        $r = Read-AllPage -PageSize 10 -Fetch { param($p) $data | Select-Object -Skip (($p - 1) * 10) -First 10 }
        $r.Items.Count | Should -Be 25
        $r.Pages | Should -Be 3
        $r.Truncated | Should -BeFalse
    }
    It 'reports a truncated run when the page guard is reached' {
        $r = Read-AllPage -PageSize 5 -MaxPages 2 -Fetch { param($p) 1..5 }
        $r.Items.Count | Should -Be 10
        $r.Truncated | Should -BeTrue
    }
    It 'handles an empty source' {
        $r = Read-AllPage -PageSize 5 -Fetch { param($p) @() }
        $r.Items.Count | Should -Be 0
        $r.Truncated | Should -BeFalse
    }
}
