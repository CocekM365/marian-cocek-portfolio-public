BeforeAll {
    Get-Module SupportToolkit | Remove-Module -Force
    $script:module = Import-Module (Join-Path $PSScriptRoot '..' 'SupportToolkit.psm1') -Force -PassThru
}

AfterAll {
    $script:module | Remove-Module -Force
}

Describe 'Resolve-ExactDirectoryObject' {
    BeforeAll {
        $script:devices = @(
            [pscustomobject]@{ Id = 'dev-001'; Name = 'NB-EXAMPLE01'; SerialNumber = 'SN1000' }
            [pscustomobject]@{ Id = 'dev-002'; Name = 'NB-EXAMPLE02'; SerialNumber = 'SN2000' }
            [pscustomobject]@{ Id = 'dev-003'; Name = 'NB-EXAMPLE02'; SerialNumber = 'SN3000' }
        )
    }

    It 'finds a device by stable ID first' {
        $r = Resolve-ExactDirectoryObject -Candidates $devices -Key 'dev-001'
        $r.Status | Should -Be 'Found'
        $r.MatchedBy | Should -Be 'Id'
    }

    It 'returns Ambiguous for a duplicated name instead of the first hit' {
        $r = Resolve-ExactDirectoryObject -Candidates $devices -Key 'nb-example02'
        $r.Status | Should -Be 'Ambiguous'
        $r.Count | Should -Be 2
        $r.Object | Should -BeNullOrEmpty
    }

    It 'never matches a similar name' {
        (Resolve-ExactDirectoryObject -Candidates $devices -Key 'NB-EXAMPLE0').Status | Should -Be 'NotFound'
    }

    It 'falls back to the serial number when the name is unknown' {
        $r = Resolve-ExactDirectoryObject -Candidates $devices -Key 'SN3000'
        $r.Object.Id | Should -Be 'dev-003'
        $r.MatchedBy | Should -Be 'SerialNumber'
    }

    It 'rejects keys shorter than three characters' {
        (Resolve-ExactDirectoryObject -Candidates $devices -Key 'NB').MatchedBy | Should -Be 'TooShort'
    }
}

Describe 'Get-OperationOutcome' {
    It 'is SUCCESS only with execution and positive read-back' {
        Get-OperationOutcome -Executed $true -Confirmed $true | Should -Be 'SUCCESS'
    }
    It 'is UNKNOWN when the read-back is missing' {
        Get-OperationOutcome -Executed $true -Confirmed $null | Should -Be 'UNKNOWN'
    }
    It 'is UNKNOWN on timeout even if the call was sent' {
        Get-OperationOutcome -Executed $true -Confirmed $true -TimedOut | Should -Be 'UNKNOWN'
    }
    It 'is PARTIAL when some items failed' {
        Get-OperationOutcome -Executed $true -Confirmed $true -SucceededItems 3 -FailedItems 1 | Should -Be 'PARTIAL'
    }
    It 'is PARTIAL, never SUCCESS, when the run faulted after some items succeeded' {
        Get-OperationOutcome -Executed $true -Confirmed $true -SucceededItems 2 -Faulted | Should -Be 'PARTIAL'
    }
    It 'is CANCELLED when stopped before execution' {
        Get-OperationOutcome -Executed $false -Cancelled | Should -Be 'CANCELLED'
    }
}

Describe 'Invoke-VerifiedChange' {
    It 'does not write when the object changed after the preview' {
        $script:applied = $false
        $r = Invoke-VerifiedChange -Target 'user01' -Preview @{ Enabled = 'True' } `
            -ReadCurrent { [pscustomobject]@{ Enabled = 'False' } } `
            -Apply { $script:applied = $true } -Verify { $true } -Confirm:$false
        $r.Result | Should -Be 'CANCELLED'
        $script:applied | Should -BeFalse
    }

    It 'reports UNKNOWN when the change is not visible yet' {
        $r = Invoke-VerifiedChange -Target 'user01' -Preview @{ Enabled = 'True' } `
            -ReadCurrent { [pscustomobject]@{ Enabled = 'True' } } `
            -Apply { 'ok' } -Verify { $false } -Confirm:$false
        $r.Result | Should -Be 'UNKNOWN'
    }

    It 'reports FAILURE when the write throws' {
        $r = Invoke-VerifiedChange -Target 'user01' -Preview @{} -ReadCurrent { $null } `
            -Apply { throw 'Forbidden' } -Verify { $true } -Confirm:$false
        $r.Result | Should -Be 'FAILURE'
        $r.Reason | Should -Match 'Forbidden'
    }

    It 'reports FAILURE when the write only raises a non-terminating error' {
        $script:verified = $false
        $r = Invoke-VerifiedChange -Target 'user01' -Preview @{} -ReadCurrent { $null } `
            -Apply { Write-Error 'Partial write rejected' } -Verify { $script:verified = $true; $true } -Confirm:$false
        $r.Result | Should -Be 'FAILURE'
        $r.Reason | Should -Match 'rejected'
        $script:verified | Should -BeFalse
    }

    It 'reports SUCCESS after a positive read-back' {
        $r = Invoke-VerifiedChange -Target 'user01' -Preview @{} -ReadCurrent { $null } `
            -Apply { 'ok' } -Verify { $true } -Confirm:$false
        $r.Result | Should -Be 'SUCCESS'
    }

    It 'writes nothing with -WhatIf' {
        $script:applied = $false
        $r = Invoke-VerifiedChange -Target 'user01' -Preview @{} -ReadCurrent { $null } `
            -Apply { $script:applied = $true } -Verify { $true } -WhatIf
        $r.Result | Should -Be 'CANCELLED'
        $script:applied | Should -BeFalse
    }
}

Describe 'Background work lifecycle (real runspace)' {
    It 'returns Ok with data' {
        $w = Start-SupportWork -ScriptBlock { param($Value) $Value * 2 } -Arguments @{ Value = 21 }
        $r = Receive-SupportWork -Work $w
        $r.Kind | Should -Be 'Ok'
        $r.Data | Should -Be 42
        $w.State | Should -Be 'Closed'
        $w.EndInvokes | Should -Be 1
    }

    It 'releases the runspace when the start fails' {
        $before = @(Get-Runspace).Count
        { Start-SupportWork -ScriptBlock { 1 } -Arguments @{ '' = 1 } } | Should -Throw
        @(Get-Runspace).Count | Should -Be $before
    }

    It 'classifies a real runtime error as Failed' {
        $w = Start-SupportWork -ScriptBlock { throw 'Graph returned 500' }
        $r = Receive-SupportWork -Work $w
        $r.Kind | Should -Be 'Failed'
        $r.Error | Should -Match '500'
    }

    It 'stops a running job and calls EndInvoke exactly once' {
        $w = Start-SupportWork -ScriptBlock { Start-Sleep -Seconds 30; 'late' }
        Start-Sleep -Milliseconds 300
        $r = Receive-SupportWork -Work $w -Stop
        $r.Kind | Should -Be 'Stopped'
        $w.EndInvokes | Should -Be 1
        (Receive-SupportWork -Work $w).Kind | Should -Be 'Empty'
        $w.EndInvokes | Should -Be 1
    }
}
