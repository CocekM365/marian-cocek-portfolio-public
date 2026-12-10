# Beispielbericht mit neutralen Testdaten

Läuft ohne Tenant und ohne Netzwerk. DNS-Antworten und Richtlinien sind Testdaten.

Laufstatus: Completed. Prüfpunkte: 11, OK: 5, Befunde: 2, nicht prüfbar: 4.

| Ziel | Bereich | Prüfpunkt | Status | Schweregrad | Detail |
|---|---|---|---|---|---|
| contoso.com | Mail | SPF | OK | Info | 1 DNS lookup in total |
| contoso.com | Mail | DMARC | Finding | Low | p=quarantine, next step reject after sender inventory |
| contoso.com | Mail | DKIM configuration | OK | Info | Signing enabled in the service |
| contoso.com | Mail | DKIM DNS | OK | Info | 1 of 2 selectors published |
| fabrikam.com | Mail | SPF | NotCheckable | Info | DNS lookup failed for fabrikam.com |
| fabrikam.com | Mail | DMARC | NotCheckable | Info | DNS lookup failed |
| fabrikam.com | Mail | DKIM configuration | NotCheckable | Info | Service configuration not reported |
| fabrikam.com | Mail | DKIM DNS | NotCheckable | Info | No selector could be resolved |
| Sample-Tenant | Identity | Block legacy authentication | OK | Info |  |
| Sample-Tenant | Identity | MFA for all users | Finding | Medium | Enforced MFA policy for All users has exclusions beyond the emergency accounts or does not cover all cloud apps |
| Sample-Tenant | Identity | Emergency access excluded | OK | Info |  |
