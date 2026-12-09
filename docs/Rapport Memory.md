# MEMORY.md : rapport sur votre projet

## Objectif

Faire le point, avec vos propres mots, sur ce que vous avez réellement construit dans votre dépôt et sur ce que vous en avez retenu. Ce rapport sert à relier les outils que vous avez mis en place aux notions du module : on y cherche votre compréhension, pas une liste d'outils.

## Livrable

- Un fichier **`MEMORY.md`** à la racine de votre dépôt (ou à la racine du dossier qui contient votre projet, si vous l'avez placé dans un sous-dossier), commité et poussé sur `main`.
- En Markdown, en français.
- Chaque affirmation sur votre projet renvoie à une preuve : lien vers un fichier, un commit, une exécution du pipeline ou un rapport.

## Ce que doit contenir le fichier

### 1. Ce que vous avez fait

Pour chaque partie du dossier, indiquez où vous en êtes : **fait**, **en partie** ou **pas commencé**.

| Partie | Ce qui est attendu |
|---|---|
| A. Menaces et exigences | Diagramme de flux, frontières de confiance, STRIDE, exigences ASVS |
| B. Pipeline | Secrets, SAST, SCA, SBOM, scan d'image, scan IaC, DAST, signature, quality gate |
| C. Durcissement | Image, stack Swarm, secrets, Terraform, mesures avant / après |
| D. Résultats | Registre trié, décisions justifiées, corrections prouvées |
| E. Exploitation | Supervision, plan de réponse à incident |

Pour chaque partie faite ou en partie : ce que vous avez mis en place, les fichiers concernés et la preuve que cela fonctionne. Pour chaque partie non faite : ce qui a bloqué, et ce qu'il faudrait faire pour la terminer.

### 2. Vos choix

Choisissez **trois décisions** que vous avez prises dans votre projet (un seuil de la quality gate, une exception, une menace traitée plutôt qu'une autre, une option de la stack, un faux positif écarté…). Pour chacune :

- la situation et les options possibles ;
- ce que vous avez choisi, et pourquoi ;
- ce que ce choix laisse comme risque.

### 3. Un problème rencontré

Décrivez un problème réel que vous avez eu (un job en échec, un outil qui ne trouvait rien, une erreur de configuration…) :

- ce que vous avez observé ;
- vos hypothèses et comment vous les avez vérifiées ;
- la cause trouvée et la correction.

### 4. Ce que vous avez retenu

- **Trois notions du module** expliquées avec vos mots, chacune illustrée par un exemple tiré de votre propre dépôt. Exemples de notions : shift-left, STRIDE, moindre privilège, quality gate, SBOM, défense en profondeur, tri CVSS / EPSS / KEV, réponse à incident.
- **Une chose que vous feriez autrement** si vous recommenciez le projet, et pourquoi.
- **Une pratique que vous pourriez appliquer** dans votre entreprise d'alternance : laquelle, sur quel projet, et ce qui pourrait freiner sa mise en place.

### 5. Outils d'IA

Si vous avez utilisé un assistant d'IA (ChatGPT, Copilot, Claude…) :

- pour quelles tâches ;
- ce qu'il a produit de faux ou d'inadapté, et comment vous l'avez repéré ;
- ce que vous avez vérifié vous-même avant de commiter.

Si vous ne l'avez pas utilisé, indiquez-le en une ligne.

## Critères

- **Exactitude :** ce que le fichier décrit correspond à ce que contient le dépôt. Un contrôle annoncé mais absent du pipeline compte comme non fait.
- **Compréhension :** vous expliquez pourquoi, pas seulement quoi. Un texte générique, qui pourrait décrire n'importe quel dépôt, n'apporte rien.
- **Honnêteté :** une partie non faite et bien analysée vaut mieux qu'une partie présentée comme faite sans preuve.
- **Preuves :** chaque point s'appuie sur un lien vers le dépôt.
