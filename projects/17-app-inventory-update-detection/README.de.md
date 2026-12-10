# Anwendungsinventar und Update-Erkennung

> Sprache: Deutsch · [English version](README.en.md)

Referenzimplementierung eines Anwendungsinventars mit Update-Erkennung, umgesetzt in PowerShell 7 mit Pester und neutralen Testdaten. Das Inventar entsteht aus Listen erkannter Apps und wird gegen die Mindestversionen eines Katalogs verglichen, dazu kommt ein Paketvorschlag. Die Zahlen einer Quelle werden nicht mit denen einer anderen addiert.

## Ablauf

```mermaid
flowchart LR
  B["Lesende Batch-Anfragen<br/>höchstens 20, nur GET"]
  M["Zusammenführen<br/>Name normalisieren,<br/>Gerät einmal zählen"]
  Q{"Version lesbar<br/>und Katalogeintrag da?"}
  O["Outdated oder Current"]
  NC["NotCheckable oder<br/>NotInCatalog"]
  P["Paketvorschlag<br/>nur aus Katalogdaten"]
  B --> M
  M --> Q
  Q -->|ja| O
  Q -->|nein| NC
  O --> P

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef red fill:#fee2e2,stroke:#b91c1c,color:#7f1d1d,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class B,M blue;
  class O green;
  class Q amber;
  class NC red;
  class P violet;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

## Entscheidungen

- Namen werden zum Gruppieren normalisiert (Schreibweise, Architekturzusatz), der Originaltext bleibt für den Bericht.
- Jedes Gerät zählt je App einmal, auch wenn es mehrere Versionen meldet.
- Eine Version, die sich nicht lesen lässt, ist NotCheckable und nie Current.
- Zeilen ohne Namen, Hersteller oder Gerät werden verworfen und nicht unter einem leeren Schlüssel gruppiert.
- Eine Graph-Batch-Anfrage enthält nur GET und höchstens 20 Anfragen.
- Ein Paketvorschlag mit Installationsbefehl entsteht nur aus Katalogdaten. Fehlt der Schalter für die stille Installation, geht der Eintrag zur manuellen Prüfung.

## Grenzen und Ausführen

Die Anfragen werden aufgebaut und nicht gesendet. Es gibt keinen Zugriff auf Intune und keine Paketierung, nur den Vorschlag. Der Katalog im Beispiel ist erfunden. 11 Pester-Tests unter PowerShell 7 auf Linux.

```powershell
Import-Module ./code/AppInventory.psm1
$rows = @(
    [pscustomobject]@{ DeviceId = 'd1'; Name = 'Sample Viewer'; Publisher = 'Contoso Software'; Version = '1.9.4' }
    [pscustomobject]@{ DeviceId = 'd2'; Name = 'Sample Viewer'; Publisher = 'Contoso Software'; Version = '2.1.0' }
)
$catalog = @{ 'contoso software|sample viewer' = @{ MinimumVersion = '2.0'; Installer = 'viewer-setup.exe'; SilentSwitch = '/quiet' } }
Get-AppUpdateStatus -Inventory (Merge-AppInventory -Rows $rows) -Catalog $catalog
```
