# Studienarbeit zu CI/CD im DevSecOps-Kontext

> Sprache: Deutsch · [English version](02_study_paper_cicd_devsecops.en.md)

Im zweiten Teil des Moduls Grundlagen wissenschaftlichen Arbeitens habe ich 2026 eine schriftliche Ausarbeitung erstellt. Stand der hier beschriebenen Fassung ist November 2026. Die Arbeit wurde mit Note 1 (45 von 50 Punkten) bewertet.

Diese Seite enthält die fachlichen Grundlagen und die Beschreibung der Methode.

## Thema und Forschungsfrage

Titel: Technische und sicherheitsbezogene Gründe für CI/CD im DevSecOps-Kontext

Forschungsfrage: Welche technischen und sicherheitsbezogenen Gründe sprechen aus Sicht von IT-Fachkräften für den Wechsel von einer zentralen Skriptablage zu Git mit einer CI/CD-Pipeline, und welche Risiken und Schutzmaßnahmen verbinden sie damit?

## Technische und sicherheitsbezogene Grundlagen

### Skriptbasierte Automatisierung

Viele Standardaufgaben in der IT-Administration lassen sich über grafische Benutzeroberflächen durchführen. Mit zunehmender Spezialisierung und Komplexität administrativer Prozesse steigt jedoch der Aufwand für deren manuelle Ausführung. Wiederkehrende administrative Aufgaben werden daher häufig mithilfe von PowerShell automatisiert (vgl. Microsoft 2026a). Hierzu werden Skripte erstellt, in denen die für einen bestimmten Prozess erforderlichen Befehle in einer definierten Reihenfolge ausgeführt werden.

PowerShell ist modular aufgebaut und ermöglicht die Einbindung unterschiedlicher Module und Programmierschnittstellen (APIs) (vgl. Microsoft 2026a). Dadurch können für eine konkrete administrative Aufgabe gezielt die erforderlichen Funktionen eingebunden werden.

Für ein IT-Team entsteht durch die zunehmende Anzahl automatisierter Aufgaben die Notwendigkeit, die verwendeten Skripte zentral bereitzustellen. Eine einfache Möglichkeit ist eine zentrale Dateiablage. Berechtigte können die Skripte gemeinsam nutzen und bei Bedarf anpassen.

Mit zunehmender Anzahl von Skripten entstehen jedoch Einschränkungen bei der Verwaltung. Die Suche nach bestimmten Skripten kann bei einer umfangreichen Ordnerstruktur aufwendig werden. Darüber hinaus ist die Nachvollziehbarkeit von Änderungen nur eingeschränkt gegeben. Werden Skripte verändert, werden diese Änderungen innerhalb der Skriptdateien nicht automatisch und vollständig dokumentiert. Dadurch kann bei mehreren Bearbeitenden schwer nachvollziehbar sein, wann eine Änderung vorgenommen wurde, welche Anpassung erfolgt ist und welcher vorherige Stand des Skripts verwendet wurde (vgl. Chacon/Straub 2014).

Eine weitere Herausforderung ergibt sich aus der Weiterentwicklung der eingesetzten PowerShell-Module. Skripte können von bestimmten Modulen, Funktionen oder Syntaxelementen abhängig sein. Werden verwendete Module weiterentwickelt, ersetzt oder nicht mehr unterstützt, kann dies dazu führen, dass bereits vorhandene Skripte angepasst werden müssen. Andernfalls besteht das Risiko, dass ein Skript aufgrund veränderter Voraussetzungen nicht mehr wie vorgesehen ausgeführt werden kann (vgl. Microsoft 2026b).

Damit zeigt sich, dass eine zentrale Dateiablage eine einfache Möglichkeit zur Bereitstellung und gemeinsamen Nutzung von PowerShell-Skripten darstellt. Mit zunehmender Anzahl und Komplexität der Automatisierungen kann sie jedoch insbesondere hinsichtlich Versionierung, Nachvollziehbarkeit, Wartbarkeit und kontrollierter Weiterentwicklung an Grenzen stoßen.

### Git

Git ist ein verteiltes Versionsverwaltungssystem, mit dem Änderungen an Dateien, beispielsweise Programmcode und Skripten, versioniert und nachvollziehbar dokumentiert werden können (vgl. Chacon/Straub 2014). Die Arbeit erfolgt innerhalb sogenannter Repositories (kurz: Repos). Änderungen an den darin enthaltenen Dateien können über sogenannte Commits in einer Änderungshistorie festgehalten werden (vgl. Chacon/Straub 2014).

Ein Commit stellt dabei einen definierten Versionsstand der bearbeiteten Dateien dar. Über eine Commit-Nachricht kann festgehalten werden, aus welchem Grund eine Änderung vorgenommen wurde und welchen Inhalt die Anpassung umfasst. Dadurch können verschiedene Entwicklungsstände eines Skripts nachvollzogen und bei Bedarf miteinander verglichen werden (vgl. Chacon/Straub 2014).

Ein Beispiel hierfür ist die Anpassung eines PowerShell-Skripts aufgrund einer neuen Vorgabe. Die bearbeitende Person nimmt die erforderlichen Änderungen am Skript vor und erstellt anschließend einen Commit. In der zugehörigen Commit-Nachricht kann festgehalten werden, welche Vorgabe umgesetzt wurde und welche Funktion des Skripts angepasst wurde. Dadurch entsteht neben dem geänderten Skript eine nachvollziehbare Dokumentation des entsprechenden Entwicklungsstandes.

Ein wesentlicher Vorteil der Versionsverwaltung ist die Wiederherstellbarkeit vorheriger Versionsstände. Darüber hinaus können unterschiedliche Versionsstände miteinander verglichen werden, wodurch sich Änderungen zwischen den einzelnen Entwicklungsständen nachvollziehen lassen. Durch die Verwendung verschiedener Entwicklungszweige (Branches) besteht zudem die Möglichkeit, unterschiedliche Versionen eines Skripts getrennt voneinander weiterzuentwickeln, ohne den bestehenden Entwicklungsstand zu verändern (vgl. Chacon/Straub 2014).

### CI/CD-Pipelines

Eine Git-basierte Versionsverwaltung kann Skripte aufnehmen und Änderungen nachvollziehbar dokumentieren. Zusätzlich können Prüfschritte wie Reviews genutzt werden, um Änderungen vor ihrer weiteren Verarbeitung zu prüfen. Eine CI/CD-Pipeline erweitert diesen Prozess um automatisierte Abläufe für die Prüfung und Bereitstellung der Skripte.

Eine Änderung an einem PowerShell-Skript kann dadurch nach dem Commit automatisiert einer Prüfung unterzogen werden, bevor weitere Bereitstellungsschritte erfolgen.

Für die Qualitätssicherung können innerhalb der Pipeline automatisierte Tests eingesetzt werden. Bei PowerShell-Skripten bietet sich hierfür beispielsweise Pester an. Zusätzlich können eigene Prüfungen integriert werden, um sicherheitsrelevante Inhalte wie versehentlich hinterlegte Zugangsdaten zu erkennen. Dadurch können Fehler und bestimmte Sicherheitsrisiken bereits innerhalb des automatisierten Prozesses erkannt werden, bevor ein Skript weiter bereitgestellt wird (vgl. Microsoft 2026f, OWASP Foundation 2025).

### Sicherheitsanforderungen und Risiken

Der Begriff DevSecOps unterstreicht die sicherheitsbezogene Bedeutung dieses Prozesses. Beim Zusammenwirken verschiedener Systeme sind unterschiedliche technische Anforderungen und Sicherheitsauffassungen zu berücksichtigen (vgl. Zhao et al. 2024, Rajapakse et al. 2022).

Mit dem Übergang von einer dateibasierten Skriptablage zu einem Git-Repository und einer automatisierten CI/CD-Pipeline verändert sich die Sicherheitsarchitektur. Die Zahl der zu betrachtenden Komponenten und Schnittstellen nimmt zu. Insbesondere muss sichergestellt werden, dass keine Zugangsdaten, Schlüssel oder Passwörter direkt in den Skripten hinterlegt werden. Ein versehentlich in ein Repository übernommenes Geheimnis kann bei entsprechender Zugänglichkeit zu einer Kompromittierung der betroffenen Zugangsdaten führen (vgl. OWASP Foundation 2026).

Auch die Sicherheit der Pipeline selbst ist zu berücksichtigen. Änderungen an Skripten werden in diesem Modell automatisiert verarbeitet und können dadurch nachgelagerte Aktionen auslösen. Eine Manipulation von Quellcode, Pipeline-Konfiguration oder Abhängigkeiten kann daher Auswirkungen auf die nachfolgende Ausführung haben. Die Relevanz von Risiken in der Lieferkette zeigt beispielsweise der Angriff auf das Update-Verfahren von Notepad++, der sich von Juni bis Dezember 2025 erstreckte. Angreifer kompromittierten dabei die Infrastruktur eines Hosting-Anbieters und konnten den Update-Verkehr gezielt auf von ihnen kontrollierte Systeme umleiten (vgl. Landesamt für Verfassungsschutz Baden-Württemberg 2026).

Der Zugriff auf ein Repository sollte auf berechtigte Personen und Systeme beschränkt werden. Neben der technischen Absicherung ist außerdem der Schutz personenbezogener Informationen zu berücksichtigen. Soweit beispielsweise E-Mail-Adressen oder andere personenbezogene Informationen nicht für die eigentliche Funktion eines Skripts erforderlich sind, sollten diese nicht dauerhaft im Quellcode hinterlegt, sondern durch geeignete Variablen oder Konfigurationswerte ersetzt werden (vgl. OWASP Foundation 2026).

Eine rollenbasierte Zugriffssteuerung (Role-Based Access Control, RBAC) ermöglicht die Zuordnung von Berechtigungen anhand festgelegter Aufgaben und Verantwortlichkeiten. Dadurch können Zugriffe auf Projekte, Repositories und weitere Ressourcen auf die jeweils erforderlichen Berechtigungen beschränkt werden.

## Methode

Die Untersuchung ist qualitativ angelegt. Ziel war es, technische und sicherheitsbezogene Gründe für den Wechsel von einer zentralen Skriptablage zu Git mit einer CI/CD-Pipeline qualitativ zu erfassen, einschließlich wahrgenommener Risiken und Schutzmaßnahmen. Gegenstand waren fachliche Perspektiven auf diesen Veränderungsprozess (vgl. Döring 2023).

Als Erhebungsmethode habe ich leitfadengestützte schriftliche Interviews eingesetzt. Die Befragten haben die Leitfragen schriftlich und in eigenen Worten beantwortet. Der Leitfaden hat die zentralen Themenbereiche für alle Interviews vergleichbar gehalten und zugleich Raum für eigene Erfahrungen gelassen (vgl. Renner und Jacob 2020). Die Fragen waren so aufgebaut, dass zuerst Erfahrungen mit Ablage und Bereitstellung von Skripten erhoben wurden. Danach folgten wahrgenommene Vorteile, Anforderungen an eine künftige Lösung und mögliche Sicherheitsrisiken. So sollte vermieden werden, dass bereits zu Beginn eine bestimmte technische Lösung als gewünschtes Ergebnis vorgegeben wird.

Die schriftlichen Antworten habe ich mit der qualitativen Inhaltsanalyse nach Mayring ausgewertet. Die Analyse richtet sich auf fixierte Kommunikation und geht systematisch, regelgeleitet und theoriegeleitet vor, sodass andere den Weg nachvollziehen können (vgl. Mayring 2022).

Ausgangspunkt war ein Kategoriensystem, das ich vor den Interviews aus der Forschungsfrage und den fachlichen Grundlagen abgeleitet habe. Angewendet habe ich die Technik der Strukturierung in Form der deduktiven Kategorienanwendung (vgl. Mayring 2022). Jede Kategorie umfasste eine Definition, ein Ankerbeispiel und eine Kodierregel. Während der Analyse habe ich geprüft, ob die Kategorien für das erhobene Material ausreichend trennscharf sind.

Kodiereinheit war die Sinneinheit, in der Regel ein vollständiger Satz, bei stichpunktartigen Antworten der einzelne Stichpunkt. Kontexteinheit war die gesamte Antwort auf eine Leitfrage. Bei der Zuordnung blieb die ursprüngliche Bedeutung der Aussagen erhalten.

Für die praktische Durchführung und Dokumentation habe ich die Software QCAmap genutzt. Sie diente der Organisation des Analyseprozesses und der Dokumentation der Zuordnungen. Die wissenschaftliche Auswertung und Interpretation lagen bei mir.

Die Qualität der Erhebung habe ich über einen einheitlichen Leitfaden, offene Fragen und eine transparente Dokumentation des Vorgehens angestrebt. Die Interviewfragen waren aus der Forschungsfrage abgeleitet. Eine unabhängige Zweitkodierung habe ich nicht durchgeführt, das Material wurde von einer Person kodiert. In dieser Erhebung gab es keine Nachfragen. Die Untersuchung erhebt keinen Anspruch auf statistische Repräsentativität.

## Was hier nicht steht

Ergebnisse der Interviewauswertung, Schlussfolgerungen und Empfehlungen veröffentliche ich nicht. Der Grund ist die Anonymisierung und die Vermeidung von Angriffsfläche. Der Volltext, die Anhänge, die Interviewtexte, die Kodierunterlagen und alle personenbezogenen Daten bleiben unveröffentlicht.

## Literatur, an der ich mich orientiert habe

Chacon, S. und Straub, B. (2014). Pro Git (2. Aufl.). Apress. DOI: 10.1007/978-1-4842-0076-6.

Döring, N. (2023). Forschungsmethoden und Evaluation in den Sozial- und Humanwissenschaften (6. Aufl.). Springer. DOI: 10.1007/978-3-662-64762-2.

Landesamt für Verfassungsschutz Baden-Württemberg (2026). Erfolgreicher Angriff auf Notepad++ durch einen staatlichen Akteur. Sicherheitshinweis vom 03.02.2026. https://www.verfassungsschutz-bw.de/,Lde/Startseite/Arbeitsfelder/Erfolgreicher+Angriff+auf+Notepad_+durch+einen+staatlichen+Akteur (Zugriff am 30.11.2026).

Mayring, P. (2022). Qualitative Inhaltsanalyse. Grundlagen und Techniken (13. Aufl.). Beltz.

Microsoft (2026a). Was ist PowerShell? Microsoft Learn. https://learn.microsoft.com/de-de/powershell/scripting/overview?view=powershell-7.6 (Zugriff am 30.11.2026).

Microsoft (2026b). about_Module_Manifests. Microsoft Learn. https://learn.microsoft.com/de-de/powershell/module/microsoft.powershell.core/about/about_module_manifests?view=powershell-7.6 (Zugriff am 11.09.2026).

Microsoft (2026f). PowerShell Gallery Publishing Guidelines and Best Practices. Microsoft Learn. https://learn.microsoft.com/en-us/powershell/gallery/concepts/publishing-guidelines?view=powershellget-3.x (Zugriff am 30.11.2026).

OWASP Foundation (2025). OWASP Top 10 CI/CD Security Risks. https://owasp.github.io/www-project-top-10-ci-cd-security-risks/ (Zugriff am 11.09.2026).

OWASP Foundation (2026). CI/CD Security Cheat Sheet. https://cheatsheetseries.owasp.org/cheatsheets/CI_CD_Security_Cheat_Sheet.html (Zugriff am 30.11.2026).

Rajapakse, R. N., Zahedi, M., Babar, M. A. und Shen, H. (2022). Challenges and solutions when adopting DevSecOps: A systematic review. Information and Software Technology, 141, Artikel 106700. DOI: 10.1016/j.infsof.2021.106700.

Renner, K.-H. und Jacob, N.-C. (2020). Das Interview. Springer. DOI: 10.1007/978-3-662-60441-0.

Zhao, X., Clear, T. und Lal, R. (2024). Identifying the primary dimensions of DevSecOps: A multi-vocal literature review. Journal of Systems and Software, 214, Artikel 112063. DOI: 10.1016/j.jss.2024.112063.
