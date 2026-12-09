# Partie 1 — Modèle de menaces et exigences : OWASP Juice Shop

> TP1. Méthode : les 4 questions du modèle de menaces, STRIDE, exigences OWASP ASVS 5.0.

## 1. Que construit-on ?

### Description de l'application et du déploiement
* **Application :** OWASP Juice Shop est une application web e-commerce construite autour d'un frontend **Angular** (Single Page Application) et d'un backend **Node.js / Express** (`app/server.ts`, `app/routes/`). Elle utilise une base de données **SQLite** via l'ORM Sequelize, stocke des fichiers sur le système local (`ftp/`, `uploads/`, journaux applicatifs) et manipule des secrets cryptographiques (clés de signature JWT, `ctf.key`).
* **Chaîne de livraison et déploiement :** Le code source est versionné sur **GitHub**, testé et compilé via un pipeline **CI/CD**, publié sous forme d'image conteneur dans un **registre**, puis déployé sur un cluster **Docker Swarm** (`docker stack deploy -c stack.yml shop`).

### Diagramme de flux de données (DFD) et frontières de confiance

```mermaid
graph TD
    subgraph FC1 ["Frontière de Confiance 1 : Client / Réseau Externe"]
        Client["Client / Administrateur (Navigateur)"] -->|HTTPS / WSS| Frontend["Interface Angular (SPA)"]
    end

    subgraph FC2 ["Frontière de Confiance 2 : Application & Données"]
        Frontend -->|REST API JSON over HTTPS| Backend["API Express.js / Node.js"]
        Backend -->|SQL / Sequelize ORM| DB[("Base de données SQLite")]
        Backend -->|POSIX File I/O| Files["Système de fichiers (ftp/, uploads/, logs)"]
        Backend -->|Lecture / Signature| Keys["Clés JWT / ctf.key"]
    end

    subgraph FC3 ["Frontière de Confiance 3 : Chaîne de Livraison & Infra"]
        Dev["Développeur"] -->|HTTPS / SSH Git Push| GitHub["Dépôt GitHub"]
        GitHub -->|Webhook HTTPS| CI["Pipeline CI/CD"]
        CI -->|Docker Registry API HTTPS| Registry[("Registre de Conteneurs")]
        Registry -->|Docker Swarm API / Overlay| Swarm["Docker Swarm (stack.yml)"]
    end
```

---

## 2. Qu'est-ce qui peut mal tourner ?

Analyse **STRIDE** (2 menaces minimum par catégorie). Impact et probabilité notés de 1 à 3 ; `Risque = Impact × Probabilité`.

| # | Élément ou flux | STRIDE | Menace | Impact | Proba. | Risque |
|---|---|---|---|---|---|---|
| **M1** | Flux Authentification ↔ API | **S**poofing | Usurpation d'identité par falsification ou vol de jeton JWT (algorithme faible ou stockage non sécurisé côté client). | 3 | 2 | **6** |
| **M2** | Formulaire de Login ↔ API | **S**poofing | Contournement d'authentification administrateur via injection SQL (`' OR 1=1--`) dans le champ email du login. | 3 | 3 | **9** |
| **M3** | Flux Panier / Commandes ↔ API | **T**ampering | Altération des prix, remises ou quantités d'articles dans les requêtes JSON avant validation par l'API. | 2 | 3 | **6** |
| **M4** | Dépôt GitHub ↔ Pipeline CI | **T**ampering | Compromission du code source ou empoisonnement des dépendances `npm` (`package.json`) avant le build de l'image. | 3 | 1 | **3** |
| **M5** | API Admin / Routes sensibles | **R**epudiation | Absence de trace d'audit horodatée et non répudiable lors des actions critiques d'administration (suppression d'avis/utilisateurs). | 2 | 2 | **4** |
| **M6** | Fichiers de journaux (Logs) | **R**epudiation | Modification ou suppression des fichiers journaux locaux par un attaquant ayant obtenu une exécution sur le conteneur. | 2 | 2 | **4** |
| **M7** | Répertoire `/ftp` ↔ Client | **I**nformation Disclosure | Exposition de fichiers sensibles, sauvegardes ou indices via le listage public `/ftp` et contournement de filtre (Null Byte / Path Traversal). | 3 | 3 | **9** |
| **M8** | Gestionnaire d'erreurs Express | **I**nformation Disclosure | Divulgation de traces d'exécution complètes (stack traces, requêtes SQL, versions) dans les réponses HTTP d'erreur. | 2 | 3 | **6** |
| **M9** | Dossier `uploads/` ↔ API | **D**enial of Service | Saturation du disque ou de la mémoire du conteneur via l'envoi massif de fichiers volumineux sans quota ni limitation. | 2 | 2 | **4** |
| **M10** | API Express (Event Loop) | **D**enial of Service | Blocage de la boucle d'événements Node.js par des requêtes complexes (ReDoS ou absence de rate-limiting). | 3 | 2 | **6** |
| **M11** | API Profil / Panier (IDOR) | **E**levation of Privilege | Accès ou modification des données d'un autre utilisateur en manipulant les identifiants numériques dans les routes API. | 3 | 3 | **9** |
| **M12** | Dépendances `npm` / Image Swarm | **E**levation of Privilege | Exploitation d'une vulnérabilité critique connue (RCE) dans une bibliothèque tierce obsolète embarquée dans le conteneur. | 3 | 2 | **6** |

### Lien avec l'OWASP Top 10 2025 (5 menaces les plus graves)
1. **M2** (Injection SQL au login — Risque 9) → **A03:2025 — Injection**
2. **M11** (IDOR sur les ressources utilisateurs — Risque 9) → **A01:2025 — Broken Access Control**
3. **M7** (Exposition de fichiers via `/ftp` — Risque 9) → **A05:2025 — Security Misconfiguration**
4. **M1** (Falsification/vol de session JWT — Risque 6) → **A07:2025 — Identification and Authentication Failures**
5. **M12** (Composants vulnérables dans l'image — Risque 6) → **A06:2025 — Vulnerable and Outdated Components**

---

## 3. Que fait-on contre ?

| Menace | Traitement | Mesure | Où |
|---|---|---|---|
| **M1** | Atténuer | Utiliser un algorithme asymétrique robuste (RS256), valider strictement `alg`, réduire la durée de vie des JWT et stocker en cookie `HttpOnly`/`Secure`. | Code (Backend) |
| **M2** | Éliminer | Remplacer les requêtes SQL concaténées par des requêtes paramétrées via Sequelize et valider le format des entrées. | Code (Backend) |
| **M3** | Atténuer | Recalculer systématiquement les prix et totaux côté serveur depuis la base SQLite sans faire confiance au payload client. | Code (Backend) |
| **M4** | Atténuer | Activer la signature des commits Git, verrouiller les versions (`package-lock.json`) et scanner les secrets/dépendances en CI. | Pipeline CI |
| **M5** | Atténuer | Journaliser chaque action d'administration avec identifiant utilisateur, horodatage et IP source via un logger structuré. | Code (Backend) |
| **M6** | Transférer | Exporter les journaux en temps réel vers un collecteur externe immuable hors du conteneur applicatif. | Stack / Infra |
| **M7** | Éliminer | Désactiver l'exposition directe de `/ftp`, valider strictement les noms de fichiers contre la traversée de répertoire et bloquer les extensions sensibles. | Code & Stack |
| **M8** | Atténuer | Configurer `NODE_ENV=production` et renvoyer des messages d'erreur génériques sans stack trace côté client. | Code / Stack |
| **M9** | Atténuer | Limiter la taille maximale des fichiers uploadés (ex. 5 Mo), vérifier le type MIME réel et appliquer un quota par utilisateur. | Code (Middleware) |
| **M10** | Atténuer | Mettre en place un middleware de rate-limiting (ex. `express-rate-limit`) et auditer les expressions régulières contre le ReDoS. | Code (Backend) |
| **M11** | Éliminer | Vérifier côté serveur que l'ID de la ressource demandée appartient bien à l'utilisateur authentifié dans le JWT. | Code (Backend) |
| **M12** | Atténuer | Bloquer le déploiement dans la CI si un scan détecte des CVE critiques sur les paquets `npm` ou l'image Docker. | Pipeline CI |

---

## 4. Exigences de sécurité (ASVS 5.0)

| # | Exigence | Référence ASVS | Menaces | Vérification (outil, test, revue) |
|---|---|---|---|---|
| **E1** | Toutes les requêtes vers la base de données doivent utiliser des requêtes paramétrées ou un ORM sécurisé pour empêcher toute injection SQL. | ASVS 5.3.4 (L1) | M2 | **Semgrep** (règles SAST SQLi) + test unitaire |
| **E2** | L'application doit vérifier l'autorisation d'accès au niveau de chaque objet métier (prévention IDOR) avant toute lecture ou écriture. | ASVS 4.2.1 (L1) | M11 | **OWASP ZAP** + tests d'intégration API |
| **E3** | Les jetons JWT doivent être signés cryptographiquement avec une clé robuste, vérifier l'algorithme attendu et expirer rapidement. | ASVS 3.5.3 (L1) | M1 | Revue de code (`app/lib/insecurity.ts`) + **Semgrep** |
| **E4** | L'accès aux fichiers statiques et téléversements doit interdire toute traversée de répertoire (`../`) et restreindre les extensions autorisées. | ASVS 12.3.1 (L1) | M7, M9 | **OWASP ZAP** (Active Scan) + revue de code |
| **E5** | L'application en production ne doit jamais exposer de traces de pile (stack traces) ou détails techniques dans les réponses d'erreur. | ASVS 7.4.1 (L1) | M8 | **OWASP ZAP** + **Checkov** (variables env `stack.yml`) |
| **E6** | Les dépendances tierces et images de conteneurs doivent être exemptes de vulnérabilités critiques connues avant mise en production. | ASVS 14.2.1 (L1) | M4, M12 | **Trivy** (scan image & `package-lock.json` en CI) |
| **E7** | Aucun secret, clé privée (`ctf.key`) ou jeton ne doit être présent en clair dans le dépôt Git ou l'image conteneur. | ASVS 14.3.3 (L1) | M1, M4 | **Gitleaks** dans le pipeline CI |
| **E8** | Les points d'accès critiques (authentification, upload, API) doivent être protégés par une limitation de débit et de taille de charge utile. | ASVS 11.1.4 (L2) | M9, M10 | Test de charge / revue de configuration Express |
| **E9** | Les événements de sécurité (connexions échouées, actions admin, refus d'accès) doivent être journalisés de manière structurée et protégée. | ASVS 7.1.1 (L1) | M5, M6 | **Checkov** (configuration volumes/logs Swarm) + revue |

---

## 5. A-t-on bien travaillé ?

* **Ce qui n'est pas couvert :** La sécurité matérielle de l'hôte Docker Swarm, la sécurité réseau sous-jacente (pare-feu cloud, segmentation VLAN), la gestion du chiffrement TLS au niveau du reverse-proxy frontal et les attaques par ingénierie sociale ciblant les développeurs.
* **Hypothèses :** Le cluster Docker Swarm est exposé derrière un reverse-proxy terminant le TLS (HTTPS), les secrets Docker Swarm sont utilisés pour injecter les clés en production, et la base SQLite est utilisée uniquement dans un cadre mono-instance.
* **Quand mettre ce modèle à jour :** À chaque ajout d'une nouvelle route API ou d'un nouveau flux de données (ex. nouveau moyen de paiement), lors d'une modification de l'architecture de déploiement (`stack.yml` ou pipeline CI/CD), ou après la découverte d'une vulnérabilité critique.