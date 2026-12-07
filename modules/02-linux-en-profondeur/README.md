# Module 02 · Linux en profondeur

<sub>① Linux et le serveur · [⬅️ 01 · Le métier DevOps et Linux](../01-metier-devops-et-linux) · [🏠 Sommaire](../../README.md#-les-15-modules) · [03 · Atelier : administrer un serveur Linux ➡️](../03-atelier-administrer-un-serveur-linux)</sub>

Lundi matin, la pré-production de Mboa Market va mal : le site rame, l'API ne répond plus, une sauvegarde manque, un paiement a échoué, le disque se remplit. Tu apprends à lire ce qui se passe dans la machine, et à réparer.

## 🎯 À la fin du module, tu sais

- trouver et arrêter un processus qui mange le processeur (`ps`, `top`, `kill`) ;
- lire, réparer et redémarrer un service systemd ; lire ses journaux avec `journalctl` ;
- installer et retirer des paquets avec `apt` ;
- programmer une tâche (`cron`, timers systemd) ;
- trouver ce qui remplit un disque, y compris un fichier supprimé mais encore ouvert.

## 📺 Le cours

| | |
|---|---|
| 🎞️ [**Les diapos**](cours/diapos.pdf) | 33 pages, celles du replay |
| 📄 [**Le support**](cours/support.pdf) | 32 pages : l'essentiel du module, à garder |
| 🎬 [**Le déroulé de la séance**](cours/demo.md) | chaque commande tapée en direct, expliquée, avec ce qu'elle affiche |

## 🧪 La pratique

### TP 2 · Mboa Market, semaine 2

Six tickets, six incidents qui tournent pour de vrai sur ta machine.

| Ticket | | Ce qu'on te demande |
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

## ✅ La correction

**Essaie d'abord sans regarder** : fais les tickets, vérifie avec `labo-verifier`, puis compare. → [**La correction**](correction/)

---

<sub>[⬅️ 01 · Le métier DevOps et Linux](../01-metier-devops-et-linux) · [🏠 Sommaire](../../README.md#-les-15-modules) · [03 · Atelier : administrer un serveur Linux ➡️](../03-atelier-administrer-un-serveur-linux)</sub>
