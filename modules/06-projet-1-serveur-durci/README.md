# Module 06 · Projet 1 · Ton serveur durci et automatisé

<sub>① Linux et le serveur · [⬅️ 05 · Réseau, DNS et HTTPS](../05-reseau-dns-et-https) · [🏠 Sommaire](../../README.md#-les-15-modules) · [07 · Scripts shell et Docker ➡️](../07-scripts-shell-et-docker)</sub>

Ta machine devient un serveur de production **décrit en code**, dans **ton** dépôt GitHub. Une commande remet le serveur dans l'état que décrit le dépôt, autant de fois que tu veux ; le deuxième passage dit « Rien à changer ». Et pour le défi, chaque push se déploie tout seul.

## 🎯 À la fin du module, tu sais

- décrire un serveur en code, et le redéployer sans surprise (idempotence) ;
- activer un pare-feu sans t'enfermer dehors (le filet de 5 minutes) ;
- faire taire les robots avec fail2ban, et installer les mises à jour de sécurité tout seul ;
- décrire SSH, le site Nginx et son certificat dans le dépôt ;
- tester ton dépôt dans une CI (ShellCheck, secrets, configurations) ;
- déployer à chaque push, avec une clé qui ne peut faire que ça.

## 🏗️ L'architecture

```mermaid
flowchart LR
    toi([Toi]) -- "git push" --> depot["GitHub<br/>ton dépôt serveur-durci"]
    depot -- "chaque push" --> ci["GitHub Actions<br/>ShellCheck · secrets · configurations"]
    ci -- "SSH, clé bridée<br/>compte deploy (défi P1-10)" --> deployer
    subgraph vm ["Ta VM Ubuntu 24.04 · /opt/serveur-durci"]
        deployer["serveur-durci-deployer<br/>git fetch + deployer.sh"]
        deployer --> base["00-base"]
        deployer --> ssh["10-ssh<br/>clés seulement"]
        deployer --> ufw["20-pare-feu<br/>ufw : 22, 80, 443"]
        deployer --> f2b["30-fail2ban"]
        deployer --> maj["40-mises-à-jour"]
        deployer --> site["50-site<br/>nginx + Let's Encrypt"]
        deployer --> cd["90-déploiement-continu"]
    end
    internet((Internet)) -- "HTTPS" --> site
```

| Module du dépôt | Ce qu'il règle |
|---|---|
| `00-base` | les outils du déploiement, et la commande `serveur-durci-deployer` |
| `10-ssh` | SSH par clé seulement, root jamais par mot de passe, 30 secondes pour s'authentifier, pas de X11 |
| `20-pare-feu` | ufw : 22, 80 et 443 ouverts, tout le reste fermé ; un filet de 5 minutes à la première activation |
| `30-fail2ban` | 5 échecs SSH en 10 minutes : banni 1 heure, deux fois plus longtemps à chaque récidive |
| `40-mises-a-jour` | les mises à jour de sécurité s'installent seules, chaque jour |
| `50-site` | Nginx en reverse proxy devant la boutique, HTTPS Let's Encrypt, HTTP vers HTTPS, en-têtes de sécurité |
| `90-deploiement-continu` | chaque push sur `main`, une fois testé par la CI, se déploie tout seul |

## 📺 Le cours

| | |
|---|---|
| 🎞️ [**Les diapos**](cours/diapos.pdf) | 22 pages, celles du replay |
| 📄 [**Le support**](cours/support.pdf) | 7 pages : l'essentiel du module, à garder |
| 🎬 [**Le déroulé de la séance**](cours/deroule.md) | chaque commande tapée en direct, expliquée, avec ce qu'elle affiche |

## 🧪 La pratique : le projet

### Le projet, en 10 étapes

Tu pars du **modèle** de dépôt : [`modele/serveur-durci/`](modele/serveur-durci/). Crée sur GitHub un dépôt **vide et public** `serveur-durci`, puis, sur ton ordinateur :

```bash
cp -r modules/06-projet-1-serveur-durci/modele/serveur-durci ~/serveur-durci
cd ~/serveur-durci
git init -b main && git add . && git commit -m "Le modèle du projet 1"
git remote add origin git@github.com:<ton compte>/serveur-durci.git
git push -u origin main
```

Puis suis les étapes : la première clone **ton** dépôt dans `/opt/serveur-durci`, sur ta machine.

| Ticket | | Ce qu'on te demande |
|---|---|---|
| `P1-01` | ★ | Ton dépôt sur GitHub, et sur ton serveur |
| `P1-02` | ★ | La CI est verte |
| `P1-03` | ★★ | Le pare-feu, sans t'enfermer dehors |
| `P1-04` | ★★ | fail2ban fait taire les robots |
| `P1-05` | ★ | Les mises à jour de sécurité s'installent seules |
| `P1-06` | ★★ | SSH par clé seulement, décrit dans le dépôt |
| `P1-07` | ★★ | Ton site du TP 5, rejoué par le dépôt |
| `P1-08` | ★ | Deux déploiements, zéro surprise |
| `P1-09` | ★ | Le README, la licence et tes choix à ton nom |
| `P1-10` | ★★★ | Défi : chaque push se déploie tout seul |

```bash
sudo ./labo.sh installer projet1       # depuis le dossier du dépôt, sur ta machine de labo
sudo labo-verifier projet1              # ton score, ticket par ticket, autant de fois que tu veux
sudo labo-reinitialiser projet1         # tout recommencer (ton travail est mis de côté, pas effacé)
```

Les tickets complets : sur ta machine, `/opt/mboa/TICKETS-PROJET1` (ils s'affichent aussi à chaque connexion), et ici : [`projet1/fichiers/TICKETS-PROJET1`](projet1/fichiers/TICKETS-PROJET1).

## ⚠️ Bon à savoir

- Il faut avoir fait le TP 4 (le compte `deploy`) et le TP 5 (le site en HTTPS) : le projet les rejoue en code.
- **Garde toujours une deuxième session SSH ouverte** quand tu touches au pare-feu ou à SSH.
- Le corrigé contient le dépôt complet, prêt à pousser : [`correction/serveur-durci/`](correction/serveur-durci/).

## ✅ La correction

**Essaie d'abord sans regarder** : fais les tickets, vérifie avec `labo-verifier`, puis compare. → [**La correction**](correction/)

---

<sub>[⬅️ 05 · Réseau, DNS et HTTPS](../05-reseau-dns-et-https) · [🏠 Sommaire](../../README.md#-les-15-modules) · [07 · Scripts shell et Docker ➡️](../07-scripts-shell-et-docker)</sub>
