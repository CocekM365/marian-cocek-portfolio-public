# Migrating Apple devices to Intune

> Language: English · [Deutsche Fassung](README.de.md)

Lab project with synthetic data. PowerShell 7 and Pester.

Two separate parts: a read-only acceptance check per stage and an action that requests an ADE sync and reads back. The lab covers the route through reset and re-enrollment.

## Two parts, kept apart

```mermaid
flowchart LR
  ABM["Assignment in ABM"]
  SYNC["Request ADE sync<br/>Invoke-AdeTokenSync"]
  RB{"New sync visible<br/>on read-back?"}
  SO["SyncObserved"]
  RQ["Requested<br/>status not confirmed"]
  ACC["Acceptance per stage<br/>Get-MigrationAcceptance"]
  AOK["Accepted"]
  AF["Failed or Incomplete<br/>with the first open stage"]
  ABM --> SYNC
  SYNC --> RB
  RB -->|yes| SO
  RB -->|no| RQ
  ACC -->|all stages Pass| AOK
  ACC -->|otherwise| AF

  classDef blue fill:#dbeafe,stroke:#1d4ed8,color:#1e3a8a,stroke-width:2px;
  classDef green fill:#e6f4ea,stroke:#188038,color:#174b2b,stroke-width:2px;
  classDef amber fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:2px;
  classDef red fill:#fee2e2,stroke:#b91c1c,color:#7f1d1d,stroke-width:2px;
  classDef violet fill:#ede9fe,stroke:#6d28d9,color:#4c1d95,stroke-width:2px;
  classDef gray fill:#f1f5f9,stroke:#64748b,color:#0f172a,stroke-width:2px;
  class SYNC,ACC blue;
  class SO,AOK green;
  class RB,RQ amber;
  class AF red;
  class ABM gray;
  linkStyle default stroke:#64748b,stroke-width:1.5px;
```

## Read only: the acceptance

`Get-MigrationAcceptance` rates every stage of a device as Pass, Fail or Unknown. The stages are ABM assignment, enrollment in Intune, profile, apps, compliance and SSO. A missing stage is Unknown and not Pass. SSO is a stage of its own, because installed apps do not prove a sign-in. The result is Accepted, Failed or Incomplete, plus the first open stage in process order. The function only reads the values passed in and queries nothing.

## With write effect: the ADE sync

`Invoke-AdeTokenSync` reads the token list, remembers the timestamp of the last sync, triggers the sync and then reads back up to three times. The result is SyncObserved, Requested, Failed, NotFound, Ambiguous or Cancelled. Requested means the request was accepted and no new sync is visible. That does not count as a success. HTTP status, result and message are separate fields. With `-WhatIf` the function reads the token list and triggers no sync. The call uses the beta endpoint of Graph, which can change.

## Permissions

In this version the sync needs DeviceManagementServiceConfig.ReadWrite.All. That is far-reaching, because it allows write access to the enrollment configuration and with it to more than the sync. I do not know a narrower permission for exactly this action and did not verify one. Whoever needs the action should assign it to an app registration of its own that serves only that purpose and not give the permission to the audit. The acceptance itself needs no permission, because it queries nothing.

## Limits

14 Pester tests run with a replaced Graph transport under PowerShell 7 on Linux. An acceptance against the real Graph API was not carried out. The lab covers reset and re-enrollment. Whether a switch without a reset is possible or faster was not investigated.

```powershell
Import-Module ./code/AppleMigration.psm1
$device = [pscustomobject]@{ Device = 'IPAD-LAB01'; AbmAssigned = 'Pass'; IntuneEnrolled = 'Pass'; ProfileApplied = 'Pass'; AppsInstalled = 'Pass'; Compliant = 'Pass'; SsoVerified = 'Fail' }
Get-MigrationAcceptance -Device $device | Format-List Device, Result, FirstOpenStage
```
