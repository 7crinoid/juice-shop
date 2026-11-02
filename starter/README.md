# Juice Shop DevSecOps : dépôt de départ

Votre dépôt pour le module DevSecOps : vous y sécurisez, TP après TP, la chaîne de livraison d'une application volontairement vulnérable, [OWASP Juice Shop](https://owasp.org/www-project-juice-shop/).

> **Juice Shop est vulnérable exprès.** Ne l'exposez jamais sur Internet. Sur le réseau de l'école, il est joignable par les autres : arrêtez la stack en fin de séance (`docker stack rm shop`). On n'attaque que ce qui nous appartient.

## Contenu

```
├── app/                    # code de Juice Shop (version épinglée, voir app/VENDORED.md)
├── scripts/fetch-app.sh    # récupère app/ : version et commit épinglés
├── Dockerfile              # image de l'application : naïve, durcie au TP4
├── stack.yml               # déploiement Docker Swarm : faible, durci au TP4
├── terraform/              # hébergement cloud (une VM) : à analyser, pas à appliquer
├── .github/workflows/ci.yml  # pipeline : build seul au départ, complété à chaque TP
└── docs/                   # le dossier, une partie par TP
```

## Mise en place (TP0)

### 1. Votre dépôt

1. Créez un dépôt avec le dossier fourni
2. Ajoutez hellodamien comme collaborateur (*Settings → Collaborators*), en lecture.

La protection de branche (TP2) n'est disponible sur un dépôt privé qu'avec GitHub Pro, gratuit avec le [GitHub Student Developer Pack](https://education.github.com/pack).

### 2. L'application sur Swarm

```console
$ docker swarm init
$ docker stack deploy -c stack.yml shop
$ docker service ls
ID             NAME       MODE         REPLICAS   IMAGE                           PORTS
…              shop_web   replicated   1/1        bkimminich/juice-shop:v20.3.0   *:3000->3000/tcp
```

Ouvrez http://localhost:3000 (le premier démarrage prend une minute). Journaux : `docker service logs -f shop_web`.

Si `docker swarm init` signale plusieurs adresses, ajoutez `--advertise-addr 127.0.0.1`.

### 3. Le pipeline

Onglet **Actions** de votre dépôt : le workflow `ci` doit s'exécuter à chaque push. Le build de l'image prend une dizaine de minutes la première fois.

## Sans Docker sur votre poste

| Solution | Comment | Limites |
|---|---|---|
| GitHub Codespaces | *Code → Codespaces → Create codespace* sur votre dépôt : Docker est installé, `docker swarm init` fonctionne. Le port 3000 s'ouvre dans l'onglet *Ports* | Quota gratuit mensuel limité : arrêtez le codespace après la séance |
| Play with Docker | https://labs.play-with-docker.com (compte Docker Hub) : *Add new instance*, `git clone`, puis les mêmes commandes | Session de 4 h, tout est effacé ensuite |
| VM Linux | Une VM (VirtualBox, UTM, cloud) avec Docker Engine | À installer avant la séance |

Le pipeline GitHub Actions n'a besoin que de votre navigateur : les outils tournent sur les runners de GitHub.

## Mettre à jour Juice Shop

`app/` contient le code d'une version précise de Juice Shop, récupéré par `scripts/fetch-app.sh` (tag **et** SHA du commit, vérifiés). Pour changer de version : modifiez les deux valeurs en tête du script, supprimez `app/`, relancez le script, puis `git add --force app`.
