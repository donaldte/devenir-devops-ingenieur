# PostgreSQL en production : rôles, connexions, performances et réplication

<sub>[Sommaire](../../../README.md#programme) › [Module 6 · Données, sauvegardes et montées de version](../) › Séance 1 sur 6</sub>

La base de ta boutique (le projet 2) tourne, mais l'API s'y connecte avec `mboa`, un superutilisateur créé par l'image Docker : une seule injection SQL, et l'attaquant a tous les droits. Cette séance la met « en production » : des comptes qui n'ont que ce qu'il leur faut, des connexions sous contrôle, une requête lente trouvée et corrigée, et une réplique toujours à jour. Tout se fait dans une base d'entraînement, sans toucher à ta boutique.

## Objectifs

À la fin de la séance, tu sais :

- définir les mots de PostgreSQL : instance, base, schéma, rôle, privilège, propriétaire, pg_hba.conf, connexion, transaction, WAL, plan, index, réplication, slot, bascule ;
- créer un compte d'application et un compte de lecture avec le strict nécessaire (`REVOKE`, `GRANT`, `ALTER DEFAULT PRIVILEGES`), et des mots de passe SCRAM ;
- lire et modifier pg_hba.conf, et dire quelle ligne laisse entrer une connexion ;
- limiter les connexions d'un rôle, et couper les transactions oubliées et les requêtes trop longues ;
- trouver la requête la plus coûteuse (`pg_stat_statements`), lire son plan (`EXPLAIN ANALYZE`) et la corriger par un index construit sans bloquer la table ;
- monter une réplique en flux (`pg_basebackup`, un slot), suivre son retard, et expliquer pourquoi elle refuse d'écrire ;
- choisir entre réplication synchrone et asynchrone, et promouvoir une réplique sans créer deux primaires (le split-brain).

## Support de cours

[Le support de la séance](cours/support.pdf) (6 pages) : l'essentiel du cours, à garder à côté du replay.

## Travaux pratiques

### TP 13 · PostgreSQL en production

L'audit de sécurité de Mboa Market a rendu son rapport : l'API se connecte en superutilisateur, le rapport des commandes du matin est de plus en plus lent, et il n'y a aucune copie à jour de la base. Tu corriges tout dans `~/tp13`, une copie de la base de la boutique en plus grand (20 000 clients, 600 000 commandes), dans des conteneurs PostgreSQL 18 : un primaire, une réplique, et un client qui joue l'application. Aucun port n'est ouvert sur ta machine : on entre par `docker compose exec`, ou par le raccourci `./pg`.

| Ticket | Difficulté | Objectif |
|---|---|---|
| `OPS-1301` | ★★ | La boutique ne se connecte plus en superutilisateur |
| `OPS-1302` | ★ | Les connexions sous contrôle |
| `OPS-1303` | ★★ | La requête lente du rapport |
| `OPS-1304` | ★★ | Une réplique, toujours à jour |
| `OPS-1305` | ★★★ | La bascule (le devoir, pour la séance suivante) |

```bash
sudo ./labo.sh installer tp13       # depuis le dossier du dépôt, sur ta machine de labo
sudo labo-verifier tp13              # ton score, ticket par ticket, autant de fois que tu veux
sudo labo-reinitialiser tp13         # tout recommencer (la base d'entraînement repart de zéro, ton dossier est mis de côté)
```

Les tickets complets : sur ta machine, `/srv/mboamarket/tickets/tp13.md` (ils s'affichent aussi à chaque connexion), et ici : [`tp13/fichiers/tp13.md`](tp13/fichiers/tp13.md).

## Bon à savoir

- Il te faut Docker sur ta machine (installé au TP 7). L'image est `postgres:18-alpine`, celle de ta boutique.
- Au premier `docker compose up`, la base se remplit : compte une minute avant que le primaire soit `healthy`.
- Les mots de passe du TP sont dans `~/tp13/.env` (lisible par toi seul) : il ne va jamais dans Git, ni sur un écran partagé.
- Après la bascule (OPS-1305), ne relance pas `docker compose up` : il redémarrerait l'ancien primaire, et tu aurais deux primaires. Le vérificateur le signale.
- Quand tu as fini, `docker compose stop` dans `~/tp13` libère la mémoire de ta machine ; la base reste dans ses volumes.

## Correction

Elle est publiée ici après la date limite du devoir (OPS-1305). D'ici là : les tickets, `labo-verifier`, et le support.

---

<sub>[← Module 5, séance 3 · Atelier — Projet 5 : des certificats sans surprise](../../05-certificats-pki-et-secrets/03-projet-5-des-certificats-sans-surprise) · [Module 6](../) · [Sommaire](../../../README.md#programme) · [Séance 2 · Sauvegarder et restaurer : RPO, RTO et plan de reprise →](../02-sauvegarder-et-restaurer)</sub>
