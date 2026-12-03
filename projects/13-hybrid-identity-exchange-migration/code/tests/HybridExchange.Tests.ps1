BeforeAll {
    Get-Module HybridExchange | Remove-Module -Force
    $script:module = Import-Module (Join-Path $PSScriptRoot '..' 'HybridExchange.psm1') -Force -PassThru
}

AfterAll { $script:module | Remove-Module -Force }

Describe 'Test-AutodiscoverScp' {
    It 'flags the SCP of a removed server as stale' {
        $entries = @(
            [pscustomobject]@{ ServerName = 'SRV-EXAMPLE01'; Url = 'https://autodiscover.contoso.com/Autodiscover/Autodiscover.xml'; ServerExists = $true }
            [pscustomobject]@{ ServerName = 'SRV-EXAMPLE02'; Url = 'https://old.contoso.com/Autodiscover/Autodiscover.xml'; ServerExists = $false }
        )
        $r = Test-AutodiscoverScp -Entries $entries -ExpectedUrl 'https://autodiscover.contoso.com/Autodiscover/Autodiscover.xml'
        ($r | Where-Object ServerName -EQ 'SRV-EXAMPLE01').Status | Should -Be 'OK'
        ($r | Where-Object ServerName -EQ 'SRV-EXAMPLE02').Status | Should -Be 'Stale'
        @($r | Where-Object ServerName -EQ '*') | Should -HaveCount 0
    }

    It 'flags active servers that publish different URLs' {
        $entries = @(
            [pscustomobject]@{ ServerName = 'SRV-EXAMPLE01'; Url = 'https://autodiscover.contoso.com/a.xml'; ServerExists = $true }
            [pscustomobject]@{ ServerName = 'SRV-EXAMPLE03'; Url = 'https://mail.contoso.com/a.xml'; ServerExists = $true }
        )
        $r = Test-AutodiscoverScp -Entries $entries -ExpectedUrl 'https://autodiscover.contoso.com/a.xml'
        ($r | Where-Object ServerName -EQ 'SRV-EXAMPLE03').Status | Should -Be 'Finding'
        ($r | Where-Object ServerName -EQ '*').Detail | Should -Match 'different'
    }
}

Describe 'New-MigrationBatchPlan' {
    It 'keeps mailboxes linked by permissions in the same batch' {
        $mbx = 'a', 'b', 'c', 'd', 'e', 'f'
        $perm = @(
            [pscustomobject]@{ Mailbox = 'a'; Trustee = 'b' }
            [pscustomobject]@{ Mailbox = 'b'; Trustee = 'c' }
            [pscustomobject]@{ Mailbox = 'e'; Trustee = 'f' }
        )
        $plan = @(New-MigrationBatchPlan -Mailboxes $mbx -Permissions $perm -MaxBatchSize 3)
        $batchOf = @{}
        foreach ($b in $plan) { foreach ($m in $b.Members) { $batchOf[$m] = $b.Batch } }
        $batchOf['a'] | Should -Be $batchOf['c']
        $batchOf['e'] | Should -Be $batchOf['f']
        ($plan | ForEach-Object Count | Measure-Object -Maximum).Maximum | Should -BeLessOrEqual 3
        ($plan.Members | Sort-Object) | Should -Be @('a', 'b', 'c', 'd', 'e', 'f')
    }

    It 'puts an oversized permission group into its own batch with a warning' {
        $mbx = 1..5 | ForEach-Object { "m$_" }
        $perm = 1..4 | ForEach-Object { [pscustomobject]@{ Mailbox = "m$_"; Trustee = "m$($_ + 1)" } }
        $plan = @(New-MigrationBatchPlan -Mailboxes $mbx -Permissions $perm -MaxBatchSize 3)
        $plan | Should -HaveCount 1
        $plan[0].Warning | Should -Match 'exceeds batch size'
    }

    It 'ignores permissions to mailboxes outside the scope' {
        $plan = @(New-MigrationBatchPlan -Mailboxes 'a', 'b' -Permissions @([pscustomobject]@{ Mailbox = 'a'; Trustee = 'zz' }) -MaxBatchSize 1)
        $plan | Should -HaveCount 2
    }
}

Describe 'Get-AutomappingAdvice' {
    It 'explains that group-based Full Access is not auto-mapped' {
        $p = @(
            [pscustomobject]@{ Mailbox = 'shared01'; Trustee = 'grp-team'; AccessRight = 'FullAccess'; GrantedViaGroup = $true }
            [pscustomobject]@{ Mailbox = 'shared01'; Trustee = 'user01'; AccessRight = 'FullAccess'; GrantedViaGroup = $false; AutoMapping = $true }
            [pscustomobject]@{ Mailbox = 'shared01'; Trustee = 'user02'; AccessRight = 'SendAs'; GrantedViaGroup = $false }
        )
        $r = @(Get-AutomappingAdvice -Permissions $p)
        $r | Should -HaveCount 2
        ($r | Where-Object Trustee -EQ 'grp-team').AutoMapped | Should -BeFalse
        ($r | Where-Object Trustee -EQ 'user01').AutoMapped | Should -BeTrue
    }

    It 'does not assume automapping for a direct grant when the source does not deliver it' {
        $p = @([pscustomobject]@{ Mailbox = 'shared02'; Trustee = 'user03'; AccessRight = 'FullAccess'; GrantedViaGroup = $false })
        $r = Get-AutomappingAdvice -Permissions $p
        $r.AutoMapped | Should -BeNullOrEmpty
        $r.Advice | Should -Match 'not delivered'
    }

    It 'reports a direct grant with automapping disabled as not mapped' {
        $p = @([pscustomobject]@{ Mailbox = 'shared02'; Trustee = 'user04'; AccessRight = 'FullAccess'; GrantedViaGroup = $false; AutoMapping = 'False' })
        (Get-AutomappingAdvice -Permissions $p).AutoMapped | Should -BeFalse
    }
}
