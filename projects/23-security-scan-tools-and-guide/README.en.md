> Language: English · [Deutsche Version](README.de.md)

# Security check for Microsoft 365 and the systems around it

This guide shows you how to check the security settings of your Microsoft 365 tenant with free tools and decide what to change first. Most of it covers Microsoft 365. At the end you'll find a shorter section on mail domains, servers, Active Directory and backups.

The tenant checks only read the configuration. Nmap and Greenbone actively probe your systems, so get approval before running them. Only change settings after approval, once you know how to undo the change. Check only your own environment or one you have written approval to check.

## Roadmap

![Roadmap of the security check in four phases](images/roadmap.en.png)

On the first day, prepare the check and note your Secure Score (sections 1 and 2). Have a Global Administrator or Privileged Role Administrator grant consent to the read permissions. Run Maester during the first week (section 3). During the first month, make the first changes and check your other systems (sections 8 and 9). See section 10 for how often to repeat the checks.

## Tools at a glance

![Overview of which tool checks which area](images/tool-overview.en.png)

| Tool | Area | Rights for a read-only run | Cost |
|---|---|---|---|
| [Microsoft Secure Score](https://security.microsoft.com/securescore) | overview of recommendations in the Microsoft Defender portal | Security Reader or Global Reader | included in the portal |
| [Maester](https://maester.dev/) | repeatable checks for Entra ID, Exchange Online, Teams and other services | Global Reader, View-Only Configuration for Exchange tests. Neither role is enough for Get-InboxRule | free, MIT license |
| [CISA ScubaGear](https://github.com/cisagov/ScubaGear) | comparison with the CISA SCuBA baselines | Global Reader for Entra ID, Security Suite, Exchange Online, SharePoint and Teams | free, CC0 license |
| [Microsoft Zero Trust Assessment](https://learn.microsoft.com/en-us/security/zero-trust/assessment/get-started) | detailed check by Zero Trust pillars | Global Reader and Security Reader, SharePoint Administrator for SharePoint | free |
| [Microsoft Graph PowerShell](https://learn.microsoft.com/en-us/powershell/microsoftgraph/get-started) | targeted checks in Entra ID | reader roles such as Global Reader or Security Reader | free |
| [Exchange Online PowerShell](https://learn.microsoft.com/en-us/powershell/exchange/exchange-online-powershell) | forwarding, inbox rules, audit status | a role with the required read cmdlets | free |
| [Internet.nl](https://internet.nl/) | SPF, DKIM, DMARC, DNSSEC and TLS of a domain | none, the domain name is enough | free |
| [CERT-Bund Reports](https://www.bsi.bund.de/DE/Themen/Unternehmen-und-Organisationen/Cyber-Sicherheitslage/Reaktion/CERT-Bund/CERT-Bund-Reports/cert-bund-reports_node.html) and [Warn- und Informationsdienst](https://wid.cert-bund.de/) | notices about exposed systems and vulnerabilities | none | free |
| [Nmap](https://nmap.org/) | ports and services reachable from outside | approval for your own IP addresses | free, open source |
| [Greenbone Community Edition](https://greenbone.github.io/docs/latest/) | vulnerability scan with a feed | approval for the target systems | free, GPL |
| [PingCastle Community Edition](https://www.pingcastle.com/download/) | health check for Active Directory | regular domain account | free for checking your own systems |
| [Veeam Security & Compliance Analyzer](https://helpcenter.veeam.com/docs/vbr/userguide/best_practices_analyzer.html) | configuration of the backup server | access to the Veeam console | part of Veeam Backup & Replication |

Secure Score and Maester are all you need to get started. You can add the other tools later to look more closely at a particular area.

Versions checked on 30 December 2026: Maester 3.0.0, ScubaGear 2.0.0, ZeroTrustAssessment 3.1.0.

## 1. Preparation

Before the first run, get approval from the person responsible for IT. Record which tenant you're checking, who will run the checks and who may read the reports.

Use an account that can only read, for example one with the Global Reader role. When you connect for the first time, Microsoft Graph asks for consent to the tool's read permissions. A Global Reader can't grant this consent. For Maester, a Global Administrator or Privileged Role Administrator grants it once, selecting Consent on behalf of your organization before clicking Accept:

```powershell
Install-Module Maester -Scope CurrentUser
Connect-MgGraph -Scopes (Get-MtGraphScope)
```

The reports contain roles, policies and object identifiers, so store them somewhere only a few people can access and never in a public repository. Make a note of the module version as well. Use the same versions when you compare two runs.

## 2. Getting a first picture with Secure Score

You'll find [Microsoft Secure Score](https://learn.microsoft.com/en-us/defender-xdr/microsoft-secure-score) in the Microsoft Defender portal. Open the Recommended actions tab, sort the list by score impact and note your current score. The score tells you how far you've implemented Microsoft's recommendations, and it gives you something to compare against after your first changes.

Security Reader and Global Reader can read the score but can't change a recommendation's status or notes. After you make a change, the score may take a while to reflect it.

## 3. Baseline run with Maester

[Maester](https://maester.dev/docs/getting-started) runs a collection of tests against your configuration and writes an HTML report. You need PowerShell 7.4 or later on Windows, Linux or macOS. If you include the Exchange Online tests, use PowerShell 7.6 or later, as required by the current ExchangeOnlineManagement module. Maester requests only read permissions by default.

```powershell
Install-Module Maester, ExchangeOnlineManagement, MicrosoftTeams -Scope CurrentUser
Connect-Maester -Service Graph, ExchangeOnline, Teams
Invoke-Maester -DisableTelemetry
```

The `-DisableTelemetry` switch stops Maester from sending usage data. After the run, you'll find the report in `./test-results`. Each test has one of these results:

| Result | Meaning |
|---|---|
| Passed | The setting matches what the test expects. |
| Failed | The setting differs. The test names the reason and the fix. |
| Investigate | You need to assess the finding yourself. |
| Skipped | The test did not run, for example because a service is not connected or a license is missing. |
| Error | The test did not run to completion. |

Your first report will usually have quite a few tests marked Failed. Start with those rated Critical and High. To run only those tests, use:

```powershell
Invoke-Maester -Severity Critical, High -DisableTelemetry
```

Within that group, begin with findings that are quick to fix and have little effect on users. In an interactive run, Maester lists them under Fix first. Mark any test that ends in Skipped or Error as unchecked in your list.

Leave out `-Privileged` and `-SendMail` for a read-only run. The first requests additional permissions, and the second is for sending the report.

## 4. Comparison with ScubaGear

If you want to compare Maester's results with a second, fixed set of requirements, add [ScubaGear](https://github.com/cisagov/ScubaGear). It checks your tenant against CISA's SCuBA baselines and runs in Windows PowerShell 5.1 on Windows.

```powershell
Install-Module -Name ScubaGear -Scope CurrentUser
Install-ScubaDependencies
Invoke-SCuBA
```

Without `-ProductNames`, ScubaGear checks Entra ID, Security Suite, Exchange Online, SharePoint and Teams. It leaves out Power Platform and Power BI because checking them requires administrator roles.

You'll find the results in a timestamped `M365BaselineConformance` folder, with an overview in `BaselineReports.html`. Fail means your tenant violates a mandatory requirement, while Warning means it doesn't meet a recommended one. Check items marked Manual yourself. ScubaGear also creates ActionPlan.csv, which lists only the failed mandatory requirements and has columns for a reason and a date.

The baseline was written for US federal agencies, so some requirements may not suit your environment. If you deliberately deviate from one, record why in the configuration file so it doesn't show up as an open item next time.

## 5. Detailed check with the Zero Trust Assessment

The [Zero Trust Assessment](https://learn.microsoft.com/en-us/security/zero-trust/assessment/get-started) goes into more detail than Maester and groups its results by Zero Trust pillar. It fits into the first month, when you've started making the first changes and need a basis for further planning. It requires PowerShell 7.6 or later, and you only get the full assessment, including SharePoint, on Windows. Here too, an administrator has to consent to the requested permissions when you connect for the first time.

Create a new, empty folder and start the assessment there:

```powershell
pwsh -NoProfile
Install-PSResource -Name ZeroTrustAssessment -Repository PSGallery -Scope CurrentUser
Connect-ZtAssessment -Tenant contoso.onmicrosoft.com
Invoke-ZtAssessment -DisableTelemetry
```

Depending on the size of your tenant, the run can take an hour or more. Here again, `-DisableTelemetry` turns off the telemetry event that's otherwise sent by default.

Open the report at `.\ZeroTrustReport\ZeroTrustAssessmentReport.html` and filter for status Failed and high risk. Then go through the skipped checks.

The SharePoint checks need the SharePoint Administrator role. If you want to stick to reader roles, you can skip assigning that role and record the SharePoint checks as unchecked.

## 6. Targeted checks

If you need to look into a finding or check something the scanners don't cover, use these read-only queries in Microsoft Graph PowerShell and Exchange Online PowerShell. Install the modules first:

```powershell
Install-Module Microsoft.Graph -Scope CurrentUser
Install-Module ExchangeOnlineManagement -Scope CurrentUser
```

### Admin roles and MFA

```powershell
Connect-MgGraph -Scopes 'RoleManagement.Read.Directory', 'AuditLog.Read.All'
$rollen = @{}
Get-MgRoleManagementDirectoryRoleDefinition -All |
    ForEach-Object { $rollen[$_.Id] = $_.DisplayName }
Get-MgRoleManagementDirectoryRoleAssignment -All -ExpandProperty principal |
    Select-Object PrincipalId,
        @{n = 'Typ'; e = { $_.Principal.AdditionalProperties['@odata.type'] } },
        @{n = 'Role'; e = { $rollen[$_.RoleDefinitionId] } }
Get-MgReportAuthenticationMethodUserRegistrationDetail -All |
    Select-Object Id, UserPrincipalName, IsMfaRegistered, IsMfaCapable
```

First you read the role definitions, then the role assignments with their principals. The Typ column shows whether the principal is a user, a group or a service principal. The second query shows which sign-in methods users have registered. Match `PrincipalId` to `Id` to see which accounts with admin roles haven't registered for MFA. If the principal is a group, list its members to check them. The list doesn't include eligible assignments in Privileged Identity Management, so check those separately. `IsMfaCapable` tells you whether an account can use MFA, but not whether that account is required to use it.

### Conditional Access

```powershell
Connect-MgGraph -Scopes 'Policy.Read.All'
Get-MgIdentityConditionalAccessPolicy -All |
    Select-Object DisplayName, State,
        @{n = 'Grant'; e = { $_.GrantControls.BuiltInControls -join ',' } },
        @{n = 'Strength'; e = { $_.GrantControls.AuthenticationStrength.DisplayName } },
        @{n = 'IncludeRoles'; e = { $_.Conditions.Users.IncludeRoles -join ',' } },
        @{n = 'ExcludeUsers'; e = { $_.Conditions.Users.ExcludeUsers -join ',' } },
        @{n = 'ExcludeGroups'; e = { $_.Conditions.Users.ExcludeGroups -join ',' } } |
    Format-List
```

`State` tells you whether a policy is active. With `enabledForReportingButNotEnforced`, the policy only logs what it would do and doesn't enforce anything. With `disabled`, it's switched off. Grant shows the built-in controls. If a policy requires MFA through an authentication strength, the strength appears under Strength and Grant can be empty. IncludeRoles lists the role IDs of the target group, and ExcludeUsers and ExcludeGroups list the excluded users and groups. Look for admin roles without required MFA and exclusions that have no documented reason.

### Apps with secrets and application permissions

```powershell
Connect-MgGraph -Scopes 'Application.Read.All'
Get-MgApplication -All -Property 'id,displayName,appId,passwordCredentials' |
    Where-Object { $_.PasswordCredentials.Count -gt 0 } |
    Select-Object DisplayName, AppId, @{n = 'Secrets'; e = { $_.PasswordCredentials.Count } },
        @{n = 'NextExpiry'; e = { $_.PasswordCredentials.EndDateTime | Where-Object { $_ -gt (Get-Date) } | Sort-Object | Select-Object -First 1 } }
```

This lists the app registrations in your own tenant that have a secret, how many secrets each has and when the next one expires. `PasswordCredentials` contains only metadata such as the expiry date, so you won't get the secret itself. To see an app's application permissions, run:

```powershell
$appId = 'APP-ID-DER-APP'  # enter the AppId of the app
$sp = Get-MgServicePrincipal -Filter "appId eq '$appId'"
Get-MgServicePrincipalAppRoleAssignment -ServicePrincipalId $sp.Id -All |
    Select-Object ResourceDisplayName, AppRoleId, CreatedDateTime
```

`AppRoleId` identifies the permission. To find its name, open the app under Enterprise apps in the Entra admin center and go to Permissions. Pay particular attention to apps with a valid secret and broad permissions such as `Mail.Read` or `Directory.ReadWrite.All` that have no recorded owner.

A service provider app registered in another tenant doesn't appear among the app registrations. It exists as an enterprise application in your tenant. This query lists the enterprise applications whose app is registered elsewhere, including Microsoft's own apps:

```powershell
$tenantId = (Get-MgContext).TenantId
Get-MgServicePrincipal -All -Property 'id,displayName,appId,appOwnerOrganizationId' |
    Where-Object { $_.AppOwnerOrganizationId -and $_.AppOwnerOrganizationId -ne $tenantId } |
    Select-Object DisplayName, AppId, AppOwnerOrganizationId
```

Use the `AppId` with the query above to read the app's application permissions. You'll find the delegated consents in the next section. The service provider can tell you which credentials it uses for its app. Before you remove a permission from an app, check with the owner what the app needs it for and get approval.

### Consent for apps

```powershell
Connect-MgGraph -Scopes 'Directory.Read.All'
Get-MgOauth2PermissionGrant -All |
    Select-Object ClientId, ResourceId, ConsentType, PrincipalId, Scope
```

Under `ConsentType`, `Principal` means the consent applies to one user and `AllPrincipals` means it applies to the whole tenant. Investigate consents for unknown apps that can access mail, files or the directory first.

### Guests

```powershell
Connect-MgGraph -Scopes 'User.Read.All'
Get-MgUser -All -Filter "userType eq 'Guest'" -Property 'id,displayName,accountEnabled,externalUserState,createdDateTime' |
    Select-Object DisplayName, AccountEnabled, ExternalUserState, CreatedDateTime
```

Active guest accounts that nobody can account for anymore are worth a look, as are old invitations that were never accepted. The contact in the business department usually knows whether an account can go.

### Forwarding and inbox rules

```powershell
Connect-ExchangeOnline
Get-EXOMailbox -ResultSize Unlimited -Properties ForwardingAddress, ForwardingSmtpAddress |
    Where-Object { $_.ForwardingAddress -or $_.ForwardingSmtpAddress } |
    Select-Object DisplayName, PrimarySmtpAddress, ForwardingAddress, ForwardingSmtpAddress
Get-InboxRule -Mailbox user01@contoso.com -IncludeHidden |
    Select-Object Name, Enabled, ForwardTo, RedirectTo, ForwardAsAttachmentTo, DeleteMessage
```

The first query finds forwarding that is set on the mailbox itself. The second reads the rules in a single mailbox, including hidden rules. For `Get-InboxRule`, you need a role that allows this command. View-Only Organization Management and Global Reader aren't enough. Look for forwarding to external or unknown destinations and for rules that delete or forward mail.

### Audit logging

```powershell
Get-AdminAuditLogConfig | Select-Object UnifiedAuditLogIngestionEnabled
```

Run this command in your Exchange Online session. In Security & Compliance PowerShell, the value is always False. `True` means audit ingestion is on. Then go to Audit in the Microsoft Purview portal and search for a recent action you know about to confirm that events are coming in.

## 7. Reading the results

The tools use different names for their results, so collect the findings in one list with a row per finding and these columns:

| Column | Content |
|---|---|
| Source | tool and test identifier |
| Area | admin roles, sign-in, apps, email, sharing, logging |
| Result | Failed, Warning, Investigate, Skipped or Error |
| Assessment | fix, exception with reason, unchecked |
| Owner | person who implements the change |
| Date | date for implementation or a new check |

Keep Skipped, Error and Investigate findings open until someone has checked them. If you decide not to fix a finding, record it as an exception with a reason and an owner.

## 8. What gets fixed first

![Decision on which finding gets fixed first](images/fix-priority.en.png)

I'd sort the findings by what an attacker could do with them. Start with accounts that have admin roles. Require MFA for all admins, preferably with separate admin accounts. Keep permanent Global Administrator assignments to a minimum and document your emergency accounts. Emergency accounts need a strong sign-in method too, for example a passkey (FIDO2).

Next, block legacy authentication. Then set up Conditional Access policies for admin roles and after that for all users. Give every exclusion an owner and an expiry date.

After that, look at apps and consents. If a secret has no known owner, find out which application uses it. Remove such a secret only after approval so you don't break a working integration. Also review broad application permissions and consents for unknown apps.

For email, check external forwarding and set up SPF, DKIM and DMARC for your domains. Then limit external sharing and guest access to what's needed. Turn on audit ingestion if it's off and adjust retention to your own requirements. Work through the remaining findings by their impact on Secure Score.

Test new or stricter Conditional Access policies, including those that block legacy authentication, in report-only mode first. Exclude your emergency accounts from these policies so they aren't blocked in an emergency. Make one change at a time. Right afterwards, check that the change works and that the affected process still runs as expected, for example sign-in with an affected account for Conditional Access. Then repeat the same read-only run. If a recommendation disrupts a documented business process, leave the finding open until the business department confirms the exception in writing.

## 9. Systems outside Microsoft 365

### Mail domain with Internet.nl

[Internet.nl](https://internet.nl/) tests a domain for SPF, DKIM, DMARC, DNSSEC and TLS. All you need to enter is the domain name. You can also query the DNS records directly:

```powershell
Resolve-DnsName example.com -Type TXT
Resolve-DnsName _dmarc.example.com -Type TXT
Resolve-DnsName selector1._domainkey.example.com -Type TXT
```

Fix a missing or overly permissive SPF record first. Then move DMARC gradually from `p=none` to `p=quarantine` and later to `p=reject`, once the DMARC reports show that all legitimate senders pass.

### CERT-Bund Reports and Warn- und Informationsdienst

CERT-Bund reports suspicious activity involving IP addresses to the network operators responsible for them, and providers are supposed to inform affected customers. Ask your provider whether it receives such reports and which address it sends them to. Compare the [Warn- und Informationsdienst](https://wid.cert-bund.de/) notices with your list of servers and appliances, giving priority to services reachable from the internet.

### Ports reachable from outside with Nmap

```bash
nmap -sV --top-ports 1000 -oN extern.txt 203.0.113.10
```

Replace `203.0.113.10` with your own approved address and run the scan from a host outside your network. Find out who's responsible for each open port and why it's needed. Close RDP, SMB, database and management ports that are reachable without a VPN first.

### Vulnerability scan with Greenbone

The [Greenbone Community Edition](https://greenbone.github.io/docs/latest/22.4/container/) runs in containers:

```bash
export DOWNLOAD_DIR=$HOME/greenbone-community-edition && mkdir -p $DOWNLOAD_DIR
curl -f -O -L https://greenbone.github.io/docs/latest/_static/compose.yaml --output-dir "$DOWNLOAD_DIR"
docker compose -f $DOWNLOAD_DIR/compose.yaml pull
docker compose -f $DOWNLOAD_DIR/compose.yaml up -d
```

You can reach the web interface locally at https://127.0.0.1. The first start creates the user admin with the password admin. Change that password right away. Wait for the feed to sync, then create a target and a task. Sort the findings by severity and deal with High or higher findings on internet-facing systems first.

### Active Directory with PingCastle

[PingCastle](https://www.pingcastle.com/download/) checks Active Directory, and a regular domain account is enough for the basic check. The Community Edition is free for checking your own systems, including in a company. If you offer PingCastle as part of a commercial service, you need to buy a license.

```powershell
.\PingCastle.exe --healthcheck --server example.com
```

The HTML report gives you a risk score and rules under Privileged Accounts, Trusts, Stale Objects and Security Anomalies. A higher score means more risk. Start with high-scoring rules under Privileged Accounts, for example too many members in Domain Admins.

### Backups with the Veeam Security & Compliance Analyzer

In the Veeam Backup & Replication console, click Security & Compliance on the Home tab to start the check. Settings that match the recommendations show Passed, and the rest show Not implemented. Look first at the Not implemented items for access protection, updates and immutable backups. Test a restore regularly as well.

## 10. Follow-up

After your first changes, compare Secure Score and Recommended actions with the previous results once a month. Repeat the same baseline run every quarter and put the two reports side by side. If you change Conditional Access, roles or mail policies, repeat the run the following week.

## Checklist

- [ ] Approval is in place, tenant, person running the check and readers are recorded
- [ ] Reader account is set up and consent to the read permissions is granted
- [ ] Storage for the reports is decided
- [ ] Secure Score and Recommended actions are noted
- [ ] Maester has run, the module version is noted
- [ ] Findings are in the shared list with assessment, owner and date
- [ ] The first three measures are decided and approved
- [ ] Implemented measures are checked again with the same read-only run
- [ ] Mail domain and systems outside Microsoft 365 are checked
- [ ] Dates for the monthly and quarterly repeats are set
