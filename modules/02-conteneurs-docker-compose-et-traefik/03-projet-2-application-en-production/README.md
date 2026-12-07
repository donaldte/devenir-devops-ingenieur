# Atelier — Projet 2 : ton application en production sur ton sous-domaine

<sub>[Sommaire](../../../README.md#programme) › [Module 2 · Conteneurs : Docker, Compose et Traefik](../) › Séance 3 sur 3</sub>

Tu construis, étape par étape, toute la boutique en six services dans un seul `compose.yaml` : Traefik, le site, l'API, PostgreSQL, Redis et la sauvegarde. À la fin, elle est **sur Internet**, à ton nom, en HTTPS, avec une sauvegarde chaque minute que tu as **prouvée** en restaurant après avoir tout détruit.

## Objectifs

À la fin de la séance, tu sais :

- décrire une application complète en six services, dans un seul `compose.yaml` ;
- n'ouvrir qu'une porte (Traefik, en HTTPS, Let's Encrypt), et cacher la base sur un réseau interne ;
- garder les données dans des volumes, et les secrets dans `.env`, jamais dans Git ;
- sauvegarder la base chaque minute, et restaurer après un incendie ;
- publier ton projet sur GitHub, avec son README et sa licence, sans aucun secret.

## Architecture

```mermaid
flowchart LR
    nav([Navigateur]) -- "HTTPS<br/>boutique.prénom.domaine" --> traefik
    subgraph vm ["Ta VM · docker compose"]
        subgraph front ["réseau front"]
            traefik["Traefik v3<br/>Let's Encrypt"]
            frontend["frontend<br/>nginx"]
        end
        backend["backend<br/>API Python"]
        subgraph back ["réseau back, interne"]
            db[("PostgreSQL 18")]
            redis[("Redis 8")]
            sauvegarde["sauvegarde<br/>cron"]
        end
    end
    traefik -- "/" --> frontend
    traefik -- "/api" --> backend
    backend --> db
    backend --> redis
    sauvegarde -- "pg_dump chaque minute" --> db
    sauvegarde -- ".sql.gz" --> disque[("/var/backups/mboa-market")]
```

| Service | Son rôle | Réseau | Port publié |
|---|---|---|---|
| `traefik` | la seule porte : `/` vers le site, `/api` vers l'API, HTTPS | front | 80, 443 |
| `frontend` | la page de la boutique (Nginx) | front | aucun |
| `backend` | l'API : les produits, le cache, le compteur de visites | front et back | aucun |
| `db` | PostgreSQL 18, les données dans un volume | back | aucun |
| `redis` | les produits en cache, le compteur | back | aucun |
| `sauvegarde` | `pg_dump` chaque minute ; la dernière heure est gardée | back | aucun |

## Cours

| Document | Description |
|---|---|
| [Diapositives](cours/diapos.pdf) | 33 pages, celles du replay |
| [Support de cours](cours/support.pdf) | 18 pages : l'essentiel de la séance |
| [Déroulé de la séance](cours/deroule.md) | chaque commande tapée en direct, expliquée, avec ce qu'elle affiche |

## Le projet

### Le projet, en 9 étapes

Le point de départ est posé dans `~/mboa-market` : le code de l'API et du site, et les modèles à compléter. Une étape = un ticket = un commit.

| Ticket | Difficulté | Objectif |
|---|---|---|
| `P2-01` | ★ | Le dépôt et les secrets, dès le début |
| `P2-02` | ★ | La base et Redis, sur le réseau back |
| `P2-03` | ★★ | L'API, construite par Compose |
| `P2-04` | ★ | Le site |
| `P2-05` | ★★ | Traefik en HTTPS, la seule porte |
| `P2-06` | ★★ | Une sauvegarde chaque minute |
| `P2-07` | ★★ | L'exercice d'incendie |
| `P2-08` | ★ | Le README et la licence |
| `P2-09` | ★★ | Sur GitHub, sans aucun secret |

```bash
sudo ./labo.sh installer projet2       # depuis le dossier du dépôt, sur ta machine de labo
sudo labo-verifier projet2              # ton score, ticket par ticket, autant de fois que tu veux
sudo labo-reinitialiser projet2         # tout recommencer (ton travail est mis de côté, pas effacé)
```

Les tickets complets : sur ta machine, `/srv/mboamarket/tickets/projet2.md` (ils s'affichent aussi à chaque connexion), et ici : [`projet2/fichiers/projet2.md`](projet2/fichiers/projet2.md).

## Bon à savoir

- Il te faut Docker (TP 7), un serveur joignable depuis Internet et un nom de domaine : ajoute le CNAME `boutique.<prénom>` vers `<prénom>.<ton domaine>` ([le guide](../../../docs/nom-de-domaine.md)).
- Traefik prend les ports 80 et 443 : le Nginx du projet 1 doit s'arrêter (l'étape 5 le dit).
- Le projet fini, prêt à pousser : [`correction/mboa-market/`](correction/mboa-market/).

## Correction

Essaie d'abord sans regarder : fais les tickets, vérifie avec `labo-verifier`, puis compare avec [la correction](correction/).

---

<sub>[← Séance 2 · Docker Compose et Traefik : publier une application en HTTPS sur un vrai domaine](../02-docker-compose-et-traefik) · [Module 2](../) · [Sommaire](../../../README.md#programme) · [Module 3, séance 1 · Git en équipe : branches, rebase, pull requests et versions →](../../03-git-et-ci-cd/01-git-en-equipe)</sub>
