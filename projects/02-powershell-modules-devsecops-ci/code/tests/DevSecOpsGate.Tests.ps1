BeforeAll {
    Get-Module DevSecOpsGate | Remove-Module -Force
    $script:module = Import-Module (Join-Path $PSScriptRoot '..' 'DevSecOpsGate.psm1') -Force -PassThru
    $script:work = Join-Path ([IO.Path]::GetTempPath()) ('gate-' + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $script:work | Out-Null
}

AfterAll {
    Remove-Item -LiteralPath $script:work -Recurse -Force -ErrorAction SilentlyContinue
    $script:module | Remove-Module -Force
}

Describe 'Find-SecretCandidate' {
    It 'flags a hard-coded password assignment' {
        $file = Join-Path $work 'bad.ps1'
        Set-Content -LiteralPath $file -Value ('$adminPassword = ' + "'" + 'Sample-Only-1234' + "'")
        $hits = @(Find-SecretCandidate -Path $file)
        $hits.Rule | Should -Contain 'PasswordAssignment'
    }

    It 'flags a GUID such as a tenant or client ID' {
        $file = Join-Path $work 'guid.ps1'
        Set-Content -LiteralPath $file -Value ('$tenant = ' + "'" + ('1a2b3c4d' + '-1111-2222-3333-' + '444455556666') + "'")
        (@(Find-SecretCandidate -Path $file)).Rule | Should -Contain 'Guid'
    }

    It 'ignores fictitious contoso mail addresses' {
        $file = Join-Path $work 'mail.ps1'
        Set-Content -LiteralPath $file -Value "`$upn = 'user01@contoso.com'"
        @(Find-SecretCandidate -Path $file) | Should -HaveCount 0
    }

    It 'flags a mail address that only starts with an allowed test domain' {
        $file = Join-Path $work 'mail-suffix.ps1'
        Set-Content -LiteralPath $file -Value "`$upn = 'user01@contoso.com.example.net'"
        (@(Find-SecretCandidate -Path $file)).Rule | Should -Contain 'MailAddress'
    }

    It 'scans YAML and config files in a folder' {
        $dir = Join-Path $work 'yaml-scan'
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
        Set-Content -LiteralPath (Join-Path $dir 'pipeline.yaml') -Value ('  $clientSecret = ' + "'" + 'Sample-Only-9876' + "'")
        Set-Content -LiteralPath (Join-Path $dir 'app.config') -Value ('AccountKey=' + ('A' * 24))
        $rules = @(Find-SecretCandidate -Path $dir).Rule
        $rules | Should -Contain 'PasswordAssignment'
        $rules | Should -Contain 'ConnectionStringKey'
    }
}

Describe 'Find-GraphWriteCall' {
    It 'finds New-Mg* and POST requests but not GET' {
        $file = Join-Path $work 'graph.ps1'
        @(
            'Get-MgUser -All'
            'New-MgGroup -DisplayName "Sample"'
            'Invoke-MgGraphRequest -Method POST -Uri "/v1.0/groups"'
            'Invoke-MgGraphRequest -Method GET -Uri "/v1.0/users"'
            'Invoke-MgGraphRequest -Uri "/v1.0/users"'
        ) | Set-Content -LiteralPath $file
        $hits = @(Find-GraphWriteCall -Path $file)
        $hits | Should -HaveCount 2
        $hits.Command | Should -Contain 'New-MgGroup'
        ($hits | Where-Object Method -EQ 'POST') | Should -Not -BeNullOrEmpty
    }

    It 'treats every non-Get Graph command as a write candidate' {
        $file = Join-Path $work 'graph-verbs.ps1'
        @(
            'Connect-MgGraph -Scopes "User.Read.All"'
            'Get-MgGroupMember -GroupId $id'
            'Add-MgGroupMemberByRef -GroupId $id -BodyParameter $ref'
            'Invoke-MgAcceptMailFolderMessage -UserId $u'
            'Invoke-MgRetryDeviceManagementWindowsAutopilotDeviceIdentityProvisioning -Id $id'
            'Confirm-MgRiskyUserCompromised -UserIds $ids'
        ) | Set-Content -LiteralPath $file
        $hits = @(Find-GraphWriteCall -Path $file)
        $hits | Should -HaveCount 4
        $hits.Command | Should -Not -Contain 'Connect-MgGraph'
        $hits.Command | Should -Not -Contain 'Get-MgGroupMember'
    }

    It 'treats an unresolvable or splatted method as a write candidate' {
        $file = Join-Path $work 'graph-method.ps1'
        @(
            'Invoke-MgGraphRequest -Method $verb -Uri "/v1.0/groups"'
            'Invoke-MgGraphRequest @request'
            'Invoke-MgGraphRequest -Method:PATCH -Uri "/v1.0/me"'
            'Invoke-MgGraphRequest DELETE "/v1.0/groups/1"'
            'Invoke-MgGraphRequest -Method GET @request'
        ) | Set-Content -LiteralPath $file
        $hits = @(Find-GraphWriteCall -Path $file)
        $hits | Should -HaveCount 4
        @($hits | Where-Object Method -EQ '<unresolved>') | Should -HaveCount 2
        $hits.Method | Should -Contain 'PATCH'
        $hits.Method | Should -Contain 'DELETE'
    }

    It 'returns every parse error, not only the first' {
        $file = Join-Path $work 'broken.ps1'
        @('function a {', '$x = (', 'if ($true) {') | Set-Content -LiteralPath $file
        $hits = @(Find-GraphWriteCall -Path $file)
        $hits.Count | Should -BeGreaterThan 1
        @($hits | Where-Object Command -NE '<ParseError>') | Should -HaveCount 0
    }

    It 'does not count a write verb inside a comment or string' {
        $file = Join-Path $work 'comment.ps1'
        @('# New-MgUser would write', '$text = "Remove-MgUser"') | Set-Content -LiteralPath $file
        @(Find-GraphWriteCall -Path $file) | Should -HaveCount 0
    }
}

Describe 'Test-ReleaseGate' {
    It 'approves only when every gate is green' {
        (Test-ReleaseGate -PesterTotal 10).Approved | Should -BeTrue
    }

    It 'is red when no tests ran' {
        $r = Test-ReleaseGate -PesterTotal 0
        $r.Approved | Should -BeFalse
        $r.Reasons -join ' ' | Should -Match 'No tests'
    }

    It 'blocks every Graph write script while the allowlist is empty' {
        $r = Test-ReleaseGate -PesterTotal 5 -GraphWriteScripts @('users/New-SampleUser.ps1')
        $r.Approved | Should -BeFalse
        $r.BlockedWriteScripts | Should -Be @('users/New-SampleUser.ps1')
    }

    It 'releases exactly the reviewed path and nothing else' {
        $r = Test-ReleaseGate -PesterTotal 5 -GraphWriteScripts @('a.ps1', 'b.ps1') -WriteAllowlist @('a.ps1')
        $r.BlockedWriteScripts | Should -Be @('b.ps1')
    }

    It 'is red when PSScriptAnalyzer is not available' {
        $r = Test-ReleaseGate -PesterTotal 5 -AnalyzerAvailable $false
        $r.Approved | Should -BeFalse
        $r.Reasons -join ' ' | Should -Match 'not available'
    }

    It 'stays red on known syntax errors and secret findings' {
        $r = Test-ReleaseGate -PesterTotal 5 -SecretFindings 1 -SyntaxBlocklistHits @('legacy/Broken.ps1')
        $r.Approved | Should -BeFalse
        $r.Reasons | Should -HaveCount 2
    }
}

Describe 'Invoke-CiGate.ps1 (real entry point)' {
    It 'publishes CI-Diagnostics always and CI-Approved only when green' {
        $src = Join-Path $work 'src-green'
        New-Item -ItemType Directory -Path (Join-Path $src 'ManualReview') -Force | Out-Null
        Set-Content -LiteralPath (Join-Path $src 'Get-Sample.ps1') -Value 'function Get-Sample { "ok" }'
        Set-Content -LiteralPath (Join-Path $src 'ManualReview/Draft.ps1') -Value 'function Get-Draft { "draft" }'
        Set-Content -LiteralPath (Join-Path $src 'Get-Sample.Tests.ps1') -Value @'
Describe 'sample' { It 'works' { 1 | Should -Be 1 } }
'@
        $out = Join-Path $work 'out-green'
        & pwsh -NoProfile -File (Join-Path $PSScriptRoot '..' 'Invoke-CiGate.ps1') -SourcePath $src -OutputPath $out | Out-Null
        $LASTEXITCODE | Should -Be 0
        Test-Path (Join-Path $out 'CI-Diagnostics/gate-result.json') | Should -BeTrue
        Test-Path (Join-Path $out 'CI-Approved/Get-Sample.ps1') | Should -BeTrue
        Test-Path (Join-Path $out 'CI-Approved/ManualReview') | Should -BeFalse
    }

    It 'copies module manifests (.psd1) to CI-Approved' {
        $src = Join-Path $work 'src-psd1'
        New-Item -ItemType Directory -Path $src -Force | Out-Null
        Set-Content -LiteralPath (Join-Path $src 'SampleModule.psm1') -Value 'function Get-SampleValue { 1 }'
        Set-Content -LiteralPath (Join-Path $src 'SampleModule.psd1') -Value "@{ RootModule = 'SampleModule.psm1'; ModuleVersion = '1.0.0' }"
        Set-Content -LiteralPath (Join-Path $src 'SampleModule.Tests.ps1') -Value "Describe 'm' { It 'y' { 1 | Should -Be 1 } }"
        $out = Join-Path $work 'out-psd1'
        & pwsh -NoProfile -File (Join-Path $PSScriptRoot '..' 'Invoke-CiGate.ps1') -SourcePath $src -OutputPath $out | Out-Null
        $LASTEXITCODE | Should -Be 0
        Test-Path (Join-Path $out 'CI-Approved/SampleModule.psd1') | Should -BeTrue
    }

    It 'removes an old CI-Approved folder when the new run is red' {
        $src = Join-Path $work 'src-stale'
        New-Item -ItemType Directory -Path $src -Force | Out-Null
        Set-Content -LiteralPath (Join-Path $src 'Get-Sample.ps1') -Value 'function Get-Sample { "ok" }'
        $out = Join-Path $work 'out-stale'
        New-Item -ItemType Directory -Path (Join-Path $out 'CI-Approved') -Force | Out-Null
        Set-Content -LiteralPath (Join-Path $out 'CI-Approved/Old.ps1') -Value '# approved in an earlier run'
        & pwsh -NoProfile -File (Join-Path $PSScriptRoot '..' 'Invoke-CiGate.ps1') -SourcePath $src -OutputPath $out -SkipPester | Out-Null
        $LASTEXITCODE | Should -Be 1
        Test-Path (Join-Path $out 'CI-Approved') | Should -BeFalse
    }

    It 'writes a red gate-result.json when a gate step throws' {
        $src = Join-Path $work 'src-crash'
        New-Item -ItemType Directory -Path $src -Force | Out-Null
        Set-Content -LiteralPath (Join-Path $src 'Get-Sample.ps1') -Value 'function Get-Sample { "ok" }'
        $badAllowlist = Join-Path $work 'allowlist-broken.json'
        Set-Content -LiteralPath $badAllowlist -Value '{ not json'
        $out = Join-Path $work 'out-crash'
        & pwsh -NoProfile -File (Join-Path $PSScriptRoot '..' 'Invoke-CiGate.ps1') -SourcePath $src -OutputPath $out `
            -AllowlistPath $badAllowlist | Out-Null
        $LASTEXITCODE | Should -Be 1
        $report = Get-Content (Join-Path $out 'CI-Diagnostics/gate-result.json') -Raw | ConvertFrom-Json
        $report.Approved | Should -BeFalse
        $report.Reasons -join ' ' | Should -Match 'Gate step failed'
        Test-Path (Join-Path $out 'CI-Approved') | Should -BeFalse
    }

    It 'keeps CI-Approved empty when a Graph write script is not allowlisted' {
        $src = Join-Path $work 'src-red'
        New-Item -ItemType Directory -Path $src -Force | Out-Null
        Set-Content -LiteralPath (Join-Path $src 'New-SampleGroup.ps1') -Value 'New-MgGroup -DisplayName "Sample"'
        Set-Content -LiteralPath (Join-Path $src 'x.Tests.ps1') -Value "Describe 'x' { It 'y' { 1 | Should -Be 1 } }"
        $out = Join-Path $work 'out-red'
        & pwsh -NoProfile -File (Join-Path $PSScriptRoot '..' 'Invoke-CiGate.ps1') -SourcePath $src -OutputPath $out | Out-Null
        $LASTEXITCODE | Should -Be 1
        Test-Path (Join-Path $out 'CI-Approved') | Should -BeFalse
        (Get-Content (Join-Path $out 'CI-Diagnostics/gate-result.json') -Raw | ConvertFrom-Json).Approved | Should -BeFalse
    }
}

Describe 'Examples shipped with the project' {
    BeforeAll {
        $script:exampleOut = Join-Path ([IO.Path]::GetTempPath()) ('gate-examples-' + [guid]::NewGuid().ToString('N'))
        $script:gateScript = Join-Path $PSScriptRoot '..' 'Invoke-CiGate.ps1'
    }
    AfterAll { Remove-Item -LiteralPath $script:exampleOut -Recurse -Force -ErrorAction SilentlyContinue }

    It 'approves the green example' {
        $out = Join-Path $script:exampleOut 'green'
        & pwsh -NoProfile -File $script:gateScript -SourcePath (Join-Path $PSScriptRoot '..' 'examples' 'scripts-green') -OutputPath $out | Out-Null
        $LASTEXITCODE | Should -Be 0
        Test-Path (Join-Path $out 'CI-Approved/Get-SampleUserReport.ps1') | Should -BeTrue
    }

    It 'blocks the red example and names the script' {
        $out = Join-Path $script:exampleOut 'red'
        & pwsh -NoProfile -File $script:gateScript -SourcePath (Join-Path $PSScriptRoot '..' 'examples' 'scripts-red') -OutputPath $out | Out-Null
        $LASTEXITCODE | Should -Be 1
        Test-Path (Join-Path $out 'CI-Approved') | Should -BeFalse
        (Get-Content (Join-Path $out 'CI-Diagnostics/gate-result.json') -Raw | ConvertFrom-Json).Reasons -join ' ' | Should -Match 'New-SampleUser.ps1'
    }
}
