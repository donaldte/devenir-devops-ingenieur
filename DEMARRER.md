# Démarrer : ta machine, ton premier TP, ta méthode

En 10 minutes, tu as une machine Ubuntu 24.04 à toi, le TP 1 installé dessus, et ton premier score.

- [1. Ta machine de labo](#1-ta-machine-de-labo)
- [2. Préparer la machine](#2-préparer-la-machine)
- [3. Ton premier TP](#3-ton-premier-tp)
- [4. La méthode, séance par séance](#4-la-méthode-séance-par-séance)
- [5. Le nom de domaine (TP 5 et projets)](#5-le-nom-de-domaine-tp-5-et-projets)
- [6. Si ça coince](#6-si-ça-coince)

## 1. Ta machine de labo

Les TP créent des comptes, des services, des règles de pare-feu : **jamais sur ton ordinateur de tous
les jours**. Il te faut une machine **Ubuntu 24.04** dédiée, que tu peux casser et recréer. Deux
choix :

| | Option A : une VM sur ton ordinateur (Multipass) | Option B : un serveur chez un hébergeur |
|---|---|---|
| Coût | gratuit | 4 à 6 € par mois |
| Suffit pour | les TP sans HTTPS public : Linux, SSH et Bash, Docker, Git, Ansible | **tout le parcours**, dont le TP 5 et les projets en HTTPS |
| Joignable depuis Internet | non | oui : HTTPS, Let's Encrypt, déploiement par GitHub Actions |
| Taille conseillée | 2 processeurs, 4 Go de mémoire, 20 Go de disque | 2 vCPU, 4 Go, 40 Go |

**Le conseil** : commence avec Multipass si tu hésites, et prends un serveur pour le TP 5 (module 1, séance 6).

### Option A : une VM Multipass

Installe [Multipass](https://canonical.com/multipass/install) (Windows, macOS ou Linux), puis, dans un
terminal (PowerShell sous Windows) :

```bash
multipass launch 24.04 --name labo --cpus 2 --memory 4G --disk 20G
multipass shell labo                    # tu es dans ta VM, en tant que « ubuntu »
```

### Option B : un serveur chez un hébergeur

Chez l'hébergeur de ton choix (OVH, Hetzner, Contabo, Scaleway, DigitalOcean…), commande un serveur
virtuel **Ubuntu 24.04**, et donne-lui ta clé SSH publique à la création. Pas encore de clé ? Sur ton
ordinateur (PowerShell, Git Bash ou Terminal) :

```bash
ssh-keygen -t ed25519 -C "prenom@portable"      # Entrée trois fois, ou une phrase de passe
cat ~/.ssh/id_ed25519.pub                        # la clé PUBLIQUE, à coller chez l'hébergeur
ssh ubuntu@<adresse IP du serveur>               # « root@ » chez certains hébergeurs
```

> La clé **privée** (`id_ed25519`, sans `.pub`) ne quitte jamais ton ordinateur. La séance SSH et Bash
> (module 1) explique pourquoi, et comment ça marche.

## 2. Préparer la machine

Sur ta machine Ubuntu :

```bash
sudo apt update && sudo apt install -y git
git clone https://github.com/donaldte/devenir-devops-ingenieur.git
cd devenir-devops-ingenieur
sudo ./labo.sh preparer alice
```

Remplace `alice` par **ton prénom** (minuscules, sans accent ni espace). `preparer` fait trois choses,
comme le formateur le faisait pour chaque élève :

1. il crée **ton compte** `alice`, avec `sudo` (et tes clés SSH, si tu es entré avec un autre compte),
   et y copie ce dépôt ;
2. il donne ton prénom à **la machine** : les TP retrouvent ainsi ton compte ;
3. il note ton **domaine**, si tu en donnes un (`--domaine mondomaine.com`) : il ne servira qu'à
   partir du TP 5.

Puis travaille avec **ton** compte :

```bash
sudo -iu alice                  # ou, depuis ton ordinateur : ssh alice@<adresse de la machine>
cd devenir-devops-ingenieur
```

## 3. Ton premier TP

```bash
sudo ./labo.sh installer tp01       # le TP 1 : Mboa Market, ta première semaine
```

Déconnecte-toi et reconnecte-toi : **tes tickets s'affichent à la connexion**. Le texte complet est sur
la machine (`less /srv/mboamarket/TICKETS.md`) et sur GitHub, dans le dossier de la séance.

Travaille ticket par ticket, et vérifie aussi souvent que tu veux :

```bash
sudo labo-verifier tp01              # ✓ ce qui est fait, ✗ ce qui manque, et un indice
sudo labo-reinitialiser tp01         # tout recommencer : ton travail est mis de côté, pas effacé
./labo.sh liste                      # tous les TP et les projets
```

## 4. La méthode, séance par séance

Le [programme](README.md#programme) range les séances par module. Pour chaque séance, dans l'ordre :

1. **Regarde le replay**, avec les **diapos** de la séance ouvertes à côté (`cours/diapos.pdf`).
2. **Refais les démos** : le **déroulé** (`cours/deroule.md`) contient chaque commande tapée pendant la
   séance, expliquée morceau par morceau, avec ce qu'elle affiche.
3. **Installe le TP** et fais les tickets : `sudo ./labo.sh installer tpNN`.
4. **Vérifie** jusqu'au score complet : `sudo labo-verifier tpNN`.
5. **Compare avec la correction** (`correction/`), seulement après : tu y trouveras d'autres façons de
   faire, et les erreurs les plus fréquentes.
6. **Relis le support** (`cours/support.pdf`) : l'essentiel de la séance, à garder.

> **Un journal de bord.** Le TP 1 te fait créer un dépôt `devops-journal` sur GitHub. Note-y chaque
> ticket : le problème, la commande, la preuve. Au bout de la formation, c'est ton portfolio.

## 5. Le nom de domaine (TP 5 et projets)

À partir du TP 5 (module 1, séance 6), ta machine doit répondre à un nom, en HTTPS : `alice.mondomaine.com`, puis
`boutique.alice.mondomaine.com` (projet 2) et `jenkins.alice.mondomaine.com` (projet 4). Il te faut :

- un **serveur joignable depuis Internet** (option B) ;
- un **nom de domaine** à toi (quelques euros par an) ;
- un enregistrement **A** `alice` vers l'adresse IP de ton serveur, puis des **CNAME** pour les projets.

Le pas-à-pas : **[docs/nom-de-domaine.md](docs/nom-de-domaine.md)**. Puis :

```bash
sudo ./labo.sh preparer alice --domaine mondomaine.com
```

> Pendant la formation, chaque élève avait `prénom.formationdevops.xyz`. Partout où tu lis
> `formationdevops.xyz` dans les tickets et les déroulés, mets ton domaine.

## 6. Si ça coince

| Ce que tu vois | Ce que tu fais |
|---|---|
| `labo.sh : lance-le avec sudo` | `sudo ./labo.sh …` |
| `la machine s'appelle « labo », mais il n'y a pas de compte « labo »` | `sudo ./labo.sh preparer <prénom>` d'abord |
| `labo-verifier : commande introuvable` | installe d'abord un TP : `sudo ./labo.sh installer tp01` |
| un ticket reste rouge | lis la ligne `→` sous le ticket : c'est l'indice ; puis le déroulé, puis la correction |
| le TP 7 ou le TP 10 parle de Docker | Docker s'installe au premier ticket du TP 7 (OPS-701) ; le TP 10 en a besoin |
| tu t'es enfermé dehors (pare-feu, SSH) | Multipass : `multipass shell labo` passe toujours ; hébergeur : sa console web (KVM/VNC) |
| la machine est trop abîmée | Multipass : `multipass delete --purge labo`, puis recrée-la ; hébergeur : « réinstaller » |
| rien de tout ça | [ouvre une issue](https://github.com/donaldte/devenir-devops-ingenieur/issues/new/choose), avec la commande et ce qu'elle affiche |

Bon parcours.
