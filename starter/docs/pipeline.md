# Partie 2 — Le pipeline

> TP2 à TP5. Décrivez chaque contrôle de `.github/workflows/ci.yml`.

| Job | Outil et version | Ce qu'il analyse | Quand | Bloquant ? | Rapport |
|---|---|---|---|---|---|
| build | Docker | construit l'image | push, PR | oui | — |

## Durcissement du workflow (TP2)

Permissions, actions épinglées par SHA, protection de la branche `main`.

## Détection de secrets (TP2)

- Hook pre-commit : …
- Job CI : …
- Faux secret commité : capture du job en échec, puis en succès (`docs/images/`).
- Exclusions (`.gitleaks.toml`, `.gitleaksignore`) et leur justification.
