BeforeAll {
    Get-Module WdacAudit | Remove-Module -Force
    $script:module = Import-Module (Join-Path $PSScriptRoot '..' 'WdacAudit.psm1') -Force -PassThru

    function global:New-SampleEventXml {
        param(
            [int]$Id, [string]$Device = 'PC-EXAMPLE01', [string]$Activity = 'act-0001',
            [hashtable]$Data = @{}, [string]$Time = '2026-11-20T08:15:00.000Z'
        )
        $items = ($Data.GetEnumerator() | ForEach-Object { "<Data Name=""$($_.Key)"">$($_.Value)</Data>" }) -join ''
        "<Event xmlns=""http://schemas.microsoft.com/win/2004/08/events/event""><System><EventID>$Id</EventID><TimeCreated SystemTime=""$Time""/><Correlation ActivityID=""{$Activity}""/><Computer>$Device</Computer></System><EventData>$items</EventData></Event>"
    }
}

AfterAll {
    Remove-Item function:global:New-SampleEventXml -ErrorAction SilentlyContinue
    $script:module | Remove-Module -Force
}

Describe 'ConvertFrom-CodeIntegrityEvent' {
    It 'reads a 3076 audit event and keeps audit and enforced apart' {
        $e = New-SampleEventXml -Id 3076 -Data @{ 'File Name' = '\Device\HarddiskVolume3\Sample\tool.exe'; 'PolicyName' = 'SamplePolicy'; 'ProductName' = 'Sample Tool'; 'SHA256 Hash' = 'AA11' } | ConvertFrom-CodeIntegrityEvent
        $e.Kind | Should -Be 'Block'
        $e.Mode | Should -Be 'Audit'
        $e.Device | Should -Be 'PC-EXAMPLE01'
        $e.Time.Kind | Should -Be 'Utc'
        (New-SampleEventXml -Id 3077 | ConvertFrom-CodeIntegrityEvent).Mode | Should -Be 'Enforced'
    }

    It 'leaves a missing field at null instead of an empty string' {
        $e = New-SampleEventXml -Id 3076 -Data @{ 'File Name' = 'a.dll' } | ConvertFrom-CodeIntegrityEvent
        $e.ProductName | Should -BeNullOrEmpty
        $null -eq $e.ProductName | Should -BeTrue
        $null -eq $e.UserWriteable | Should -BeTrue
    }

    It 'reads the user-writable flag as a boolean' {
        (New-SampleEventXml -Id 3076 -Data @{ UserWriteable = '1' } | ConvertFrom-CodeIntegrityEvent).UserWriteable | Should -BeTrue
        (New-SampleEventXml -Id 3076 -Data @{ UserWriteable = '0' } | ConvertFrom-CodeIntegrityEvent).UserWriteable | Should -BeFalse
    }

    It 'returns nothing for an event id it does not handle' {
        @(New-SampleEventXml -Id 3099 | ConvertFrom-CodeIntegrityEvent) | Should -HaveCount 0
    }

    It 'reads the signer fields of a 3089 event' {
        $e = New-SampleEventXml -Id 3089 -Data @{ PublisherName = 'Contoso Software' } | ConvertFrom-CodeIntegrityEvent
        $e.Kind | Should -Be 'Signature'
        $e.Publisher | Should -Be 'Contoso Software'
    }
}

Describe 'Join-SignerInfo and Group-AuditSoftware' {
    BeforeAll {
        $a1 = 'act-0001'
        $a2 = 'act-0002'
        $script:events = @(
            New-SampleEventXml -Id 3076 -Activity $a1 -Data @{ 'File Name' = 'a.exe'; ProductName = 'Sample Tool' } | ConvertFrom-CodeIntegrityEvent
            New-SampleEventXml -Id 3089 -Activity $a1 -Data @{ PublisherName = 'Contoso Software' } | ConvertFrom-CodeIntegrityEvent
            New-SampleEventXml -Id 3076 -Activity $a2 -Device 'PC-EXAMPLE02' -Data @{ 'File Name' = 'b.dll'; ProductName = 'Sample Tool' } | ConvertFrom-CodeIntegrityEvent
            New-SampleEventXml -Id 3077 -Activity 'act-0003' -Device 'PC-EXAMPLE02' -Data @{ 'File Name' = 'c.exe' } | ConvertFrom-CodeIntegrityEvent
        )
        $script:joined = @(Join-SignerInfo -Events $events)
    }

    It 'joins the publisher by activity id and drops the signature rows' {
        $joined | Should -HaveCount 3
        ($joined | Where-Object File -EQ 'a.exe').Publisher | Should -Be 'Contoso Software'
    }

    It 'does not join a signature across devices' {
        ($joined | Where-Object File -EQ 'b.dll').Publisher | Should -BeNullOrEmpty
    }

    It 'keeps an unsigned file visible in the group Unknown' {
        $g = @(Group-AuditSoftware -Events $joined)
        ($g | Where-Object Software -EQ 'Unknown').Events | Should -Be 2
        ($g | Where-Object Software -EQ 'Contoso Software|Sample Tool').Devices | Should -Be 1
    }

    It 'counts enforced blocks separately from audit events' {
        $g = @(Group-AuditSoftware -Events $joined)
        ($g | Where-Object Software -EQ 'Unknown').Blocked | Should -Be 1
    }
}

Describe 'Get-AllowRuleSuggestion' {
    It 'proposes a publisher rule only for signed software outside user-writable folders' {
        $s = [pscustomobject]@{ Software = 'Contoso Software|Sample Tool'; UserWriteable = 0 }
        ($s | Get-AllowRuleSuggestion).Rule | Should -Be 'PublisherRule'
    }

    It 'sends user-writable locations and unknown software to a person' {
        $w = [pscustomobject]@{ Software = 'Contoso Software|Sample Tool'; UserWriteable = 2 }
        $u = [pscustomobject]@{ Software = 'Unknown'; UserWriteable = 0 }
        ($w | Get-AllowRuleSuggestion).Rule | Should -Be 'ManualReview'
        ($u | Get-AllowRuleSuggestion).Rule | Should -Be 'ManualReview'
    }
}

Describe 'Test-AuditCoverage' {
    It 'reports a silent device as NoData and not as clean' {
        $ev = @(New-SampleEventXml -Id 3076 -Device 'PC-EXAMPLE01' | ConvertFrom-CodeIntegrityEvent)
        $r = @(Test-AuditCoverage -ExpectedDevices 'PC-EXAMPLE01', 'PC-EXAMPLE09' -Events $ev -Since ([datetime]'2026-11-01'))
        ($r | Where-Object Device -EQ 'PC-EXAMPLE01').Status | Should -Be 'Reported'
        ($r | Where-Object Device -EQ 'PC-EXAMPLE09').Status | Should -Be 'NoData'
    }

    It 'ignores events older than the window' {
        $ev = @(New-SampleEventXml -Id 3076 -Time '2026-01-01T00:00:00Z' | ConvertFrom-CodeIntegrityEvent)
        (Test-AuditCoverage -ExpectedDevices 'PC-EXAMPLE01' -Events $ev -Since ([datetime]'2026-11-01')).Status | Should -Be 'NoData'
    }
}

Describe 'ConvertTo-CollectorCsv' {
    It 'neutralises cells that a spreadsheet would read as a formula' {
        $csv = ConvertTo-CollectorCsv -Rows @([pscustomobject]@{ File = '=HYPERLINK("x")'; Device = 'PC-EXAMPLE01' })
        $csv | Should -Match "'=HYPERLINK"
        $csv | Should -Not -Match '"=HYPERLINK'
    }
}

Describe 'New-GraphUploadRequest' {
    It 'uses one PUT up to 4 MB and does not overwrite' {
        $r = New-GraphUploadRequest -DriveId 'drive-1' -Folder 'Events/Site A' -FileName 'pc.csv' -ContentLength 1000
        $r.Mode | Should -Be 'SimplePut'
        $r.Method | Should -Be 'PUT'
        $r.Uri | Should -Match 'Events/Site%20A/pc\.csv:/content\?@microsoft\.graph\.conflictBehavior=fail$'
    }

    It 'switches to an upload session above 4 MB' {
        (New-GraphUploadRequest -DriveId 'd' -Folder 'x' -FileName 'a.csv' -ContentLength (5MB)).Mode | Should -Be 'UploadSession'
    }

    It 'rejects names with path or reserved characters' {
        { New-GraphUploadRequest -DriveId 'd' -Folder 'x' -FileName '..\a.csv' -ContentLength 1 } | Should -Throw
        { New-GraphUploadRequest -DriveId 'd' -Folder 'x' -FileName 'a#b.csv' -ContentLength 1 } | Should -Throw
    }
}

Describe 'Test-UploadPermission and New-SiteGrantRequest' {
    It 'accepts Sites.Selected and flags broad roles' {
        (Test-UploadPermission -GrantedRoles 'Sites.Selected').Status | Should -Be 'OK'
        $b = Test-UploadPermission -GrantedRoles 'Sites.Selected', 'Files.ReadWrite.All'
        $b.Status | Should -Be 'Finding'
        $b.Detail | Should -Match 'Files\.ReadWrite\.All'
    }

    It 'does not call a read-only role sufficient and an empty list OK' {
        (Test-UploadPermission -GrantedRoles 'Sites.Read.All').Status | Should -Be 'Finding'
        (Test-UploadPermission -GrantedRoles @()).Status | Should -Be 'NotCheckable'
    }

    It 'builds a write grant for one site and refuses a bigger role' {
        $g = New-SiteGrantRequest -SiteId 'contoso.sharepoint.com,site-1,web-1' -AppId 'sample-app-id' -AppDisplayName 'Sample uploader'
        $g.Body.roles | Should -Be @('write')
        { New-SiteGrantRequest -SiteId 's' -AppId 'a' -AppDisplayName 'n' -Role 'owner' } | Should -Throw
    }
}

Describe 'Invoke-GraphUpload' {
    BeforeAll { $script:req = New-GraphUploadRequest -DriveId 'd' -Folder 'x' -FileName 'a.csv' -ContentLength 10 }

    It 'reports an upload through the injected transport' {
        (Invoke-GraphUpload -Request $req -Content 'a' -Transport { 201 }).Result | Should -Be 'Uploaded'
    }

    It 'keeps the http status as a field and the content out of the message' {
        $r = Invoke-GraphUpload -Request $req -Content 'secret-row' -Transport {
            $ex = [System.InvalidOperationException]::new('body with secret-row')
            $ex.Data['HttpStatus'] = 403
            throw $ex
        }
        $r.Result | Should -Be 'Failed'
        $r.HttpStatus | Should -Be 403
        $r.Message | Should -Not -Match 'secret-row'
    }

    It 'does not call the transport with -WhatIf' {
        $script:called = $false
        $r = Invoke-GraphUpload -Request $req -Content 'a' -Transport { $script:called = $true; 201 } -WhatIf
        $r.Result | Should -Be 'Cancelled'
        $script:called | Should -BeFalse
    }
}

Describe 'Example shipped with the project' {
    It 'prints exactly the expected output' {
        $script = Join-Path $PSScriptRoot '..' 'examples' 'Invoke-AuditDemo.ps1'
        $expected = Join-Path $PSScriptRoot '..' 'examples' 'erwartete-ausgabe.txt'
        $normalize = { param($t) (($t -split "`r?`n" | ForEach-Object { $_.TrimEnd() }) -join "`n").Trim() -replace "`n{3,}", "`n`n" }
        $actual = (& pwsh -NoProfile -File $script) -join "`n"
        (& $normalize $actual) | Should -Be (& $normalize (Get-Content $expected -Raw))
    }
}
