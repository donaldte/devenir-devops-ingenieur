# Docker : images, conteneurs, volumes et réseaux

<sub>[Sommaire](../../../README.md#programme) › [Module 2 · Conteneurs : Docker, Compose et Traefik](../) › Séance 1 sur 3</sub>

Deux heures en une soirée : la première rattrape le shell (lire un script d'entreprise de haut en bas, écrire les scripts de Mboa Market, ShellCheck), la seconde ouvre Docker : images, conteneurs, couches, et l'API de Mboa Market mise en image, comme en production.

## Objectifs

À la fin de la séance, tu sais :

- lire un script d'entreprise avec une méthode, et dire ce que fait chaque partie ;
- les briques de tous les scripts : guillemets, expansions, tests, boucles, fonctions, redirections, `trap` ;
- déboguer avec `bash -n`, `bash -x` et ShellCheck ;
- la différence entre un conteneur et une VM, une image et un conteneur, et ce qu'est une couche ;
- écrire un Dockerfile multi-étapes, avec un utilisateur non root et un healthcheck ;
- garder les données dans un volume, et publier un port sans trouer ton pare-feu.

## Cours

| Document | Description |
|---|---|
| [Diapositives](cours/diapos.pdf) | 28 pages, celles du replay |
| [Support de cours](cours/support.pdf) | 18 pages : l'essentiel de la séance |
| [Déroulé de la séance](cours/deroule.md) | chaque commande tapée en direct, expliquée, avec ce qu'elle affiche |

## Travaux pratiques

### TP 6 · Les scripts de Mboa Market

Dans `~/tp06` : un vrai script de sauvegarde à lire, les ventes et le journal d'accès à analyser, et cinq scripts à écrire, du plus simple au gros script de santé.

| Ticket | Difficulté | Objectif |
|---|---|---|
| `OPS-601` | ★ | Lire le script de sauvegarde |
| `OPS-602` | ★ | `bonjour.sh` : un vrai script |
| `OPS-603` | ★★ | `ventes.sh` : le chiffre d'affaires par ville |
| `OPS-604` | ★★ | `top-ip.sh` : qui frappe le plus à la porte ? |
| `OPS-605` | ★★ | `ranger.sh` : ranger sans rien casser |
| `OPS-606` | ★★★ | `sante.sh` : le gros script |

```bash
sudo ./labo.sh installer tp06       # depuis le dossier du dépôt, sur ta machine de labo
sudo labo-verifier tp06              # ton score, ticket par ticket, autant de fois que tu veux
sudo labo-reinitialiser tp06         # tout recommencer (ton travail est mis de côté, pas effacé)
```

Les tickets complets : sur ta machine, `/srv/mboamarket/tickets/tp06.md` (ils s'affichent aussi à chaque connexion), et ici : [`tp06/fichiers/tp06.md`](tp06/fichiers/tp06.md).

### TP 7 · Mboa Market en conteneurs

Dans `~/tp07/api` : l'API de Mboa Market et un Dockerfile naïf. À toi d'en faire une image deux fois plus légère, qui ne tourne pas en root, avec un healthcheck honnête.

| Ticket | Difficulté | Objectif |
|---|---|---|
| `OPS-701` | ★ | Docker sur ta VM durcie, pare-feu toujours actif |
| `OPS-702` | ★★ | L'image de l'API en multi-étapes, deux fois plus légère |
| `OPS-703` | ★★ | L'API ne tourne pas en root |
| `OPS-704` | ★★ | Un healthcheck qui dit la vérité |
| `OPS-705` | ★★ | Les données survivent au conteneur |
| `OPS-706` | ★★ | Le pare-feu protège aussi les conteneurs |

```bash
sudo ./labo.sh installer tp07       # depuis le dossier du dépôt, sur ta machine de labo
sudo labo-verifier tp07              # ton score, ticket par ticket, autant de fois que tu veux
sudo labo-reinitialiser tp07         # tout recommencer (ton travail est mis de côté, pas effacé)
```

Les tickets complets : sur ta machine, `/srv/mboamarket/tickets/tp07.md` (ils s'affichent aussi à chaque connexion), et ici : [`tp07/fichiers/tp07.md`](tp07/fichiers/tp07.md).

## Bon à savoir

- Le TP 7 suppose le pare-feu du projet 1 (`ufw` actif) : Docker contourne `ufw` si on le laisse faire, et le ticket OPS-706 t'apprend à l'en empêcher.

## Correction

Essaie d'abord sans regarder : fais les tickets, vérifie avec `labo-verifier`, puis compare avec [la correction](correction/).

---

<sub>[← Module 1, séance 7 · Atelier — Projet 1 : ton serveur durci et automatisé](../../01-linux-reseau-et-premier-serveur/07-projet-1-serveur-durci) · [Module 2](../) · [Sommaire](../../../README.md#programme) · [Séance 2 · Docker Compose et Traefik : publier une application en HTTPS sur un vrai domaine →](../02-docker-compose-et-traefik)</sub>
