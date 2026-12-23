<p align="center">
  <img src="assets/banniere.svg" alt="Devenir DevOps Ingénieur : de Linux au cloud" width="100%">
</p>

<p align="center">
  <a href="https://github.com/donaldte/devenir-devops-ingenieur/actions/workflows/verifications.yml"><img alt="Vérifications" src="https://github.com/donaldte/devenir-devops-ingenieur/actions/workflows/verifications.yml/badge.svg"></a>
  <img alt="Ubuntu 24.04" src="https://img.shields.io/badge/Ubuntu-24.04-E95420?logo=ubuntu&logoColor=white">
  <img alt="Langue : français" src="https://img.shields.io/badge/langue-fran%C3%A7ais-1d4ed8">
  <a href="#licence"><img alt="Licence" src="https://img.shields.io/badge/licence-MIT%20%2F%20CC%20BY--NC--SA-555"></a>
</p>

<p align="center">
  <a href="DEMARRER.md">Démarrer</a> ·
  <a href="#programme">Programme</a> ·
  <a href="#projets">Projets</a> ·
  <a href="#le-laboratoire">Le laboratoire</a> ·
  <a href="#questions-fréquentes">Questions fréquentes</a>
</p>

# Devenir DevOps Ingénieur

Formation DevOps en français, de Linux au cloud : les cours, des travaux pratiques vérifiés
automatiquement sur ta propre machine, des projets d'entreprise, et toutes les corrections.

Les séances sont enregistrées. Ce dépôt contient tout ce qu'il faut pour les suivre en replay et refaire
chaque exercice : le support de chaque séance, les TP prêts à installer et leurs corrections.

> **La formation est en cours.** Chaque module est publié ici après ses séances. Suis le dépôt (*Watch*)
> pour être prévenu.

## Ce qui distingue cette formation

- **Un fil rouge d'entreprise.** Tu rejoins l'équipe DevOps de Mboa Market, une boutique en ligne
  fictive de Douala et Montréal. Chaque TP est une série de tickets réalistes : un serveur qui rame, une
  API qui ne démarre plus, un disque qui se remplit, une mise en production qui casse le site.
- **Des TP vérifiés automatiquement.** `sudo labo-verifier tp05` inspecte réellement ta machine, ticket
  par ticket, et indique ce qui manque encore.
- **Des projets de bout en bout.** Chaque module se termine par un projet versionné sur GitHub, qui
  tourne réellement sur ta machine.
- **Des corrections détaillées.** Ticket par ticket : les commandes, ce qu'elles affichent, et les erreurs
  les plus fréquentes.

## Programme

Onze modules, de Linux au cloud. Chaque module regroupe ses séances (une séance, un replay) et se termine
par un projet.

```mermaid
flowchart TB
    subgraph l1 [" "]
        direction LR
        m1["1 · Linux, réseau<br/>et ton premier serveur"] --> m2["2 · Conteneurs<br/>Docker, Compose, Traefik"] --> m3["3 · Git et CI/CD"] --> m4["4 · Automatiser<br/>avec Ansible"]
    end
    subgraph l2 [" "]
        direction LR
        m5["5 · Certificats,<br/>PKI et secrets"] --> m6["6 · Données, sauvegardes<br/>et montées de version"] --> m7["7 · Infrastructure as Code<br/>avec Terraform"] --> m8["8 · Kubernetes,<br/>Helm et GitOps"]
    end
    subgraph l3 [" "]
        direction LR
        m9["9 · Observabilité,<br/>SRE et DevSecOps"] --> m10["10 · Cloud AWS ou Azure<br/>et projet final"] --> m11["11 · Soutenances<br/>et suite"]
    end
    l1 --> l2 --> l3
    classDef publie fill:#1e3a5f,stroke:#0e7490,color:#ffffff,font-weight:bold
    classDef encours fill:#e0f2fe,stroke:#0e7490,color:#0c4a6e,font-weight:bold
    classDef avenir fill:#f8fafc,stroke:#94a3b8,color:#475569,stroke-dasharray:4 3
    class m1,m2,m3,m4,m5 publie
    class m6 encours
    class m7,m8,m9,m10,m11 avenir
    style l1 fill:none,stroke:none
    style l2 fill:none,stroke:none
    style l3 fill:none,stroke:none
```

<sub>En bleu foncé : les modules publiés. En bleu clair : le module en cours. En pointillés : les modules à venir.</sub>

| Module | Séances | Projet | Statut |
|---|---|---|---|
| [1 · Linux, réseau et ton premier serveur](modules/01-linux-reseau-et-premier-serveur) | 7 | Projet 1 · ton serveur durci et automatisé | Publié |
| [2 · Conteneurs : Docker, Compose et Traefik](modules/02-conteneurs-docker-compose-et-traefik) | 3 | Projet 2 · ton application en production sur ton sous-domaine | Publié |
| [3 · Git et CI/CD](modules/03-git-et-ci-cd) | 3 | Projet 3 · chaque release se déploie toute seule | Publié |
| [4 · Automatiser les serveurs avec Ansible](modules/04-automatiser-les-serveurs-avec-ansible) | 3 | Projet 4 · ton serveur reconstruit en une commande | Publié |
| [5 · Certificats, PKI et secrets](modules/05-certificats-pki-et-secrets) | 3 | Projet 5 · des certificats sans surprise | Publié |
| [6 · Données, sauvegardes et montées de version](modules/06-donnees-sauvegardes-et-montees-de-version) | 6 | Projets 6 et 7 · des sauvegardes prouvées, une montée de version sans perte | En cours |
| [7 · Infrastructure as Code avec Terraform](modules/07-infrastructure-as-code-avec-terraform) | 6 | Projet 8 · toute ton infrastructure en code | À venir |
| [8 · Kubernetes, Helm et GitOps](modules/08-kubernetes-helm-et-gitops) | 12 | Projet 9 · ta plateforme Kubernetes en GitOps | À venir |
| [9 · Observabilité, SRE et DevSecOps](modules/09-observabilite-sre-et-devsecops) | 6 | Projet 10 · game day, post-mortem et pipeline sécurisée | À venir |
| [10 · Parcours cloud (AWS ou Azure) et projet final](modules/10-parcours-cloud-aws-ou-azure-et-projet-final) | 12 par parcours | Projet final | À venir |
| [11 · Soutenances et suite](modules/11-soutenances-et-suite) | 4 | La soutenance | À venir |

### Module 1 · Linux, réseau et ton premier serveur

| N° | Séance | Pratique |
|---|---|---|
| 1 | [Atelier de lancement : ton poste DevOps, GitHub et le labo](modules/01-linux-reseau-et-premier-serveur/01-atelier-de-lancement) | mise en place du labo |
| 2 | [Le métier DevOps et Linux : terminal, fichiers, utilisateurs et droits](modules/01-linux-reseau-et-premier-serveur/02-metier-devops-et-linux) | TP 1 · 6 tickets |
| 3 | [Linux en profondeur : processus, services systemd, paquets, journaux et disques](modules/01-linux-reseau-et-premier-serveur/03-linux-en-profondeur) | TP 2 · 6 tickets |
| 4 | [Atelier : administrer un serveur Linux](modules/01-linux-reseau-et-premier-serveur/04-atelier-administrer-un-serveur-linux) | TP 3 · 14 tickets |
| 5 | [SSH et Bash : se connecter et automatiser proprement](modules/01-linux-reseau-et-premier-serveur/05-ssh-et-bash) | TP 4 · 8 tickets |
| 6 | [Réseau pour DevOps : IP, ports, DNS, HTTP et TLS](modules/01-linux-reseau-et-premier-serveur/06-reseau-pour-devops) | TP 5 · 8 tickets |
| 7 | [Atelier — Projet 1 : ton serveur durci et automatisé](modules/01-linux-reseau-et-premier-serveur/07-projet-1-serveur-durci) | Projet · 10 étapes |

### Module 2 · Conteneurs : Docker, Compose et Traefik

| N° | Séance | Pratique |
|---|---|---|
| 1 | [Docker : images, conteneurs, volumes et réseaux](modules/02-conteneurs-docker-compose-et-traefik/01-docker) | TP 6 et TP 7 · 12 tickets |
| 2 | [Docker Compose et Traefik : publier une application en HTTPS sur un vrai domaine](modules/02-conteneurs-docker-compose-et-traefik/02-docker-compose-et-traefik) | TP 8 · 6 tickets |
| 3 | [Atelier — Projet 2 : ton application en production sur ton sous-domaine](modules/02-conteneurs-docker-compose-et-traefik/03-projet-2-application-en-production) | Projet · 9 étapes |

### Module 3 · Git et CI/CD

| N° | Séance | Pratique |
|---|---|---|
| 1 | [Git en équipe : branches, rebase, pull requests et versions](modules/03-git-et-ci-cd/01-git-en-equipe) | TP 9 · 7 tickets |
| 2 | [GitHub Actions : intégration et livraison continues](modules/03-git-et-ci-cd/02-github-actions) | 8 démonstrations |
| 3 | [Atelier — Projet 3 : chaque release se déploie toute seule](modules/03-git-et-ci-cd/03-projet-3-chaque-release-se-deploie) | Projet · 7 étapes |

### Module 4 · Automatiser les serveurs avec Ansible

| N° | Séance | Pratique |
|---|---|---|
| 1 | [Ansible : inventaires, playbooks et idempotence](modules/04-automatiser-les-serveurs-avec-ansible/01-ansible-inventaires-et-playbooks) | TP 10 · 5 tickets |
| 2 | [Ansible avancé : rôles, Vault et tests](modules/04-automatiser-les-serveurs-avec-ansible/02-ansible-avance-roles-vault-et-tests) | Exercice et défi |
| 3 | [Atelier — Projet 4 : ton serveur reconstruit en une commande](modules/04-automatiser-les-serveurs-avec-ansible/03-projet-4-serveur-reconstruit-en-une-commande) | Projet · 7 étapes |

### Module 5 · Certificats, PKI et secrets

| N° | Séance | Pratique |
|---|---|---|
| 1 | [Certificats TLS : chaîne de confiance, ACME et Let's Encrypt](modules/05-certificats-pki-et-secrets/01-certificats-tls) | TP 11 · 2 tickets |
| 2 | [PKI interne, mTLS et gestion des secrets](modules/05-certificats-pki-et-secrets/02-pki-interne-mtls-et-secrets) | TP 12 · 5 tickets |
| 3 | [Atelier — Projet 5 : des certificats sans surprise](modules/05-certificats-pki-et-secrets/03-projet-5-des-certificats-sans-surprise) | Projet · 9 étapes |

### Module 6 · Données, sauvegardes et montées de version

| N° | Séance | Pratique |
|---|---|---|
| 1 | [PostgreSQL en production : rôles, connexions, performances et réplication](modules/06-donnees-sauvegardes-et-montees-de-version/01-postgresql-en-production) | TP 13 · 5 tickets |
| 2 | [Sauvegarder et restaurer : RPO, RTO et plan de reprise](modules/06-donnees-sauvegardes-et-montees-de-version/02-sauvegarder-et-restaurer) | TP 14 · 5 tickets |
| 3 | [Atelier — Projet 6 : des sauvegardes prouvées par la restauration](modules/06-donnees-sauvegardes-et-montees-de-version/03-projet-6-des-sauvegardes-prouvees-par-la-restauration) | Projet · 7 étapes |
| 4 | [Montées de version : préparer, répéter, basculer, revenir](modules/06-donnees-sauvegardes-et-montees-de-version/04-montees-de-version) | Pipeline CVE · exercice |
| 5 | Séance projets et rattrapage | à venir |
| 6 | Atelier — Projet 7 : une montée de version sans perte de données | à venir |

Chaque séance a sa page : objectifs, support de cours, travaux pratiques et correction. Les séances des modules 7 à 11 sont listées sur la page de chaque module.

## Projets

Chaque module se termine par un projet, comme en entreprise : un dépôt GitHub à ton nom, déployé sur ta
machine.

### Projet 1 — Ton serveur durci et automatisé

Le serveur est décrit en code dans ton dépôt : pare-feu, fail2ban, mises à jour automatiques, SSH, site
HTTPS. Une commande le remet dans l'état décrit, autant de fois que nécessaire ; chaque push testé par la
CI se déploie seul. [Module 1, séance 7](modules/01-linux-reseau-et-premier-serveur/07-projet-1-serveur-durci)

```mermaid
flowchart LR
    toi([Toi]) -- "git push" --> depot["GitHub<br/>dépôt serveur-durci"]
    depot -- "chaque push" --> ci["GitHub Actions<br/>ShellCheck · secrets · configurations"]
    ci -- "SSH, clé restreinte<br/>compte deploy" --> deployer
    subgraph vm ["Serveur Ubuntu 24.04"]
        deployer["serveur-durci-deployer<br/>git fetch + deployer.sh"]
        deployer --> ssh["10-ssh<br/>clés uniquement"]
        deployer --> ufw["20-pare-feu<br/>ufw : 22, 80, 443"]
        deployer --> f2b["30-fail2ban"]
        deployer --> maj["40-mises-à-jour<br/>de sécurité"]
        deployer --> site["50-site<br/>nginx + Let's Encrypt"]
    end
    internet((Internet)) -- "HTTPS" --> site
```

### Projet 2 — Ton application en production sur ton sous-domaine

Toute la boutique Mboa Market dans un seul `compose.yaml` : un point d'entrée unique en HTTPS, la base de
données sur un réseau interne, une sauvegarde chaque minute, et un exercice de reprise après sinistre.
[Module 2, séance 3](modules/02-conteneurs-docker-compose-et-traefik/03-projet-2-application-en-production)

```mermaid
flowchart LR
    nav([Navigateur]) -- "HTTPS<br/>boutique.prénom.domaine" --> traefik
    subgraph vm ["Serveur · docker compose"]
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

### Projet 3 — Chaque release se déploie toute seule

La boutique du projet 2 reçoit sa chaîne de livraison complète : chaque pull request démarre la boutique
sur une machine neuve ; chaque version publie ses images et sa release, puis met la production à jour
après approbation, avec retour arrière en une relance.
[Module 3, séance 3](modules/03-git-et-ci-cd/03-projet-3-chaque-release-se-deploie)

```mermaid
flowchart LR
    dev([Toi]) -- "push · pull request" --> ci["CI<br/>la boutique démarre sur un runner neuf<br/>+ action attendre-reponse"]
    dev -- "tag v1.0.0" --> tests
    subgraph livraison ["Livraison"]
        direction LR
        tests["Tests<br/>la même CI"] --> images["Images<br/>3 images sur ghcr.io"] --> release["Release<br/>notes de version"] --> prod["Production<br/>après approbation"]
    end
    prod -- "SSH, compte livreur<br/>une seule commande autorisée" --> vm["Serveur<br/>nouvelle version"]
    vm -. "vérifiée depuis Internet" .-> prod
```

### Projet 4 — Ton serveur reconstruit en une commande

Un serveur Jenkins entièrement décrit en Ansible : un rôle écrit pour le projet, un rôle téléchargé, des
collections, Vault, ansible-lint et Molecule, une préproduction et une production, livrées par GitHub
Actions. [Module 4, séance 3](modules/04-automatiser-les-serveurs-avec-ansible/03-projet-4-serveur-reconstruit-en-une-commande)

```mermaid
flowchart LR
    dev([Toi]) -- "pull request" --> ci["CI<br/>ansible-lint, puis Molecule<br/>un Jenkins réel, testé puis supprimé"]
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

### Projet 5 — Des certificats sans surprise

Ta machine a sa propre PKI, limitée à tes noms ; Jenkins émet et révoque les certificats par deux
pipelines ; ta racine est installée sur ton poste, et ton Jenkins a son cadenas. Ansible ne fabrique plus
le certificat : il insère celui que la PKI a livré. Puis un incident : une clé compromise, révoquée,
remplacée, réinsérée. [Module 5, séance 3](modules/05-certificats-pki-et-secrets/03-projet-5-des-certificats-sans-surprise)

```mermaid
flowchart LR
    dev([Toi]) -- "Build with Parameters<br/>CN, SAN, type, durée, renouveler" --> jenkins["Jenkins<br/>pki-emettre · pki-revoquer"]
    jenkins -- "sudo -u pki" --> pki["La PKI de la machine<br/>racine hors ligne · intermédiaire<br/>noms limités"]
    pki -- "livre clé, certificat, chaîne" --> ansible["Ansible<br/>contrôle, puis insère"]
    ansible --> ks["Jenkins HTTPS :8443<br/>keystore avec la chaîne"]
    poste(["Ton poste<br/>la racine dans le magasin de la machine"]) -- "le cadenas" --> ks
    pki -. "CRL, renouvellement<br/>chaque nuit" .-> pki
```

Les projets suivants, du projet 6 au projet final, sont publiés avec leurs modules.

## Le laboratoire

Pendant la formation, le formateur installait chaque TP sur les machines des élèves. Ici, tu l'installes
toi-même sur ta propre machine Ubuntu 24.04, avec `labo.sh` :

```bash
git clone https://github.com/donaldte/devenir-devops-ingenieur.git
cd devenir-devops-ingenieur
sudo ./labo.sh preparer alice              # une fois : ton compte et le nom de la machine
sudo ./labo.sh installer tp01              # installe le TP 1 et ses incidents
sudo labo-verifier tp01                    # ton score, ticket par ticket
```

Le vérificateur examine réellement la machine et indique ce qui reste à faire :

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

| Commande | Rôle |
|---|---|
| `./labo.sh liste` | liste les TP et les projets, avec leur module et leur séance |
| `sudo ./labo.sh installer tp05` | installe un TP ou un projet, ou le met à jour sans toucher à ton travail |
| `sudo labo-verifier tp05` | vérifie ton travail, autant de fois que nécessaire |
| `sudo labo-reinitialiser tp05` | remet le TP à zéro ; ton travail est renommé, jamais supprimé |

Le guide complet, avec la création de la machine : [DEMARRER.md](DEMARRER.md).

## Prérequis

| Élément | Utilisation | Coût |
|---|---|---|
| Une machine Ubuntu 24.04 dédiée au labo | tous les TP | gratuit en local avec [Multipass](https://canonical.com/multipass), ou 4 à 6 € par mois chez un hébergeur |
| Une machine accessible depuis Internet | à partir du TP 5, et pour les projets : HTTPS, déploiement par GitHub Actions | la même, chez un hébergeur |
| Un nom de domaine | à partir du TP 5 : `prénom.ton-domaine` | quelques euros par an ([guide](docs/nom-de-domaine.md)) |
| Un compte GitHub | dès le module 1 | gratuit |

Aucune expérience préalable n'est requise : la formation part de zéro. Il faut seulement être à l'aise avec
un ordinateur et prêt à travailler en ligne de commande.

## Organisation du dépôt

```text
devenir-devops-ingenieur/
├── DEMARRER.md                          préparer sa machine et installer son premier TP
├── labo.sh                              installer, vérifier et réinitialiser un TP
├── labo/                                le vérificateur commun et la réinitialisation
├── docs/                                les guides (nom de domaine…)
└── modules/
    ├── 01-linux-reseau-et-premier-serveur/
    │   ├── README.md                    le module : ses séances et son projet
    │   ├── 01-atelier-de-lancement/
    │   ├── 02-metier-devops-et-linux/
    │   │   ├── README.md                la séance : objectifs, cours, TP, correction
    │   │   ├── cours/                   support.pdf : l'essentiel de la séance
    │   │   ├── tp01/                    le TP tel qu'il s'installe : tickets, fichiers, vérificateur
    │   │   └── correction/              la correction, ticket par ticket
    │   └── …
    ├── 02-conteneurs-docker-compose-et-traefik/
    └── …                                jusqu'au module 11
```

## Questions fréquentes

<details>
<summary><b>Je débute sous Linux. La formation est-elle accessible ?</b></summary>

Oui. Le module 1 commence par le terminal. Les corrections détaillent chaque commande, et le vérificateur
indique, ticket par ticket, ce qui reste à faire.
</details>

<details>
<summary><b>Puis-je travailler sur mon ordinateur personnel ?</b></summary>

Non. Les TP créent des comptes, des services et des règles de pare-feu : utilise une machine dédiée, une VM
locale (Multipass) ou un serveur chez un hébergeur, que tu peux recréer à tout moment.
[DEMARRER.md](DEMARRER.md) détaille les deux options.
</details>

<details>
<summary><b>Windows ou macOS ?</b></summary>

Les deux conviennent. Ton ordinateur sert à ouvrir un terminal (PowerShell, Git Bash ou Terminal) et à te
connecter en SSH à la machine Ubuntu, sur laquelle tout se déroule.
</details>

<details>
<summary><b>Les supports et les corrections mentionnent « centrale » et « formationdevops.xyz ».</b></summary>

`centrale` était la machine du formateur, et chaque élève disposait de `prénom.formationdevops.xyz`. Chez
toi, c'est ta machine et ton domaine : `sudo ./labo.sh preparer alice --domaine mondomaine.com`.
</details>

<details>
<summary><b>Je bloque sur un ticket.</b></summary>

1. Lis l'indication sous le ticket dans `sudo labo-verifier`.
2. Reprends le passage du replay et le support de la séance (`cours/support.pdf`).
3. Consulte la correction de la séance.
4. Si le problème persiste, [ouvre une issue](https://github.com/donaldte/devenir-devops-ingenieur/issues/new/choose).
</details>

<details>
<summary><b>Puis-je suivre les modules dans un autre ordre ?</b></summary>

Les modules s'appuient les uns sur les autres : le TP 7 suppose le pare-feu du projet 1, le TP 10 utilise
Docker, le projet 3 part de la boutique du projet 2. Suis l'ordre la première fois.
</details>

<details>
<summary><b>Quand les modules suivants sont-ils publiés ?</b></summary>

Après leurs séances en direct : chaque module arrive ici avec ses supports, ses TP et ses corrections. La
page de chaque module à venir liste déjà ses séances.
</details>

## Contribuer

Une erreur, une commande devenue obsolète, un TP qui ne fonctionne plus sur une nouvelle version
d'Ubuntu : ouvre une issue ou une pull request. [CONTRIBUTING.md](CONTRIBUTING.md) explique la démarche.

## Licence

- Le **code** (scripts, TP, vérificateurs, fichiers des corrections) est sous licence [MIT](LICENSE).
- Les **contenus pédagogiques** (supports, énoncés, textes des corrections) sont sous licence
  [CC BY-NC-SA 4.0](LICENSE-CONTENU.md) : partage et adaptation autorisés avec attribution, sans usage
  commercial.

## Auteur

Formation conçue et animée par **Donald Tedom** ([@donaldte](https://github.com/donaldte)).

<sub>Mboa Market est une entreprise fictive, créée pour la formation.</sub>
