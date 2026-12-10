# SharePoint-Sites und Teams per Antrag

> Sprache: Deutsch · [English version](README.en.md)

Architekturkonzept mit Referenzcode für SharePoint-Sites und Teams per Antrag, umgesetzt in PowerShell 7 mit Pester und neutralen Testdaten. Ein Antrag erzeugt einen geordneten Plan für Site, Team, Bibliotheken und Freigaberegeln. Der Code zeigt Validierung, Planung und den HTTP-Einstieg einer Azure Function. Die Ausführung der Schritte ist nicht Teil des Codes.

## Ablauf

```mermaid
flowchart LR
  REQ["Antrag"]
  FN["HTTP-Trigger<br/>prüft nur"]
  V{"Gültig?"}
  E400["HTTP 400<br/>mit Fehlerliste"]
  Q["Queue<br/>HTTP 202"]
  WK["Worker führt Plan aus<br/>erster Schritt, der nicht Done ist"]
  REQ --> FN
  FN --> V
  V -->|ja| Q
  V -->|nein| E400
  Q --> WK

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef red fill:#fee2e2,stroke:#b91c1c,color:#7f1d1d,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class FN,WK blue;
  class V amber;
  class E400 red;
  class Q violet;
  class REQ gray;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

## Idempotenz, genau gesagt

Der Plan benutzt einen Alias, der aus Projektnummer und Titel abgeleitet wird (Umlaute und Sonderzeichen werden fest umgeschrieben). Der Alias ist der stabile Schlüssel, nach dem ein Worker vor dem Anlegen suchen kann. `Get-NextProvisioningStep` liefert den ersten Schritt, der nicht Done ist, so setzt ein Lauf nach einem Fehler dort an. Das beweist die Wiederholbarkeit der Planlogik und nicht die der Ausführung. Offen und nicht getestet sind der Abbruch zwischen Anlegen und Speichern des Status, doppelte Zustellung aus der Queue und zwei Worker gleichzeitig. Ein Worker müsste dafür vor jedem Schritt über den Alias prüfen, ob das Objekt existiert.

## Berechtigungen und Trade-offs

- Die Function enthält kein Geheimnis und läuft mit einer Managed Identity.
- Die Rechte dieser Identität sind der heikle Teil. Ein Recht wie Group.ReadWrite.All wäre breit. Sites.Selected begrenzt den Zugriff auf SharePoint auf einzelne Sites. Der Referenzcode legt keine Rechte fest.
- Die Vorlage bestimmt die Freigaben. Ohne Gäste in der Vorlage lässt der Plan keinen Antrag mit Gästen durch. Die Site darf strenger sein als der Mandant und nicht freizügiger.
- Annahme und Ausführung getrennt: Die Antwort bleibt schnell, dafür braucht es eine Queue und einen Worker.
- Mindestens zwei Besitzer, damit eine Site nicht verwaist, wenn einer geht.

## Grenzen und Ausführen

18 Pester-Tests, darunter ein Test des echten `run.ps1` mit ersetzten Bindings, unter PowerShell 7 auf Linux. Kein Lauf in Azure, kein Zugriff auf SharePoint oder Teams.

```powershell
Import-Module ./code/Provisioning.psm1
$request = [pscustomobject]@{
    Template = 'project'; Title = 'Sample Project'; ProjectNumber = 'P-2026-014'
    Owners = @('owner1@contoso.com', 'owner2@contoso.com'); AllowGuests = $true; RequestedBy = 'requester@contoso.com'
}
Test-ProvisioningRequest -Request $request
(New-ProvisioningPlan -Request $request).Steps | Format-Table Order, Step, Target
```
