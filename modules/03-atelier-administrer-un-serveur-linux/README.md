# Module 03 · Atelier : administrer un serveur Linux

<sub>① Linux et le serveur · [⬅️ 02 · Linux en profondeur](../02-linux-en-profondeur) · [🏠 Sommaire](../../README.md#-les-15-modules) · [04 · SSH et Bash ➡️](../04-ssh-et-bash)</sub>

Un atelier de quatre heures, ticket par ticket. La boutique en ligne arrive sur la pré-production : on crée le compte de Nadia, la webdesigneuse, on installe Nginx, on met la boutique en ligne, puis l'API du stock devient un vrai service systemd derrière Nginx. Enfin Koffi publie la version de novembre… et la boutique casse.

## 🎯 À la fin du module, tu sais

- préparer les comptes et les dossiers d'un site, avec les bons droits ;
- installer Nginx, servir un site et lire ses journaux ;
- écrire ton propre service systemd, et prouver qu'il redémarre seul ;
- mettre Nginx en reverse proxy devant une API ;
- résoudre deux incidents de production (403, 502) en lisant les journaux ;
- corriger l'outil de publication de l'équipe, et pousser le projet sur GitHub.

## 📺 Le cours

| | |
|---|---|
| 🎞️ [**Les diapos**](cours/diapos.pdf) | 40 pages, celles du replay |
| 📄 [**Le support**](cours/support.pdf) | 25 pages : l'essentiel du module, à garder |
| 🎬 [**Le déroulé de la séance**](cours/deroule.md) | chaque commande tapée en direct, expliquée, avec ce qu'elle affiche |

## 🧪 La pratique

### TP 3 · L'atelier, en 14 tickets

Trois parties : les comptes, Nginx et la boutique ; ton service systemd derrière Nginx ; l'incident de la version de novembre.

| Ticket | | Ce qu'on te demande |
|---|---|---|
| `OPS-301` | ★ | Le compte de Nadia |
| `OPS-302` | ★ | Le dossier du site |
| `OPS-303` | ★ | Nginx sur le serveur |
| `OPS-304` | ★ | Nadia livre la boutique |
| `OPS-305` | ★★ | La boutique en ligne, avec ses journaux |
| `OPS-306` | ★ | Le compte de l'API du stock |
| `OPS-307` | ★★ | L'API du stock devient un service |
| `OPS-308` | ★ | La preuve : systemd relance l'API |
| `OPS-309` | ★★ | Nginx devant l'API |
| `OPS-310` | ★ | Publier la version de novembre |
| `OPS-311` | ★★ | Incident : les promotions en 403 |
| `OPS-312` | ★★ | Incident : le stock en 502 |
| `OPS-313` | ★★★ | Défi : corriger l'outil de publication |
| `OPS-314` | ★★ | Le projet sur GitHub |

```bash
sudo ./labo.sh installer tp03       # depuis le dossier du dépôt, sur ta machine de labo
sudo labo-verifier tp03              # ton score, ticket par ticket, autant de fois que tu veux
sudo labo-reinitialiser tp03         # tout recommencer (ton travail est mis de côté, pas effacé)
```

Les tickets complets : sur ta machine, `/srv/mboamarket/TICKETS.md` (ils s'affichent aussi à chaque connexion), et ici : [`tp03/TICKETS.md`](tp03/TICKETS.md).

## ✅ La correction

**Essaie d'abord sans regarder** : fais les tickets, vérifie avec `labo-verifier`, puis compare. → [**La correction**](correction/)

---

<sub>[⬅️ 02 · Linux en profondeur](../02-linux-en-profondeur) · [🏠 Sommaire](../../README.md#-les-15-modules) · [04 · SSH et Bash ➡️](../04-ssh-et-bash)</sub>
