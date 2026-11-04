# Partie 1 — Modèle de menaces et exigences

> TP1. Méthode : les 4 questions du modèle de menaces, STRIDE, exigences OWASP ASVS.

## 1. Que construit-on ?

Description courte de l'application et de son déploiement (Swarm, CI, registre).

Diagramme de flux de données (image ou bloc Mermaid) : entités externes, processus, stockages, flux, **frontières de confiance**.

## 2. Qu'est-ce qui peut mal tourner ?

Au moins 2 menaces par lettre STRIDE. Notez impact et probabilité de 1 à 3 ; risque = impact × probabilité.

| # | Élément ou flux | STRIDE | Menace | Impact | Proba. | Risque |
|---|---|---|---|---|---|---|
| M1 | | S | | | | |

| # | Élément ou flux | STRIDE | Menace | Impact | Proba. | Risque |
|---|---|---|---|---|---|---|
| **M1** | Flux Authentification ↔ API | **S**poofing | Vol de jeton JWT ou manipulation de l'en-tête pour usurper l'identité d'un autre utilisateur. | 3 | 2 | **6** |
| **M2** | Formulaire de Login ↔ API | **S**poofing | Contournement d'authentification via injection SQL dans le champ de connexion pour obtenir les droits administrateur. | 3 | 3 | **9** |
| **M3** | Panier / API Commandes | **T**ampering | Modification illicite des prix ou des quantités d'articles dans le panier lors du transit vers l'API. | 2 | 3 | **6** |
| **M4** | Dépôt GitHub ↔ Pipeline CI | **T**ampering | Altération du code source ou empoisonnement des dépendances npm avant la compilation dans la CI. | 3 | 1 | **3** |
| **M5** | API / Actions Admin | **R**epudiation | Absence de journalisation sécurisée et détaillée des actions de suppression ou de modification de comptes administrateurs. | 2 | 2 | **4** |
| **M6** | Fichiers de Journaux (Logs) | **R**epudiation | Modification ou effacement des fichiers journaux par un attaquant ayant obtenu un accès en écriture sur le conteneur. | 2 | 2 | **4** |
| **M7** | Répertoire FTP `/ftp` | **I**nformation Disclosure | Exposition non intentionnelle de fichiers sensibles ou de sauvegardes dans le dossier `/ftp` accessible publiquement. | 3 | 3 | **9** |
| **M8** | Gestionnaire d'Erreurs API | **I**nformation Disclosure | Retour de messages d'erreur techniques verbeux (stack traces, structures SQL) exposant la logique interne de l'application. | 2 | 3 | **6** |
| **M9** | Dossier `uploads/` ↔ API | **D**enial of Service | Saturation de l'espace disque ou de la mémoire via l'upload massif de fichiers volumineux non restreints. | 2 | 2 | **4** |
| **M10** | API Express / Boucles | **D**enial of Service | Exploitation de requêtes complexes ou de boucles bloquantes provoquant un épuisement du thread unique Node.js. | 3 | 2 | **6** |
| **M11** | API Profil / IDOR | **E**levation of Privilege | Consultation ou modification des données personnelles d'autres utilisateurs via la manipulation d'identifiants numériques directs (IDOR). | 3 | 3 | **9** |
| **M12** | Dépendances npm / Conteneur | **E**levation of Privilege | Utilisation de bibliothèques tierces obsolètes contenant des vulnérabilités connues (RCE) dans le conteneur Swarm. | 3 | 2 | **6** |

## 3. Que fait-on contre ?

| Menace | Traitement (atténuer, éliminer, transférer, accepter) | Mesure | Où (code, pipeline, stack, infra) |
|---|---|---|---|
| M1 | | | |

| Menace | Traitement | Mesure de sécurité | Localisation |
|---|---|---|---|
| **M1** | Atténuer | Signature cryptographique robuste des JWT, expiration courte et stockage sécurisé (httpOnly / cookies sécurisés). | Code (Backend) |
| **M2** | Éliminer | Utilisation systématique de requêtes paramétrées (ORM Sequelize) et validation stricte des entrées utilisateur. | Code (Backend) |
| **M3** | Atténuer | Validation côté serveur des prix et des montants du panier ; interdiction de faire confiance aux données envoyées par le client. | Code (Backend) |
| **M4** | Atténuer | Mise en place de contrôles d'intégrité (Signed Commits, vérification SCA avec npm audit/Gitleaks dans la CI). | Pipeline CI |
| **M5** | Atténuer | Centralisation et horodatage immuable des journaux d'audit pour les actions sensibles (Winston / ELK). | Code & Infrastructure |
| **M6** | Transférer | Stockage des logs sur un volume externe sécurisé en lecture seule pour les conteneurs applicatifs. | Infrastructure (Docker Stack) |
| **M7** | Éliminer | Désactivation ou restriction stricte des listes de répertoires (`autoindex off` / filtrage des extensions autorisées sur `/ftp`). | Stack & Code |
| **M8** | Atténuer | Désactivation des modes de débogage verbeux en production et standardisation des messages d'erreur génériques. | Code (Config) |
| **M9** | Atténuer | Imposition de quotas stricts sur la taille des fichiers uploadés et limitation du débit (Rate Limiting). | Code (Middleware) |
| **M10** | Atténuer | Mise en place de limiteurs de débit globaux (rate-limiting via Express) et timeouts stricts sur les requêtes lourdes. | Code (Backend) |
| **M11** | Éliminer | Vérification systématique des autorisations et des rôles (Access Control) liés à l'utilisateur authentifié pour chaque requête d'objet. | Code (Backend) |
| **M12** | Atténuer | Intégration d'un scanner de vulnérabilités d'images (Trivy) et de dépendances (Snyk / Dependabot) dans le pipeline. | Pipeline CI |

## 4. Exigences de sécurité (ASVS)

8 exigences au moins, niveau L1 ou L2, chacune reliée à une menace et à un moyen de vérification.

| Exigence | Référence ASVS | Menaces | Vérification (outil, test, revue) |
|---|---|---|---|
| | | | |

| # | Exigence | Référence ASVS | Menaces couvertes | Moyen de vérification |
|---|---|---|---|---|
| **E1** | Valider, filtrer et encoder toutes les entrées utilisateur provenant des requêtes HTTP. | ASVS 5.1.3 (L1) | M2 | Semgrep / Revue de code |
| **E2** | S'assurer que l'application applique un contrôle d'accès adéquat pour empêcher les IDOR. | ASVS 4.2.1 (L1) | M11 | Tests fonctionnels de sécurité / ZAP |
| **E3** | Vérifier que les jetons de session (JWT) sont signés cryptographiquement et validés de manière sécurisée. | ASVS 3.5.2 (L1) | M1 | Revue de code / Test unitaire |
| **E4** | Restreindre l'accès aux répertoires de fichiers publics (`/ftp`, `/uploads`) et empêcher le listage. | ASVS 12.1.1 (L1) | M7, M9 | Checkov / Scan ZAP |
| **E5** | S'assurer que les messages d'erreur ne révèlent pas d'informations sensibles sur l'infrastructure ou le code. | ASVS 7.1.1 (L1) | M8 | Revue de code / ZAP |
| **E6** | Vérifier que toutes les bibliothèques tierces et composants open-source sont analysés pour détecter des failles. | ASVS 14.2.1 (L1) | M12 | Trivy / npm audit dans la CI |
| **E7** | Implémenter des contrôles de limitation de débit (Rate Limiting) sur les points d'API sensibles. | ASVS 11.2.1 (L2) | M9, M10 | Test d'intégration / Revue de configuration |
| **E8** | Consigner dans les journaux les événements de sécurité critiques (échecs d'authentification, accès non autorisés). | ASVS 7.3.1 (L1) | M5, M6 | Revue de configuration / Checkov |
## 5. A-t-on bien travaillé ?

Ce qui n'est pas couvert, hypothèses, quand mettre ce modèle à jour.
