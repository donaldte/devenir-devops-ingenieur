# Sauvegarder et restaurer : RPO, RTO et plan de reprise

<sub>[Sommaire](../../../README.md#programme) › [Module 6 · Données, sauvegardes et montées de version](../) › Séance 2 sur 6</sub>

Ta boutique (le projet 2) fait un `pg_dump` chaque minute, et tu l'as restaurée une fois. Mais un directeur ne demande pas « avez-vous des sauvegardes ? » : il demande combien de données on perd, et combien de temps on reste fermés. Cette séance donne les mots pour répondre, trouve les trous de la sauvegarde actuelle, la prouve sur un serveur d'essai, la garde plus longtemps, puis la met à l'épreuve d'un vrai incident, chronomètre en main.

## Objectifs

À la fin de la séance, tu sais :

- définir la sauvegarde, la restauration, le RPO, le RTO, la rétention, les générations, la règle 3-2-1, les sauvegardes logique et physique, le WAL archivé et la restauration à un instant précis (PITR), le plan de reprise ;
- mesurer le RPO et le RTO d'une installation réelle, et dire ce qui manque pour tenir des objectifs donnés ;
- restaurer une sauvegarde sur un serveur d'essai, sans toucher à la base en service ;
- écrire un script d'essai de restauration qui répond par son code de sortie, prêt pour un pipeline ;
- garder une copie par heure pendant sept jours, par un script de root lancé par cron ;
- réparer une base après une erreur logique, en choisissant la sauvegarde d'avant l'incident, et dire ce qui est perdu ;
- écrire un plan de reprise d'une page, et le jouer.

## Support de cours

[Le support de la séance](cours/support.pdf) (5 pages) : l'essentiel du cours, à garder à côté du replay.

## Travaux pratiques

### TP 14 · Sauvegarder et restaurer

Le directeur de Mboa Market veut des chiffres : perdre au plus 5 minutes de données, rouvrir en 30 minutes au plus. Tu regardes ce que vaut la sauvegarde de ta boutique, tu la restaures sur un serveur d'essai (`~/tp14`, un PostgreSQL vide qui voit les sauvegardes en lecture seule), tu en fais un script, tu gardes une copie par heure pendant une semaine, puis tu répares ta vraie boutique après un incident : un script de promotion qui met tous les prix à 0. Tout ce que tu trouves va dans ton plan de reprise, `~/tp14/PLAN-DE-REPRISE.md`.

| Ticket | Difficulté | Objectif |
|---|---|---|
| `OPS-1401` | ★ | Les chiffres que le directeur demande |
| `OPS-1402` | ★★ | Restaurer à côté, sans toucher à la boutique |
| `OPS-1403` | ★★ | L'essai de restauration, en une commande |
| `OPS-1404` | ★ | Garder une semaine, pas une heure |
| `OPS-1405` | ★★ | L'exercice : tous les prix à 0 |

```bash
sudo ./labo.sh installer tp14       # depuis le dossier du dépôt, sur ta machine de labo
sudo labo-verifier tp14              # ton score, ticket par ticket, autant de fois que tu veux
sudo labo-reinitialiser tp14         # tout recommencer (le serveur d'essai repart de zéro, ton dossier est mis de côté)
```

Les tickets complets : sur ta machine, `/srv/mboamarket/tickets/tp14.md` (ils s'affichent aussi à chaque connexion), et ici : [`tp14/fichiers/tp14.md`](tp14/fichiers/tp14.md).

## Bon à savoir

- Il te faut ta boutique du projet 2 en marche sur la même machine, avec son service `sauvegarde` : le TP lit ses sauvegardes (`/var/backups/mboa-market`) et son compte PostgreSQL.
- Le serveur d'essai n'ouvre aucun port, et voit les sauvegardes en lecture seule : il ne peut rien abîmer.
- La boutique n'est touchée qu'à l'exercice (OPS-1405), quand tu lances `sudo mboa-incident`. Avant l'incident, il garde une copie de secours de la base dans `/var/lib/labo-tp14`.
- Les sauvegardes contiennent toutes les données de la boutique, en clair : elles restent lisibles par root seul, et ne vont jamais dans Git.

## Correction

Elle est publiée ici après le projet 6. D'ici là : les tickets, `labo-verifier`, et le support.

---

<sub>[← Séance 1 · PostgreSQL en production : rôles, connexions, performances et réplication](../01-postgresql-en-production) · [Module 6](../) · [Sommaire](../../../README.md#programme) · [Séance 3 · Atelier — Projet 6 : des sauvegardes prouvées par la restauration →](../03-projet-6-des-sauvegardes-prouvees-par-la-restauration)</sub>
