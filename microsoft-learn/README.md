# Microsoft Learn & Certification Roadmaps

> Language: English · [Deutsche Version](README.de.md)

This area turns my study notes and lab experience into an original, maintainable knowledge base for Microsoft endpoint management, Microsoft 365 administration, identity, security, and Windows Server hybrid infrastructure.

Last reviewed: 12 October 2026  
Important: Certification status and exam objectives change. Verify the official Microsoft Learn page before planning an exam.

## Start here

- [Combined roadmap: Microsoft Cloud, Endpoints & Hybrid Infrastructure](Roadmap_Microsoft_Cloud_and_Hybrid_Infrastructure.md)
- [Lab catalogue based on my study exercises](Lab_catalogue_from_study_exercises.md)
- [MD-102, Endpoint Administrator](MD-102_Endpoint_Administrator.md)
- [MS-102, Microsoft 365 Administrator](MS-102_Microsoft_365_Administrator.md)
- [AZ-800, Windows Server Hybrid Core Infrastructure (archive)](AZ-800_Windows_Server_Hybrid_Core_Infrastructure.md)
- [AZ-801, Windows Server Hybrid Advanced Services (archive)](AZ-801_Windows_Server_Hybrid_Advanced_Services.md)

## Certification status at review date

| Exam | Status on 12 Oct 2026 | How this repository uses the material |
|---|---|---|
| MD-102 | Active, use the current official Skills Measured guide | Primary current certification track |
| MS-102 | Official English exam page lists 30 Nov 2026, localized guide wording may differ | Check the current exam booking page before planning, retain concepts as Microsoft 365 administration knowledge afterward |
| AZ-800 | Retired 30 Sep 2026 | Technical reference for Windows Server hybrid infrastructure, not an active exam plan |
| AZ-801 | Retired 30 Sep 2026 | Technical reference for security, resilience and recovery, not an active exam plan |

Official status and objectives:
- [MD-102 study guide](https://learn.microsoft.com/de-de/credentials/certifications/resources/study-guides/md-102)
- [MS-102 study guide](https://learn.microsoft.com/de-de/credentials/certifications/resources/study-guides/ms-102)
- [AZ-800 study guide](https://learn.microsoft.com/de-de/credentials/certifications/resources/study-guides/az-800)
- [AZ-801 study guide](https://learn.microsoft.com/de-de/credentials/certifications/resources/study-guides/az-801)
- [Microsoft retired exams and courses](https://learn.microsoft.com/de-de/credentials/certifications/retired-courses)

## How the source material is handled

The uploaded archives include course presentations, exercise sheets, lab instructions, sample tenant data, CSV files and reference notes. They are used to identify subjects and practical skills-not copied into this public repository. Published content is newly written and does not include original WBS branding, course slides, exercise PDFs, user lists, tenant data, original exam questions or answer keys.

Some lab topics refer to older products or workflows. Those are marked as legacy and compared with current Microsoft Learn guidance before being used as recommendations.

## Learning workflow

1. Read the relevant official Microsoft Learn objectives.
2. Review the topic summary in this repository.
3. Complete a lab in an isolated test environment using synthetic names and data.
4. Record the goal, prerequisites, expected result, troubleshooting evidence and cleanup.
5. Re-check official documentation when a portal, feature, license or product lifecycle changes.
6. Mark a topic complete only after being able to explain it and demonstrate it-not merely after reading it.

## Quality and security rules

- Use least privilege, test tenants and test devices.
- No production changes without authorization, review and a rollback plan.
- Never commit secrets, certificates, tokens, tenant exports, personal data or employer-specific identifiers.
- Prefer Microsoft Graph and supported administration interfaces over obsolete modules or undocumented endpoints.
- Treat exam objectives as a scope guide, not a substitute for hands-on experience.
