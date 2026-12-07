# Le métier DevOps et Linux : terminal, fichiers, utilisateurs et droits

<sub>[Sommaire](../../../README.md#programme) › [Module 1 · Linux, réseau et ton premier serveur](../) › Séance 2 sur 7</sub>

Ton premier jour chez **Mboa Market**, une boutique en ligne de Douala et Montréal (fictive : c'est le fil rouge de toute la formation). Tu découvres le métier DevOps, puis le terminal : l'arborescence, les utilisateurs, les groupes et les droits, les bases de tout serveur en entreprise.

## Objectifs

À la fin de la séance, tu sais :

- ce que fait une équipe DevOps, et pourquoi Linux est partout ;
- te déplacer dans l'arborescence, lire et modifier des fichiers depuis le terminal ;
- créer des comptes et des groupes, et partager un dossier d'équipe ;
- lire et régler les droits (`chmod`, `chown`, les droits spéciaux), et protéger un secret ;
- donner une seule commande en `sudo`, sans donner les clés du serveur ;
- tenir ton journal de bord dans un dépôt GitHub.

## Cours

| Document | Description |
|---|---|
| [Diapositives](cours/diapos.pdf) | 26 pages, celles du replay |
| [Support de cours](cours/support.pdf) | 29 pages : l'essentiel de la séance |
| [Déroulé de la séance](cours/demo.md) | chaque commande tapée en direct, expliquée, avec ce qu'elle affiche |

## Travaux pratiques

### TP 1 · Mboa Market, semaine 1

Cette machine est le serveur de **pré-production** de Mboa Market. Deux développeurs arrivent, le dossier d'équipe n'existe pas, le secret de l'application traîne, et les clients ne peuvent plus envoyer leurs photos.

| Ticket | Difficulté | Objectif |
|---|---|---|
| `OPS-101` | ★ | Ton journal de bord (un dépôt GitHub) |
| `OPS-102` | ★ | Onboarding de deux développeurs |
| `OPS-103` | ★★ | Le dossier d'équipe |
| `OPS-104` | ★★ | Le secret de l'application |
| `OPS-105` | ★★ | Incident : les photos ne s'envoient plus |
| `OPS-106` | ★★★ | Défi : déployer sans être administrateur |

```bash
sudo ./labo.sh installer tp01       # depuis le dossier du dépôt, sur ta machine de labo
sudo labo-verifier tp01              # ton score, ticket par ticket, autant de fois que tu veux
sudo labo-reinitialiser tp01         # tout recommencer (ton travail est mis de côté, pas effacé)
```

Les tickets complets : sur ta machine, `/srv/mboamarket/TICKETS.md` (ils s'affichent aussi à chaque connexion), et ici : [`tp01/TICKETS.md`](tp01/TICKETS.md).

## Bon à savoir

- Il te faut un compte GitHub dès cette séance : le ticket OPS-101 te fait créer ton dépôt `devops-journal`.

## Correction

Essaie d'abord sans regarder : fais les tickets, vérifie avec `labo-verifier`, puis compare avec [la correction](correction/).

---

<sub>[← Séance 1 · Atelier de lancement : ton poste DevOps, GitHub et le labo](../01-atelier-de-lancement) · [Module 1](../) · [Sommaire](../../../README.md#programme) · [Séance 3 · Linux en profondeur : processus, services systemd, paquets, journaux et disques →](../03-linux-en-profondeur)</sub>
