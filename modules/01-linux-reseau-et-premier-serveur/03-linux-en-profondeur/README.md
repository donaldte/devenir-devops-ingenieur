# Linux en profondeur : processus, services systemd, paquets, journaux et disques

<sub>[Sommaire](../../../README.md#programme) › [Module 1 · Linux, réseau et ton premier serveur](../) › Séance 3 sur 7</sub>

Lundi matin, la pré-production de Mboa Market va mal : le site rame, l'API ne répond plus, une sauvegarde manque, un paiement a échoué, le disque se remplit. Tu apprends à lire ce qui se passe dans la machine, et à réparer.

## Objectifs

À la fin de la séance, tu sais :

- trouver et arrêter un processus qui mange le processeur (`ps`, `top`, `kill`) ;
- lire, réparer et redémarrer un service systemd ; lire ses journaux avec `journalctl` ;
- installer et retirer des paquets avec `apt` ;
- programmer une tâche (`cron`, timers systemd) ;
- trouver ce qui remplit un disque, y compris un fichier supprimé mais encore ouvert.

## Cours

| Document | Description |
|---|---|
| [Diapositives](cours/diapos.pdf) | 33 pages, celles du replay |
| [Support de cours](cours/support.pdf) | 32 pages : l'essentiel de la séance |
| [Déroulé de la séance](cours/demo.md) | chaque commande tapée en direct, expliquée, avec ce qu'elle affiche |

## Travaux pratiques

### TP 2 · Mboa Market, semaine 2

Six tickets, six incidents qui tournent pour de vrai sur ta machine.

| Ticket | Difficulté | Objectif |
|---|---|---|
| `OPS-201` | ★ | Le serveur rame |
| `OPS-202` | ★ | Les outils de l'équipe |
| `OPS-203` | ★★ | L'API ne démarre plus |
| `OPS-204` | ★★ | La sauvegarde toutes les 5 minutes |
| `OPS-205` | ★★ | Incident : la transaction en échec |
| `OPS-206` | ★★★ | Défi : le disque se remplit |

```bash
sudo ./labo.sh installer tp02       # depuis le dossier du dépôt, sur ta machine de labo
sudo labo-verifier tp02              # ton score, ticket par ticket, autant de fois que tu veux
sudo labo-reinitialiser tp02         # tout recommencer (ton travail est mis de côté, pas effacé)
```

Les tickets complets : sur ta machine, `/srv/mboamarket/TICKETS.md` (ils s'affichent aussi à chaque connexion), et ici : [`tp02/TICKETS.md`](tp02/TICKETS.md).

## Correction

Essaie d'abord sans regarder : fais les tickets, vérifie avec `labo-verifier`, puis compare avec [la correction](correction/).

---

<sub>[← Séance 2 · Le métier DevOps et Linux : terminal, fichiers, utilisateurs et droits](../02-metier-devops-et-linux) · [Module 1](../) · [Sommaire](../../../README.md#programme) · [Séance 4 · Atelier : administrer un serveur Linux →](../04-atelier-administrer-un-serveur-linux)</sub>
