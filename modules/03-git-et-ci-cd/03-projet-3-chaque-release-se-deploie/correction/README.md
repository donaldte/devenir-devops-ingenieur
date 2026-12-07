# Corrigé du projet 3 — la CI/CD de Mboa Market

> **Essaie d'abord sans regarder.** Fais les étapes en suivant le replay, et ne viens ici qu'après, ou quand tu
> bloques vraiment. Les fichiers de chaque étape, un par un, sont dans [`../etapes/`](../etapes/).

[`mboa-market/`](mboa-market/) est le dépôt **tel qu'il est à la fin de l'atelier** : la boutique du
projet 2, plus toute sa chaîne CI/CD. Il est au nom du compte du formateur (`donaldte`, dans les noms des
images) : remplace-le par **ton** compte GitHub, en minuscules.

| Fichier | Ce qu'il fait | Étape |
|---|---|---|
| [`.github/workflows/ci.yml`](mboa-market/.github/workflows/ci.yml) | à chaque push et pull request : la boutique démarre sur un runner neuf, et répond | 1, 2 |
| [`.github/actions/attendre-reponse/action.yml`](mboa-market/.github/actions/attendre-reponse/action.yml) | ta propre action : attendre qu'une adresse réponde, avec un délai | 2 |
| [`compose.yaml`](mboa-market/compose.yaml) | les images viennent de `ghcr.io`, au numéro de la version | 3 |
| [`.github/workflows/livraison.yml`](mboa-market/.github/workflows/livraison.yml) | un tag `vX.Y.Z` : les tests, les trois images, la release, puis la production après ton approbation | 3, 5 |
| [`deploiement/mboa-deployer`](mboa-market/deploiement/mboa-deployer) | la seule commande que la clé du `livreur` peut lancer : mettre une version en production | 4 |
| [`deploiement/sudoers`](mboa-market/deploiement/sudoers) | ce que le `livreur` peut faire en root : ce déploiement, rien d'autre | 4 |
| [`.github/dependabot.yml`](mboa-market/.github/dependabot.yml) | les nouvelles versions des actions, proposées chaque semaine en pull request | 7 |

## Les réglages de ton dépôt (Settings)

- **Environments → `production`** : *Required reviewers* (toi), *Deployment branches and tags* : les tags
  `v*` seulement ; les secrets de la production (la clé privée du `livreur`) et ses variables (l'adresse
  de ta machine, son empreinte SSH) vivent **dans l'environnement**, pas dans le dépôt.
- **Rules** : `main` protégé par le check de la CI.
- **Packages** : les trois images, liées au dépôt.

## Le retour arrière

Une version casse la production ? **Actions → Livraison** → le run de la version d'avant → la flèche ⟳
à côté du job **Production** → *Re-run jobs* → approuve. Une minute après, la production est revenue à cette
version. Rien à reconstruire : les images de chaque version sont déjà sur `ghcr.io`. (Les données, elles, ne
reculent pas : c'est le rôle des sauvegardes du projet 2.)
