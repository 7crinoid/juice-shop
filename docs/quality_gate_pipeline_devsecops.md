# Quality Gate & Sécurité du Pipeline CI/CD

Ce document définit les règles de contrôle qualité et sécurité (*Quality Gate*) mises en place sur le dépôt (`7crinoid/juice-shop`), les seuils de blocage retenus, les exceptions appliquées ainsi que l'analyse des résultats observés lors de l'exécution du pipeline.

---

## 1. Architecture des contrôles (Pipelines CI/CD)

La validation repose sur deux workflows GitHub Actions (`permissions: contents: read`, actions épinglées par SHA avec `persist-credentials: false`) ainsi que sur un contrôle local avant commit :

| Étape / Outil | Workflow / Emplacement | Rôle |
| :--- | :--- | :--- |
| **Pre-commit (Gitleaks)** | `.pre-commit-config.yaml` (`v8.30.1`) | Bloque en local tout commit contenant un secret. |
| **Secret Scanning (Gitleaks)** | `.github/workflows/ci.yml` (`v8.30.1`) | Analyse l'intégralité de l'historique Git (`fetch-depth: 0`). |
| **SAST (Semgrep)** | `.github/workflows/security.yml` (`1.183.0`) | Analyse statique du code source (`p/owasp-top-ten`, `p/javascript`). |
| **SCA (Trivy)** | `.github/workflows/security.yml` (`0.76.1`) | Analyse des vulnérabilités des dépendances (`fs --scanners vuln`). |
| **SBOM (Syft)** | `.github/workflows/security.yml` (`v1.55.0`) | Génération de l'inventaire logiciel au format CycloneDX JSON (`sbom.cdx.json`) publié en artefact. |
| **Maintenance (Dependabot)** | `.github/dependabot.yml` | Surveillance hebdomadaire des mises à jour (`npm`, `github-actions`, `docker`). |

---

## 2. Seuils de blocage (Quality Gate)

Pour garantir qu'aucune régression critique ne soit intégrée sur la branche principale (`main`), les seuils suivants sont appliqués :

* **Détection de secrets (Gitleaks) :** **0 fuite tolérée** (hors empreintes explicitement déclarées). Tout secret détecté dans l'historique échoue le job (`exit code 1`).
* **Analyse statique SAST (Semgrep) :** **Bloquante sur toute alerte détectée** via l'option `--error` sur les règles `p/owasp-top-ten` et `p/javascript`. Le rapport complet (`semgrep.json`) est systématiquement exporté en artefact (`semgrep-report`).
* **Analyse des dépendances SCA (Trivy) :** **Bloquante sur les sévérités `HIGH` et `CRITICAL`** (`--severity HIGH,CRITICAL --exit-code 1`).
* **Génération SBOM (Syft) :** **Obligatoire** à chaque exécution du pipeline de sécurité avec publication de l'artefact `sbom-cyclonedx` (`CycloneDX 1.7`).

---

## 3. Exceptions et règles d'ignorance

Le projet reposant sur **OWASP Juice Shop** (application volontairement vulnérable pour l'apprentissage), plusieurs mécanismes d'exception encadrés sont en place afin d'éviter les faux positifs bloquants :

1. **Secrets de test intégrés (`.gitleaks.toml`) :**
   * Conservation des règles par défaut (`[extend] useDefault = true`).
   * Exclusion du répertoire applicatif `^starter/app/` contenant les clés et identifiants volontairement exposés par Juice Shop.
2. **Empreintes de secrets neutralisées (`.gitleaksignore`) :**
   * Permet d'ignorer spécifiquement l'empreinte (*fingerprint*) d'un faux secret de test présent dans l'historique Git, accompagnée d'un commentaire justificatif.
3. **Vulnérabilités sans correctif disponible (`Trivy`) :**
   * Utilisation du drapeau `--ignore-unfixed` afin de ne pas bloquer le pipeline sur des CVE pour lesquelles aucun correctif officiel n'existe encore.
4. **Exceptions CVE ciblées (`.trivyignore.yaml`) :**
   * Fichier dédié aux vulnérabilités intentionnelles ou acceptées temporairement, chaque entrée devant comporter une justification (`statement`) et une date d'expiration (`expires`).

---

## 4. Bilan des exécutions et points d'attention

Lors de la validation du pipeline (commit `6cd8d01`), les résultats suivants ont été constatés :

* **Gitleaks Secrets Scan (`SUCCÈS` — 13s) :** 19 commits analysés, aucune fuite non autorisée détectée.
* **SBOM Generation avec Syft (`SUCCÈS` — 9s) :** Génération valide du fichier `sbom.cdx.json` (CycloneDX 1.7, 5,02 Ko) inventoriant les composants et workflows du dépôt, publié en artefact (`sbom-cyclonedx`).
* **SAST avec Semgrep (`ÉCHEC` — `exit code 1`) :** 331 règles exécutées sur 1 361 fichiers, remontant **53 findings bloquants** (incluant les vulnérabilités natives de Juice Shop dans `starter/app/` ainsi que le cas de test volontaire `eval(req.query.x)` dans `2fa.ts`).
  * *Action :* Ne pas bloquer sur l'existant de `starter/app/` en production (via `.semgrepignore` ou `--baseline-commit` sur les Pull Requests) et retirer le code de test `eval(...)` avant fusion sur `main`.
* **SCA avec Trivy (`SUCCÈS` — 24s) :** Aucune vulnérabilité `HIGH`/`CRITICAL` remontée à la racine (`Number of language-specific files: 0`), les manifestes applicatifs (`package.json` / lockfiles) étant situés dans le sous-dossier `starter/app/`.
  * *Action :* Cibler explicitement `./starter/app` dans la commande Trivy (et/ou scanner l'image Docker construite) pour couvrir réellement les dépendances Node.js.
* **Dependabot (`ÉCHEC` sur l'écosystème `docker`) :** Dependabot signale `No Dockerfiles nor Kubernetes YAML found in /` car le `Dockerfile` se trouve dans `/starter` et les fichiers `npm` dans `/starter/app`.
  * *Action :* Mettre à jour `.github/dependabot.yml` avec `directory: "/starter"` pour `docker` et `directory: "/starter/app"` pour `npm`.