BeforeAll {
    Get-Module HelloCloudTrust | Remove-Module -Force
    $script:module = Import-Module (Join-Path $PSScriptRoot '..' 'HelloCloudTrust.psm1') -Force -PassThru

    $script:sample = @'
+----------------------------------------------------------------------+
| Device State                                                         |
+----------------------------------------------------------------------+

             AzureAdJoined : YES
          EnterpriseJoined : NO
              DomainJoined : YES
                DomainName : CONTOSO

+----------------------------------------------------------------------+
| User State                                                           |
+----------------------------------------------------------------------+

                    NgcSet : YES

+----------------------------------------------------------------------+
| SSO State                                                            |
+----------------------------------------------------------------------+

                AzureAdPrt : YES
                 OnPremTgt : YES
                  CloudTgt : YES
'@
    function global:New-SampleState {
        param($DomainJoined = $true, $AzureAdJoined = $true, $NgcSet = $true, $AzureAdPrt = $true, $OnPremTgt = $true, $CloudTgt = $true)
        [pscustomobject]@{ DomainJoined = $DomainJoined; AzureAdJoined = $AzureAdJoined; NgcSet = $NgcSet; AzureAdPrt = $AzureAdPrt; OnPremTgt = $OnPremTgt; CloudTgt = $CloudTgt }
    }
}

AfterAll {
    Remove-Item function:global:New-SampleState -ErrorAction SilentlyContinue
    $script:module | Remove-Module -Force
}

Describe 'ConvertFrom-DsregStatus' {
    It 'reads the fields from the text of dsregcmd' {
        $s = ConvertFrom-DsregStatus -Text $sample
        $s.DomainJoined | Should -BeTrue
        $s.AzureAdJoined | Should -BeTrue
        $s.NgcSet | Should -BeTrue
        $s.CloudTgt | Should -BeTrue
    }

    It 'keeps a missing line at null and not at false' {
        $s = ConvertFrom-DsregStatus -Text ($sample -replace '(?m)^\s*CloudTgt.*$', '')
        $null -eq $s.CloudTgt | Should -BeTrue
        $s.OnPremTgt | Should -BeTrue
    }

    It 'handles empty text without an error' {
        $s = ConvertFrom-DsregStatus -Text ''
        $null -eq $s.DomainJoined | Should -BeTrue
    }

    It 'reads NO as false' {
        (ConvertFrom-DsregStatus -Text ($sample -replace 'NgcSet : YES', 'NgcSet : NO')).NgcSet | Should -BeFalse
    }
}

Describe 'Get-JoinType' {
    It 'names the join types' {
        Get-JoinType -State (New-SampleState) | Should -Be 'Hybrid'
        Get-JoinType -State (New-SampleState -DomainJoined $false) | Should -Be 'CloudOnly'
        Get-JoinType -State (New-SampleState -AzureAdJoined $false) | Should -Be 'OnPremOnly'
        Get-JoinType -State (New-SampleState -DomainJoined $null) | Should -Be 'Unknown'
    }
}

Describe 'Test-DeviceCloudTrust' {
    It 'passes a complete hybrid device' {
        $r = @(Test-DeviceCloudTrust -Device 'PC-EXAMPLE01' -State (New-SampleState))
        @($r | Where-Object Status -NE 'OK') | Should -HaveCount 0
    }

    It 'flags a cloud only device and a missing Hello container' {
        $r = @(Test-DeviceCloudTrust -Device 'PC-EXAMPLE02' -State (New-SampleState -DomainJoined $false -NgcSet $false))
        ($r | Where-Object Check -EQ 'Join type').Status | Should -Be 'Finding'
        ($r | Where-Object Check -EQ 'Hello provisioned').Status | Should -Be 'Finding'
    }

    It 'treats a missing on-premises ticket as not checkable while the network position is unknown' {
        $r = @(Test-DeviceCloudTrust -Device 'PC-EXAMPLE03' -State (New-SampleState -OnPremTgt $false))
        ($r | Where-Object Check -EQ 'Kerberos tickets').Status | Should -Be 'NotCheckable'
    }

    It 'makes it a finding on the corporate network and expected off it' {
        $on = @(Test-DeviceCloudTrust -Device 'PC-EXAMPLE03' -State (New-SampleState -OnPremTgt $false) -OnNetwork $true)
        $off = @(Test-DeviceCloudTrust -Device 'PC-EXAMPLE03' -State (New-SampleState -OnPremTgt $false) -OnNetwork $false)
        ($on | Where-Object Check -EQ 'Kerberos tickets').Status | Should -Be 'Finding'
        ($off | Where-Object Check -EQ 'Kerberos tickets').Status | Should -Be 'NotCheckable'
    }

    It 'flags a missing cloud ticket whatever the network position is' {
        $r = @(Test-DeviceCloudTrust -Device 'PC-EXAMPLE04' -State (New-SampleState -CloudTgt $false -OnPremTgt $false) -OnNetwork $false)
        ($r | Where-Object Check -EQ 'Kerberos tickets').Status | Should -Be 'Finding'
    }

    It 'reports unknown fields as not checkable and never as OK' {
        $r = @(Test-DeviceCloudTrust -Device 'PC-EXAMPLE05' -State (New-SampleState -NgcSet $null -AzureAdPrt $null))
        ($r | Where-Object Check -EQ 'Hello provisioned').Status | Should -Be 'NotCheckable'
        ($r | Where-Object Check -EQ 'Primary refresh token').Status | Should -Be 'NotCheckable'
    }
}

Describe 'Test-CloudTrustTenant' {
    It 'separates ok, finding and not collected' {
        $facts = [pscustomobject]@{ KerberosServerObjectPresent = $true; DomainControllersSupported = $false; CloudTrustPolicyEnabled = $null }
        $r = @(Test-CloudTrustTenant -Facts $facts)
        ($r | Where-Object Check -Match 'Kerberos server').Status | Should -Be 'OK'
        ($r | Where-Object Check -Match 'Domain controllers').Status | Should -Be 'Finding'
        ($r | Where-Object Check -Match 'cloud trust').Status | Should -Be 'NotCheckable'
        ($r | Where-Object Check -Match 'enabled by policy').Status | Should -Be 'NotCheckable'
    }
}

Describe 'Get-HelloRolloutSummary' {
    It 'counts ready devices, devices with findings and devices that could not be checked' {
        $f = @(
            Test-DeviceCloudTrust -Device 'A' -State (New-SampleState)
            Test-DeviceCloudTrust -Device 'B' -State (New-SampleState -NgcSet $false)
            Test-DeviceCloudTrust -Device 'C' -State (New-SampleState -OnPremTgt $false)
        )
        $s = Get-HelloRolloutSummary -Findings $f
        $s.Devices | Should -Be 3
        $s.Ready | Should -Be 1
        $s.WithFindings | Should -Be 1
        $s.NotCheckable | Should -Be 1
    }

    It 'ignores tenant findings in the device count' {
        $s = Get-HelloRolloutSummary -Findings @(Test-CloudTrustTenant -Facts ([pscustomobject]@{}))
        $s.Devices | Should -Be 0
    }
}
