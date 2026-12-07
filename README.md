<p align="center">
  <img src="assets/banniere.svg" alt="Devenir DevOps Ingénieur : de ton premier ls à un pipeline qui déploie tout seul" width="100%">
</p>

<p align="center">
  <a href="#-les-15-modules"><img alt="15 modules" src="https://img.shields.io/badge/modules-15-0e7490?style=for-the-badge"></a>
  <a href="#-le-labo-sur-ta-machine"><img alt="10 TP vérifiés" src="https://img.shields.io/badge/TP%20v%C3%A9rifi%C3%A9s-10-16a34a?style=for-the-badge"></a>
  <a href="#%EF%B8%8F-ce-que-tu-vas-construire"><img alt="4 projets" src="https://img.shields.io/badge/projets-4-7c3aed?style=for-the-badge"></a>
  <img alt="En français" src="https://img.shields.io/badge/langue-fran%C3%A7ais-1d4ed8?style=for-the-badge">
  <img alt="Ubuntu 24.04" src="https://img.shields.io/badge/Ubuntu-24.04-E95420?style=for-the-badge&logo=ubuntu&logoColor=white">
</p>

<p align="center">
  <b>La formation DevOps complète, en français : Linux, réseau, Docker, Git, GitHub Actions et Ansible.</b><br>
  Les cours, les TP installables sur ta machine, un vérificateur qui te dit ce qui manque, 4 projets d'entreprise et toutes les corrections.
</p>

<p align="center">
  <a href="DEMARRER.md"><b>🚀 Démarrer en 10 minutes</b></a> ·
  <a href="#-les-15-modules"><b>📚 Les modules</b></a> ·
  <a href="#%EF%B8%8F-ce-que-tu-vas-construire"><b>🏗️ Les projets</b></a> ·
  <a href="#-questions-fréquentes"><b>❓ FAQ</b></a>
</p>

---

> **Tu suis la formation en replay ?** Tout ce que la classe a fait en direct est ici, module par module :
> les diapos, le support, le déroulé de chaque séance (ce qui a été dit et tapé), le TP à installer sur
> ta machine, et sa correction. Regarde la vidéo, puis refais tout chez toi.

## ✨ Ce qui rend cette formation différente

|   |   |
|---|---|
| 🏪 **Une entreprise, pas des exercices** | Tu rejoins l'équipe DevOps de **Mboa Market**, une boutique en ligne (fictive) de Douala et Montréal. Chaque TP est une semaine de tickets : le serveur rame, l'API ne démarre plus, le disque se remplit, la version de novembre casse la boutique… |
| ✅ **Un vérificateur sur ta machine** | `sudo labo-verifier tp05` inspecte ta machine pour de vrai, ticket par ticket, et te dit ce qui manque. Tu sais quand c'est fini, et pourquoi ça ne l'est pas. |
| 🏗️ **Quatre projets de bout en bout** | Un serveur durci décrit en code, une boutique en six conteneurs, sa chaîne CI/CD jusqu'à la production, et un Jenkins livré par Ansible et GitHub Actions. |
| 🧑‍🏫 **Toutes les corrections** | Ticket par ticket, avec les commandes, ce qu'elles répondent, et les erreurs qu'on voit le plus. |
| 🇫🇷 **En français, commande par commande** | Chaque commande des déroulés est expliquée morceau par morceau : l'outil, chaque option, chaque symbole. |
| 🔁 **Recommencer sans risque** | `sudo labo-reinitialiser tp08` remet un TP à zéro : ton travail est mis de côté, jamais effacé. |

## 🏗️ Ce que tu vas construire

Chaque partie de la formation finit par un projet, comme en entreprise : un dépôt GitHub à ton nom, qui
tourne pour de vrai sur ta machine.

### Projet 1 · Ton serveur durci et automatisé

Ta VM devient un serveur de production **décrit en code** : chaque réglage vit dans ton dépôt, et une
commande remet le serveur dans cet état, autant de fois que tu veux. → [module 06](modules/06-projet-1-serveur-durci)

```mermaid
flowchart LR
    toi([Toi]) -- "git push" --> depot["GitHub<br/>ton dépôt serveur-durci"]
    depot -- "chaque push" --> ci["GitHub Actions<br/>ShellCheck · secrets · configurations"]
    ci -- "SSH, clé bridée<br/>compte deploy" --> deployer
    subgraph vm ["Ta VM Ubuntu 24.04"]
        deployer["serveur-durci-deployer<br/>git fetch + deployer.sh"]
        deployer --> ssh["10-ssh<br/>clés seulement"]
        deployer --> ufw["20-pare-feu<br/>ufw : 22, 80, 443"]
        deployer --> f2b["30-fail2ban<br/>les robots bannis"]
        deployer --> maj["40-mises-à-jour<br/>de sécurité, seules"]
        deployer --> site["50-site<br/>nginx + Let's Encrypt"]
    end
    internet((Internet)) -- "HTTPS" --> site
```

### Projet 2 · La boutique Mboa Market en six conteneurs

Toute la boutique dans un seul `compose.yaml` : une seule porte en HTTPS, la base sur un réseau
interne, une sauvegarde chaque minute, et l'exercice d'incendie : tout détruire, puis restaurer.
→ [module 09](modules/09-projet-2-boutique-docker-compose)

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
    sauvegarde --> disque[("/var/backups")]
```

### Projet 3 · Le CI/CD de la boutique, de `git push` à la production

La boutique du projet 2 reçoit sa chaîne complète : chaque pull request démarre la boutique sur une
machine neuve ; chaque version publie ses images, sa release, puis met la production à jour après ton
approbation. → [module 12](modules/12-projet-3-ci-cd-de-la-boutique)

```mermaid
flowchart LR
    dev([Toi]) -- "push · pull request" --> ci["CI<br/>la boutique démarre sur un runner neuf<br/>+ ton action attendre-reponse"]
    dev -- "tag v1.0.0" --> tests
    subgraph livraison ["Livraison"]
        direction LR
        tests["Tests<br/>la même CI"] --> images["Images<br/>3 images sur ghcr.io"] --> release["Release<br/>notes de version"] --> prod["Production<br/>après ton approbation"]
    end
    prod -- "SSH, compte livreur<br/>une seule commande permise" --> vm["Ta VM<br/>la nouvelle version"]
    vm -. "vérifiée depuis Internet" .-> prod
```

### Projet 4 · Un Jenkins en HTTPS par machine, livré par Ansible et GitHub Actions

Un mini-projet d'entreprise qui reprend tout Ansible : un rôle à toi, un rôle téléchargé, des
collections, Galaxy, Vault, ansible-lint, Molecule, la préproduction puis la production.
→ [module 15](modules/15-projet-4-jenkins-ansible-ci-cd)

```mermaid
flowchart LR
    dev([Toi]) -- "pull request" --> ci["CI<br/>ansible-lint, puis Molecule<br/>un vrai Jenkins, testé puis jeté"]
    dev -- "Run workflow<br/>environnement + machines" --> cd["Déploiement<br/>GitHub Actions"]
    cd -- "ansible-playbook<br/>SSH + Vault" --> j1 & j2
    subgraph preprod ["préproduction"]
        j1["Java 25 + Jenkins LTS<br/>HTTPS :8443, compte admin"]
    end
    subgraph production ["production"]
        j2["Java 25 + Jenkins LTS<br/>HTTPS :8443, compte admin"]
    end
    ca["Autorité de certification<br/>clé chiffrée par Vault"] -. "signe le keystore" .-> j1 & j2
```

## 🗺️ Le parcours

Quatre parties, quinze modules, dans l'ordre de la formation. Chaque partie finit par son projet.

```mermaid
flowchart LR
    subgraph A ["① Linux et le serveur"]
        direction TB
        m01["01 · Le métier DevOps et Linux"] --> m02["02 · Linux en profondeur"] --> m03["03 · Atelier : administrer un serveur"] --> m04["04 · SSH et Bash"] --> m05["05 · Réseau, DNS et HTTPS"] --> m06(["06 · Projet 1<br/>serveur durci"])
    end
    subgraph B ["② Les conteneurs"]
        direction TB
        m07["07 · Scripts shell et Docker"] --> m08["08 · Réseaux, volumes, Compose"] --> m09(["09 · Projet 2<br/>la boutique en Compose"])
    end
    subgraph C ["③ Git et la CI/CD"]
        direction TB
        m10["10 · Git et GitHub en équipe"] --> m11["11 · GitHub Actions"] --> m12(["12 · Projet 3<br/>le CI/CD de la boutique"])
    end
    subgraph D ["④ L'automatisation"]
        direction TB
        m13["13 · Ansible : l'introduction"] --> m14["14 · Rôles, Vault et tests"] --> m15(["15 · Projet 4<br/>Jenkins par Ansible"])
    end
    A --> B --> C --> D
    classDef projet fill:#7c3aed,stroke:#5b21b6,color:#ffffff,font-weight:bold
    class m06,m09,m12,m15 projet
```

## 📚 Les 15 modules

Chaque module a sa page : le cours (diapos, support, déroulé de la séance), la pratique, et la correction.

### ① Linux et le serveur

| | Module | Tu y apprends | La pratique |
|---|---|---|---|
| 01 | [**Le métier DevOps et Linux**](modules/01-metier-devops-et-linux) | le terminal, l'arborescence, les utilisateurs, les groupes, les droits, `sudo` | 🧪 TP 1 · 6 tickets |
| 02 | [**Linux en profondeur**](modules/02-linux-en-profondeur) | les processus, systemd, les paquets, les journaux, les disques, `cron` | 🧪 TP 2 · 6 tickets |
| 03 | [**Atelier : administrer un serveur Linux**](modules/03-atelier-administrer-un-serveur-linux) | Nginx, un service systemd à toi, le reverse proxy, deux incidents de production | 🧪 TP 3 · 14 tickets |
| 04 | [**SSH et Bash**](modules/04-ssh-et-bash) | les clés, durcir un serveur SSH sans s'enfermer dehors, des scripts qui se relancent sans dégât | 🧪 TP 4 · 8 tickets |
| 05 | [**Réseau, DNS et HTTPS**](modules/05-reseau-dns-et-https) | le DNS de la racine à l'IP, les ports, nginx en reverse proxy, Let's Encrypt, `tcpdump` | 🧪 TP 5 · 8 tickets |
| 06 | [**Projet 1 · Ton serveur durci**](modules/06-projet-1-serveur-durci) | le serveur en code : pare-feu, fail2ban, mises à jour, SSH, site HTTPS, CI, déploiement continu | 🏗️ 10 étapes |

### ② Les conteneurs

| | Module | Tu y apprends | La pratique |
|---|---|---|---|
| 07 | [**Scripts shell et Docker**](modules/07-scripts-shell-et-docker) | lire et écrire des scripts solides, ShellCheck ; images multi-étapes, non-root, healthcheck, volumes | 🧪 TP 6 + TP 7 · 12 tickets |
| 08 | [**Docker : réseaux, volumes, Compose**](modules/08-docker-reseaux-volumes-compose) | deux conteneurs qui s'appellent par leur nom, les volumes, une application en un fichier | 🧪 TP 8 · 6 tickets |
| 09 | [**Projet 2 · La boutique en Compose**](modules/09-projet-2-boutique-docker-compose) | six services, Traefik en HTTPS, réseaux séparés, sauvegarde et restauration, GitHub | 🏗️ 9 étapes |

### ③ Git et la CI/CD

| | Module | Tu y apprends | La pratique |
|---|---|---|---|
| 10 | [**Git et GitHub en équipe**](modules/10-git-et-github-en-equipe) | branches, rebase, conflits, `revert`, `reflog`, pull requests, versions | 🧪 TP 9 · 7 tickets |
| 11 | [**GitHub Actions**](modules/11-github-actions) | workflows, tests, matrices, actions maison, SemVer, environnements, sécurité de la CI | 🎬 8 démos à rejouer |
| 12 | [**Projet 3 · Le CI/CD de la boutique**](modules/12-projet-3-ci-cd-de-la-boutique) | la CI, ton action, les images sur ghcr.io, la release, la production avec approbation, le retour arrière | 🏗️ 7 étapes |

### ④ L'automatisation

| | Module | Tu y apprends | La pratique |
|---|---|---|---|
| 13 | [**Ansible : l'introduction**](modules/13-ansible-introduction) | inventaires, commandes ad hoc, playbooks, templates, idempotence | 🧪 TP 10 · 5 tickets |
| 14 | [**Ansible : rôles, Vault et tests**](modules/14-ansible-roles-vault-et-tests) | rôles, Galaxy, collections, Vault, préproduction et production, ansible-lint, Molecule | 🏋️ exercice + défi |
| 15 | [**Projet 4 · Jenkins par Ansible et GitHub Actions**](modules/15-projet-4-jenkins-ansible-ci-cd) | un rôle, un keystore, une autorité de certification, la CI et le déploiement choisi | 🏗️ 7 étapes |

**72 tickets de TP et 26 étapes de projet**, tous vérifiés automatiquement sur ta machine.

## 🧪 Le labo, sur ta machine

Pendant la formation, le formateur installait chaque TP sur les machines des élèves depuis son
ordinateur. Ici, **tu fais la même chose toi-même**, sur ta propre machine Ubuntu 24.04, avec `labo.sh` :

```bash
git clone https://github.com/donaldte/devenir-devops-ingenieur.git
cd devenir-devops-ingenieur
sudo ./labo.sh preparer alice              # une fois : ton compte, le nom de ta machine
sudo ./labo.sh installer tp01              # installe le TP 1 : la machine a ses « incidents »
sudo labo-verifier tp01                    # ton score, ticket par ticket
```

Le vérificateur regarde ta machine pour de vrai, et te dit précisément ce qui manque :

```text
$ sudo labo-verifier tp01
Mboa Market · TP 1 — Linux : utilisateurs, groupes et droits
Machine : alice · 07/12/2026 04:35
────────────────────────────────────────────────────────────
 ✗  OPS-101  ★    Ton journal de bord devops-journal
      → Clone ton dépôt dans ton home : cd ~ && git clone git@github.com:<ton-compte>/devops-journal.git
 ✓  OPS-102  ★    Onboarding : amina et koffi dans le groupe equipe
 ✓  OPS-103  ★★   Le dossier d'équipe /srv/mboamarket/partage
 ✓  OPS-104  ★★   Le secret de l'application (/srv/mboamarket/config/.env)
 ✓  OPS-105  ★★   Incident : les photos ne s'envoient plus
 ✗  OPS-106  ★★★  Défi : koffi déploie avec sudo, et rien d'autre
      → Aucune règle pour koffi et mboa-deploy dans /etc/sudoers.d/.
────────────────────────────────────────────────────────────
Score : 4/6. Relance « sudo labo-verifier tp01 » après chaque correction.
```

| Commande | Ce qu'elle fait |
|---|---|
| `./labo.sh liste` | les TP et les projets, module par module |
| `sudo ./labo.sh installer tp05` | installe un TP ou un projet (ou le met à jour, sans toucher à ton travail) |
| `sudo labo-verifier tp05` | vérifie ton travail, autant de fois que tu veux |
| `sudo labo-reinitialiser tp05` | remet le TP à zéro : ton travail est renommé, jamais effacé |

➡️ **Le guide complet, avec la machine à créer : [DEMARRER.md](DEMARRER.md).**

## 🧰 Ce qu'il te faut

| | Pour quoi | Coût |
|---|---|---|
| 🖥️ **Une machine Ubuntu 24.04** à toi, dédiée au labo | tous les TP | gratuit en local ([Multipass](https://canonical.com/multipass)), ou 4 à 6 € par mois chez un hébergeur |
| 🌍 **Une machine joignable depuis Internet** | le module 05 et les projets (HTTPS, déploiement par GitHub Actions) | la même, chez un hébergeur |
| 🏷️ **Un nom de domaine** | le module 05 et les projets : `ton-prénom.ton-domaine` | quelques euros par an ([le guide](docs/nom-de-domaine.md)) |
| 🐙 **Un compte GitHub** | à partir du module 03 | gratuit |
| ⏱️ **Une quarantaine d'heures** | 15 séances de 2 à 4 heures, plus le temps des TP | |

Pas besoin d'être développeur : on part de zéro. Il faut savoir utiliser un ordinateur, et accepter de
taper des commandes.

## 📁 Le dépôt

```text
devenir-devops-ingenieur/
├── DEMARRER.md                  préparer ta machine, installer ton premier TP
├── labo.sh                      installer, vérifier, remettre à zéro un TP
├── labo/                        le vérificateur commun et la remise à zéro
├── docs/                        les guides : ton nom de domaine…
└── modules/
    ├── 01-metier-devops-et-linux/
    │   ├── README.md            le module : objectifs, cours, TP, correction
    │   ├── cours/               diapos.pdf, support.pdf, le déroulé de la séance
    │   ├── tp01/                le TP, tel qu'il s'installe (tickets, fichiers, vérificateur)
    │   └── correction/          la correction, ticket par ticket
    ├── 02-linux-en-profondeur/
    ├── …
    └── 15-projet-4-jenkins-ansible-ci-cd/
```

## ❓ Questions fréquentes

<details>
<summary><b>Je n'ai jamais touché à Linux. Est-ce pour moi ?</b></summary>

Oui. Le module 01 commence par le terminal et `ls`. Les déroulés expliquent chaque commande morceau
par morceau, et chaque TP te dit, ticket par ticket, ce qui manque encore.
</details>

<details>
<summary><b>Je peux travailler sur mon ordinateur de tous les jours ?</b></summary>

Non : les TP créent des comptes, des services et des règles de pare-feu. Prends une machine dédiée,
une VM locale (Multipass, gratuit) ou un petit serveur chez un hébergeur. Si tu la casses, tu la
recrées. [DEMARRER.md](DEMARRER.md) explique les deux.
</details>

<details>
<summary><b>Windows ou macOS ?</b></summary>

Les deux marchent : ton ordinateur sert à ouvrir un terminal (PowerShell, Git Bash, ou le Terminal de
macOS) et à te connecter en SSH à ta machine Ubuntu, où tout se passe.
</details>

<details>
<summary><b>Pendant la formation, on parlait de « centrale » et de « formationdevops.xyz »…</b></summary>

`centrale` était la machine du formateur, et chaque élève avait `prénom.formationdevops.xyz`. Chez toi,
c'est **ta** machine et **ton** domaine : `sudo ./labo.sh preparer alice --domaine mondomaine.com`, et
partout où tu lis `formationdevops.xyz`, mets le tien.
</details>

<details>
<summary><b>Je bloque sur un ticket.</b></summary>

1. Relis la ligne `→` sous le ticket dans `sudo labo-verifier` : elle dit ce qui manque.
2. Regarde le passage du replay et le déroulé du module (`cours/deroule.md`).
3. Ouvre la correction du module.
4. Toujours bloqué ? [Ouvre une issue](https://github.com/donaldte/devenir-devops-ingenieur/issues/new/choose) : quelqu'un a peut-être eu le même souci.
</details>

<details>
<summary><b>Je peux faire les modules dans le désordre ?</b></summary>

Les modules s'appuient les uns sur les autres : le TP 7 suppose le pare-feu du projet 1, le TP 10
utilise Docker, le projet 3 part de la boutique du projet 2. Suis l'ordre la première fois.
</details>

## 🤝 Contribuer

Une coquille, une commande qui ne marche plus, un TP qui casse sur une nouvelle version d'Ubuntu ?
Ouvre une issue ou une pull request : [CONTRIBUTING.md](CONTRIBUTING.md) explique comment.
Si cette formation t'aide, ⭐ **mets une étoile au dépôt** : c'est ce qui aide les autres à le trouver.

## 📜 Licence

- Le **code** (scripts, TP, vérificateurs, corrections) : licence [MIT](LICENSE).
- Les **contenus** (diapos, supports, déroulés, énoncés) : [CC BY-NC-SA 4.0](LICENSE-CONTENU.md). Tu
  peux les utiliser et les partager en citant l'auteur, pas les vendre.

## 👤 L'auteur

Créé et enseigné par **Donald Tedom** ([@donaldte](https://github.com/donaldte)), ingénieur DevOps.

<p align="center"><sub>Mboa Market est une entreprise fictive. Toute ressemblance avec une vraie boutique de Douala ou de Montréal serait une heureuse coïncidence.</sub></p>
