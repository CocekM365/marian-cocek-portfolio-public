#requires -Version 7.0
<#
.SYNOPSIS
    Runs the evaluation logic against neutral test data and writes a Markdown report.

.DESCRIPTION
    No network access and no tenant. DNS answers, the DKIM service state and the Conditional Access
    policies are fixtures. The report shows one result of each kind: OK, Finding and NotCheckable.

.EXAMPLE
    pwsh -NoProfile -File ./examples/Invoke-SampleAudit.ps1 -OutputPath ./examples/beispielbericht.md
#>
[CmdletBinding()]
param([string]$OutputPath)

Import-Module (Join-Path $PSScriptRoot '..' 'M365ReadOnlyAudit.psm1') -Force

$dns = @{
    'contoso.com'                         = @('v=spf1 include:spf.protection.outlook.com ip4:192.0.2.0/24 -all')
    '_dmarc.contoso.com'                  = @('v=DMARC1; p=quarantine; rua=mailto:dmarc@contoso.com')
    'spf.protection.outlook.com'          = @('v=spf1 ip4:203.0.113.0/24 -all')
    'selector1._domainkey.contoso.com'    = @('v=DKIM1; k=rsa; p=MIGfMA0GCSqGSIb3DQEBAQUAA4GNADCBiQKBgQC1')
}
$resolveTxt = { param($Name) if ($dns.ContainsKey($Name)) { $dns[$Name] } else { throw "NXDOMAIN $Name" } }
$resolveCname = { param($Name) $null }

$findings = [System.Collections.Generic.List[object]]::new()
foreach ($f in Test-MailDomainAuthentication -Domain 'contoso.com' -ResolveTxt $resolveTxt -ResolveCname $resolveCname -DkimConfig ([pscustomobject]@{ Enabled = $true })) {
    $findings.Add(($f | Add-Member -NotePropertyName Target -NotePropertyValue 'contoso.com' -PassThru))
}
# a second domain whose DNS cannot be queried: the checks must end as NotCheckable
$broken = { param($Name) throw 'resolver timeout' }
foreach ($f in Test-MailDomainAuthentication -Domain 'fabrikam.com' -ResolveTxt $broken -DkimConfig $null) {
    $findings.Add(($f | Add-Member -NotePropertyName Target -NotePropertyValue 'fabrikam.com' -PassThru))
}

$policies = @(
    @{ displayName = 'Block legacy clients'; state = 'enabled'
       conditions = @{ clientAppTypes = @('exchangeActiveSync', 'other'); users = @{ includeUsers = @('All'); excludeUsers = @('sample-emergency-01') }; applications = @{ includeApplications = @('All') } }
       grantControls = @{ builtInControls = @('block') } }
    @{ displayName = 'MFA for everyone'; state = 'enabled'
       conditions = @{ users = @{ includeUsers = @('All'); excludeUsers = @('sample-emergency-01'); excludeGroups = @('sample-group-service') }; applications = @{ includeApplications = @('All') } }
       grantControls = @{ builtInControls = @('mfa') } }
)
foreach ($f in Test-ConditionalAccessBaseline -Policies $policies -BreakGlassIds 'sample-emergency-01') {
    $findings.Add(($f | Add-Member -NotePropertyName Target -NotePropertyValue 'Sample-Tenant' -PassThru))
}

$summary = Get-AuditRunSummary -Findings $findings
$lines = [System.Collections.Generic.List[string]]::new()
$lines.Add('# Beispielbericht mit neutralen Testdaten')
$lines.Add('')
$lines.Add('Läuft ohne Tenant und ohne Netzwerk. DNS-Antworten und Richtlinien sind Testdaten.')
$lines.Add('')
$lines.Add("Laufstatus: $($summary.RunStatus). Prüfpunkte: $($summary.Checks), OK: $($summary.OK), Befunde: $($summary.Findings), nicht prüfbar: $($summary.NotCheckable).")
$lines.Add('')
$lines.Add('| Ziel | Bereich | Prüfpunkt | Status | Schweregrad | Detail |')
$lines.Add('|---|---|---|---|---|---|')
foreach ($f in $findings) {
    $lines.Add(('| {0} | {1} | {2} | {3} | {4} | {5} |' -f $f.Target, $f.Area, $f.Check, $f.Status, $f.Severity, ($f.Detail -replace '\|', '/')))
}
$text = ($lines -join "`n") + "`n"
if ($OutputPath) { Set-Content -LiteralPath $OutputPath -Value $text -Encoding utf8 -NoNewline } else { $text }
