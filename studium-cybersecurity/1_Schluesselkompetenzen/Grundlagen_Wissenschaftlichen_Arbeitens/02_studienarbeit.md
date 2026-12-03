# Studienarbeit zu CI/CD im DevSecOps-Kontext

> Sprache: Deutsch · [English version](02_study_paper_cicd_devsecops.en.md)

Im zweiten Teil des Moduls habe ich 2026 eine schriftliche Ausarbeitung erstellt. Stand der hier beschriebenen Fassung ist November 2026. Die Arbeit selbst veröffentliche ich nicht. Hier steht nur, welches Thema ich bearbeitet habe und wie ich methodisch vorgegangen bin.

## Thema und Forschungsfrage

Titel: Technische und sicherheitsbezogene Gründe für CI/CD im DevSecOps-Kontext

Forschungsfrage: Welche technischen und sicherheitsbezogenen Gründe sprechen aus Sicht von IT-Fachkräften für den Wechsel von einer PowerShell-Skriptablage zu CI/CD mit Git, Azure DevOps und lokalem Agenten, und welche Risiken und Schutzmaßnahmen verbinden sie damit?

## Aufbau

Die Ausarbeitung folgt den vier Teilen des Moduls und ist in Kapitel gegliedert:

1. Einleitung mit Thema, Forschungsfrage und Begründung der Relevanz
2. Fachliche Grundlagen zu Skriptablage, Versionierung, CI/CD und Sicherheit
3. Studiendesign, einschließlich Erhebung, Gütekriterien und erwarteter Hürden
4. Qualitative Inhaltsanalyse der Interviews
5. Kritische Reflexion, Grenzen der Untersuchung und offene Anschlussfragen

## Vorgehen

Die Untersuchung ist qualitativ angelegt. Ich habe leitfadengestützte schriftliche Experteninterviews mit vier IT-Fachkräften geführt. Die Personen kamen aus unterschiedlichen Funktionen, nämlich IT-Leitung, Entwicklung, Leitung des IT-Supports und IT-Support. Ein weiteres geplantes Interview ist nicht zurückgekommen. Jede Funktion ist deshalb nur durch eine Person vertreten.

Die Auswertung folgt der qualitativen Inhaltsanalyse nach Mayring, als strukturierende und deduktive Kategorienanwendung. Unterstützt hat mich dabei die Software QCAmap. Das Kategoriensystem umfasst acht Kategorien, die ich aus der Forschungsfrage abgeleitet habe:

- Defizite der bestehenden Skriptablage
- technische Gründe für Git
- Gründe für Azure DevOps und CI/CD
- Begründung für einen lokalen, selbst betriebenen Agenten
- Sicherheit und Berechtigungen
- neue Risiken von Pipeline und Agent
- Anforderungen und Schutzmaßnahmen
- organisatorische Hürden

Kodiereinheit war die Sinneinheit, in der Regel ein vollständiger Satz, bei stichpunktartigen Antworten der einzelne Stichpunkt. Kontexteinheit war die gesamte Antwort auf eine Leitfrage.

## Was ich methodisch festgehalten habe

Eine Kategorie ohne Beleg ist ein Ergebnis und wird offen ausgewiesen. Die Begründung für den lokalen Agenten fand sich in keinem der vier Interviews. Ich habe diese Kategorie deshalb nicht nachträglich mit Aussagen aus der Literatur gefüllt.

Die schriftliche Form der Interviews ließ keine Nachfragen zu. Das begrenzt die Tiefe, besonders bei schwach besetzten Kategorien. Die Kodierung habe ich allein vorgenommen, ohne Zweitkodierung. Das schränkt die intersubjektive Absicherung ein.

Aus den Aussagen einer einzelnen Person folgere ich keine typische Sicht einer ganzen Funktion. Empirisch beantwortet die Untersuchung die Forschungsfrage nur zum Teil. Aussagen zum lokalen Agenten stützen sich auf Literatur, nicht auf das Interviewmaterial.

## Was hier nicht steht

Die Ausarbeitung, die Interviewtexte, die Kodierunterlagen und alle personenbezogenen Daten bleiben unveröffentlicht. Zitate aus den Interviews gebe ich hier nicht wieder.

## Literatur, an der ich mich orientiert habe

Für die Methode habe ich vor allem Mayring (2022) zur qualitativen Inhaltsanalyse, Renner und Jacob (2020) zum Interview und Döring (2023) zu Forschungsmethoden genutzt. Zur wissenschaftlichen Integrität habe ich die Richtlinien der Österreichischen Agentur für wissenschaftliche Integrität herangezogen.

Fachlich kamen Literatur zu Git und Continuous Delivery hinzu, außerdem öffentlich verfügbare Texte zur Sicherheit von CI/CD-Pipelines, unter anderem von OWASP und NIST, und Herstellerdokumentation dort, wo es um konkrete Produkte ging. Zitiert habe ich durchgängig im Harvard-Stil.
