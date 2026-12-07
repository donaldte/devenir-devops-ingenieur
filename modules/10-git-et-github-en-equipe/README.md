# Module 10 · Git et GitHub en équipe

<sub>③ Git et la CI/CD · [⬅️ 09 · Projet 2 · La boutique Mboa Market en Docker Compose](../09-projet-2-boutique-docker-compose) · [🏠 Sommaire](../../README.md#-les-15-modules) · [11 · GitHub Actions ➡️](../11-github-actions)</sub>

Cinq personnes, un dépôt : comment ne pas se marcher dessus. Branches, rebase, conflits, historique propre avant une pull request, réparer une erreur sans réécrire l'histoire, retrouver un travail perdu, et poser une version.

## 🎯 À la fin du module, tu sais

- ce que sont un commit, une branche, `HEAD` et `origin/main`, et lire `git log --graph` ;
- fusionner, résoudre un conflit, rebaser ta branche, nettoyer ton historique avant une PR ;
- réparer une erreur : `revert`, `reset`, `reflog` ;
- choisir une stratégie de branches (GitHub Flow, Git Flow, trunk-based…) ;
- SSH avec GitHub : clé personnelle ou de déploiement, deux comptes, signature des commits ;
- organiser une équipe sur GitHub : rôles, protection de `main`, CODEOWNERS, versions et releases.

## 📺 Le cours

| | |
|---|---|
| 🎞️ [**Les diapos**](cours/diapos.pdf) | 31 pages, celles du replay |
| 📄 [**Le support**](cours/support.pdf) | 11 pages : l'essentiel du module, à garder |
| 🎬 [**Le déroulé de la séance**](cours/deroule.md) | chaque commande tapée en direct, expliquée, avec ce qu'elle affiche |

## 🧪 La pratique

### TP 9 · Git en équipe

Dans `~/tp09` : un « GitHub » local (où `main` est protégé contre le `push --force`) et ta copie de travail, avec une histoire déjà écrite : un collègue a poussé après ton clone, trois commits brouillons attendent d'être rangés, une branche a été supprimée.

| Ticket | | Ce qu'on te demande |
|---|---|---|
| `OPS-901` | ★ | Tes réglages Git d'équipe |
| `OPS-902` | ★ | Une branche par sujet : la promo de Noël |
| `OPS-903` | ★★ | Rebase sur le main de l'équipe, avec un conflit |
| `OPS-904` | ★★ | Trois brouillons, un seul commit |
| `OPS-905` | ★★ | La fusion, et la version v1.1.0 |
| `OPS-906` | ★★ | Annuler sans réécrire l'histoire |
| `OPS-907` | ★★ | Retrouver un travail perdu |

```bash
sudo ./labo.sh installer tp09       # depuis le dossier du dépôt, sur ta machine de labo
sudo labo-verifier tp09              # ton score, ticket par ticket, autant de fois que tu veux
sudo labo-reinitialiser tp09         # tout recommencer (ton travail est mis de côté, pas effacé)
```

Les tickets complets : sur ta machine, `/srv/mboamarket/tickets/tp09.md` (ils s'affichent aussi à chaque connexion), et ici : [`tp09/fichiers/tp09.md`](tp09/fichiers/tp09.md).

## ⚠️ Bon à savoir

- Pendant le cours, la classe a aussi ouvert, fait relire et fusionné une vraie pull request dans une organisation GitHub. Seul, refais-le sur un dépôt à toi : une branche, une PR, une relecture (par un ami, ou par toi-même le lendemain), une fusion, une release `v1.0.0`.

## ✅ La correction

**Essaie d'abord sans regarder** : fais les tickets, vérifie avec `labo-verifier`, puis compare. → [**La correction**](correction/)

---

<sub>[⬅️ 09 · Projet 2 · La boutique Mboa Market en Docker Compose](../09-projet-2-boutique-docker-compose) · [🏠 Sommaire](../../README.md#-les-15-modules) · [11 · GitHub Actions ➡️](../11-github-actions)</sub>
