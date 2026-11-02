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

## 3. Que fait-on contre ?

| Menace | Traitement (atténuer, éliminer, transférer, accepter) | Mesure | Où (code, pipeline, stack, infra) |
|---|---|---|---|
| M1 | | | |

## 4. Exigences de sécurité (ASVS)

8 exigences au moins, niveau L1 ou L2, chacune reliée à une menace et à un moyen de vérification.

| Exigence | Référence ASVS | Menaces | Vérification (outil, test, revue) |
|---|---|---|---|
| | | | |

## 5. A-t-on bien travaillé ?

Ce qui n'est pas couvert, hypothèses, quand mettre ce modèle à jour.
