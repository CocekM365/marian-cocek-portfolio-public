# Study paper on CI/CD in a DevSecOps context

> Language: English · [Deutsche Fassung](02_studienarbeit.md)

In the second part of the module I wrote a paper in 2026. The version described here is from November 2026. I am not publishing the paper itself. This page only records the topic I worked on and the method I used.

## Topic and research question

Title: Technical and security-related reasons for CI/CD in a DevSecOps context

Research question: From the point of view of IT professionals, what technical and security-related reasons support a move from a PowerShell script store to CI/CD with Git, Azure DevOps and a local agent, and what risks and safeguards do they associate with that move?

## Structure

The paper follows the four parts of the module and is organized into chapters:

1. Introduction with topic, research question and a justification of relevance
2. Subject background on script storage, version control, CI/CD and security
3. Study design, including data collection, quality criteria and expected obstacles
4. Qualitative content analysis of the interviews
5. Critical reflection, limits of the study and open follow-up questions

## Method

The study is qualitative. I conducted written, guide-based expert interviews with four IT professionals. They came from different roles: IT management, development, IT support management and IT support. One further planned interview was not returned. Each role is therefore represented by only one person.

The analysis follows qualitative content analysis as described by Mayring, as a structuring, deductive application of categories. I used the software QCAmap for this work. The category system has eight categories, derived from the research question:

- shortcomings of the existing script store
- technical reasons for Git
- reasons for Azure DevOps and CI/CD
- the case for a local, self-hosted agent
- security and permissions
- new risks of the pipeline and the agent
- requirements and safeguards
- organizational obstacles

The coding unit was the unit of meaning, usually a complete sentence, or a single bullet where the answers were written as bullet points. The context unit was the full answer to a guide question.

## Methodological points I kept

A category without evidence is a finding and is reported as such. None of the four interviews gave a reason for the local agent. I therefore did not fill that category later with statements from the literature.

The written form of the interviews left no room for follow-up questions. That limits depth, especially for thinly populated categories. I did the coding alone, without a second coder. That limits how far another person can check the assignments.

I do not treat one person's statements as the typical view of a whole role. Empirically, the study answers the research question only in part. Claims about the local agent rest on literature, not on the interview material.

## What is not published here

The paper, the interview texts, the coding records and all personal data remain unpublished. I do not reproduce quotations from the interviews on this page.

## Literature I used as orientation

For the method I mainly used Mayring (2022) on qualitative content analysis, Renner and Jacob (2020) on the interview, and Döring (2023) on research methods. For research integrity I drew on the guidelines of the Austrian Agency for Research Integrity.

On the subject matter I added literature on Git and continuous delivery, publicly available texts on the security of CI/CD pipelines, including work by OWASP and NIST, and vendor documentation where the point was specific to a product. I cited throughout in the Harvard style.
