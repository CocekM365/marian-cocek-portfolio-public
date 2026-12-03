# [Projekttitel]

> Status: [im Betrieb / im Einsatz / Plan / Lab / Konzept / …]  
> Projekttyp: [Berufliche Erfahrung, anonymisiert / Lab / Konzept / Studium / …]  
> Zeitraum: [MM/JJJJ, MM/JJJJ oder Lab-Fassung MM/JJJJ]  
> Rolle: [Rolle]  
> English version: [README.en.md](README.en.md)

## Ausgangslage und Ziel

Beschreibe kurz das Problem und das Ziel. Behaupte keinen produktiven Einsatz, der nicht belegt ist.

## Vorgehen und Architektur

Erkläre den Ansatz, die wichtigen Entscheidungen und das Zusammenspiel der Teile. Ergänze nur dann ein Diagramm, wenn es sicher veröffentlicht werden kann.

```mermaid
flowchart LR
    A[Eingabe] --> B[Verarbeitung]
    B --> C[Ergebnis]
```

## Verlauf und Meilensteine

| Zeitpunkt | Meilenstein |
|---|---|
| [MM/JJJJ oder Lab-Verlauf] | [Was in diesem Schritt entstanden ist] |

Unbelegte Zeitangaben als Lab-Verlauf formulieren, nicht schätzen.

## Ergebnis und Lessons Learned

### Ergebnis

Beschreibe, was tatsächlich vorliegt. Keine unbelegten Ergebnisse.

### Lessons Learned

- [Erkenntnis 1]
- [Erkenntnis 2]

## Tech-Stack

[Technologien, durch Mittelpunkte getrennt]

## Repräsentativer Code

| Datei | Inhalt |
|---|---|
| [`code/Modul.psm1`](code/Modul.psm1) | [Kurzbeschreibung] |
| [`code/tests/Modul.Tests.ps1`](code/tests/Modul.Tests.ps1) | Pester-Tests |

```powershell
Import-Module ./code/Modul.psm1
# kurzes, mit synthetischen Daten lauffähiges Beispiel
```

## Grenzen der Veröffentlichung

Nicht enthalten: Tenant-URLs, echte Organisationsnamen, Benutzerlisten, Zugangsdaten, interne Pfade oder Konfiguration. Labs verwenden synthetische Daten.
