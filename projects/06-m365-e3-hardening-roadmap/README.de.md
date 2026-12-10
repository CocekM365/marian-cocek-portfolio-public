# Härtungsroadmap für Microsoft 365 E3

> Sprache: Deutsch · [English version](README.en.md)

Prüfwerkzeug für eine Roadmap von Sicherheitsmaßnahmen auf Basis von Microsoft 365 E3, als Referenzimplementierung in PowerShell 7 mit Pester und neutralen Testdaten. Jede Maßnahme trägt Ist, Ziel, Lizenz, Pilot, Rollout und Kontrollpunkt. Eine Maßnahme ohne vorhandene Lizenz darf nur Idea oder Planned sein.

## Stufen

```mermaid
flowchart LR
  I["Idea"]
  P["Planned"]
  PI["Pilot"]
  A["Audit"]
  E["Enforced"]
  R["Rollout"]
  LIC["Lizenz fehlt:<br/>nur Idea oder Planned"]
  I --> P
  P --> PI
  PI --> A
  A --> E
  E --> R
  LIC -.-> P

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef red fill:#fee2e2,stroke:#b91c1c,color:#7f1d1d,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class P,PI blue;
  class E,R green;
  class A amber;
  class LIC red;
  class I gray;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

## Lizenzmatrix als Arbeitsgrundlage

Die Tabelle ist eine Arbeitsgrundlage und keine Lizenzberatung. Lizenzumfang und Bereitstellung ändern sich, deshalb vor jeder Entscheidung die aktuelle Microsoft-Dokumentation und den eigenen Tenant prüfen (Quellen unten).

| Baustein | Referenz Microsoft 365 E3 | Zusätzlich (E5 oder Add-on) | Hinweis |
|---|---|---|---|
| Intune | Plan 1 | Erweiterungen laut Microsoft-Ankündigung für E3 und E5 | Umfang und Zeitpunkt der Bereitstellung im Tenant prüfen |
| Entra ID | P1 mit Conditional Access und Authentifizierungsstärken | P2 mit risikobasiertem Conditional Access, ID Protection, PIM | Access Reviews je nach Paket prüfen |
| Defender for Endpoint | Plan 1 | Plan 2 mit EDR und Hunting | Paketzuordnung laut Lizenzdokumentation prüfen |
| Defender for Office 365 | Exchange Online Protection | Plan 1 und 2 | Eine Aufnahme von Plan 1 in E3 laut Ankündigung gegen die Servicebeschreibung prüfen |
| Purview | DLP für Exchange, SharePoint und OneDrive, manuelle Labels, Aufbewahrung, Audit Standard | Auto-Labeling, Endpoint-DLP, Audit Premium, Insider Risk | je Funktion prüfen |

## Reihenfolge und Regeln

Die Reihenfolge schöpft zuerst aus, was die vorhandene Lizenz enthält: Identität, Geräte, Mail, Härtung, Updates, Daten, Überblick, danach Add-ons. Neue Conditional-Access-Richtlinien laufen zuerst im Berichtsmodus, Attack-Surface-Reduction-Regeln zuerst im Audit. Ohne ausgenommene Notfallkonten kann eine Richtlinie den Mandanten aussperren. Jede Maßnahme bekommt einen messbaren Kontrollpunkt.

`Test-HardeningMeasure` prüft Lizenz, Stufen, Pilotgruppe, Audit vor Erzwingen und Quelle je Maßnahme. `roadmap.example.json` ist eine erfundene Beispiel-Roadmap, `Get-RoadmapReport` erzeugt daraus den Bericht. 13 Pester-Tests, getestet unter PowerShell 7 auf Linux.

## Ausführen

```powershell
Import-Module ./code/HardeningRoadmap.psm1
Import-HardeningRoadmap -Path ./code/roadmap.example.json |
    Test-HardeningMeasure -AvailableLicenses 'E3' | Where-Object { -not $_.Valid }
```

## Quellen

- [Entra-Lizenzen P1 und P2](https://learn.microsoft.com/en-us/entra/fundamentals/licensing)
- [Neuerungen in Microsoft Intune](https://learn.microsoft.com/en-us/intune/whats-new/)
- [Defender for Office 365, Servicebeschreibung](https://learn.microsoft.com/en-us/office365/servicedescriptions/office-365-advanced-threat-protection-service-description)
- [Authentifizierungsstärken](https://learn.microsoft.com/en-us/entra/identity/authentication/concept-authentication-strengths)
- [Notfallkonten](https://learn.microsoft.com/en-us/entra/identity/role-based-access-control/security-emergency-access)
- [Preset Security Policies](https://learn.microsoft.com/en-us/defender-office-365/preset-security-policies)
- [Microsoft Secure Score](https://learn.microsoft.com/en-us/defender-xdr/microsoft-secure-score)
