> Sprache: Deutsch · [English version](README.en.md)

# Sicherheitsprüfung für Microsoft 365 und die Systeme drumherum

Diese Anleitung zeigt dir, wie du mit kostenlosen Werkzeugen die Sicherheitseinstellungen deines Microsoft-365-Tenants prüfst. Danach kannst du entscheiden, was du zuerst änderst. Der Schwerpunkt liegt auf Microsoft 365. Für Mail-Domänen, Server, Active Directory und Backups gibt es am Ende einen kürzeren Teil.

Die Prüfungen im Tenant lesen nur die Konfiguration. Nmap und Greenbone fragen dagegen deine eigenen Systeme aktiv ab und brauchen deshalb vorher eine Freigabe. Ändere Einstellungen erst nach Freigabe und nur, wenn klar ist, wie du die Änderung zurücknimmst. Beschränke die Prüfung auf deine eigene Umgebung oder auf eine, für die du eine schriftliche Freigabe hast.

## Roadmap

![Roadmap der Sicherheitsprüfung in vier Phasen](images/roadmap.de.png)

Beginne am ersten Tag mit der Vorbereitung und dem Secure Score (Abschnitte 1 und 2). Die Zustimmung zu den Leseberechtigungen lässt du von einem Global Administrator oder Privileged Role Administrator erteilen. In der ersten Woche prüfst du den Tenant mit Maester (Abschnitt 3), im ersten Monat setzt du die ersten Änderungen um und nimmst dir die übrigen Systeme vor (Abschnitte 8 und 9). Wie oft du danach wieder prüfst, steht in Abschnitt 10.

## Werkzeuge im Überblick

![Übersicht, welches Werkzeug welchen Bereich prüft](images/tool-overview.de.png)

| Werkzeug | Bereich | Rechte für den Leselauf | Kosten |
|---|---|---|---|
| [Microsoft Secure Score](https://security.microsoft.com/securescore) | Überblick über Empfehlungen im Microsoft Defender-Portal | Security Reader oder Global Reader | im Portal enthalten |
| [Maester](https://maester.dev/) | wiederholbare Prüfungen für Entra ID, Exchange Online, Teams und weitere Dienste | Global Reader, für Exchange-Tests View-Only Configuration. Für Get-InboxRule reicht keine der beiden Rollen | kostenlos, MIT-Lizenz |
| [CISA ScubaGear](https://github.com/cisagov/ScubaGear) | Abgleich mit den SCuBA-Baselines der CISA | Global Reader für Entra ID, Security Suite, Exchange Online, SharePoint und Teams | kostenlos, CC0-Lizenz |
| [Microsoft Zero Trust Assessment](https://learn.microsoft.com/en-us/security/zero-trust/assessment/get-started) | ausführliche Prüfung nach Zero-Trust-Säulen | Global Reader und Security Reader, für SharePoint zusätzlich SharePoint Administrator | kostenlos |
| [Microsoft Graph PowerShell](https://learn.microsoft.com/en-us/powershell/microsoftgraph/get-started) | gezielte Einzelprüfungen in Entra ID | Leserollen wie Global Reader oder Security Reader | kostenlos |
| [Exchange Online PowerShell](https://learn.microsoft.com/en-us/powershell/exchange/exchange-online-powershell) | Weiterleitungen, Posteingangsregeln, Audit-Status | Rolle mit den benötigten Lesebefehlen | kostenlos |
| [Internet.nl](https://internet.nl/) | SPF, DKIM, DMARC, DNSSEC und TLS einer Domain | keine, der Domainname reicht | kostenlos |
| [CERT-Bund Reports](https://www.bsi.bund.de/DE/Themen/Unternehmen-und-Organisationen/Cyber-Sicherheitslage/Reaktion/CERT-Bund/CERT-Bund-Reports/cert-bund-reports_node.html) und [Warn- und Informationsdienst](https://wid.cert-bund.de/) | Hinweise auf auffällige Systeme und Schwachstellen | keine | kostenlos |
| [Nmap](https://nmap.org/) | von außen erreichbare Ports und Dienste | Freigabe für die eigenen IP-Adressen | kostenlos, Open Source |
| [Greenbone Community Edition](https://greenbone.github.io/docs/latest/) | Schwachstellenscan mit Feed | Freigabe für die Zielsysteme | kostenlos, GPL |
| [PingCastle Community Edition](https://www.pingcastle.com/download/) | Zustandsprüfung für Active Directory | normales Domänenkonto | kostenlos für die Prüfung der eigenen Systeme |
| [Veeam Security & Compliance Analyzer](https://helpcenter.veeam.com/docs/vbr/userguide/best_practices_analyzer.html) | Konfiguration des Backup-Servers | Zugriff auf die Veeam-Konsole | Teil von Veeam Backup & Replication |

Zum Einstieg reichen Secure Score und Maester. Die anderen Werkzeuge kannst du später dazunehmen, um einen einzelnen Bereich genauer anzusehen.

Stand der geprüften Versionen am 30. Dezember 2026: Maester 3.0.0, ScubaGear 2.0.0, ZeroTrustAssessment 3.1.0.

## 1. Vorbereitung

Hole dir vor dem ersten Lauf die Freigabe von der Person, die für die IT verantwortlich ist. Halte dabei fest, welchen Tenant du prüfst, wer den Lauf ausführt und wer die Berichte später lesen darf.

Nimm für die Läufe ein Konto, das nur lesen darf, zum Beispiel mit der Rolle Global Reader. Beim ersten Verbinden fragt Microsoft Graph nach der Zustimmung zu den Leseberechtigungen des Werkzeugs. Ein Global Reader kann diese Zustimmung nicht selbst erteilen. Bei Maester erteilt ein Global Administrator oder Privileged Role Administrator die Zustimmung einmalig. Diese Person führt die folgenden Befehle aus und wählt vor Accept die Option Consent on behalf of your organization aus:

```powershell
Install-Module Maester -Scope CurrentUser
Connect-MgGraph -Scopes (Get-MtGraphScope)
```

Die Berichte enthalten Rollen, Richtlinien und Kennungen von Objekten. Speichere sie deshalb an einem Ort, auf den nur wenige Personen Zugriff haben, und nie in einem öffentlichen Repository. Notiere dir außerdem die Modulversion, damit du zwei Läufe mit denselben Versionen vergleichen kannst.

## 2. Erstes Bild mit Secure Score

[Microsoft Secure Score](https://learn.microsoft.com/en-us/defender-xdr/microsoft-secure-score) findest du im Microsoft Defender-Portal. Im Reiter Recommended actions sortierst du die Liste nach Punktwirkung und notierst den aktuellen Stand. Der Wert zeigt, wie weit du die Empfehlungen von Microsoft umgesetzt hast. Von diesem Stand aus kannst du nach den ersten Änderungen vergleichen.

Security Reader und Global Reader dürfen den Score lesen, können aber weder den Status noch die Notizen einer Empfehlung ändern. Nach einer Änderung kann es eine Weile dauern, bis der Score sie berücksichtigt.

## 3. Baseline-Lauf mit Maester

[Maester](https://maester.dev/docs/getting-started) prüft deine Konfiguration mit einer Sammlung von Tests und schreibt einen HTML-Bericht. Du brauchst PowerShell 7.4 oder neuer, unter Windows, Linux oder macOS. Nimmst du die Exchange-Online-Tests mit, muss es PowerShell 7.6 oder neuer sein, weil das aktuelle Modul ExchangeOnlineManagement das voraussetzt. Standardmäßig fragt Maester nur Leseberechtigungen an.

```powershell
Install-Module Maester, ExchangeOnlineManagement, MicrosoftTeams -Scope CurrentUser
Connect-Maester -Service Graph, ExchangeOnline, Teams
Invoke-Maester -DisableTelemetry
```

`-DisableTelemetry` verhindert, dass Maester Nutzungsdaten überträgt. Den Bericht findest du nach dem Lauf im Ordner `./test-results`. Jeder Test endet mit einem dieser Ergebnisse:

| Ergebnis | Bedeutung |
|---|---|
| Passed | Die Einstellung entspricht der Erwartung des Tests. |
| Failed | Die Einstellung weicht ab. Der Test nennt Grund und Behebung. |
| Investigate | Den Befund musst du selbst bewerten. |
| Skipped | Der Test lief nicht, etwa weil ein Dienst nicht verbunden ist oder eine Lizenz fehlt. |
| Error | Der Test lief nicht bis zum Ende durch. |

Im ersten Bericht stehen meist viele Tests auf Failed. Nimm dir zuerst die mit der Severity Critical und High vor. Wenn du nur diese Tests laufen lassen willst, rufe Maester so auf:

```powershell
Invoke-Maester -Severity Critical, High -DisableTelemetry
```

Fang in dieser Gruppe mit Befunden an, die du mit wenig Aufwand beheben kannst und die für die Benutzer wenig ändern. Im interaktiven Lauf zeigt Maester sie dir im Feld Fix first an. Markiere Tests mit Skipped oder Error in deiner Liste als ungeprüft.

Die Schalter `-Privileged` und `-SendMail` brauchst du für einen reinen Leselauf nicht. Mit dem ersten fordert Maester zusätzliche Berechtigungen an, der zweite ist für den Versand des Berichts da.

## 4. Abgleich mit ScubaGear

Wenn du die Ergebnisse von Maester gegen eine zweite, feste Vorgabe halten willst, kannst du [ScubaGear](https://github.com/cisagov/ScubaGear) dazunehmen. Es vergleicht deinen Tenant mit den SCuBA-Baselines der CISA und läuft auf Windows unter Windows PowerShell 5.1.

```powershell
Install-Module -Name ScubaGear -Scope CurrentUser
Install-ScubaDependencies
Invoke-SCuBA
```

Gibst du `-ProductNames` nicht an, prüft ScubaGear Entra ID, Security Suite, Exchange Online, SharePoint und Teams. Power Platform und Power BI bleiben außen vor, weil sie Administratorrollen brauchen.

Die Ergebnisse landen in einem Ordner `M365BaselineConformance` mit Zeitstempel, die Übersicht steht in `BaselineReports.html`. Fail heißt dort, dass dein Tenant eine Muss-Vorgabe verletzt. Bei Warning erfüllt er eine Soll-Vorgabe nicht, und Punkte mit Manual prüfst du von Hand. ScubaGear legt außerdem die Datei ActionPlan.csv an. Darin stehen nur die verletzten Muss-Vorgaben, mit Spalten für Begründung und Termin.

Die Baseline richtet sich an US-Bundesbehörden, deshalb passt nicht jede Vorgabe zu deiner Umgebung. Weichst du bewusst von einer ab, halte die Begründung in der Konfigurationsdatei fest, damit die Vorgabe beim nächsten Lauf nicht wieder als offener Punkt auftaucht.

## 5. Ausführliche Prüfung mit dem Zero Trust Assessment

Das [Zero Trust Assessment](https://learn.microsoft.com/en-us/security/zero-trust/assessment/get-started) geht tiefer als Maester und ordnet die Ergebnisse nach Zero-Trust-Säulen. Es eignet sich für den ersten Monat, wenn die ersten Maßnahmen schon laufen und du eine Grundlage für die weitere Planung brauchst. Du benötigst PowerShell 7.6 oder neuer. Den vollen Umfang mit SharePoint bekommst du nur unter Windows. Auch hier muss beim ersten Verbinden ein Administrator der Zustimmung zu den angeforderten Berechtigungen zustimmen.

Lege einen neuen, leeren Ordner an und starte das Assessment dort:

```powershell
pwsh -NoProfile
Install-PSResource -Name ZeroTrustAssessment -Repository PSGallery -Scope CurrentUser
Connect-ZtAssessment -Tenant contoso.onmicrosoft.com
Invoke-ZtAssessment -DisableTelemetry
```

Je nach Größe des Tenants kann der Lauf eine Stunde oder länger dauern. `-DisableTelemetry` schaltet auch hier das Telemetrieereignis ab, das das Assessment sonst standardmäßig sendet.

Öffne danach den Bericht unter `.\ZeroTrustReport\ZeroTrustAssessmentReport.html` und filtere nach dem Status Failed und hohem Risk. Anschließend gehst du die übersprungenen Prüfungen durch.

Für die SharePoint-Prüfungen braucht das Assessment die Rolle SharePoint Administrator. Wenn du nur mit Leserollen arbeiten möchtest, kannst du auf diese Rolle verzichten. Trage die SharePoint-Prüfungen dann als ungeprüft ein.

## 6. Gezielte Einzelprüfungen

Wenn du einen Befund genauer prüfen willst oder ein Scanner einen Bereich nicht abdeckt, helfen dir ein paar lesende Abfragen mit Microsoft Graph PowerShell und Exchange Online PowerShell:

```powershell
Install-Module Microsoft.Graph -Scope CurrentUser
Install-Module ExchangeOnlineManagement -Scope CurrentUser
```

### Adminrollen und MFA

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

Zuerst liest du die Rollendefinitionen und dann die Rollenzuweisungen mit dem jeweiligen Principal. Die Spalte Typ zeigt, ob der Principal ein Benutzer, eine Gruppe oder ein Dienstprinzipal ist. Die zweite Abfrage liefert den Registrierungsstand der Anmeldemethoden. Gleiche `PrincipalId` und `Id` ab. So siehst du, welche Konten mit Adminrollen keine MFA registriert haben. Steht eine Gruppe als Principal in der Liste, löse ihre Mitglieder einzeln auf. Berechtigte Zuweisungen in Privileged Identity Management fehlen in dieser Liste. Prüfe sie separat. `IsMfaCapable` zeigt dir, ob das Konto MFA nutzen kann. Ob MFA für dieses Konto vorgeschrieben ist, zeigt der Wert nicht.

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

An `State` erkennst du, ob eine Richtlinie aktiv ist. Bei `enabledForReportingButNotEnforced` protokolliert sie nur und setzt nichts durch, bei `disabled` ist sie ausgeschaltet. Grant zeigt die eingebauten Steuerelemente. Verlangt eine Richtlinie MFA über eine Authentifizierungsstärke, steht diese unter Strength, und Grant kann leer sein. IncludeRoles nennt die Rollen-IDs der Zielgruppe, ExcludeUsers und ExcludeGroups die ausgenommenen Benutzer und Gruppen. Suche nach Adminrollen ohne MFA-Pflicht und nach Ausnahmen ohne dokumentierte Begründung.

### Apps mit Secrets und Anwendungsrechten

```powershell
Connect-MgGraph -Scopes 'Application.Read.All'
Get-MgApplication -All -Property 'id,displayName,appId,passwordCredentials' |
    Where-Object { $_.PasswordCredentials.Count -gt 0 } |
    Select-Object DisplayName, AppId, @{n = 'Secrets'; e = { $_.PasswordCredentials.Count } },
        @{n = 'NextExpiry'; e = { $_.PasswordCredentials.EndDateTime | Where-Object { $_ -gt (Get-Date) } | Sort-Object | Select-Object -First 1 } }
```

Die Ausgabe enthält die App-Registrierungen deines eigenen Tenants, die Secrets haben, mit der Anzahl der Secrets und dem nächsten Ablaufdatum. `PasswordCredentials` enthält nur Metadaten wie das Ablaufdatum. Den Wert eines Secrets gibt die Abfrage nicht aus. Welche Anwendungsrechte die App hat, siehst du mit dieser Abfrage:

```powershell
$appId = 'APP-ID-DER-APP'  # AppId der App eintragen
$sp = Get-MgServicePrincipal -Filter "appId eq '$appId'"
Get-MgServicePrincipalAppRoleAssignment -ServicePrincipalId $sp.Id -All |
    Select-Object ResourceDisplayName, AppRoleId, CreatedDateTime
```

`AppRoleId` ist die Kennung der Berechtigung. Öffne im Entra admin center unter Enterprise apps die betreffende App, dort steht der Name der Berechtigung unter Permissions. Sieh dir besonders Apps mit gültigem Secret und weitreichenden Rechten wie `Mail.Read` oder `Directory.ReadWrite.All` an, bei denen kein Verantwortlicher eingetragen ist.

Eine Dienstleister-App, die in einem anderen Tenant registriert ist, taucht bei den App-Registrierungen nicht auf. Sie steht als Unternehmensanwendung in deinem Tenant. Diese Abfrage listet die Unternehmensanwendungen, deren App woanders registriert ist, darunter auch die von Microsoft:

```powershell
$tenantId = (Get-MgContext).TenantId
Get-MgServicePrincipal -All -Property 'id,displayName,appId,appOwnerOrganizationId' |
    Where-Object { $_.AppOwnerOrganizationId -and $_.AppOwnerOrganizationId -ne $tenantId } |
    Select-Object DisplayName, AppId, AppOwnerOrganizationId
```

Mit der `AppId` liest du über die Abfrage oben die Anwendungsrechte der App. Die delegierten Zustimmungen findest du im nächsten Abschnitt. Welche Anmeldedaten der Dienstleister für seine App verwendet, kann er dir selbst sagen. Bevor du einer App ein Recht entziehst, klärst du mit dem Verantwortlichen, wofür sie es braucht, und holst die Freigabe ein.

### Zustimmungen für Apps

```powershell
Connect-MgGraph -Scopes 'Directory.Read.All'
Get-MgOauth2PermissionGrant -All |
    Select-Object ClientId, ResourceId, ConsentType, PrincipalId, Scope
```

Bei `ConsentType` steht `Principal` für einen einzelnen Benutzer und `AllPrincipals` für den ganzen Tenant. Kläre vor allem Zustimmungen für unbekannte Apps, die auf Mail, Dateien oder das Verzeichnis zugreifen dürfen.

### Gäste

```powershell
Connect-MgGraph -Scopes 'User.Read.All'
Get-MgUser -All -Filter "userType eq 'Guest'" -Property 'id,displayName,accountEnabled,externalUserState,createdDateTime' |
    Select-Object DisplayName, AccountEnabled, ExternalUserState, CreatedDateTime
```

Interessant sind aktive Gastkonten, die niemand mehr zuordnen kann, und alte Einladungen, die nie angenommen wurden. Ob ein Konto wegkann, weiß meist der Ansprechpartner im Fachbereich.

### Weiterleitungen und Posteingangsregeln

```powershell
Connect-ExchangeOnline
Get-EXOMailbox -ResultSize Unlimited -Properties ForwardingAddress, ForwardingSmtpAddress |
    Where-Object { $_.ForwardingAddress -or $_.ForwardingSmtpAddress } |
    Select-Object DisplayName, PrimarySmtpAddress, ForwardingAddress, ForwardingSmtpAddress
Get-InboxRule -Mailbox user01@contoso.com -IncludeHidden |
    Select-Object Name, Enabled, ForwardTo, RedirectTo, ForwardAsAttachmentTo, DeleteMessage
```

Die erste Abfrage findet die Weiterleitungen, die am Postfach selbst eingetragen sind. Die Regeln eines einzelnen Postfachs liest du mit der zweiten Abfrage, auch die versteckten. Für `Get-InboxRule` brauchst du eine Rolle, die den Befehl erlaubt. View-Only Organization Management und Global Reader reichen dafür nicht. Achte auf Weiterleitungen an externe oder unbekannte Ziele und auf Regeln, die Mails löschen oder weiterleiten.

### Audit-Protokollierung

```powershell
Get-AdminAuditLogConfig | Select-Object UnifiedAuditLogIngestionEnabled
```

Führe den Befehl in der Exchange-Online-Sitzung aus. In Security & Compliance PowerShell steht der Wert immer auf False. Bei `True` ist die Erfassung an. Suche anschließend im Microsoft Purview portal unter Audit nach einer bekannten Aktion aus letzter Zeit, um zu sehen, ob Ereignisse ankommen.

## 7. Ergebnisse lesen

Die Werkzeuge benennen ihre Ergebnisse unterschiedlich. Sammle die Befunde deshalb in einer gemeinsamen Liste mit einer Zeile pro Befund und diesen Spalten:

| Spalte | Inhalt |
|---|---|
| Quelle | Werkzeug und Kennung des Tests |
| Bereich | Adminrollen, Anmeldung, Apps, E-Mail, Freigaben, Protokollierung |
| Ergebnis | Failed, Warning, Investigate, Skipped oder Error |
| Bewertung | beheben, Ausnahme mit Begründung, ungeprüft |
| Verantwortlich | Person, die die Änderung umsetzt |
| Termin | Datum für Umsetzung oder erneute Prüfung |

Lasse Befunde mit Skipped, Error und Investigate offen, bis jemand sie geprüft hat. Was du bewusst nicht behebst, trägst du als Ausnahme mit Begründung und einem Verantwortlichen ein.

## 8. Was zuerst behoben wird

![Entscheidung, welcher Befund zuerst behoben wird](images/fix-priority.de.png)

Ich würde die Befunde danach sortieren, wie viel ein Angreifer damit anfangen kann. Oben stehen die Konten mit Adminrollen. Für alle Admins sollte MFA gelten, am besten mit getrennten Administrationskonten, möglichst wenigen dauerhaften Zuweisungen als Global Administrator und dokumentierten Notfallkonten. Auch die Notfallkonten brauchen eine starke Anmeldemethode, zum Beispiel einen Passkey (FIDO2).

Danach kommt die Anmeldung. Legacy Authentication sollte blockiert sein. Anschließend folgen Conditional-Access-Richtlinien für Adminrollen und dann für alle Benutzer. Ausnahmen bekommen einen Verantwortlichen und ein Ablaufdatum.

Als Nächstes kommen Apps und Zustimmungen. Hat ein Secret keinen bekannten Verantwortlichen, klärst du zuerst, welche Anwendung es nutzt. Entferne ein solches Secret erst nach Freigabe, damit keine laufende Anbindung ausfällt. Prüfe in diesem Schritt auch weitreichende Anwendungsrechte und Zustimmungen für unbekannte Apps.

Bei E-Mail geht es um Weiterleitungen nach extern und um SPF, DKIM und DMARC für die eigenen Domänen. Danach begrenzt du externe Freigaben und den Gastzugriff auf den benötigten Umfang. Bei der Protokollierung schaltest du die Audit-Erfassung ein, falls sie aus ist, und passt die Aufbewahrung an deine Vorgaben an. Den Rest arbeitest du nach der Punktwirkung im Secure Score ab.

Neue oder verschärfte Richtlinien für Conditional Access, auch zum Blockieren von Legacy Authentication, testest du zuerst im Modus Report-only. Nimm die Notfallkonten aus diesen Richtlinien heraus, damit sie im Notfall nicht blockiert werden. Setze pro Änderung nur eine Sache um. Prüfe direkt danach, ob die Änderung greift und der betroffene Ablauf noch funktioniert, bei Conditional Access zum Beispiel die Anmeldung mit einem betroffenen Konto. Anschließend wiederholst du denselben Leselauf. Stört eine Empfehlung einen belegten Geschäftsprozess, bleibt der Befund offen, bis der Fachbereich die Ausnahme schriftlich bestätigt.

## 9. Systeme außerhalb von Microsoft 365

### Mail-Domäne mit Internet.nl

[Internet.nl](https://internet.nl/) testet eine Domain auf SPF, DKIM, DMARC, DNSSEC und TLS. Dafür reicht der Domainname. Mit diesen Befehlen kannst du die DNS-Einträge auch direkt abfragen:

```powershell
Resolve-DnsName example.com -Type TXT
Resolve-DnsName _dmarc.example.com -Type TXT
Resolve-DnsName selector1._domainkey.example.com -Type TXT
```

Einen fehlenden oder zu weiten SPF-Eintrag behebst du als Erstes. DMARC stellst du danach schrittweise von `p=none` auf `p=quarantine` und später auf `p=reject` um, sobald die DMARC-Berichte zeigen, dass alle legitimen Absender bestehen.

### CERT-Bund Reports und Warn- und Informationsdienst

CERT-Bund meldet Auffälligkeiten zu IP-Adressen an die zuständigen Netzbetreiber. Provider sollen ihre betroffenen Kunden darüber informieren. Frage bei deinem Provider nach, ob solche Meldungen eingehen und an welche Adresse sie gehen. Gleiche den [Warn- und Informationsdienst](https://wid.cert-bund.de/) mit deiner Liste der Server und Appliances ab. Meldungen zu Diensten, die aus dem Internet erreichbar sind, haben dabei Vorrang.

### Von außen erreichbare Ports mit Nmap

```bash
nmap -sV --top-ports 1000 -oN extern.txt 203.0.113.10
```

Ersetze `203.0.113.10` durch deine eigene, freigegebene Adresse und starte den Scan von einem Host außerhalb deines Netzes. Ermittle für jeden offenen Port, wer dafür verantwortlich ist und wofür er gebraucht wird. RDP, SMB, Datenbanken und Verwaltungszugänge, die ohne VPN erreichbar sind, schließt du als Erstes.

### Schwachstellenscan mit Greenbone

Die [Greenbone Community Edition](https://greenbone.github.io/docs/latest/22.4/container/) läuft in Containern:

```bash
export DOWNLOAD_DIR=$HOME/greenbone-community-edition && mkdir -p $DOWNLOAD_DIR
curl -f -O -L https://greenbone.github.io/docs/latest/_static/compose.yaml --output-dir "$DOWNLOAD_DIR"
docker compose -f $DOWNLOAD_DIR/compose.yaml pull
docker compose -f $DOWNLOAD_DIR/compose.yaml up -d
```

Die Weboberfläche erreichst du lokal unter https://127.0.0.1. Beim ersten Start wird der Benutzer admin mit dem Passwort admin angelegt. Ändere dieses Passwort direkt danach. Warte dann, bis der Feed abgeglichen ist, und lege ein Ziel und einen Task an. Sortiere die Funde nach Severity. Bearbeite zuerst Funde ab High auf Systemen, die aus dem Internet erreichbar sind.

### Active Directory mit PingCastle

[PingCastle](https://www.pingcastle.com/download/) prüft Active Directory. Für die grundlegende Prüfung reicht ein normales Domänenkonto. Die Community Edition ist für die Prüfung der eigenen Systeme kostenlos, auch für Unternehmen. Wer PingCastle als Teil eines kommerziellen Angebots einsetzt, braucht eine gekaufte Lizenz.

```powershell
.\PingCastle.exe --healthcheck --server example.com
```

Der HTML-Bericht zeigt einen Risikowert und Regeln in den Bereichen Privileged Accounts, Trusts, Stale Objects und Security Anomalies. Je höher der Wert, desto größer das Risiko. Beginne mit den Regeln unter Privileged Accounts, die viele Punkte haben, zum Beispiel wenn zu viele Konten Mitglied in Domain Admins sind.

### Backups mit dem Veeam Security & Compliance Analyzer

In der Konsole von Veeam Backup & Replication startet die Prüfung, sobald du auf dem Tab Home die Schaltfläche Security & Compliance wählst. Einstellungen, die der Empfehlung entsprechen, haben den Status Passed, alle anderen Not implemented. Kümmere dich bei Not implemented zuerst um Zugriffsschutz, Updates und unveränderliche Sicherungen. Teste außerdem regelmäßig eine Rücksicherung.

## 10. Nachprüfung

Nach den ersten Änderungen vergleichst du einmal im Monat den Secure Score und die Recommended actions mit dem vorigen Stand. Wiederhole einmal im Quartal denselben Baseline-Lauf und lege beide Berichte nebeneinander. Nach Änderungen an Conditional Access, Rollen oder Mail-Richtlinien wiederholst du den Lauf in der folgenden Woche.

## Checkliste

- [ ] Freigabe liegt vor, Tenant, ausführende Person und Leserkreis sind festgehalten
- [ ] Lesekonto ist eingerichtet und die Zustimmung zu den Leseberechtigungen ist erteilt
- [ ] Ablage für die Berichte ist festgelegt
- [ ] Secure Score und Recommended actions sind notiert
- [ ] Maester ist gelaufen, die Modulversion ist notiert
- [ ] Befunde stehen mit Bewertung, Verantwortlichem und Termin in der gemeinsamen Liste
- [ ] Die ersten drei Maßnahmen sind festgelegt und freigegeben
- [ ] Umgesetzte Maßnahmen sind mit demselben Leselauf nachgeprüft
- [ ] Mail-Domäne und Systeme außerhalb von Microsoft 365 sind geprüft
- [ ] Termine für die monatliche und vierteljährliche Wiederholung stehen fest
