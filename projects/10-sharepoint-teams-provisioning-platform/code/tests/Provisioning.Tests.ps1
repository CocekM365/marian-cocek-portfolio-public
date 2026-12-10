BeforeAll {
    Get-Module Provisioning | Remove-Module -Force
    $script:module = Import-Module (Join-Path $PSScriptRoot '..' 'Provisioning.psm1') -Force -PassThru
    $script:valid = [pscustomobject]@{
        Template = 'project'; Title = 'Büroumzug Süd'; ProjectNumber = 'P-2026-014'
        Owners = @('owner1@contoso.com', 'owner2@contoso.com'); AllowGuests = $true; RequestedBy = 'requester@contoso.com'
    }
}

AfterAll { $script:module | Remove-Module -Force }

Describe 'ConvertTo-UrlAlias' {
    It 'replaces umlauts and special characters' {
        ConvertTo-UrlAlias -Text 'Büroumzug Süd / Straße' | Should -Be 'bueroumzug-sued-strasse'
    }
    It 'cuts to the maximum length without a trailing dash' {
        $a = ConvertTo-UrlAlias -Text ('abc def ' * 10) -MaxLength 12
        $a.Length | Should -BeLessOrEqual 12
        $a | Should -Not -Match '-$'
    }
}

Describe 'Test-ProvisioningRequest' {
    It 'accepts a complete project request' {
        (Test-ProvisioningRequest -Request $valid).Valid | Should -BeTrue
    }
    It 'requires two owners' {
        $r = $valid.PSObject.Copy(); $r.Owners = @('owner1@contoso.com')
        (Test-ProvisioningRequest -Request $r).Errors | Should -Contain 'At least two owners are required'
    }
    It 'rejects guests for a template that forbids them' {
        $r = $valid.PSObject.Copy(); $r.Template = 'department'
        (Test-ProvisioningRequest -Request $r).Errors | Should -Contain "Template 'department' does not allow guests"
    }
    It 'rejects a wrong project number' {
        $r = $valid.PSObject.Copy(); $r.ProjectNumber = '14'
        (Test-ProvisioningRequest -Request $r).Valid | Should -BeFalse
    }
    It 'rejects an alias that already exists (same alias rule as the plan, with project number)' {
        (Test-ProvisioningRequest -Request $valid -ExistingAliases 'p-2026-014-bueroumzug-sued').Valid | Should -BeFalse
    }
    It 'checks exactly the alias the plan would create' {
        $plan = New-ProvisioningPlan -Request $valid
        (Test-ProvisioningRequest -Request $valid -ExistingAliases $plan.Alias).Errors | Should -Contain "Site alias '$($plan.Alias)' already exists"
        (Test-ProvisioningRequest -Request $valid -ExistingAliases 'bueroumzug-sued').Valid | Should -BeTrue
    }
    It 'rejects a title made only of special characters' {
        $r = $valid.PSObject.Copy(); $r.Title = '!!! ??? ///'
        (Test-ProvisioningRequest -Request $r).Errors | Should -Contain 'Title yields no usable site alias'
    }
}

Describe 'New-ProvisioningPlan / Get-NextProvisioningStep' {
    It 'builds ordered steps with the project number in the alias' {
        $plan = New-ProvisioningPlan -Request $valid
        $plan.Alias | Should -Be 'p-2026-014-bueroumzug-sued'
        $plan.Steps[0].Step | Should -Be 'CreateGroupSite'
        ($plan.Steps | Where-Object Step -EQ 'CreateChannel').Target | Should -Be @('Planning', 'Documents')
        ($plan.Steps | Where-Object Step -EQ 'SetSharing').Target | Should -Be 'ExistingExternalUserSharingOnly'
    }
    It 'creates no Teams steps for the archive template' {
        $r = $valid.PSObject.Copy(); $r.Template = 'archive'; $r.AllowGuests = $false
        @((New-ProvisioningPlan -Request $r).Steps | Where-Object Step -In 'EnableTeam', 'CreateChannel') | Should -HaveCount 0
    }
    It 'refuses to plan a site without a usable alias' {
        $r = $valid.PSObject.Copy(); $r.Title = '%%%'
        { New-ProvisioningPlan -Request $r } | Should -Throw '*no usable site alias*'
    }
    It 'never plans guest sharing for a template that forbids guests' {
        $r = $valid.PSObject.Copy(); $r.Template = 'department'; $r.AllowGuests = $true
        ((New-ProvisioningPlan -Request $r).Steps | Where-Object Step -EQ 'SetSharing').Target | Should -Be 'Disabled'
    }
    It 'plans a request without optional fields under StrictMode' {
        $r = [pscustomobject]@{ Template = 'archive'; Title = 'Archiv 2020' }
        $plan = New-ProvisioningPlan -Request $r
        $plan.Alias | Should -Be 'archiv-2020'
        ($plan.Steps | Where-Object Step -EQ 'SetOwners').Target | Should -Be ''
    }
    It 'resumes at the first step that is not done' {
        $plan = New-ProvisioningPlan -Request $valid
        $plan.Steps[0].Status = 'Done'; $plan.Steps[1].Status = 'Failed'
        (Get-NextProvisioningStep -Steps $plan.Steps).Step | Should -Be 'SetOwners'
    }
}

Describe 'Function run.ps1 (real entry point with stubbed bindings)' {
    BeforeAll {
        $script:runPath = Join-Path $PSScriptRoot '..' 'function-app' 'ProvisionRequest' 'run.ps1'
        if (-not ('HttpResponseContext' -as [type])) {
            Add-Type -TypeDefinition 'public class HttpResponseContext { public int StatusCode; public object Body; }'
        }
        function global:Push-OutputBinding { param([string]$Name, $Value) $global:SampleBindings[$Name] = $Value }
    }
    BeforeEach { $global:SampleBindings = @{} }
    AfterAll {
        Remove-Item function:global:Push-OutputBinding -ErrorAction SilentlyContinue
        Remove-Variable -Name SampleBindings -Scope Global -ErrorAction SilentlyContinue
    }

    It 'queues a valid request and answers 202' {
        & $runPath -Request ([pscustomobject]@{ Body = ($valid | ConvertTo-Json) }) -TriggerMetadata @{}
        $global:SampleBindings['Response'].StatusCode | Should -Be 202
        ($global:SampleBindings['ProvisioningQueue'] | ConvertFrom-Json).plan.Alias | Should -Be 'p-2026-014-bueroumzug-sued'
    }

    It 'answers 400 and queues nothing for an invalid request' {
        $bad = $valid.PSObject.Copy(); $bad.Owners = @()
        & $runPath -Request ([pscustomobject]@{ Body = ($bad | ConvertTo-Json) }) -TriggerMetadata @{}
        $global:SampleBindings['Response'].StatusCode | Should -Be 400
        $global:SampleBindings.ContainsKey('ProvisioningQueue') | Should -BeFalse
    }

    It 'answers 400 for a body that is not JSON' {
        & $runPath -Request ([pscustomobject]@{ Body = 'not json' }) -TriggerMetadata @{}
        $global:SampleBindings['Response'].StatusCode | Should -Be 400
    }
}
