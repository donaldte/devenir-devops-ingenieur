# Déroulé de la séance · Docker : images, conteneurs, volumes et réseaux

> **Le déroulé de la séance**, tel que le formateur l'a suivi pendant le cours enregistré : ce qu'il dit,
> ce qu'il tape, et ce qui s'affiche. Pendant la formation, `centrale` était la machine du formateur, et
> chaque élève avait `prénom.formationdevops.xyz` ; chez toi, c'est **ta** machine de labo et **ton** domaine.
> Les commandes `bash tp.sh …` du formateur deviennent `sudo ./labo.sh …` ([DEMARRER.md](../../../../DEMARRER.md)).

**Mercredi 18 novembre 2026 · minuit à Douala (18 h à Montréal) · 2 heures sans pause · 28 diapos**

Deux cours d'une heure : la première heure rattrape le shell, la deuxième est le cours 5, Docker. Chaque heure finit par ses exercices, rangés comme ceux du TP 1 : dans `/srv/mboamarket/tickets/`.

À la fin de la soirée, chaque élève :

1. lit un script d'entreprise de haut en bas avec une méthode, et dit ce que fait chaque partie ;
2. connaît les briques de tous les scripts : guillemets, expansions, codes de retour, tests, boucles, fonctions, arguments, redirections, `trap` ;
3. débogue un script avec `bash -n`, `bash -x` et ShellCheck ;
4. explique la différence entre un conteneur et une VM, entre une image et un conteneur, et ce qu'est une couche ;
5. écrit un Dockerfile multi-étapes avec un utilisateur non root et un healthcheck, garde ses données dans un volume, et publie un port sans trouer son pare-feu.

**Comment lire ce déroulé.** Chaque bloc a la même forme :

- **Le but** : ce qu'ils doivent avoir compris à la fin du bloc.
- **Tu dis** : l'explication, à dire avec tes mots.
- **Tu montres** : les commandes à taper. Après `#`, ce qui s'affiche ou ton commentaire (Bash ignore ce qui suit `#`).
- **Ils retiennent** : à répéter à la fin du bloc.

**Où taper** : **[centrale]** = ton terminal sur centrale, **connecté comme un élève** : `ssh labo-centrale`, puis `sudo -iu centrale`. Tu es alors dans `/home/centrale`, avec `~/tp06` et `~/tp07` comme eux. **[PowerShell]** = ton ordinateur.

**Ce qui a été testé.** Toute la partie shell a été lancée sur Ubuntu 24.04 (Bash 5.2.21) avec le kit du TP 6 : les sorties après `#` sont réelles, aux dates près. La partie Docker a été jouée avec Docker Engine 29 sur Ubuntu 24.04. Une limite : Docker Hub était fermé dans le bac à sable, donc `python:3.12` et `python:3.12-slim` y ont été remplacées par des images équivalentes. Les tailles notées « environ » sont celles des vraies images : lis les chiffres exacts en direct.

## Le plan

| Heure | À Douala | Durée | Bloc | Diapos |
|---|---|---|---|---|
| 0:00 | minuit | 5 min | Accueil, les deux heures de la soirée | 1–2 |
| | | | **Heure 1 · Rattrapage shell** | |
| 0:05 | 00 h 05 | 10 min | **Lire un script d'entreprise** : les 5 zones, la méthode | 3–5 |
| 0:15 | 00 h 15 | 25 min | **Les briques**, au terminal | 6–11 |
| 0:40 | 00 h 40 | 5 min | **Déboguer** : `bash -n`, `bash -x`, ShellCheck | 12 |
| 0:45 | 00 h 45 | 15 min | **Exercices** : le TP 6, OPS-601 et OPS-602 en classe | 13–14 |
| | | | **Heure 2 · Cours 5 · Docker** | |
| 1:00 | 01 h 00 | 8 min | **Conteneur ou VM** | 15–16 |
| 1:08 | 01 h 08 | 10 min | **Images et couches**, le cache | 17–18 |
| 1:18 | 01 h 18 | 12 min | **Le Dockerfile multi-étapes**, l'utilisateur non root | 19–21 |
| 1:30 | 01 h 30 | 7 min | **Publier un port sans trouer le pare-feu** | 22–23 |
| 1:37 | 01 h 37 | 7 min | **Volumes et réseaux** | 24 |
| 1:44 | 01 h 44 | 5 min | **Healthchecks** | 25 |
| 1:49 | 01 h 49 | 8 min | **Exercices** : le TP 7, ① et ② pour dimanche | 26 |
| 1:57 | 01 h 57 | 3 min | À retenir, la suite | 27–28 |

## Avant le cours (20 minutes)

1. **Les TP 6 et 7 sur toutes les machines.** Dézippe `cours-05-kit.zip` à côté de `tp.sh` : il ajoute `tp/tp06/` et `tp/tp07/`. Puis, dans Git Bash :
   ```bash
   bash tp.sh installer tp06          # quelques secondes par machine (apt installe shellcheck)
   bash tp.sh installer tp07
   bash tp.sh notes tp06              # tout le monde à 0/6
   ```
   Chaque machine reçoit les tickets dans `/srv/mboamarket/tickets/tp06.md` et `tp07.md`, à côté de `tp01.md` à `tp03.md`. Les tickets des TP 4, 5 et du projet 1 y sont aussi rangés (`tp04.md`, `tp05.md`, `projet1.md`) : tout est au même endroit. Le travail de l'élève va dans `~/tp06` et `~/tp07`.
2. **Docker sur centrale**, pour que les démos n'attendent pas : les commandes de la diapo 26 (c'est aussi le ticket ① des élèves). Puis télécharge les images à l'avance (environ 600 Mo) :
   ```bash
   sudo docker run --rm hello-world
   for image in python:3.12 python:3.12-slim alpine:3.22 nginx:alpine; do sudo docker pull "$image"; done
   sudo ufw status                    # actif : 22, 80, 443. Il le faut pour la démo du piège (1:30)
   ```
   Ne pose **pas** encore `/etc/docker/daemon.json` : tu le poses devant eux, après le piège.
3. **Deux fenêtres** : PowerShell sur ton ordinateur, et `ssh labo-centrale` puis `sudo -iu centrale`.

---

# 0:00 · Accueil (5 min) · diapos 1 et 2

**Tu dis** : « Ce soir, deux heures. La première rattrape le shell : vous avez écrit du Bash au TP 4 et dans le projet 1, et certains ont souffert. Le but n'est pas de connaître toutes les commandes, c'est de savoir **lire** un script qu'on vous donne au travail, et d'en **écrire** un qui ne casse rien. La deuxième heure, c'est Docker : comment on fabrique une image propre pour la production. Les exercices de chaque heure sont dans `/srv/mboamarket/tickets/`, là où étaient ceux du TP 1. »

---

# Heure 1 · Rattrapage shell (0:00 → 1:00)

## 0:05 · Lire un script d'entreprise (10 min) · diapos 3 à 5

**Le but** : avoir une méthode pour lire n'importe quel script, du haut vers le bas, sans paniquer.

**Tu dis** :
- « Au travail, vous lirez dix scripts pour un que vous écrirez : la sauvegarde lancée par cron chaque nuit, une étape de la CI, le script de démarrage d'une image Docker, le `deployer.sh` du projet 1. Celui qui sait lire un script sait réparer la production. »
- « Un script sérieux a toujours **5 zones**, dans cet ordre » (diapo 4) :
  1. **l'en-tête** : `#!/usr/bin/env bash`, à quoi il sert, comment l'utiliser, ses codes de sortie ;
  2. **les réglages de sûreté** : `set -Eeuo pipefail` ;
  3. **les constantes et la configuration** : les variables du haut, souvent `${VAR:-défaut}` ;
  4. **les fonctions** : les outils (`journal`, `erreur`, `usage`, `nettoyer`) ;
  5. **le programme** : les options, les vérifications, le travail, la fin.
- « Et **la méthode pour le lire** (diapo 5) : 1. l'en-tête, puis `-h` ; 2. le `set` ; 3. les variables du haut (ce qu'on peut changer de l'extérieur) ; 4. le programme, **en bas**, et chaque fonction au moment où il l'appelle ; 5. un essai, puis `bash -x` pour le voir tourner. »

**Tu montres** [centrale], en lisant le script à voix haute zone par zone :
```bash
cd ~/tp06
ls -R                                  # donnees/ (acces.log, ventes.csv) et lire/ (sauvegarde.sh)
less lire/sauvegarde.sh                # q pour sortir. Montre les 5 zones, dans l'ordre
bash lire/sauvegarde.sh -h
# Utilisation : sauvegarde.sh [-n] [-g NOMBRE] SOURCE DESTINATION
#   -n          essai : montre ce qui serait fait, sans rien changer
#   -g NOMBRE   le nombre d'archives à garder (par défaut 7, ou la variable GARDER)
#   -h          cette aide
bash lire/sauvegarde.sh -n donnees archives        # l'essai d'abord, toujours
# 2026-11-18 23:48:04 début : donnees → archives/donnees-20261118-234804.tar.gz
# 2026-11-18 23:48:04 [essai] tar -czf /tmp/tmp.8q7SXSCIKM/donnees-20261118-234804.tar.gz -C . donnees
# 2026-11-18 23:48:04 fin : 0 ancienne(s) supprimée(s)
bash lire/sauvegarde.sh donnees archives           # pour de vrai
# 2026-11-18 23:48:09 début : donnees → archives/donnees-20261118-234809.tar.gz
# 2026-11-18 23:48:09 archive vérifiée : donnees-20261118-234809.tar.gz (8.0K)
# 2026-11-18 23:48:09 fin : 0 ancienne(s) supprimée(s)
bash lire/sauvegarde.sh /nexiste/pas archives; echo "code : $?"
# sauvegarde.sh : le dossier /nexiste/pas n'existe pas
# code : 3                             ← le code dit POURQUOI ça a raté : il est écrit dans l'en-tête
bash lire/sauvegarde.sh -g deux donnees archives; echo "code : $?"
# sauvegarde.sh : -g attend un nombre, pas « deux »
# code : 2
```

Puis, dans `less`, arrête-toi sur trois lignes, qui reviennent dans tous les scripts d'entreprise :
- `readonly JOURNAL=${JOURNAL:-$HOME/sauvegarde.log}` : « la valeur de la variable d'environnement `JOURNAL` si elle existe, sinon `~/sauvegarde.log`. C'est la porte de configuration : `JOURNAL=/tmp/j.log bash lire/sauvegarde.sh …` ».
- `trap nettoyer EXIT` : « quoi qu'il arrive, même sur une erreur, `nettoyer` passe à la sortie. Le dossier temporaire ne traîne jamais. »
- `exec 9> "$DESTINATION/.verrou"` puis `flock -n 9` : « un verrou. Si la sauvegarde de la nuit dure encore quand la suivante démarre, la deuxième s'arrête avec le code 4 au lieu d'écrire dans la même archive. »

**Ils retiennent** : en-tête, `set`, variables, fonctions, programme. On lit le programme en bas, puis les fonctions qu'il appelle. Un essai (`-n`) avant le vrai.

## 0:15 · Les briques, au terminal (25 min) · diapos 6 à 11

**Le but** : reconnaître et utiliser les huit briques qu'on retrouve dans tous les scripts. Tout se tape au terminal, dans `~/tp06`.

### Les guillemets (4 min) · diapo 6

**Tu dis** : « La règle numéro un du shell : **une variable se met toujours entre guillemets doubles**. Sans guillemets, Bash coupe la valeur aux espaces et en fait plusieurs mots. Entre apostrophes, il ne remplace rien du tout. »

```bash
nom="Mboa Market"                      # pas d'espace autour du =
echo "Bienvenue chez $nom"
# Bienvenue chez Mboa Market
echo 'Bienvenue chez $nom'
# Bienvenue chez $nom                  ← entre apostrophes : rien n'est remplacé
fichier="rapport final.txt"
touch "$fichier"
ls -l $fichier                         # sans guillemets…
# ls: cannot access 'rapport': No such file or directory
# ls: cannot access 'final.txt': No such file or directory     ← deux arguments au lieu d'un
ls -l "$fichier"
# -rw-r--r-- 1 centrale centrale 0 Nov 18 23:49 rapport final.txt
```

« Imaginez `rm -rf $dossier` avec un dossier qui s'appelle `Mes documents` : il efface `Mes` et `documents`, deux choses que vous n'aviez pas demandées. »

### Les expansions (5 min) · diapo 7

**Tu dis** : « Bash sait découper une variable sans appeler d'autre programme. Ce sont les lignes qui ressemblent à du chinois dans les scripts : `${archive##*/}`. Il suffit de connaître ces six-là. »

```bash
archive=/var/backups/mboa/donnees-20261118.tar.gz
echo "${archive##*/}"                  # donnees-20261118.tar.gz       ← le nom, sans le dossier
echo "${archive%/*}"                   # /var/backups/mboa             ← le dossier, sans le nom
echo "${archive%.tar.gz}"              # /var/backups/mboa/donnees-20261118    ← sans l'extension
echo "${#archive}"                     # 41                            ← la longueur
echo "${GARDER:-7}"                    # 7                             ← une valeur par défaut, si GARDER est vide
echo "$(( 3 * 4200 + 450 ))"           # 13050                         ← $(( )) : un calcul entier
lignes=$(wc -l < donnees/ventes.csv)   # $( ) : la sortie d'une commande, dans une variable
echo "ventes.csv a $lignes lignes"     # ventes.csv a 41 lignes
```

« Le moyen de s'en souvenir : sur un clavier QWERTY, `#` est à gauche du `$`, il coupe **à gauche** ; `%` est à droite, il coupe **à droite**. Un signe : le morceau le plus court ; deux signes : le plus long. »

### Les codes de retour (5 min) · diapo 8

**Tu dis** : « Chaque commande rend un nombre en finissant : **0, c'est réussi** ; tout le reste, c'est un échec, et le nombre dit lequel. `$?` donne celui de la dernière commande. Tout le reste en découle : `&&`, `||`, `if`. »

```bash
ls /srv > /dev/null; echo $?           # 0
ls /nexiste 2> /dev/null; echo $?      # 2          ← échec : man ls dit ce que veut dire 2
grep -q Kribi donnees/ventes.csv && echo "Kribi a vendu"
# Kribi a vendu                        ← && : seulement si la commande d'avant a réussi
grep -q Limbé donnees/ventes.csv || echo "rien à Limbé"
# rien à Limbé                         ← || : seulement si elle a raté
[[ -f donnees/ventes.csv ]] && echo "le fichier existe"
# le fichier existe
if (( lignes > 10 )); then echo "plus de 10 lignes"; fi
# plus de 10 lignes
```

Montre la diapo 8, les tests à connaître : `-f` (fichier), `-d` (dossier), `-x` (exécutable), `-z` (vide), `-n` (pas vide), `==` et `!=` (texte), `=~` (expression régulière), `(( a > b ))` pour les nombres.

« `if` ne teste pas une condition : il lance une commande et regarde son code. `[[ … ]]` est une commande comme une autre, qui rend 0 ou 1. »

### Les boucles (4 min) · diapo 9

**Tu dis** : « Deux boucles suffisent : `for` pour une liste (des fichiers, des arguments), `while read` pour un fichier ligne par ligne. »

```bash
for f in donnees/*; do echo "fichier : $f"; done
# fichier : donnees/acces.log
# fichier : donnees/ventes.csv
tail -n +2 donnees/ventes.csv | head -3 | while IFS=, read -r date ville produit quantite prix; do
	echo "$date $ville : $((quantite * prix)) F"
done
# 2026-11-09 Bafoussam : 25200 F
# 2026-11-10 Yaoundé : 1800 F
# 2026-11-11 Kribi : 450 F
```

« `tail -n +2` saute la ligne des titres. `IFS=,` coupe la ligne aux virgules, `read -r` range chaque morceau dans une variable. Cette ligne `while IFS=… read -r` est dans tous les scripts qui lisent un CSV ou une liste de comptes : c'était celle de `mboa-comptes` au TP 4. »

### Les fonctions et les arguments (4 min) · diapo 10

**Tu dis** : « Un script reçoit ses arguments dans `$1`, `$2`… ; `$#` dit combien il y en a, `"$@"` les donne tous, chacun intact. Une fonction, c'est un petit script dans le script : elle reçoit aussi `$1`, `$2`…, et `local` garde ses variables pour elle. »

Écris le script devant eux, avec `nano salut.sh` :
```bash
#!/usr/bin/env bash
set -euo pipefail

usage() {
	echo "Utilisation : ${0##*/} PRÉNOM…" >&2
	exit 2
}

saluer() {
	local prenom=$1
	echo "Bonjour $prenom !"
}

(($# >= 1)) || usage
for prenom in "$@"; do
	saluer "$prenom"
done
```
```bash
chmod +x salut.sh
./salut.sh Awa "Jean Paul"
# Bonjour Awa !
# Bonjour Jean Paul !                  ← "$@" garde « Jean Paul » en un seul argument
./salut.sh; echo "code : $?"
# Utilisation : salut.sh PRÉNOM…
# code : 2                             ← l'usage va sur la sortie d'erreur (>&2), avec un code ≠ 0
```

« Le programme principal tient en quatre lignes, en bas : c'est ce qu'on lit en premier. Les options (`-n`, `-g 3`) se lisent avec `getopts` : regardez la boucle `while getopts` de `sauvegarde.sh`, elle est toujours écrite comme ça. »

### Les redirections, les tubes et trap (3 min) · diapo 11

```bash
./salut.sh Awa > sortie.txt                  # > : la sortie dans un fichier (écrasé)
./salut.sh >> sortie.txt 2> erreurs.txt      # >> : ajoute à la fin ; 2> : les erreurs, à part
cat erreurs.txt
# Utilisation : salut.sh PRÉNOM…
cut -d' ' -f1 donnees/acces.log | sort | uniq -c | sort -rn | head -3
#      97 45.155.205.233
#      88 102.244.37.12
#      50 154.72.160.9                  ← | : la sortie de l'un devient l'entrée du suivant
bash -c 'set -e; trap "echo nettoyé" EXIT; echo travail; false; echo jamais'
# travail
# nettoyé                              ← false a arrêté le script (set -e), et trap a quand même nettoyé
```

« `2>&1` envoie les erreurs au même endroit que la sortie : `commande > journal.txt 2>&1`. Et `/dev/null`, c'est la poubelle. »

**Ils retiennent** (diapo 11, en bas) : des guillemets autour de chaque variable ; 0 = réussi ; `&&` si ça marche, `||` sinon ; `while IFS=, read -r` pour lire un fichier ; `local` dans les fonctions ; l'usage et les erreurs sur `>&2` avec un code ≠ 0 ; `trap … EXIT` pour nettoyer.

## 0:40 · Déboguer (5 min) · diapo 12

**Le but** : trois outils, dans cet ordre, avant de demander de l'aide.

```bash
bash -n salut.sh; echo $?              # 0 : la syntaxe est bonne (rien n'est lancé)
bash -x ./salut.sh Awa                 # chaque ligne, telle qu'elle est lancée, avec ses valeurs
# + set -euo pipefail
# + (( 1 >= 1 ))
# + for prenom in "$@"
# + saluer Awa
# + local prenom=Awa
# + echo 'Bonjour Awa !'
# Bonjour Awa !
printf '#!/usr/bin/env bash\nrm -rf $DOSSIER/*\n' > danger.sh
shellcheck danger.sh
# rm -rf $DOSSIER/*
#        ^--------^ SC2115 (warning): Use "${var:?}" to ensure this never expands to /* .
#        ^------^ SC2086 (info): Double quote to prevent globbing and word splitting.
shellcheck lire/sauvegarde.sh; echo $?     # 0 : rien à redire
```

**Tu dis** : « Lisez le SC2115 : si `DOSSIER` est vide, la ligne devient `rm -rf /*`. C'est arrivé en vrai, en 2015 : le script de Steam pour Linux a effacé tous les fichiers de certains joueurs, parce qu'une variable était vide. ShellCheck l'aurait vu. Chaque code a sa page : `https://www.shellcheck.net/wiki/SC2115`. La CI du projet 1 lance déjà ShellCheck à chaque push. »

**Ils retiennent** : `bash -n` (la syntaxe), `bash -x` (ce qui se passe vraiment), `shellcheck` (les pièges). Dans un script, `set -x` et `set +x` allument et éteignent la trace sur un passage.

## 0:45 · Exercices : le TP 6 (15 min) · diapos 13 et 14

**Tu montres** :
```bash
ls /srv/mboamarket/tickets/            # projet1.md tp01.md … tp05.md tp06.md tp07.md : tout au même endroit
less /srv/mboamarket/tickets/tp06.md
sudo labo-verifier tp06                # 0/6, avec la raison de chaque ticket
```

| Ticket | | En classe ? |
|---|---|---|
| OPS-601 | ★ Lire le script de sauvegarde (6 réponses dans `~/tp06/reponses.txt`) | **oui** |
| OPS-602 | ★ `bonjour.sh` : un vrai script, avec son usage et ses codes | **oui** |
| OPS-603 | ★★ `ventes.sh` : le chiffre d'affaires par ville, depuis le CSV | cette semaine |
| OPS-604 | ★★ `top-ip.sh` : qui frappe le plus à la porte, dans le journal nginx | cette semaine |
| OPS-605 | ★★ `ranger.sh` : ranger un dossier, et pouvoir le relancer sans dégât | cette semaine |
| OPS-606 | ★★★ `sante.sh` : le gros script, un bilan de santé de la VM | cette semaine |

**Tu dis** : « OPS-601 se fait avec `less`, `-h` et un essai : ne devinez pas, lancez. OPS-602, c'est le `salut.sh` de tout à l'heure, à votre façon. Les quatre autres pour dimanche : chacun est un vrai script qu'on trouve en entreprise. Le vérificateur lance vos scripts sur ses propres fichiers, pas seulement sur les vôtres : ne trichez pas sur le fichier d'exemple. »

Pendant qu'ils travaillent, passe voir les erreurs classiques : des espaces autour du `=`, une variable sans guillemets, `$1` au lieu de `"$@"`, l'usage sur la sortie normale au lieu de `>&2`, le script oublié sans `chmod +x`.

---

# Heure 2 · Cours 5 · Docker : les bases d'une image de production (1:00 → 2:00)

## 1:00 · Conteneur ou VM (8 min) · diapos 15 et 16

**Le but** : savoir dire ce qu'est un conteneur, et ce qu'il partage avec l'hôte.

**Tu dis** :
- « Votre VM chez OVH ou Contabo est une **machine virtuelle** : un ordinateur entier simulé, avec **son noyau**, son système, ses disques. Elle démarre en une minute et pèse des gigaoctets. »
- « Un **conteneur** n'est pas une machine. C'est un **processus** de l'hôte, qu'on enferme : il ne voit que ses fichiers, ses processus et son réseau (ce sont les *namespaces*), et on limite sa mémoire et son CPU (les *cgroups*). Il **partage le noyau** de l'hôte. Il démarre en une fraction de seconde et pèse des mégaoctets. »
- « Une **image**, c'est le modèle : des fichiers et une configuration, en lecture seule. Un **conteneur**, c'est une image qui tourne. Une image, cent conteneurs possibles. »
- « Conséquence pour la sécurité : la VM est isolée par du matériel simulé, le conteneur seulement par le noyau qu'il partage. C'est pour ça qu'on ne fait pas tourner les conteneurs en root (on y vient). »

**Tu montres** [centrale] :
```bash
sudo docker run --rm alpine:3.22 cat /etc/os-release | head -2
# NAME="Alpine Linux"                  ← ses fichiers à lui : une autre distribution
# ID=alpine
uname -r; sudo docker run --rm alpine:3.22 uname -r
# 6.8.0-…-generic
# 6.8.0-…-generic                      ← le même noyau : celui de l'hôte
sudo docker run -d --name dodo alpine:3.22 sleep 300
sudo docker exec dodo ps
# PID   USER     TIME  COMMAND
#     1 root      0:00 sleep 300       ← dedans, il est le processus 1 et ne voit que lui
ps -ef | grep 'sleep 300' | grep -v grep
# root  41522  41499  0 00:02 ?  00:00:00 sleep 300     ← dehors : un processus comme un autre
sudo docker rm -f dodo
```

**Ils retiennent** : un conteneur = un processus isolé et limité, qui partage le noyau de l'hôte. Une image = le modèle en lecture seule ; un conteneur = une image qui tourne.

## 1:08 · Images et couches, le cache (10 min) · diapos 17 et 18

**Le but** : comprendre qu'une image est une pile de couches, et que l'ordre du Dockerfile décide de ce qui est reconstruit.

**Tu dis** :
- « Chaque instruction qui change des fichiers (`RUN`, `COPY`, `ADD`) ajoute une **couche** : la liste de ce qui a changé. Une image, c'est une pile de couches en lecture seule. Le conteneur pose par-dessus une couche fine où il écrit. »
- « Deux images construites sur `python:3.12` partagent ses couches : elles ne sont qu'une fois sur le disque. »
- « Le **cache** : Docker réutilise une couche si son instruction et ses fichiers n'ont pas changé. Mais dès qu'une couche change, **toutes celles qui suivent** sont refaites. Donc on met en haut ce qui change rarement (les dépendances), et en bas ce qui change souvent (le code). »

**Tu montres** [centrale] :
```bash
cd ~/tp07/api
ls                                     # app.py  Dockerfile.naif  requirements.txt
cat Dockerfile.naif                    # FROM python:3.12, COPY . ., RUN pip install, CMD gunicorn
sudo docker build -f Dockerfile.naif -t mboa-api:naif .
sudo docker image ls mboa-api
# IMAGE           ID             DISK USAGE   CONTENT SIZE
# mboa-api:naif   …              environ 1,1 Go    environ 400 Mo
sudo docker history mboa-api:naif | head -6        # une ligne par couche, avec sa taille
echo "# une modification" >> app.py
sudo docker build -f Dockerfile.naif -t mboa-api:naif .
# … RUN pip install -r requirements.txt     ← relancé ! COPY . . était avant : le code a changé, tout ce qui suit est refait
```

« Le remède : copier `requirements.txt` seul, installer, et **ensuite** copier le code. Une modification du code ne refait plus que la dernière couche. C'est ce que fait le Dockerfile de production. » Puis remets `app.py` comme avant : `sed -i '$ d' app.py` (efface la dernière ligne).

**Ils retiennent** : une image = des couches ; une couche qui change refait toutes celles d'après ; les dépendances avant le code.

## 1:18 · Le Dockerfile multi-étapes, l'utilisateur non root (12 min) · diapos 19 à 21

**Le but** : savoir pourquoi et comment on sépare la construction de l'image finale, et ne plus tourner en root.

**Tu dis** :
- « L'image naïve contient tout : le compilateur, les en-têtes, pip, des centaines de paquets dont l'API n'a pas besoin pour tourner. Chaque paquet en trop, ce sont des mégaoctets à télécharger à chaque déploiement, et des failles possibles. »
- « Le **multi-étapes** : une première image construit (`AS construction`), une deuxième, petite, reçoit **seulement le résultat** avec `COPY --from=construction`. La première ne part jamais en production. »
- « Pour Python, le résultat, c'est un environnement virtuel, `/opt/venv`. En Go ou en Java, ce serait un binaire ou un `.jar`. Le principe est le même. »
- « Par défaut, un conteneur tourne en **root**, et c'est le même root que celui de l'hôte. Si quelqu'un s'échappe du conteneur, il est root sur votre serveur. La ligne `USER` règle ça. »

Montre la diapo 20, puis écris le fichier `Dockerfile` devant eux (dans `~/tp07/api`) :
```dockerfile
# Étape 1 : la construction. L'image complète, avec ses compilateurs. Elle ne part pas en production.
FROM python:3.12 AS construction
RUN python3 -m venv /opt/venv
ENV PATH=/opt/venv/bin:$PATH
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Étape 2 : l'image de production. Python seul, l'environnement construit, le code, un utilisateur.
FROM python:3.12-slim
RUN groupadd --system --gid 10001 mboa \
    && useradd --system --uid 10001 --gid mboa --no-create-home --shell /usr/sbin/nologin mboa \
    && install -d -o mboa -g mboa /donnees
COPY --from=construction /opt/venv /opt/venv
WORKDIR /app
COPY app.py .
ENV PATH=/opt/venv/bin:$PATH PYTHONUNBUFFERED=1 MBOA_DONNEES=/donnees
USER mboa
EXPOSE 8000
HEALTHCHECK --interval=30s --timeout=3s --start-period=10s --retries=3 \
    CMD ["python3", "-c", "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8000/sante', timeout=2)"]
CMD ["gunicorn", "--bind", "0.0.0.0:8000", "--workers", "2", "app:app"]
```
Et un fichier `.dockerignore`, pour ne pas envoyer n'importe quoi à Docker :
```text
donnees/
__pycache__/
*.pyc
.git
```
```bash
sudo docker build -t mboa-api:1.0 .
sudo docker image ls mboa-api
# IMAGE           ID             DISK USAGE   CONTENT SIZE
# mboa-api:1.0    …              environ 150 Mo    environ 50 Mo      ← environ 7 fois plus légère
# mboa-api:naif   …              environ 1,1 Go    environ 400 Mo
sudo docker run --rm mboa-api:naif id
# uid=0(root) gid=0(root) groups=0(root)
sudo docker run --rm mboa-api:1.0 id
# uid=10001(mboa) gid=10001(mboa) groups=10001(mboa)
```

Puis le danger du groupe `docker` :
```bash
sudo docker run --rm -v /:/hote alpine:3.22 wc -l /hote/etc/shadow
# 34 /hote/etc/shadow                  ← le fichier des mots de passe de l'HÔTE, que seul root peut lire
```
**Tu dis** : « Qui peut lancer `docker` peut monter le disque de l'hôte et le lire, ou l'écrire. Être dans le groupe `docker`, c'est être root. Sur un serveur, on garde `sudo docker`, et on n'ajoute personne au groupe à la légère. »

**Ils retiennent** : `AS construction` puis `COPY --from=construction` ; la petite image (`-slim`) pour la production ; `USER` avec un utilisateur créé pour l'application ; le groupe `docker` = root.

## 1:30 · Publier un port sans trouer le pare-feu (7 min) · diapos 22 et 23

**Le but** : savoir que `-p 8088:80` ouvre le port au monde entier, **même avec ufw**, et savoir l'éviter.

**Tu montres** [centrale] :
```bash
sudo ufw status                        # actif : 22, 80, 443. Le 8088 n'y est pas
sudo docker run -d --name piege -p 8088:80 nginx:alpine
sudo docker port piege
# 80/tcp -> 0.0.0.0:8088               ← toutes les adresses
# 80/tcp -> [::]:8088
```
[PowerShell] :
```powershell
curl.exe -sI http://centrale.formationdevops.xyz:8088 | Select-Object -First 1
# HTTP/1.1 200 OK                      ← le pare-feu dit non, et pourtant ça passe
```

**Tu dis** : « Docker écrit ses propres règles dans le noyau, dans la table `nat`. Le paquet est redirigé vers le conteneur **avant** d'arriver aux règles d'ufw : ufw ne le voit jamais. La documentation de Docker le dit en toutes lettres : les ports publiés contournent ufw. Vous croyez être protégé, et votre base de données est ouverte au monde. C'est une des fuites de données les plus fréquentes. »

La correction : on publie seulement sur la machine (`127.0.0.1`), et nginx fait la porte d'entrée, comme au TP 5. Et on le met par défaut, pour ne pas compter sur sa mémoire :
```bash
sudo docker rm -f piege
sudo tee /etc/docker/daemon.json << 'EOF'
{
  "ip": "127.0.0.1",
  "default-network-opts": {
    "bridge": { "com.docker.network.bridge.host_binding_ipv4": "127.0.0.1" }
  }
}
EOF
sudo systemctl restart docker
sudo docker run -d --name piege -p 8088:80 nginx:alpine
sudo docker port piege
# 80/tcp -> 127.0.0.1:8088             ← la machine seule
sudo docker rm -f piege
```
[PowerShell] : la même commande `curl.exe` ne répond plus.

**Ils retiennent** : un port publié contourne ufw. On publie sur `127.0.0.1` (`-p 127.0.0.1:8081:8000`), et `daemon.json` le met par défaut (`ip` pour le réseau par défaut, `default-network-opts` pour les réseaux qu'on crée).

## 1:37 · Volumes et réseaux (7 min) · diapo 24

**Le but** : garder les données quand le conteneur disparaît, et faire parler deux conteneurs par leur nom.

**Tu dis** : « Un conteneur est **jetable** : on le supprime et on en recrée un à chaque nouvelle version. Tout ce qu'il a écrit dans sa couche disparaît avec lui. Les données vont donc dans un **volume** : un dossier géré par Docker, qui survit aux conteneurs. »

```bash
sudo docker volume create mboa-donnees
sudo docker run -d --name mboa-api --restart unless-stopped \
    -v mboa-donnees:/donnees -p 127.0.0.1:8081:8000 mboa-api:1.0
curl -s -X POST -H 'Content-Type: application/json' -d '{"nom": "savon", "prix": 450}' http://127.0.0.1:8081/produits
# {"id":1,"nom":"savon","prix":450}
sudo docker rm -f mboa-api                         # le conteneur disparaît…
sudo docker run -d --name mboa-api --restart unless-stopped \
    -v mboa-donnees:/donnees -p 127.0.0.1:8081:8000 mboa-api:1.0
curl -s http://127.0.0.1:8081/produits
# [{"id":1,"nom":"savon","prix":450}]              ← … le savon est toujours là
```

**Tu dis** : « Sur un réseau que vous créez, Docker donne un DNS : chaque conteneur joint les autres **par leur nom**. Pas d'adresse IP à retenir, elle change à chaque redémarrage. »

```bash
sudo docker network create mboa
sudo docker network connect mboa mboa-api
sudo docker run --rm --network mboa alpine:3.22 wget -qO- http://mboa-api:8000/sante
# {"etat":"ok"}                                    ← joint par son nom, sans port publié
```

**Ils retiennent** : les données dans un volume, jamais dans le conteneur ; un réseau créé par vous, et les conteneurs se trouvent par leur nom.

## 1:44 · Healthchecks (5 min) · diapo 25

**Le but** : savoir qu'un conteneur « Up » n'est pas forcément un service qui marche.

**Tu dis** : « Docker sait que le processus tourne. Il ne sait pas s'il répond. Le `HEALTHCHECK` du Dockerfile pose la question toutes les 30 secondes ; trois échecs de suite, et le conteneur est `unhealthy`. Attention : Docker seul **ne redémarre pas** un conteneur malade. Il le signale ; ce sont Compose, Swarm ou Kubernetes qui agissent. »

```bash
sudo docker ps --format '{{.Names}}  {{.Status}}'
# mboa-api  Up 2 minutes (healthy)
sudo docker inspect --format '{{.State.Health.Status}}' mboa-api
# healthy
sudo docker exec -u 0 mboa-api chmod 000 /donnees  # on casse : l'API ne peut plus ouvrir sa base
sleep 100; sudo docker ps --format '{{.Names}}  {{.Status}}'
# mboa-api  Up 4 minutes (unhealthy)               ← il tourne, mais il est malade
sudo docker exec -u 0 mboa-api chmod 755 /donnees  # on répare : healthy au prochain test
```

« Notre healthcheck utilise Python, pas `curl` : l'image `-slim` n'a pas `curl`, et on ne l'ajoute pas pour si peu. »

**Ils retiennent** : `HEALTHCHECK` dit si le service répond ; `docker ps` l'affiche ; Docker seul ne répare rien.

## 1:49 · Exercices : le TP 7 (8 min) · diapo 26

**Tu montres** : `less /srv/mboamarket/tickets/tp07.md`, puis `sudo labo-verifier tp07`.

| Ticket | | Pour quand ? |
|---|---|---|
| OPS-701 | ★ ① Docker sur ta VM durcie, pare-feu toujours actif | **dimanche**, à commencer en classe |
| OPS-702 | ★★ ② Le Dockerfile multi-étapes de l'API, une image au moins deux fois plus légère | **dimanche** |
| OPS-703 | ★★ L'API ne tourne pas en root | cette semaine |
| OPS-704 | ★★ Un healthcheck qui dit la vérité | cette semaine |
| OPS-705 | ★★ Les données survivent au conteneur | cette semaine |
| OPS-706 | ★★ Le pare-feu protège aussi les conteneurs | cette semaine |

**Tu dis** : « ① et ② pour dimanche. Commencez ① maintenant : les commandes sont sur la diapo, c'est la méthode officielle de Docker. Gardez une deuxième session ouverte, comme toujours quand on touche au réseau de son serveur. Et pas de `-p 8081:8000` tout court : vous savez maintenant pourquoi. »

## 1:57 · À retenir, la suite (3 min) · diapos 27 et 28

- **Shell** : lire un script, c'est en-tête, `set`, variables, fonctions, programme. Guillemets partout, 0 = réussi, `trap` pour nettoyer, ShellCheck avant de pousser.
- **Docker** : un conteneur est un processus isolé qui partage le noyau ; une image, des couches ; multi-étapes pour une petite image ; `USER` pour ne pas être root ; un volume pour les données ; un réseau pour se parler par son nom ; `HEALTHCHECK` pour savoir si ça répond ; et **127.0.0.1** pour publier un port.
- **Pour dimanche** : ① et ② (TP 7). Le TP 6 pour ceux qui veulent rattraper le shell : les quatre derniers tickets sont les vrais scripts d'un DevOps junior.
- **La suite** : Docker Compose, pour décrire plusieurs conteneurs dans un fichier, et une image publiée dans un registre par la CI.

---

# Si ça casse

| Ce qui arrive | Quoi faire |
|---|---|
| `permission denied while trying to connect to the Docker daemon socket` | `sudo docker …` (on ne s'ajoute pas au groupe `docker` : c'est root) |
| `toomanyrequests: You have reached your pull rate limit` | Docker Hub limite les téléchargements anonymes par adresse IP. `sudo docker login` avec un compte gratuit, ou attendre une heure |
| `docker build` : `pip install` dit `Temporary failure in name resolution` | le conteneur de construction n'a pas de réseau. `sudo systemctl restart docker` remet les règles réseau de Docker, puis réessaie |
| L'API ne démarre pas : `sudo docker logs mboa-api` | `unable to open database file` : le volume a été rempli par l'image naïve (root). Rends-le à `mboa` sans rien perdre : `sudo docker run --rm -v mboa-donnees:/donnees alpine:3.22 chown -R 10001:10001 /donnees` |
| `unhealthy` alors que l'API répond | lis le journal du test : `sudo docker inspect --format '{{json .State.Health.Log}}' mboa-api` |
| Un élève a lancé `-p 8081:8000` | `sudo docker rm -f mboa-api`, puis relancer avec `-p 127.0.0.1:8081:8000` ; et `daemon.json` (OPS-706) |
| `labo-verifier tp06` : un script « ne s'exécute pas » | `chmod +x ~/tp06/le-script.sh`, et une première ligne `#!/usr/bin/env bash` |
| Trop long | coupe les tests de la diapo 8 (ils sont dans le support) et le réseau `mboa` de 1:37 ; garde le piège du pare-feu |
