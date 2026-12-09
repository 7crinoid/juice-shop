# MEMORY.md : rapport sur mon projet

Dépôt : <https://github.com/7crinoid/juice-shop>

## 1. Ce que j’ai fait

| Partie | État | Preuve principale |
|---|---|---|
| A. Menaces et exigences | Fait (références de numérotation à corriger, voir A) | [`docs/threat-model.md`](https://github.com/7crinoid/juice-shop/blob/27ef708/docs/threat-model.md) |
| B. Pipeline | En partie : 1 contrôle complet, 4 partiels, 4 non faits | [`ci.yml`](https://github.com/7crinoid/juice-shop/blob/27ef708/.github/workflows/ci.yml), [`security.yml`](https://github.com/7crinoid/juice-shop/blob/27ef708/.github/workflows/security.yml) |
| C. Durcissement | Pas commencé | [`Dockerfile`](https://github.com/7crinoid/juice-shop/blob/27ef708/starter/Dockerfile), [`stack.yml`](https://github.com/7crinoid/juice-shop/blob/27ef708/starter/stack.yml) inchangés depuis [`dc0703f`](https://github.com/7crinoid/juice-shop/commit/dc0703f) |
| D. Résultats | Pas commencé | [`starter/docs/findings.md`](https://github.com/7crinoid/juice-shop/blob/27ef708/starter/docs/findings.md) est resté le gabarit |
| E. Exploitation | Pas commencé | [`starter/docs/incident-response.md`](https://github.com/7crinoid/juice-shop/blob/27ef708/starter/docs/incident-response.md) est resté le gabarit |

### A. Menaces et exigences : fait

[`docs/threat-model.md`](https://github.com/7crinoid/juice-shop/blob/27ef708/docs/threat-model.md) contient :

- un diagramme de flux (Mermaid) avec 3 frontières de confiance : client / réseau externe, application et données, chaîne de livraison et infrastructure ;
- une analyse STRIDE de 12 menaces (M1 à M12, 2 par lettre), notées impact × probabilité ; les trois plus risquées (risque 9) sont M2 (injection SQL au login), M7 (exposition de `/ftp`) et M11 (IDOR) ;
- un traitement par menace (éliminer, atténuer, transférer) avec l’endroit où la mesure s’applique ;
- 9 exigences E1 à E9 rattachées à l’ASVS, chacune avec son moyen de vérification ;
- une section sur ce qui n’est pas couvert, les hypothèses et le moment où mettre le modèle à jour.

Réserves à lever avant le rendu (vérifiées après coup) :

- Le tableau « Lien avec l’OWASP Top 10 2025 » utilise la numérotation de l’édition 2021 (Injection en A03, Security Misconfiguration en A05, composants vulnérables en A06). Dans l’édition 2025, Injection est A05, Security Misconfiguration est A02, et A03 est « Software Supply Chain Failures » ([OWASP Top 10:2025](https://owasp.org/Top10/2025/)).
- Les références ASVS de E1 à E9 (5.3.4, 4.2.1, 3.5.3, 12.3.1, 7.4.1, 14.2.1, 14.3.3, 11.1.4, 7.1.1) ressemblent à la numérotation de l’ASVS 4.0.x. L’ASVS 5.0 est organisé autrement (V5 File Handling, V8 Authorization, V9 Self-contained Tokens, V13 Configuration, V14 Data Protection, V16 Logging and Error Handling) : les numéros sont à re-vérifier dans le [CSV officiel 5.0.0](https://github.com/OWASP/ASVS).
- Une copie partielle et mélangée au gabarit existe aussi dans [`starter/docs/threat-model.md`](https://github.com/7crinoid/juice-shop/blob/27ef708/starter/docs/threat-model.md) ; la version de référence est celle de `docs/`.

### B. Pipeline : en partie

| Contrôle | État | Où | Ce qui fonctionne, ce qui limite |
|---|---|---|---|
| Secrets | Fait | [`.pre-commit-config.yaml`](https://github.com/7crinoid/juice-shop/blob/27ef708/.pre-commit-config.yaml) ; job `secrets` dans [`ci.yml` L11-L23](https://github.com/7crinoid/juice-shop/blob/27ef708/.github/workflows/ci.yml#L11-L23) ; [`.gitleaks.toml`](https://github.com/7crinoid/juice-shop/blob/27ef708/.gitleaks.toml) | Deux couches (hook local + CI) et scan de tout l’historique (`fetch-depth: 0`, L18). Preuve : une fausse clé AWS a été commitée pour tester ([`18bc193`](https://github.com/7crinoid/juice-shop/commit/18bc193)), puis neutralisée par empreinte ([`1d7ef9d`](https://github.com/7crinoid/juice-shop/commit/1d7ef9d)). Run Gitleaks en échec puis en succès. |
| SAST | En partie | Job `sast` dans [`security.yml` L13-L33](https://github.com/7crinoid/juice-shop/blob/27ef708/.github/workflows/security.yml#L13-L33) | Semgrep 1.183.0, règles `p/owasp-top-ten` et `p/javascript`, `--error` (toute alerte fait échouer le job), rapport `semgrep.json` publié en artefact. Mais le job est rouge en permanence sur le code existant de `starter/app/` (53 findings selon mes notes). Test du contrôle : `eval(req.query.x);` injecté dans `starter/app/routes/2fa.ts` ([`f78024a`](https://github.com/7crinoid/juice-shop/commit/f78024a)), puis retiré ([`6cd8d01`](https://github.com/7crinoid/juice-shop/commit/6cd8d01)). |
| SCA | En partie | Job `sca` dans [`security.yml` L35-L46](https://github.com/7crinoid/juice-shop/blob/27ef708/.github/workflows/security.yml#L35-L46) | Trivy 0.76.1, `HIGH,CRITICAL`, `--ignore-unfixed`, `--exit-code 1`. Le job est vert, mais il n’analyse pas les dépendances de l’application : aucun `package-lock.json` n’est suivi par Git (détail en partie 3). |
| SBOM | En partie | Job `sbom` dans [`security.yml` L48-L65](https://github.com/7crinoid/juice-shop/blob/27ef708/.github/workflows/security.yml#L48-L65) | Syft v1.55.0, format CycloneDX, artefact `sbom-cyclonedx` publié. Il ne contient aucun paquet npm, pour la même raison que le SCA (vérification avec Claude sur une copie locale, même version de Syft : 69 composants dont 52 GitHub Actions et 0 npm). Mes notes indiquent 5,02 Ko : à recontrôler en ouvrant l’artefact. |
| Scan d’image | Non fait | aucun | Aucune étape `docker build` ni `trivy image` dans les deux workflows. Pas encore fait ; d’après le planning du dossier ([`starter/docs/README.md`](https://github.com/7crinoid/juice-shop/blob/27ef708/starter/docs/README.md)), le pipeline est complété aux TP4 et TP5. Pour finir : construire [`starter/Dockerfile`](https://github.com/7crinoid/juice-shop/blob/27ef708/starter/Dockerfile) dans la CI puis scanner l’image avec Trivy. |
| Scan IaC | Non fait | aucun | Aucun scan de [`starter/terraform/`](https://github.com/7crinoid/juice-shop/tree/27ef708/starter/terraform) ni de `stack.yml`. Mon modèle de menaces cite Checkov comme moyen de vérification (E5, E9) mais il n’est pas dans le pipeline : contrôle annoncé, donc non fait. Pas encore fait (planning : TP4 et TP5). |
| DAST | Non fait | aucun | Pas de job OWASP ZAP, alors que E2, E4 et E5 le citent. Il faudrait lancer l’application dans la CI puis la scanner. Pas encore fait (planning : TP4 et TP5). |
| Signature | Non fait | aucun | Aucune signature, et aucune image publiée dans un registre. Pas encore fait (planning : TP4 et TP5). |
| Quality gate | En partie | Seuils décrits dans [`docs/quality_gate_pipeline_devsecops.md`](https://github.com/7crinoid/juice-shop/blob/27ef708/docs/quality_gate_pipeline_devsecops.md), appliqués par les codes de sortie des jobs | Gitleaks : 0 fuite ; Semgrep : toute alerte ; Trivy : HIGH et CRITICAL ; SBOM obligatoire. Manque : image, IaC, DAST, et la preuve que ces jobs sont des checks obligatoires : le code `eval(...)` a été fusionné sur `main` via la PR #3 ([`3800c80`](https://github.com/7crinoid/juice-shop/commit/3800c80)) alors que Semgrep l’aurait signalé. À vérifier dans *Settings → Branches / Rulesets*. |

À côté du tableau, [`dependabot.yml`](https://github.com/7crinoid/juice-shop/blob/27ef708/.github/dependabot.yml) surveille `npm`, `github-actions` et `docker`. Le dossier npm a été corrigé en `/starter/app` ([`6cd8d01`](https://github.com/7crinoid/juice-shop/commit/6cd8d01)) ; l’entrée `docker` pointe encore sur `/` (L14) alors que le Dockerfile est dans `/starter`.

### C. Durcissement : pas commencé

[`starter/Dockerfile`](https://github.com/7crinoid/juice-shop/blob/27ef708/starter/Dockerfile) (`FROM node:24`, exécution en root, `npm install`), [`starter/stack.yml`](https://github.com/7crinoid/juice-shop/blob/27ef708/starter/stack.yml) (`CTF_KEY` en clair dans `environment`) et [`starter/terraform/`](https://github.com/7crinoid/juice-shop/tree/27ef708/starter/terraform) sont identiques à ceux du [premier commit](https://github.com/7crinoid/juice-shop/commit/dc0703f). Le tableau avant / après de [`hardening.md`](https://github.com/7crinoid/juice-shop/blob/27ef708/starter/docs/hardening.md) est vide.

- Ce qui a bloqué : cette partie n’a pas encore été abordée en cours de TP ; le dossier la rattache au TP4 ([`starter/docs/README.md`](https://github.com/7crinoid/juice-shop/blob/27ef708/starter/docs/README.md)).
- Pour terminer : mesurer l’image de départ avec Trivy (donc d’abord le scan d’image de la partie B), puis durcir (image de base réduite, utilisateur non root, secret Swarm pour `CTF_KEY`, limites de ressources), puis mesurer à nouveau et remplir le tableau.

### D. Résultats : pas commencé

[`findings.md`](https://github.com/7crinoid/juice-shop/blob/27ef708/starter/docs/findings.md) n’a pas été modifié. La matière première existe côté SAST (le rapport `semgrep-report`), mais aucun tri n’a été fait ; côté SCA elle n’existera qu’après la correction du lockfile.

- Ce qui a bloqué : cette partie n’a pas encore été abordée en cours de TP ; le dossier la rattache au TP5 ([`starter/docs/README.md`](https://github.com/7crinoid/juice-shop/blob/27ef708/starter/docs/README.md)).
- Pour terminer : trier les alertes (CVSS, EPSS, KEV), justifier chaque décision (corriger, accepter avec date d’expiration, faux positif) et prouver au moins une correction par un scan avant / après.

### E. Exploitation : pas commencé

[`incident-response.md`](https://github.com/7crinoid/juice-shop/blob/27ef708/starter/docs/incident-response.md) est resté le gabarit ; il n’y a ni supervision ni plan de réponse.

- Ce qui a bloqué : cette partie n’a pas encore été abordée en cours de TP ; le dossier la rattache à la séance 7 ([`starter/docs/README.md`](https://github.com/7crinoid/juice-shop/blob/27ef708/starter/docs/README.md)).
- Pour terminer : choisir quoi surveiller (journaux de l’application, échecs d’authentification, alertes du pipeline) et écrire le plan : détecter, contenir, éradiquer, récupérer, tirer les leçons.

### Écarts constatés entre mes documents et le dépôt

Ces écarts sont listés tels quels ; une fois les documents corrigés, le tableau pourra être réduit.

| Ce que mes documents disent | Ce que contient le dépôt |
|---|---|
| « Actions épinglées par SHA » ([quality gate §1](https://github.com/7crinoid/juice-shop/blob/27ef708/docs/quality_gate_pipeline_devsecops.md)) | `actions/upload-artifact@v4` n’est pas épinglé ([L30](https://github.com/7crinoid/juice-shop/blob/27ef708/.github/workflows/security.yml#L30), [L62](https://github.com/7crinoid/juice-shop/blob/27ef708/.github/workflows/security.yml#L62)) ; l’épinglage a été retiré au commit [`5768934`](https://github.com/7crinoid/juice-shop/commit/5768934) |
| Gitleaks exclut `^starter/app/` | `.gitleaks.toml` contient `app/`, un motif non ancré qui exclut tout chemin contenant `app/` |
| L’empreinte ignorée est « accompagnée d’un commentaire justificatif » | `.gitleaksignore` ne contient qu’une ligne, sans commentaire |
| `.trivyignore.yaml` : chaque exception a une justification et une expiration | Le fichier ne contient qu’une entrée-modèle (`CVE-XXXX-XXXX`, `some-package@1.0.0`) et n’est pas référencé dans la commande Trivy |
| Actions à faire : cibler `./starter/app` (Trivy), `directory: "/starter"` (Dependabot docker) | Non appliquées : Trivy cible `.` (L46), Dependabot docker pointe sur `/` (L14). Seuls le dossier npm et le retrait du `eval` ont été corrigés (`6cd8d01`) |
| `.semgrepignore` évite les faux positifs de `starter/app/` | Ses motifs commencent par `app/` alors que le code est sous `starter/app/` : ils ne correspondent probablement à rien |
| [`docs/Memory.md`](https://github.com/7crinoid/juice-shop/blob/27ef708/docs/Memory.md) : « Partie A partiellement finie » ; SCA et SBOM « Fait » | La partie A est complète ; SCA et SBOM tournent mais ne voient pas l’application |

## 2. Mes choix

### Décision 1 : traiter la fausse clé de test dans l’historique (Gitleaks)

- Situation et options. Pour tester Gitleaks, une fausse clé AWS a été commitée dans `config/aws.js` ([`18bc193`](https://github.com/7crinoid/juice-shop/commit/18bc193)) puis le fichier a été supprimé ([`75d2939`](https://github.com/7crinoid/juice-shop/commit/75d2939)). Comme le job lit tout l’historique, la clé reste détectable. Options : (a) réécrire l’historique avec `git filter-repo` ; (b) ignorer l’empreinte dans [`.gitleaksignore`](https://github.com/7crinoid/juice-shop/blob/27ef708/.gitleaksignore) ; (c) exclure un chemin dans [`.gitleaks.toml`](https://github.com/7crinoid/juice-shop/blob/27ef708/.gitleaks.toml).
- Ce que j’ai choisi. (b) pour la fausse clé ([`1d7ef9d`](https://github.com/7crinoid/juice-shop/commit/1d7ef9d)) et (c) pour le code de Juice Shop, qui embarque exprès des secrets de test.
- Pourquoi. Juice Shop est vulnérable exprès et embarque des secrets de test : sans exclusion, Gitleaks aurait échoué à chaque exécution et le contrôle serait devenu inutilisable (c’est la raison donnée dans mon [rapport de quality gate §3](https://github.com/7crinoid/juice-shop/blob/27ef708/docs/quality_gate_pipeline_devsecops.md)). Pour la fausse clé AWS, qui est un faux secret créé pour le test, ignorer sa seule empreinte est plus précis qu’exclure un dossier ; réécrire l’historique aurait changé tous les identifiants de commit, donc cassé les branches et les PR, pour un secret qui n’en est pas un.
- Risque laissé. La fausse clé reste dans l’historique et l’exception n’est pas justifiée par un commentaire. Le motif `app/` est large : un vrai secret commité dans un chemin contenant `app/` ne serait pas détecté.

### Décision 2 : rendre Semgrep bloquant sur tout l’existant

- Situation et options. La première version ([`43d3e0a`](https://github.com/7crinoid/juice-shop/commit/43d3e0a)) comparait à la branche de base sur les PR (`--baseline-commit`, `--severity ERROR`) : seules les nouvelles alertes bloquaient. Options : (a) bloquer sur toute alerte de tout le dépôt ; (b) ne bloquer que les nouvelles alertes de sévérité ERROR ; (c) publier le rapport sans bloquer.
- Ce que j’ai choisi. (a) : la logique de comparaison a été retirée dans [`1a785df`](https://github.com/7crinoid/juice-shop/commit/1a785df) (fusionné par la PR #3).
- Pourquoi. Je voulais prouver que la gate bloque vraiment. Les commits qui suivent portent tous le titre « test: insert vulnerability for quality gate test » : après l’injection de `eval(req.query.x)` ([`f78024a`](https://github.com/7crinoid/juice-shop/commit/f78024a)), j’ai retiré le filtre `--severity ERROR` ([`6ba1a3a`](https://github.com/7crinoid/juice-shop/commit/6ba1a3a)) puis la comparaison à la branche de base ([`1a785df`](https://github.com/7crinoid/juice-shop/commit/1a785df)), pour arriver à une règle simple et stricte, où toute alerte fait échouer le job. Ce choix a un coût que mon rapport reconnaît ([quality gate §4](https://github.com/7crinoid/juice-shop/blob/27ef708/docs/quality_gate_pipeline_devsecops.md)) : il bloque aussi sur l’existant de `starter/app/`, d’où l’idée de revenir à `.semgrepignore` ou à `--baseline-commit`.
- Risque laissé. Juice Shop contient volontairement des vulnérabilités : le job est rouge en permanence, ce qui pousse à l’ignorer ou à le contourner. `--error` bloque aussi les alertes de faible sévérité, donc beaucoup de bruit.

### Décision 3 : le seuil de la quality gate côté dépendances (Trivy)

- Situation et options. Options : tout bloquer, ne bloquer que CRITICAL, ou HIGH et CRITICAL ; inclure ou non les vulnérabilités sans correctif.
- Ce que j’ai choisi. `HIGH,CRITICAL` avec `--ignore-unfixed` ([`security.yml` L46](https://github.com/7crinoid/juice-shop/blob/27ef708/.github/workflows/security.yml#L46)).
- Pourquoi. Je voulais une gate qu’on puisse respecter. Bloquer dès MEDIUM ou LOW noierait l’équipe sous les alertes, et bloquer sur une faille sans correctif ne laisse aucune action possible, à part attendre : mon [rapport de quality gate §3](https://github.com/7crinoid/juice-shop/blob/27ef708/docs/quality_gate_pipeline_devsecops.md) donne cette raison pour `--ignore-unfixed`. HIGH et CRITICAL sont les sévérités pour lesquelles un correctif doit être appliqué avant la fusion.
- Risque laissé. Une faille grave sans correctif passe en silence : « pas de correctif » ne veut pas dire « pas de risque ». Il faudrait la compenser par une exception datée, mais [`.trivyignore.yaml`](https://github.com/7crinoid/juice-shop/blob/27ef708/.trivyignore.yaml) n’est qu’un modèle.

## 3. Un problème rencontré : le SCA est vert mais n’analyse rien

- Ce que j’ai observé. Après le commit [`6cd8d01`](https://github.com/7crinoid/juice-shop/commit/6cd8d01), le job Trivy réussit en 24 s, avec « Number of language-specific files: 0 » dans ses logs, et le SBOM ne contient aucun paquet npm.  Run Trivy et artefact `sbom-cyclonedx`.
- Première hypothèse (celle de mes notes). Trivy ne regarde pas le bon dossier, car les manifestes sont dans `starter/app/`. Pourtant le commit [`5768934`](https://github.com/7crinoid/juice-shop/commit/5768934) a déjà remplacé la cible `app/` par `.`, et Trivy parcourt les sous-dossiers : le dossier seul n’explique pas « 0 fichier ». Cette piste n’a pas été appliquée : la commande Trivy cible toujours `.` ([`security.yml` L46](https://github.com/7crinoid/juice-shop/blob/27ef708/.github/workflows/security.yml#L46)).
- Deuxième hypothèse : aucun lockfile n’est commité. Trivy et Syft lisent `package-lock.json`, pas `package.json`. Vérifications possibles :
  - `git ls-files | grep package-lock` ne renvoie rien ;
  - [`starter/app/.gitignore` L10](https://github.com/7crinoid/juice-shop/blob/27ef708/starter/app/.gitignore#L10) ignore `package-lock.json` ;
  - [`scripts/fetch-app.sh` L56-L58](https://github.com/7crinoid/juice-shop/blob/27ef708/starter/scripts/fetch-app.sh#L56-L58) génère bien le lockfile, et [`starter/README.md`](https://github.com/7crinoid/juice-shop/blob/27ef708/starter/README.md) demande `git add --force app` pour contourner ce `.gitignore`.
- Cause trouvée. Aucun `package-lock.json` n’est commité, donc Trivy et Syft n’ont aucune dépendance npm à lire. Le lockfile est bien produit par `fetch-app.sh`, mais le `.gitignore` de l’application l’ignore (L10) et il n’a pas été ajouté (le README demandait `git add --force app`). Pour confirmer, j’ai fait rejouer avec Claude, sur une copie locale du dépôt, la commande Syft du pipeline (même version, v1.55.0) : avant, 69 composants dont 0 npm (52 GitHub Actions, 17 fichiers) ; après génération du lockfile avec les arguments du script, 726 composants dont 656 npm. Trivy n’a pas pu être rejoué dans cet environnement (sa base de vulnérabilités est inaccessible), mais il lit les mêmes lockfiles : son « 0 fichier » est cohérent avec la même cause.
- Correction. Ajouter le lockfile à Git malgré le `.gitignore` :

  ```bash
  cd starter/app
  npm install --package-lock-only --ignore-scripts --no-audit --no-fund
  git add --force package-lock.json
  git commit -m "fix: commit lockfile so Trivy and Syft can see npm dependencies"
  ```

  Limite : ce lockfile ne couvre que le `package.json` racine ; `starter/app/frontend/` a son propre `package.json`, sans lockfile.

## 4. Ce que j’ai retenu

### Trois notions du module

#### 1. Le shift-left, avec les hooks pre-commit (Gitleaks)

Le shift-left, c’est chercher les problèmes le plus tôt possible, quand on écrit le code, plutôt que juste avant la mise en production. Plus on trouve tard, plus c’est cher à corriger : un secret déjà poussé sur GitHub est dans l’historique et il faut le révoquer, alors qu’un secret bloqué avant le commit ne part jamais.

Un hook est un petit script que Git lance tout seul à chaque `git commit`. Dans mon dépôt, [`.pre-commit-config.yaml`](https://github.com/7crinoid/juice-shop/blob/27ef708/.pre-commit-config.yaml) branche Gitleaks : si je commite quelque chose qui ressemble à une clé ou à un mot de passe, le commit est refusé. J’ai compris que ça ne suffit pas seul : le hook tourne sur mon poste, donc il faut l’installer (`pre-commit install`) sur chaque clone, et on peut le sauter avec `git commit --no-verify`. C’est pour ça que le même contrôle existe aussi dans la CI ([`ci.yml`](https://github.com/7crinoid/juice-shop/blob/27ef708/.github/workflows/ci.yml#L11-L23)), qui ne peut pas être oubliée et qui relit tout l’historique. Exemple concret : ma fausse clé AWS de test a été repérée par Gitleaks, puisque j’ai dû ajouter son empreinte dans [`.gitleaksignore`](https://github.com/7crinoid/juice-shop/blob/27ef708/.gitleaksignore).

#### 2. L’analyse statique (SAST) avec Semgrep, et la quality gate

SAST veut dire *Static Application Security Testing* : on analyse le code source sans lancer l’application, un peu comme un correcteur d’orthographe pour la sécurité. Semgrep lit mon code avec des règles (chez moi `p/owasp-top-ten` et `p/javascript`) et repère des motifs dangereux, par exemple un `eval()` qui reçoit une donnée venant de l’utilisateur. Il ne sait pas si c’est vraiment exploitable : il montre où regarder.

Pour vérifier qu’il fonctionne, j’ai injecté volontairement `eval(req.query.x);` dans `2fa.ts` ([`f78024a`](https://github.com/7crinoid/juice-shop/commit/f78024a)) et il l’a bien remonté (voir le rapport `semgrep-report` du run). Ça m’a aussi montré la limite : Juice Shop est vulnérable exprès, donc Semgrep remonte 53 alertes et le job est toujours rouge. Un outil qui dit toujours « non » finit par ne plus être regardé. Ce que j’ai retenu : un scanner ne suffit pas, il faut une quality gate, c’est-à-dire une règle claire (`--error` : toute alerte fait échouer le job) et un réglage de ce qui compte (exclure les dossiers de test, ou ne regarder que les nouvelles alertes d’une PR avec `--baseline-commit`, ce que faisait ma première version avant [`1a785df`](https://github.com/7crinoid/juice-shop/commit/1a785df)).

#### 3. Garder ses dépendances à jour avec Dependabot (chaîne d’approvisionnement)

Juice Shop est fait en grande partie de code que je n’ai pas écrit : les paquets npm. Quand une faille est trouvée dans l’un d’eux, il faut le mettre à jour, sinon l’application hérite de la faille (c’est la menace M12 de mon modèle). Dependabot est un robot de GitHub qui surveille les dépendances et ouvre tout seul une pull request quand une version plus récente existe. Mon [`dependabot.yml`](https://github.com/7crinoid/juice-shop/blob/27ef708/.github/dependabot.yml) surveille chaque semaine trois choses : npm, les GitHub Actions et le Dockerfile.

Ce que j’ai observé : des branches `dependabot/...` sont apparues, par exemple express de 4.22.3 à 5.3.0 ou sanitize-html de 1.4.2 à 2.18.2. Une mise à jour automatique n’est pas sans risque : passer d’Express 4 à 5 est un changement majeur qui peut casser l’application, donc la CI et les tests doivent valider chaque PR avant de fusionner, au lieu de cliquer sur « merge » à l’aveugle. Dependabot m’a aussi appris à vérifier mes chemins : il a échoué sur `docker` avec « No Dockerfiles found in / », car mon Dockerfile est dans `/starter`. À ne pas confondre avec Trivy (SCA) : Dependabot met à jour les dépendances, Trivy signale les vulnérabilités.

### Une chose que je ferais autrement

Je testerais chaque outil sur un cas connu avant de croire au vert. Mon job Trivy est passé au vert en 24 secondes alors que son log indiquait « Number of language-specific files: 0 » : il n’avait rien analysé de mon application. Un job vert indique que l’outil n’a pas échoué, sans dire s’il a vu ce qu’il devait voir. Si je recommençais, je ferais pour chaque contrôle ce que j’ai fait pour Gitleaks et Semgrep (une fausse clé, un `eval` volontaire) : introduire dès le début une faiblesse connue, vérifier que l’outil la détecte, et seulement ensuite lui faire confiance. Je lirais aussi les logs jusqu’au bout, au lieu de regarder seulement la couleur du job.

### Une pratique applicable dans mon entreprise d’alternance

Dans mon entreprise, l’infrastructure est décrite avec Puppet et le code est sur GitLab. Deux pratiques de ce module s’y appliqueraient directement.

1. Un hook de détection de secrets sur le dépôt Puppet. Avec pre-commit et Gitleaks, comme dans ce projet : un mot de passe écrit en clair dans un manifeste ou dans des données Hiera est refusé avant d’être commité. On peut ajouter des règles Gitleaks personnalisées pour les motifs propres à Puppet (par exemple `password => '...'`). Le même contrôle serait doublé dans la CI GitLab, comme je l’ai fait avec `ci.yml`.
2. Un suivi automatique des modules Puppet. Chaque nouvelle version d’un module listé dans le `Puppetfile` ouvrirait une issue ou une merge request GitLab. Dependabot étant un service de GitHub, l’outil à regarder pour GitLab est Renovate : il sait lire un `Puppetfile` et mettre à jour les modules du Puppet Forge ou en Git ([documentation Renovate, manager Puppet](https://docs.renovatebot.com/modules/manager/puppet)), et il fonctionne avec GitLab CI ([exemple de mise en place](https://dev.to/betadots/how-to-keep-your-puppet-modules-up-to-date-with-renovate-19jn)).

Freins possibles : le hook doit être installé par chaque personne (d’où le doublon en CI) ; un dépôt ancien peut contenir des secrets dans son historique et produire beaucoup de faux positifs au début ; une mise à jour de module Puppet peut changer le comportement des serveurs, donc il faut un environnement de test avant de fusionner ; il faut enfin un jeton d’accès GitLab pour l’outil et du temps d’équipe pour traiter les issues.

## 5. Outils d’IA

J’ai utilisé Claude (Anthropic) et Gemini (Google) :

- pour le code : écrire des fichiers du TP (workflows GitHub Actions, configuration des outils) ;
- pour débugger : comprendre pourquoi un job échouait ;
- pour mieux comprendre à quoi servent vraiment certains outils (Semgrep, Trivy, Syft, Dependabot…).

Claude m’a aussi aidé à rédiger une première version de ce fichier (relevé de l’état du dépôt, explications de la partie 4) et à vérifier la numérotation OWASP Top 10:2025 et ASVS 5.0.

Ce que j’ai vérifié moi-même avant de commiter : la syntaxe des fichiers et leur fonctionnement réel, en lançant les jobs dans GitHub Actions et en provoquant des échecs volontaires pour voir si les contrôles réagissaient (fausse clé AWS, `eval(req.query.x)`). Limite : je n’avais pas vérifié que Trivy et Syft analysaient bien les dépendances de l’application (voir partie 3).