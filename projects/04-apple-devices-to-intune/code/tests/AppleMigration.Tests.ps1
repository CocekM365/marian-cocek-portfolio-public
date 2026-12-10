BeforeAll {
    Get-Module AppleMigration | Remove-Module -Force
    $script:module = Import-Module (Join-Path $PSScriptRoot '..' 'AppleMigration.psm1') -Force -PassThru
}

AfterAll { $script:module | Remove-Module -Force }

Describe 'Get-MigrationAcceptance' {
    It 'accepts only when every stage including SSO passed' {
        $d = [pscustomobject]@{ Device = 'IPAD-TEST01'; AbmAssigned = 'Pass'; IntuneEnrolled = 'Pass'; ProfileApplied = 'Pass'; AppsInstalled = 'Pass'; Compliant = 'Pass'; SsoVerified = 'Pass' }
        (Get-MigrationAcceptance -Device $d).Accepted | Should -BeTrue
    }

    It 'does not accept installed apps as a migration when SSO failed' {
        $d = [pscustomobject]@{ Device = 'IPHONE-TEST02'; AbmAssigned = 'Pass'; IntuneEnrolled = 'Pass'; ProfileApplied = 'Pass'; AppsInstalled = 'Pass'; Compliant = 'Pass'; SsoVerified = 'Fail' }
        $r = Get-MigrationAcceptance -Device $d
        $r.Result | Should -Be 'Failed'
        $r.FirstOpenStage | Should -Be 'SsoVerified'
    }

    It 'treats a missing stage as Incomplete, not as Pass' {
        $d = [pscustomobject]@{ Device = 'IPHONE-TEST03'; AbmAssigned = 'Pass'; IntuneEnrolled = 'Pass' }
        $r = Get-MigrationAcceptance -Device $d
        $r.Result | Should -Be 'Incomplete'
        $r.FirstOpenStage | Should -Be 'ProfileApplied'
    }

    It 'names the first non-Pass stage in process order, even when a later stage failed' {
        $d = [pscustomobject]@{ Device = 'IPAD-TEST04'; AbmAssigned = 'Pass'; IntuneEnrolled = 'Pass'; ProfileApplied = 'Pass'; AppsInstalled = 'Pass'; SsoVerified = 'Fail' }
        $r = Get-MigrationAcceptance -Device $d
        $r.Result | Should -Be 'Failed'
        $r.FirstOpenStage | Should -Be 'Compliant'
    }

    It 'accepts stage values with surrounding spaces and rows without a Device column' {
        $d = [pscustomobject]@{ AbmAssigned = ' Pass '; IntuneEnrolled = 'pass'; ProfileApplied = 'Pass'; AppsInstalled = 'Pass'; Compliant = 'Pass'; SsoVerified = "Pass`t" }
        $r = Get-MigrationAcceptance -Device $d
        $r.Accepted | Should -BeTrue
        $r.Device | Should -BeNullOrEmpty
    }

    It 'works on the pipeline' {
        $rows = @(
            [pscustomobject]@{ Device = 'A'; AbmAssigned = 'Pass' }
            [pscustomobject]@{ Device = 'B'; AbmAssigned = 'Fail' }
        )
        ($rows | Get-MigrationAcceptance).Result | Should -Be @('Incomplete', 'Failed')
    }
}

Describe 'Invoke-AdeTokenSync' {
    BeforeAll {
        $script:old = '2026-10-01T08:00:00Z'
        $script:new = '2026-10-02T08:00:00Z'
    }

    It 'reports SyncObserved only when the read-back shows a newer sync' {
        $script:calls = @()
        $req = {
            param($Method, $Uri)
            $script:calls += "$Method $Uri"
            if ($Method -eq 'GET' -and $Uri -match 'depOnboardingSettings$') {
                return @{ value = @(@{ id = 'tok-1'; tokenName = 'SampleToken'; lastSyncTriggeredDateTime = $script:old }) }
            }
            if ($Method -eq 'GET') { return @{ id = 'tok-1'; lastSyncTriggeredDateTime = $script:new } }
        }
        $r = Invoke-AdeTokenSync -TokenName 'sampletoken' -Request $req -ReadBackDelaySeconds 0 -Confirm:$false
        $r.Result | Should -Be 'SyncObserved'
        ($script:calls -match '^POST .*syncWithAppleDeviceEnrollmentProgram$') | Should -HaveCount 1
    }

    It 'reports Requested (not success) when no newer sync is visible' {
        $req = {
            param($Method, $Uri)
            if ($Method -eq 'GET' -and $Uri -match 'depOnboardingSettings$') {
                return @{ value = @(@{ id = 'tok-1'; tokenName = 'SampleToken'; lastSyncTriggeredDateTime = $script:old }) }
            }
            if ($Method -eq 'GET') { return @{ id = 'tok-1'; lastSyncTriggeredDateTime = $script:old } }
        }
        (Invoke-AdeTokenSync -TokenName 'SampleToken' -Request $req -ReadBackDelaySeconds 0 -Confirm:$false).Result | Should -Be 'Requested'
    }

    It 'carries the HTTP status in a structured field on failure' {
        $req = {
            param($Method)
            if ($Method -eq 'GET') { return @{ value = @(@{ id = 'tok-1'; tokenName = 'SampleToken' }) } }
            $ex = [System.InvalidOperationException]::new('Request failed')
            $ex.Data['HttpStatus'] = 429
            throw $ex
        }
        $r = Invoke-AdeTokenSync -TokenName 'SampleToken' -Request $req -ReadBackDelaySeconds 0 -Confirm:$false
        $r.Result | Should -Be 'Failed'
        $r.HttpStatus | Should -Be 429
    }

    It 'returns Failed with the HTTP status when the token list cannot be read' {
        $req = {
            param($Method, $Uri)
            $null = $Method, $Uri
            $ex = [System.Exception]::new('Forbidden')
            $ex.Data['HttpStatus'] = 403
            throw $ex
        }
        $r = Invoke-AdeTokenSync -TokenName 'SampleToken' -Request $req -ReadBackDelaySeconds 0 -Confirm:$false
        $r.Result | Should -Be 'Failed'
        $r.HttpStatus | Should -Be 403
    }

    It 'reports Requested when the read-back GET fails after an accepted request' {
        $req = {
            param($Method, $Uri)
            if ($Method -eq 'GET' -and $Uri -match 'depOnboardingSettings$') {
                return @{ value = @(@{ id = 'tok-1'; tokenName = 'SampleToken'; lastSyncTriggeredDateTime = $script:old }) }
            }
            if ($Method -eq 'GET') { throw 'Service unavailable' }
        }
        $r = Invoke-AdeTokenSync -TokenName 'SampleToken' -Request $req -ReadBackAttempts 2 -ReadBackDelaySeconds 0 -Confirm:$false
        $r.Result | Should -Be 'Requested'
        $r.Message | Should -Match 'read-back failed'
    }

    It 'does not throw on an unparseable timestamp and reports Requested' {
        $req = {
            param($Method, $Uri)
            if ($Method -eq 'GET' -and $Uri -match 'depOnboardingSettings$') {
                return @{ value = @(@{ id = 'tok-1'; tokenName = 'SampleToken'; lastSyncTriggeredDateTime = 'not-a-date' }) }
            }
            if ($Method -eq 'GET') { return @{ id = 'tok-1'; lastSyncTriggeredDateTime = 'still-not-a-date' } }
        }
        $r = Invoke-AdeTokenSync -TokenName 'SampleToken' -Request $req -ReadBackAttempts 1 -ReadBackDelaySeconds 0 -Confirm:$false
        $r.Result | Should -Be 'Requested'
    }

    It 'returns Ambiguous for duplicated token names and sends nothing' {
        $script:posted = $false
        $req = {
            param($Method)
            if ($Method -eq 'POST') { $script:posted = $true }
            @{ value = @(@{ id = 'a'; tokenName = 'SampleToken' }, @{ id = 'b'; tokenName = 'SampleToken' }) }
        }
        (Invoke-AdeTokenSync -TokenName 'SampleToken' -Request $req -Confirm:$false).Result | Should -Be 'Ambiguous'
        $script:posted | Should -BeFalse
    }

    It 'sends nothing with -WhatIf' {
        $script:posted = $false
        $req = {
            param($Method)
            if ($Method -eq 'POST') { $script:posted = $true }
            @{ value = @(@{ id = 'a'; tokenName = 'SampleToken' }) }
        }
        (Invoke-AdeTokenSync -TokenName 'SampleToken' -Request $req -WhatIf).Result | Should -Be 'Cancelled'
        $script:posted | Should -BeFalse
    }
}
