# Study paper on CI/CD in a DevSecOps context

> Language: English · [Deutsche Fassung](02_studienarbeit.md)

In the second part of the module on the fundamentals of academic research and writing I wrote a paper in 2026. The version described here is from November 2026. The paper was graded 1 (45 of 50 points).

This page contains the subject foundations and a description of the method.

## Topic and research question

Title: Technical and security-related reasons for CI/CD in a DevSecOps context

Research question: From the point of view of IT professionals, what technical and security-related reasons support a move from a central script store to Git with a CI/CD pipeline, and what risks and safeguards do they associate with that move?

## Technical and security-related foundations

### Script-based automation

Many routine administrative tasks can be carried out through graphical user interfaces. As administrative processes become more specialized and more complex, the effort of doing them by hand increases. Recurring administrative tasks are therefore often automated with PowerShell (see Microsoft 2026a). Scripts are written in which the commands required for a given process run in a defined order.

PowerShell is modular and allows different modules and application programming interfaces (APIs) to be included (see Microsoft 2026a). The functions required for a concrete administrative task can therefore be added in a targeted way.

As the number of automated tasks grows, an IT team needs a central way to provide the scripts in use. One simple option is a central file store. Authorized people can use the scripts together and adapt them when needed.

As the number of scripts grows, however, limits appear in how they are managed. Finding a particular script can become time-consuming in a large folder structure. In addition, changes are only partly traceable. When scripts are changed, those changes are not recorded automatically and completely inside the script files. When several people edit the same scripts, it can therefore be hard to see when a change was made, what was adapted, and which earlier version was in use (see Chacon and Straub 2014).

A further challenge follows from the ongoing development of the PowerShell modules in use. Scripts can depend on particular modules, functions or syntax. If modules are developed further, replaced or withdrawn, existing scripts may need to be adapted. Otherwise there is a risk that a script will no longer run as intended because its prerequisites have changed (see Microsoft 2026b).

A central file store is therefore a simple way to provide PowerShell scripts and to use them together. As the number and complexity of automations grow, it can reach its limits, especially with regard to versioning, traceability, maintainability and controlled further development.

### Git

Git is a distributed version control system that can version changes to files, for example program code and scripts, and record them in a traceable way (see Chacon and Straub 2014). The work takes place in repositories (repos for short). Changes to the files they contain can be recorded in a history through commits (see Chacon and Straub 2014).

A commit is a defined version of the files being worked on. A commit message can record why a change was made and what the adaptation contains. Different development states of a script can therefore be traced and, where needed, compared (see Chacon and Straub 2014).

One example is the adaptation of a PowerShell script to a new requirement. The person doing the work makes the necessary changes to the script and then creates a commit. The commit message can record which requirement was implemented and which function of the script was changed. Alongside the changed script, a traceable record of that development state is created.

A major advantage of version control is that earlier versions can be restored. Different versions can also be compared, so changes between development states become visible. By using separate development branches, different versions of a script can be developed in isolation without changing the existing baseline (see Chacon and Straub 2014).

### CI/CD pipelines

A Git-based version control system can hold scripts and record changes in a traceable way. In addition, review steps can be used to check changes before they are processed further. A CI/CD pipeline extends this process with automated flows for checking and deploying scripts.

A change to a PowerShell script can therefore be checked automatically after the commit, before further deployment steps follow.

For quality assurance, automated tests can be used inside the pipeline. For PowerShell scripts, Pester is one such option. Additional checks can be added to detect security-relevant content such as credentials stored by mistake. Errors and certain security risks can thus be found within the automated process, before a script is deployed further (see Microsoft 2026f, OWASP Foundation 2025).

### Security requirements and risks

The term DevSecOps underlines the security relevance of this process. When different systems work together, different technical requirements and views of security have to be taken into account (see Zhao et al. 2024, Rajapakse et al. 2022).

With the move from a file-based script store to a Git repository and an automated CI/CD pipeline, the security architecture changes. The number of components and interfaces that have to be considered increases. In particular, credentials, keys or passwords must not be stored directly in the scripts. A secret committed to a repository by mistake can, if it is accessible, lead to a compromise of the affected credentials (see OWASP Foundation 2026).

The security of the pipeline itself also has to be considered. In this model, changes to scripts are processed automatically and can trigger later actions. Manipulation of source code, pipeline configuration or dependencies can therefore affect subsequent execution. The relevance of supply-chain risks is illustrated by the attack on the Notepad++ update process, which ran from June to December 2025. Attackers compromised the infrastructure of a hosting provider and were able to redirect update traffic to systems they controlled (see Landesamt für Verfassungsschutz Baden-Württemberg 2026).

Access to a repository should be restricted to authorized people and systems. Besides technical safeguards, the protection of personal data has to be considered. Where, for example, e-mail addresses or other personal information are not required for the actual function of a script, they should not be stored permanently in the source code, but replaced by suitable variables or configuration values (see OWASP Foundation 2026).

Role-based access control (RBAC) allows permissions to be assigned according to defined tasks and responsibilities. Access to projects, repositories and further resources can thus be limited to the permissions actually required.

## Method

The study is qualitative. The aim was to capture technical and security-related reasons for a move from a central script store to Git with a CI/CD pipeline, including perceived risks and safeguards. The subject was professional perspectives on this kind of change (see Döring 2023).

As the method of data collection I used written, guide-based interviews. The participants answered the guide questions in writing and in their own words. The guide kept the central topics comparable across all interviews and still left room for individual experience (see Renner and Jacob 2020). The questions were ordered so that experience with storing and providing scripts was collected first. Perceived advantages, requirements for a future solution and possible security risks came later. The aim was to avoid presenting a particular technical solution as the expected result at the outset.

I analysed the written answers with qualitative content analysis as described by Mayring. The analysis addresses fixed communication and proceeds in a systematic, rule-based and theory-led way, so that others can follow the path (see Mayring 2022).

The starting point was a category system that I derived from the research question and the subject foundations before the interviews. I applied the technique of structuring in the form of deductive category application (see Mayring 2022). Each category had a definition, an anchor example and a coding rule. During the analysis I checked whether the categories were distinct enough for the material collected.

The coding unit was the unit of meaning, usually a complete sentence, or a single bullet where the answers were written as bullet points. The context unit was the full answer to a guide question. Assignments kept the original meaning of the statements.

For the practical work and the documentation I used the software QCAmap. It supported the organization of the analysis and the documentation of the assignments. The academic analysis and interpretation remained mine.

I aimed for quality of data collection through a uniform guide, open questions and transparent documentation of the procedure. The interview questions were derived from the research question. I did not carry out an independent second coding. The material was coded by one person. In this data collection there were no follow-up questions. The study makes no claim to statistical representativeness.

## What is not published here

I am not publishing the results of the interview analysis, the conclusions or any recommendations. The reason is anonymization and the avoidance of attack surface. The full text, the appendices, the interview texts, the coding records and all personal data remain unpublished.

## Literature I used as orientation

Chacon, S. and Straub, B. (2014). Pro Git (2nd ed.). Apress. DOI: 10.1007/978-1-4842-0076-6.

Döring, N. (2023). Forschungsmethoden und Evaluation in den Sozial- und Humanwissenschaften (6th ed.). Springer. DOI: 10.1007/978-3-662-64762-2.

Landesamt für Verfassungsschutz Baden-Württemberg (2026). Erfolgreicher Angriff auf Notepad++ durch einen staatlichen Akteur. Security advisory dated 03.02.2026. https://www.verfassungsschutz-bw.de/,Lde/Startseite/Arbeitsfelder/Erfolgreicher+Angriff+auf+Notepad_+durch+einen+staatlichen+Akteur (accessed 30.11.2026).

Mayring, P. (2022). Qualitative Inhaltsanalyse. Grundlagen und Techniken (13th ed.). Beltz.

Microsoft (2026a). Was ist PowerShell? Microsoft Learn. https://learn.microsoft.com/de-de/powershell/scripting/overview?view=powershell-7.6 (accessed 30.11.2026).

Microsoft (2026b). about_Module_Manifests. Microsoft Learn. https://learn.microsoft.com/de-de/powershell/module/microsoft.powershell.core/about/about_module_manifests?view=powershell-7.6 (accessed 11.09.2026).

Microsoft (2026f). PowerShell Gallery Publishing Guidelines and Best Practices. Microsoft Learn. https://learn.microsoft.com/en-us/powershell/gallery/concepts/publishing-guidelines?view=powershellget-3.x (accessed 30.11.2026).

OWASP Foundation (2025). OWASP Top 10 CI/CD Security Risks. https://owasp.github.io/www-project-top-10-ci-cd-security-risks/ (accessed 11.09.2026).

OWASP Foundation (2026). CI/CD Security Cheat Sheet. https://cheatsheetseries.owasp.org/cheatsheets/CI_CD_Security_Cheat_Sheet.html (accessed 30.11.2026).

Rajapakse, R. N., Zahedi, M., Babar, M. A. and Shen, H. (2022). Challenges and solutions when adopting DevSecOps: A systematic review. Information and Software Technology, 141, article 106700. DOI: 10.1016/j.infsof.2021.106700.

Renner, K.-H. and Jacob, N.-C. (2020). Das Interview. Springer. DOI: 10.1007/978-3-662-60441-0.

Zhao, X., Clear, T. and Lal, R. (2024). Identifying the primary dimensions of DevSecOps: A multi-vocal literature review. Journal of Systems and Software, 214, article 112063. DOI: 10.1016/j.jss.2024.112063.
