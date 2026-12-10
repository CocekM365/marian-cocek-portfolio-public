BeforeAll {
    Get-Module M365ReadOnlyAudit | Remove-Module -Force
    $script:modulePath = Join-Path $PSScriptRoot '..' 'M365ReadOnlyAudit.psm1'
    $script:module = Import-Module $script:modulePath -Force -PassThru
    $script:key = 'MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAlab'
}

AfterAll { $script:module | Remove-Module -Force }

Describe 'Test-SpfRecord' {
    It 'accepts a strict record' { (Test-SpfRecord -Record 'v=spf1 include:spf.protection.outlook.com -all').Status | Should -Be 'OK' }
    It 'flags a missing record as High' { (Test-SpfRecord -Record $null).Severity | Should -Be 'High' }
    It 'flags +all' { (Test-SpfRecord -Record 'v=spf1 +all').Detail | Should -Match '\+all' }
    It 'flags more than 10 lookups' {
        $rec = 'v=spf1 ' + ((1..11 | ForEach-Object { "include:s$_.example.com" }) -join ' ') + ' -all'
        (Test-SpfRecord -Record $rec).Detail | Should -Match '11 DNS lookups'
    }
    It 'counts a, mx and ptr with CIDR suffix or qualifier, but not ip4 or all' {
        $rec = 'v=spf1 a/24 mx/24 ~a:mail.contoso.com/28 ?mx ptr ip4:192.0.2.0/24 include:spf.protection.outlook.com -all'
        (Test-SpfRecord -Record $rec).Detail | Should -Match '^6 DNS lookups'
    }
    It 'says when nested includes were not followed' {
        (Test-SpfRecord -Record 'v=spf1 include:spf.protection.outlook.com -all').Detail | Should -Match 'nested includes not followed'
    }
    It 'follows include and redirect recursively with a resolver' {
        $resolver = {
            param($Name)
            switch ($Name) {
                'spf.example.com' { 'v=spf1 include:a.example.com include:b.example.com -all' }
                'a.example.com' { 'v=spf1 ' + ((1..5 | ForEach-Object { "include:a$_.example.com" }) -join ' ') + ' -all' }
                'b.example.com' { 'v=spf1 mx a ptr exists:%{i}.example.com -all' }
                default { 'v=spf1 -all' }
            }
        }
        $r = Test-SpfRecord -Record 'v=spf1 include:spf.example.com -all' -ResolveTxt $resolver
        $r.Status | Should -Be 'Finding'
        $r.Detail | Should -Match '^12 DNS lookups in total'
    }
    It 'is NotCheckable, not OK, when a nested include cannot be resolved' {
        $r = Test-SpfRecord -Record 'v=spf1 include:gone.example.com -all' -ResolveTxt { param($Name) throw "NXDOMAIN $Name" }
        $r.Status | Should -Be 'NotCheckable'
        $r.Detail | Should -Match 'gone\.example\.com'
    }
    It 'survives an include loop' {
        $resolver = { param($Name) if ($Name -eq 'loop.example.com') { 'v=spf1 include:loop.example.com -all' } }
        (Test-SpfRecord -Record 'v=spf1 include:loop.example.com -all' -ResolveTxt $resolver).Status | Should -Be 'OK'
    }
}

Describe 'Test-DmarcRecord' {
    It 'is OK only with reject and reports' { (Test-DmarcRecord -Record 'v=DMARC1; p=reject; rua=mailto:dmarc@contoso.com').Status | Should -Be 'OK' }
    It 'rates p=none as monitoring only' { (Test-DmarcRecord -Record 'v=DMARC1; p=none').Severity | Should -Be 'Medium' }
    It 'flags reject without reports' { (Test-DmarcRecord -Record 'v=DMARC1; p=reject').Detail | Should -Match 'without rua' }
    It 'rates reject without reports as Low, because the policy is enforced' { (Test-DmarcRecord -Record 'v=DMARC1; p=reject').Severity | Should -Be 'Low' }
    It 'does not accept a rua value without a mailto: URI as reports' {
        (Test-DmarcRecord -Record 'v=DMARC1; p=reject; rua=dmarc@contoso.com').Status | Should -Be 'Finding'
    }
}

Describe 'Test-MailDomainAuthentication' {
    It 'reports DKIM configuration OK but DNS as finding when the key is not published' {
        $resolver = {
            param($Name)
            switch -Wildcard ($Name) {
                'contoso.com' { 'v=spf1 include:spf.protection.outlook.com -all' }
                '_dmarc.contoso.com' { 'v=DMARC1; p=reject; rua=mailto:dmarc@contoso.com' }
                default { @() }
            }
        }
        $r = @(Test-MailDomainAuthentication -Domain 'contoso.com' -ResolveTxt $resolver -DkimConfig ([pscustomobject]@{ Enabled = $true }))
        ($r | Where-Object Check -EQ 'DKIM configuration').Status | Should -Be 'OK'
        ($r | Where-Object Check -EQ 'DKIM DNS').Status | Should -Be 'Finding'
    }

    It 'never reports OK when the DNS lookup fails' {
        $resolver = { param($Name) throw "SERVFAIL $Name" }
        $r = @(Test-MailDomainAuthentication -Domain 'contoso.com' -ResolveTxt $resolver -DkimConfig $null)
        $r.Status | Should -Not -Contain 'OK'
        @($r | Where-Object Status -EQ 'NotCheckable') | Should -HaveCount 4
    }

    It 'flags several SPF records as High instead of rating the first one' {
        $resolver = {
            param($Name)
            switch ($Name) {
                'contoso.com' { 'v=spf1 include:spf.protection.outlook.com -all'; 'v=spf1 mx -all' }
                default { @() }
            }
        }
        $spf = @(Test-MailDomainAuthentication -Domain 'contoso.com' -ResolveTxt $resolver -DkimConfig $null) | Where-Object Check -EQ 'SPF'
        $spf.Severity | Should -Be 'High'
        $spf.Detail | Should -Match '2 SPF records'
    }

    It 'checks the Exchange Online selector CNAME and reads the key at its target' {
        $script:asked = @()
        $txtResolver = {
            param($Name)
            $script:asked += $Name
            if ($Name -like 'selector1-contoso-com._domainkey.contoso.onmicrosoft.com') { "v=DKIM1; k=rsa; p=$script:key" } else { @() }
        }
        $cname = {
            param($Name)
            if ($Name -eq 'selector1._domainkey.contoso.com') { 'selector1-contoso-com._domainkey.contoso.onmicrosoft.com.' }
        }
        $r = @(Test-MailDomainAuthentication -Domain 'contoso.com' -ResolveTxt $txtResolver -ResolveCname $cname -DkimConfig ([pscustomobject]@{ Enabled = $true }))
        $dkim = $r | Where-Object Check -EQ 'DKIM DNS'
        $dkim.Status | Should -Be 'OK'
        $dkim.Detail | Should -Match 'via CNAME'
        $script:asked | Should -Contain 'selector1-contoso-com._domainkey.contoso.onmicrosoft.com'
    }

    It 'reports DKIM DNS OK when a selector carries a key' {
        $resolver = {
            param($Name)
            if ($Name -like 'selector1._domainkey.*') { "v=DKIM1; k=rsa; p=$script:key" } else { @() }
        }
        $r = @(Test-MailDomainAuthentication -Domain 'contoso.com' -ResolveTxt $resolver -DkimConfig ([pscustomobject]@{ Enabled = $true }))
        ($r | Where-Object Check -EQ 'DKIM DNS').Status | Should -Be 'OK'
    }
}

Describe 'Test-ConditionalAccessBaseline' {
    BeforeAll {
        $script:policies = @(
            [pscustomobject]@{ state = 'enabled'; conditions = [pscustomobject]@{ clientAppTypes = @('exchangeActiveSync', 'other'); users = [pscustomobject]@{ includeUsers = @('All'); excludeUsers = @('bg-1') } }; grantControls = [pscustomobject]@{ builtInControls = @('block'); authenticationStrength = $null } }
            [pscustomobject]@{ state = 'enabledForReportingButNotEnforced'; conditions = [pscustomobject]@{ clientAppTypes = @('all'); users = [pscustomobject]@{ includeUsers = @('All'); excludeUsers = @() } }; grantControls = [pscustomobject]@{ builtInControls = @('mfa'); authenticationStrength = $null } }
        )
    }

    It 'does not count a report-only MFA policy as enforced' {
        $r = @(Test-ConditionalAccessBaseline -Policies $policies -BreakGlassIds 'bg-1')
        ($r | Where-Object Check -EQ 'MFA for all users').Status | Should -Be 'Finding'
        ($r | Where-Object Check -EQ 'Block legacy authentication').Status | Should -Be 'OK'
        ($r | Where-Object Check -EQ 'Report-only policies').Detail | Should -Match '1 in report-only'
    }

    It 'flags an enforced policy that does not exclude the emergency account' {
        $r = @(Test-ConditionalAccessBaseline -Policies $policies -BreakGlassIds 'bg-1', 'bg-2')
        ($r | Where-Object Check -EQ 'Emergency access excluded').Status | Should -Be 'Finding'
    }

    It 'does not rate an MFA policy with extra user exclusions as MFA for all users' {
        $p = @([pscustomobject]@{ state = 'enabled'; conditions = [pscustomobject]@{ applications = [pscustomobject]@{ includeApplications = @('All') }; users = [pscustomobject]@{ includeUsers = @('All'); excludeUsers = @('bg-1', 'user-17') } }; grantControls = [pscustomobject]@{ builtInControls = @('mfa') } })
        $mfa = @(Test-ConditionalAccessBaseline -Policies $p -BreakGlassIds 'bg-1') | Where-Object Check -EQ 'MFA for all users'
        $mfa.Status | Should -Be 'Finding'
        $mfa.Severity | Should -Be 'Medium'
    }

    It 'rates MFA for all users OK when only the emergency accounts are excluded' {
        $p = @([pscustomobject]@{ state = 'enabled'; conditions = [pscustomobject]@{ applications = [pscustomobject]@{ includeApplications = @('All') }; users = [pscustomobject]@{ includeUsers = @('All'); excludeUsers = @('bg-1') } }; grantControls = [pscustomobject]@{ builtInControls = @('mfa') } })
        (@(Test-ConditionalAccessBaseline -Policies $p -BreakGlassIds 'bg-1') | Where-Object Check -EQ 'MFA for all users').Status | Should -Be 'OK'
    }

    It 'reads policies with missing optional fields under StrictMode' {
        $p = @(@{ state = 'enabled'; conditions = @{ users = @{ includeUsers = @('All') } } }, [pscustomobject]@{ displayName = 'no state' })
        $r = @(Test-ConditionalAccessBaseline -Policies $p -BreakGlassIds 'bg-1')
        ($r | Where-Object Check -EQ 'Policy data').Status | Should -Be 'NotCheckable'
        ($r | Where-Object Check -EQ 'Emergency access excluded').Status | Should -Be 'Finding'
    }

    It 'is NotCheckable, not OK, for emergency access when no policy is enforced' {
        $r = @(Test-ConditionalAccessBaseline -Policies @() -BreakGlassIds 'bg-1')
        ($r | Where-Object Check -EQ 'Emergency access excluded').Status | Should -Be 'NotCheckable'
    }

    It 'ignores policies that do not apply to the emergency account' {
        $p = @([pscustomobject]@{ state = 'enabled'; conditions = [pscustomobject]@{ users = [pscustomobject]@{ includeUsers = @('user-17'); excludeUsers = @() } }; grantControls = [pscustomobject]@{ builtInControls = @('mfa') } })
        (@(Test-ConditionalAccessBaseline -Policies $p -BreakGlassIds 'bg-1') | Where-Object Check -EQ 'Emergency access excluded').Status | Should -Be 'OK'
    }

    It 'says NotCheckable when no emergency accounts are given' {
        $r = @(Test-ConditionalAccessBaseline -Policies $policies)
        ($r | Where-Object Check -EQ 'Emergency access excluded').Status | Should -Be 'NotCheckable'
    }
}

Describe 'Get-AuditRunSummary' {
    It 'keeps run status Completed even when checks are NotCheckable' {
        $f = @(
            New-AuditFinding -Area 'Mail' -Check 'SPF' -Status 'OK'
            New-AuditFinding -Area 'Mail' -Check 'DKIM DNS' -Status 'NotCheckable'
            New-AuditFinding -Area 'Identity' -Check 'MFA' -Status 'Finding' -Severity 'High'
        )
        $s = Get-AuditRunSummary -Findings $f
        $s.RunStatus | Should -Be 'Completed'
        $s.NotCheckable | Should -Be 1
        $s.HighFindings | Should -Be 1
    }
}

Describe 'Read-only guarantee (supplementary source check)' {
    It 'contains no writing cmdlet or request' {
        $tokens = $null; $errors = $null
        $ast = [System.Management.Automation.Language.Parser]::ParseFile($script:modulePath, [ref]$tokens, [ref]$errors)
        $names = $ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.CommandAst] }, $true) | ForEach-Object { $_.GetCommandName() }
        @($names | Where-Object { $_ -match '^(New|Set|Update|Remove|Add|Enable|Disable)-(Mg|Mailbox|Transport|DkimSigning|Org)' }) | Should -HaveCount 0
        @($names | Where-Object { $_ -eq 'Invoke-MgGraphRequest' }) | Should -HaveCount 0
    }
}

Describe 'Sample audit with neutral test data' {
    It 'produces OK, Finding and NotCheckable results in one report' {
        $path = Join-Path ([IO.Path]::GetTempPath()) ('sample-audit-' + [guid]::NewGuid().ToString('N') + '.md')
        try {
            & pwsh -NoProfile -File (Join-Path $PSScriptRoot '..' 'examples' 'Invoke-SampleAudit.ps1') -OutputPath $path
            $LASTEXITCODE | Should -Be 0
            $text = Get-Content -LiteralPath $path -Raw
            $text | Should -Match '\| OK \|'
            $text | Should -Match '\| Finding \|'
            $text | Should -Match '\| NotCheckable \|'
            $text | Should -Match 'Laufstatus: Completed'
        }
        finally { Remove-Item -LiteralPath $path -Force -ErrorAction SilentlyContinue }
    }
}
