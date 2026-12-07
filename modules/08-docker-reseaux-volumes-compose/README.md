# Module 08 · Docker : réseaux, volumes et Compose

<sub>② Les conteneurs · [⬅️ 07 · Scripts shell et Docker](../07-scripts-shell-et-docker) · [🏠 Sommaire](../../README.md#-les-15-modules) · [09 · Projet 2 · La boutique Mboa Market en Docker Compose ➡️](../09-projet-2-boutique-docker-compose)</sub>

La boutique Mboa Market, version 2, en trois conteneurs. D'abord à la main, avec Docker seul : deux conteneurs qui s'appellent par leur nom, une base dont les données survivent. Puis toute la boutique dans un seul fichier, avec Docker Compose.

## 🎯 À la fin du module, tu sais

- pourquoi `localhost` ne marche pas entre deux conteneurs, et comment Docker les branche ;
- faire parler des conteneurs par leur nom, sur un réseau que tu crées ;
- entre conteneurs, ne publier aucun port : une seule porte, sur `127.0.0.1` ;
- choisir entre volume nommé, bind mount et tmpfs ; sauvegarder et restaurer une base ;
- décrire une application dans un `compose.yaml` : services, réseaux, volumes, healthchecks, `depends_on` ;
- savoir ce que `docker compose down -v` détruit.

## 📺 Le cours

| | |
|---|---|
| 🎞️ [**Les diapos**](cours/diapos.pdf) | 36 pages, celles du replay |
| 📄 [**Le support**](cours/support.pdf) | 17 pages : l'essentiel du module, à garder |
| 🎬 [**Le déroulé de la séance**](cours/deroule.md) | chaque commande tapée en direct, expliquée, avec ce qu'elle affiche |

## 🧪 La pratique

### TP 8 · La boutique : réseaux, volumes, Compose

Dans `~/tp08/boutique` : l'API version 2, la base, Nginx, et un modèle de `compose.yaml`.

| Ticket | | Ce qu'on te demande |
|---|---|---|
| `OPS-801` | ★ | Deux conteneurs qui s'appellent par leur nom |
| `OPS-802` | ★★ | À la main : l'API appelle sa base par son nom |
| `OPS-803` | ★★ | À la main : les données survivent au conteneur |
| `OPS-804` | ★★ | La boutique en un fichier : Compose |
| `OPS-805` | ★★ | Chacun son réseau : front et back |
| `OPS-806` | ★★★ | Sauvegarder, tout casser, restaurer |

```bash
sudo ./labo.sh installer tp08       # depuis le dossier du dépôt, sur ta machine de labo
sudo labo-verifier tp08              # ton score, ticket par ticket, autant de fois que tu veux
sudo labo-reinitialiser tp08         # tout recommencer (ton travail est mis de côté, pas effacé)
```

Les tickets complets : sur ta machine, `/srv/mboamarket/tickets/tp08.md` (ils s'affichent aussi à chaque connexion), et ici : [`tp08/fichiers/tp08.md`](tp08/fichiers/tp08.md).

## ✅ La correction

**Essaie d'abord sans regarder** : fais les tickets, vérifie avec `labo-verifier`, puis compare. → [**La correction**](correction/)

---

<sub>[⬅️ 07 · Scripts shell et Docker](../07-scripts-shell-et-docker) · [🏠 Sommaire](../../README.md#-les-15-modules) · [09 · Projet 2 · La boutique Mboa Market en Docker Compose ➡️](../09-projet-2-boutique-docker-compose)</sub>
