# Déroulé de la séance · Le métier DevOps et Linux : terminal, fichiers, utilisateurs et droits

> **Le déroulé de la séance**, tel que le formateur l'a suivi pendant le cours enregistré : ce qu'il dit,
> ce qu'il tape, et ce qui s'affiche. Pendant la formation, `centrale` était la machine du formateur, et
> chaque élève avait `prénom.formationdevops.xyz` ; chez toi, c'est **ta** machine de labo et **ton** domaine.
> Les commandes `bash tp.sh …` du formateur deviennent `sudo ./labo.sh …` ([DEMARRER.md](../../../../DEMARRER.md)).

**Le fil rouge.** Mboa Market, une boutique en ligne fictive de Douala et Montréal. Ce soir, tes élèves arrivent dans son équipe DevOps. Ta machine `centrale` joue le serveur de pré-production : le TP y est installé comme chez eux.

**Comment lire cette fiche**
- **Dis** : la phrase à dire avant de taper.
- Dans chaque bloc de code, les lignes `#` au-dessus d'une commande expliquent chacun de ses morceaux : la commande, chaque option, chaque symbole. Lis-les à voix haute, puis tape la commande, qui est la seule ligne sans `#`. Si tu copies-colles le bloc entier, les lignes `#` sont ignorées par le terminal.
- **Ils voient** : la sortie à faire remarquer.
- **À vous** : une minute où les élèves tapent la même chose sur leur VM.

Tu es `root` sur la centrale, mais garde les `sudo` : ce sont les commandes que tes élèves taperont avec leur compte.

---

## 0. Avant le cours (5 minutes)

```bash
# ssh            Secure SHell : ouvrir un terminal sur une machine à distance, de façon chiffrée
# labo-centrale  le raccourci vers ta machine, rangé dans ~/.ssh/config
ssh labo-centrale

# ls (list)          afficher le contenu d'un dossier
# /srv/mboamarket    le dossier de l'application : s'il existe, le TP est installé
#                    (sinon, depuis ton PC : bash tp.sh installer tp01 centrale)
ls /srv/mboamarket

# id     afficher l'identité d'un compte : son numéro (UID), son groupe, ses groupes
# ;      enchaîner deux commandes sur la même ligne, l'une après l'autre
id jules ; id mboa

# clear  effacer l'écran du terminal
clear
```

Agrandis la police du terminal (Ctrl + +). Partage l'écran du terminal, et garde cette fiche ouverte à côté.

---

## 1. Se repérer sur un serveur (diapo 10, vers 0:35)

**Dis :** « Un serveur n'a ni écran ni souris. Avant de toucher à quoi que ce soit, on se repère : qui je suis, sur quelle machine, avec quel système. »

```bash
# whoami   « who am I ? » : le nom du compte avec lequel je suis connecté
whoami

# hostname   le nom de la machine
hostname

# cat              (concatenate) afficher le contenu d'un fichier
# /etc/os-release  la carte d'identité du système : son nom et sa version
# |                le « pipe » : envoyer ce résultat à la commande suivante, au lieu de l'afficher
# head -3          garder seulement les 3 premières lignes (-3 est la forme courte de -n 3)
cat /etc/os-release | head -3

# uptime   depuis combien de temps la machine tourne, et sa charge (load average)
uptime
```

**Ils voient :** `root`, `centrale`, `Ubuntu 24.04`, puis depuis combien de temps la machine tourne.

**Dis :** « Ici je suis root parce que c'est ma machine d'administration. Vous, vous êtes connectés avec votre prénom, et vous passez par sudo. C'est la bonne pratique, on y revient tout à l'heure. »

**À vous :** `whoami` et `hostname` sur votre VM. Votre machine porte votre prénom.

---

## 2. L'arborescence : la visite guidée (diapo 11)

**Dis :** « Sous Linux, il n'y a pas de C: ni de D:. Tout part d'une seule racine, `/`. »

```bash
# ls   lister
# /    la racine : le dossier qui contient tous les autres
ls /
```

**Ils voient :** `bin boot dev etc home lib … root run srv tmp usr var`.

### /etc : la configuration

**Dis :** « Quand on te dit "change la configuration de SSH" ou "de Nginx", tu vas dans `/etc`. C'est du texte : on le lit, on le versionne. »

```bash
# ls /etc   lister le dossier de la configuration
# |         envoyer la liste à la commande suivante
# head      garder les 10 premières lignes (10, c'est le nombre par défaut)
ls /etc | head

# cat /etc/hostname   afficher le fichier qui contient le nom de la machine
cat /etc/hostname

# ls /etc/ssh/   la configuration de SSH : sshd_config pour le serveur, ssh_config pour le client
ls /etc/ssh/
```

**Ils voient :** `sshd_config`, le fichier de configuration du serveur SSH.

### /var/log : les journaux

**Dis :** « Quand quelque chose ne va pas, c'est le premier endroit où on regarde. »

```bash
# /var/log   « var » pour variable : ce qui change tout le temps ; « log » : les journaux
ls /var/log

# /var/log/mboamarket/   les journaux de notre application
ls /var/log/mboamarket/
```

**Ils voient :** `app.log` (le journal de l'application) et `deploy.log` (le journal des déploiements).

### /home, /srv, /usr/bin, /tmp, /root

```bash
# /home   un dossier par personne : le « home » de chaque utilisateur
ls /home

# /srv   (serve) les données des applications que la machine sert
ls /srv

# /srv/mboamarket   notre application : app (le code), config, uploads (les photos), les tickets
ls /srv/mboamarket

# which   dire où se trouve le programme d'une commande : une commande est un fichier
which ls

# ls /usr/bin   lister le dossier des programmes
# |             envoyer cette liste à la commande suivante
# wc            (word count) compter les mots, les lignes, les caractères
# -l            (lines) seulement le nombre de lignes : ici, le nombre de programmes
ls /usr/bin | wc -l

# ls -l   (long) le format détaillé : droits, propriétaire, groupe, taille, date
# -d      (directory) afficher le dossier lui-même, et non ce qu'il contient
# /tmp    le dossier temporaire, ouvert à tous (le « t » à la fin des droits : on en reparle)
ls -ld /tmp

# sudo    (superuser do) lancer la commande en tant que root, l'administrateur
# /root   le home de root, réservé à root : sans sudo, un utilisateur normal est refusé
sudo ls /root
```

**Dis :** « Retenez cinq adresses : `/etc` pour la configuration, `/var/log` pour les journaux, `/home` pour les personnes, `/srv` pour les applications, `/usr/bin` pour les programmes. »

**À vous :** trouvez le chemin complet du fichier de configuration du serveur SSH et écrivez-le dans le chat. Réponse : `/etc/ssh/sshd_config`.

---

## 3. Les commandes du quotidien (diapos 12 et 13, vers 0:50)

**Dis :** « Premier jour chez Mboa Market : vous vous faites un coin pour vos notes. »

```bash
# cd   (change directory) aller dans un dossier
# ~    ton home : /root pour root, /home/<prénom> pour vous
cd ~

# pwd   (print working directory) afficher le dossier où je suis
pwd

# mkdir   (make directory) créer un dossier
# -p      (parents) créer aussi les dossiers parents qui manquent (ici mboa), sans erreur s'ils existent
# mboa/notes mboa/scripts   deux dossiers d'un coup
mkdir -p mboa/notes mboa/scripts

# ls mboa   vérifier : notes et scripts sont là
ls mboa

# cd mboa/notes   un chemin relatif : il part de là où je suis (sans / au début)
cd mboa/notes

# pwd   je suis maintenant dans /root/mboa/notes
pwd
```

### Écrire, lire, copier, déplacer, supprimer

```bash
# echo "…"      afficher un texte
# >             rediriger ce texte dans un fichier : le crée, ou l'ÉCRASE s'il existe
# journal.txt   le fichier
echo "Jour 1 : je découvre le serveur de Mboa Market" > journal.txt

# >>   rediriger en AJOUTANT à la fin du fichier, sans effacer ce qu'il contient
echo "Commande du jour : ls -la" >> journal.txt

# cat journal.txt   afficher le fichier : les deux lignes y sont
cat journal.txt

# ls -l   le format détaillé
# -a      (all) montrer aussi les fichiers cachés, ceux qui commencent par un point,
#         dont « . » (le dossier où je suis) et « .. » (le dossier parent)
ls -la
```

**Dis :** « Un seul `>` écrase le fichier, deux `>>` ajoutent à la fin. Avec un seul `>` sur le mauvais fichier, on perd une configuration. »

```bash
# cp   (copy) copier : cp <source> <destination>
cp journal.txt journal-sauvegarde.txt

# mv   (move) déplacer, ou renommer : mv <source> <destination>
# ../scripts/   .. = le dossier parent, donc ~/mboa/scripts
mv journal-sauvegarde.txt ../scripts/

# ls ../scripts   la copie est arrivée
ls ../scripts

# rm   (remove) supprimer un fichier : sans corbeille, sans confirmation
rm ../scripts/journal-sauvegarde.txt

# ls ../scripts   le dossier est vide
ls ../scripts

# cd ..   remonter d'un niveau, dans le dossier parent
cd ..

# cd -   revenir au dossier où j'étais juste avant
cd -
```

**Dis :** « `rm` n'a pas de corbeille. Ce qui est supprimé est perdu. »

### Lire un journal comme un pro

```bash
# wc -l    compter les lignes (lines)
# /var/log/mboamarket/app.log   le journal de l'application : combien de lignes ?
wc -l /var/log/mboamarket/app.log

# head -n 3   (head = la tête) afficher le début du fichier ; -n 3 : 3 lignes
head -n 3 /var/log/mboamarket/app.log

# tail -n 5   (tail = la queue) afficher la fin du fichier, donc le plus récent ; -n 5 : 5 lignes
tail -n 5 /var/log/mboamarket/app.log

# less   lire un fichier page par page :
#        flèches ou espace pour avancer, /ERROR pour chercher « ERROR », n pour l'endroit suivant, q pour quitter
less /var/log/mboamarket/app.log
```

**Ils voient :** `32` lignes. La fin du journal contient déjà des `ERROR`.

### Chercher, mesurer

```bash
# find              chercher des fichiers dans un dossier et tous ses sous-dossiers
# /srv/mboamarket   où chercher
# -name "*.py"      par nom : * veut dire « n'importe quoi », donc tout ce qui finit par .py
#                   (les guillemets empêchent le shell de remplacer * lui-même)
find /srv/mboamarket -name "*.py"

# du   (disk usage) la place que prend un dossier
# -s   (summarize) un seul total, au lieu du détail de chaque sous-dossier
# -h   (human) en Ko, Mo ou Go, lisible par un humain
du -sh /srv/mboamarket

# df   (disk free) la place libre sur les disques
# -h   (human) en Go
# /    seulement le disque qui contient la racine
df -h /

# history   les commandes que j'ai tapées
# |         envoyer la liste à la commande suivante
# tail -5   garder les 5 dernières
history | tail -5
```

**Dis :** « `df -h`, c'est ce qu'on tape quand l'alerte "disque à 90 %" arrive. »

**À vous :** créez `~/mboa/notes/journal.txt` avec deux lignes, puis affichez-le avec `cat`.

---

## 4. Cas concret : les photos ne s'envoient plus (diapo 14, vers 0:58)

**Dis :** « 9 h 15. Le support appelle : les clients ne peuvent plus joindre une photo à leur commande. La règle : on ne touche à rien avant d'avoir lu le journal. On travaille avec des faits. »

```bash
# tail -n 20   les 20 dernières lignes du journal : ce qui vient de se passer
tail -n 20 /var/log/mboamarket/app.log
```

**Dis :** « Combien d'erreurs ? »

```bash
# grep    chercher les lignes qui contiennent un mot
# -c      (count) compter les lignes trouvées au lieu de les afficher
# ERROR   le mot cherché (grep fait la différence entre majuscules et minuscules)
grep -c ERROR /var/log/mboamarket/app.log
```

**Ils voient :** `8`.

**Dis :** « Lesquelles ? »

```bash
# grep ERROR   afficher les lignes qui contiennent ERROR
# |            les envoyer à la commande suivante
# head -4      garder les 4 premières
grep ERROR /var/log/mboamarket/app.log | head -4

# "Permission denied"   les guillemets sont obligatoires : il y a un espace dans ce qu'on cherche
grep "Permission denied" /var/log/mboamarket/app.log
```

**Ils voient :** quatre lignes `PermissionError: [Errno 13] Permission denied: '/srv/mboamarket/uploads/commande-1042-photo.jpg'`, puis 1043, 1044 et 1045.

**Dis :** « Quelles commandes sont touchées ? C'est la question du service client. »

```bash
# grep -o              (only matching) n'afficher que le morceau trouvé, pas toute la ligne
# "commande-[0-9]*"    « commande- » suivi de chiffres : [0-9] = un chiffre, * = autant qu'il y en a
# |                    envoyer les morceaux trouvés à la commande suivante
# sort                 trier
# -u                   (unique) enlever les doublons
grep -o "commande-[0-9]*" /var/log/mboamarket/app.log | sort -u
```

**Ils voient :** `commande-1042` à `commande-1045`. Quatre clients touchés, depuis 09:09:58.

**Dis :** « L'application n'a pas le droit d'écrire. Qui est l'application, et à qui appartient le dossier ? »

```bash
# grep mboa /etc/passwd   la ligne du compte mboa dans la liste des comptes
grep mboa /etc/passwd

# ls -l   détaillé
# -d      le dossier lui-même, pas son contenu
ls -ld /srv/mboamarket/uploads
```

**Ils voient :**
- l'application tourne sous `mboa`, avec un shell `/usr/sbin/nologin` ;
- le dossier est `drwxr-xr-x root root`.

**Dis :** « Le dossier appartient à root. mboa n'est ni root, ni dans le groupe root : pour ce dossier, c'est un "autre", et les autres n'ont que `r-x`, pas d'écriture. On a la cause. La correction, c'est votre ticket OPS-105, et pas avec un `chmod 777`. »

**À vous :** `grep -c ERROR /var/log/mboamarket/app.log` sur votre VM. Vous devez trouver 8.

---

## 5. Qui est qui (diapo 16, vers 1:05)

```bash
# id   mon identité : uid (mon numéro), gid (mon groupe principal), groups (tous mes groupes)
id

# id jules   l'identité du stagiaire
id jules

# grep jules /etc/passwd   la ligne de jules dans /etc/passwd, la liste des comptes
grep jules /etc/passwd
```

**Ils voient :** `jules:x:1001:1001:Jules, stagiaire:/home/jules:/bin/bash`. Les numéros changent d'une machine à l'autre.

**Dis :** « Une ligne de `/etc/passwd`, ce sont sept champs séparés par `:` : le nom, `x` (le mot de passe est ailleurs, dans `/etc/shadow`), l'UID, le GID, la description, le home et le shell. »

```bash
# grep mboa /etc/passwd   le compte de l'application : son shell est /usr/sbin/nologin
grep mboa /etc/passwd

# su       (switch user) devenir un autre utilisateur
# -        avec son environnement, comme s'il se connectait vraiment
# mboa     le compte de l'application
su - mboa
```

**Ils voient :** `This account is currently not available.`

**Dis :** « mboa est un compte de service : il fait tourner l'application, mais personne ne peut s'y connecter. C'est voulu. »

```bash
# getent      (get entries) lire les listes du système : comptes, groupes…
# group sudo  la ligne du groupe sudo : ses membres ont le droit d'être administrateurs
getent group sudo
```

---

## 6. Onboarding et offboarding (diapo 17)

**Dis :** « Lundi, deux développeurs arrivent : Amina et Koffi. Un compte par personne, jamais de compte partagé. »

```bash
# groupadd equipe   créer le groupe « equipe »
sudo groupadd equipe

# useradd      créer un compte
# -m           (make home) créer son dossier personnel /home/amina
# -s /bin/bash (shell) son interpréteur de commandes
# -G equipe    (groups) ses groupes en plus du sien ; son groupe principal porte son nom
# amina        le nom du compte
sudo useradd -m -s /bin/bash -G equipe amina

# id amina   vérifier : ses groupes sont amina et equipe
id amina

# ls -ld /home/amina   son dossier existe, et lui appartient
ls -ld /home/amina

# getent group equipe   la ligne du groupe : amina en est membre
getent group equipe
```

**Ils voient :** `groups=…(amina),…(equipe)` et `equipe:x:…:amina`.

### Le piège du -a, en vrai

```bash
# -G equipe,adm   deux groupes, séparés par une virgule, sans espace
#                 (adm : le groupe qui peut lire les journaux du système)
sudo useradd -m -s /bin/bash -G equipe,adm koffi

# id koffi   ses groupes : koffi, adm, equipe
id koffi

# usermod   (user modify) modifier un compte
# -G adm    sa liste de groupes DEVIENT « adm » : elle remplace l'ancienne
sudo usermod -G adm koffi

# id koffi   equipe a disparu !
id koffi

# -a    (append) AJOUTER à la liste au lieu de la remplacer ; toujours avec -G
sudo usermod -aG equipe koffi

# id koffi   equipe est revenu
id koffi
```

**Dis :** « Sans `-a`, `usermod -G` remplace tous les groupes. En production, c'est quelqu'un qui perd ses accès un lundi matin. »

### Le départ

**Dis :** « Koffi quitte l'entreprise. On coupe l'accès tout de suite, mais on garde ses fichiers pour l'équipe. »

```bash
# usermod -L   (lock) verrouiller son mot de passe
# -e 1         (expire) date d'expiration du compte : le jour 1 (2 janvier 1970), donc déjà expiré.
#              Un compte expiré ne peut plus se connecter, même avec une clé SSH.
sudo usermod -L -e 1 koffi

# chage      (change age) les dates du compte : mot de passe, expiration
# -l         (list) les afficher
# | head -4  garder les 4 premières lignes
sudo chage -l koffi | head -4

# ls -ld /home/koffi   ses fichiers sont toujours là
ls -ld /home/koffi
```

**Ils voient :** `Account expires : Jan 02, 1970`. Le compte est expiré depuis toujours.

---

## 7. Lire les droits (diapo 18, vers 1:25)

**Dis :** « Chaque fichier a un propriétaire, un groupe, et trois paquets de droits : pour le propriétaire, pour le groupe, pour les autres. »

```bash
# ls -l /etc/passwd   la liste des comptes : -rw-r--r-- root root
ls -l /etc/passwd

# ls -l /etc/shadow   les mots de passe chiffrés : -rw-r----- root shadow
ls -l /etc/shadow
```

**Ils voient :**
- `-rw-r--r-- root root` : tout le monde lit `passwd`, il n'y a pas de secret dedans ;
- `-rw-r----- root shadow` : `shadow` contient les mots de passe chiffrés, donc personne d'autre ne le lit.

**Dis :** « Et chez Mboa Market ? »

```bash
# ls -l .env   le fichier des secrets de l'application
ls -l /srv/mboamarket/config/.env

# sudo -u jules   lancer la commande EN TANT QUE jules : on teste ce que lui peut faire
# cat .env        essayer de lire le fichier
sudo -u jules cat /srv/mboamarket/config/.env
```

**Ils voient :** `-rw-rw-rw-`, puis **le stagiaire qui lit le mot de passe de la base de données**.

**Dis :** « Le stagiaire peut lire le mot de passe de la base, et même modifier le fichier. En entreprise, c'est un incident de sécurité, et le secret est considéré comme compromis. C'est le ticket OPS-104. »

```bash
# stat   toutes les informations d'un fichier
# -c     (format) choisir quoi afficher :
#        %a les droits en chiffres, %A en lettres, %U le propriétaire, %G le groupe, %n le nom
stat -c '%a %A %U:%G %n' /srv/mboamarket/config/.env
```

**Ils voient :** `666 -rw-rw-rw- root:root`, les droits en chiffres et en lettres.

---

## 8. Les droits en chiffres, chmod et chown (diapos 19 et 20)

**Dis :** « r vaut 4, w vaut 2, x vaut 1. On additionne : rw- = 6, r-- = 4, --- = 0. Donc 640. »

```bash
# mkdir -p /srv/demo   un dossier pour la démo (-p : pas d'erreur s'il existe déjà)
sudo mkdir -p /srv/demo

# touch   créer un fichier vide (ou mettre à jour sa date s'il existe)
sudo touch /srv/demo/rapport.txt

# ls -l   il est en -rw-r--r-- root root, soit 644
ls -l /srv/demo/rapport.txt

# chmod   (change mode) changer les droits
# 640     6 = rw- pour le propriétaire, 4 = r-- pour le groupe, 0 = --- pour les autres
sudo chmod 640 /srv/demo/rapport.txt

# chown         (change owner) changer le propriétaire et le groupe
# root:equipe   propriétaire:groupe
sudo chown root:equipe /srv/demo/rapport.txt

# ls -l   maintenant : -rw-r----- root equipe
ls -l /srv/demo/rapport.txt
```

**Dis :** « Preuve par l'essai. Un ingénieur ne dit pas "normalement ça marche", il le montre. »

```bash
# sudo -u amina cat   amina (du groupe equipe) essaie de lire
# &&                  la commande suivante ne s'exécute que si la première a réussi
# echo "…"            afficher le message de réussite
sudo -u amina cat /srv/demo/rapport.txt && echo "amina : lecture OK"

# sudo -u jules cat   jules (hors du groupe) essaie : Permission denied
sudo -u jules cat /srv/demo/rapport.txt
```

**Dis :** « On peut aussi écrire les droits en lettres. »

```bash
# chmod o+r   o (others, les autres) + r : AJOUTER la lecture aux autres
# ;           puis
# stat -c '%a %A'   afficher les droits en chiffres et en lettres : 644
sudo chmod o+r /srv/demo/rapport.txt ; stat -c '%a %A' /srv/demo/rapport.txt

# chmod u=rw,g=r,o=   u (user, le propriétaire) = rw ; g (group) = r ; o (others) = rien
sudo chmod u=rw,g=r,o= /srv/demo/rapport.txt ; stat -c '%a %A' /srv/demo/rapport.txt
```

### Le x sur un dossier : traverser

**Dis :** « Sur un dossier, r permet de lister, w de créer et supprimer, x d'entrer. Voilà ce qui arrive quand on oublie le x. »

```bash
# mkdir /srv/demo/coffre   un dossier « coffre »
sudo mkdir /srv/demo/coffre

# echo "…"     le texte à écrire
# |            l'envoyer à la commande suivante
# sudo tee     tee écrit ce qu'il reçoit dans un fichier ; avec sudo, il écrit en root
#              (« sudo echo … > fichier » ne marche pas : c'est mon shell qui fait le >, pas root)
# > /dev/null  jeter ce que tee affiche : /dev/null est le « trou noir » du système
echo "code-porte : 4821" | sudo tee /srv/demo/coffre/code.txt > /dev/null

# chmod 744   7 = rwx pour root ; 4 = r-- pour le groupe ; 4 = r-- pour les autres (PAS de x)
sudo chmod 744 /srv/demo/coffre

# ls -ld   le dossier : drwxr--r--
ls -ld /srv/demo/coffre

# sudo -u jules ls    jules liste le dossier : il a le r, il voit le nom du fichier…
sudo -u jules ls /srv/demo/coffre

# sudo -u jules cat   …mais il ne peut pas l'ouvrir : sans x, on ne traverse pas le dossier
sudo -u jules cat /srv/demo/coffre/code.txt
```

**Dis :** « Jules voit qu'il y a un fichier, mais il ne peut pas entrer dans le dossier pour l'ouvrir. »

### Le dossier d'équipe et le setgid

**Dis :** « L'équipe veut un dossier commun. Regardez bien le groupe des fichiers. »

```bash
# mkdir   le dossier commun
sudo mkdir /srv/demo/partage

# chown root:equipe   il appartient à root et au groupe equipe
sudo chown root:equipe /srv/demo/partage

# chmod 770   7 = rwx pour root ; 7 = rwx pour equipe ; 0 = rien pour les autres
sudo chmod 770 /srv/demo/partage

# sudo -u amina touch   amina crée un fichier dans le dossier
sudo -u amina touch /srv/demo/partage/avant.txt

# ls -l   regardez la colonne du groupe
ls -l /srv/demo/partage
```

**Ils voient :** `avant.txt … amina amina`. Le fichier est au groupe **amina**, pas `equipe` : Koffi ne pourra pas le modifier.

```bash
# chmod 2770   le 2 devant, c'est le setgid : chaque fichier créé ici prendra le groupe du dossier
sudo chmod 2770 /srv/demo/partage

# amina crée un deuxième fichier
sudo -u amina touch /srv/demo/partage/apres.txt

# ls -l    comparez avant.txt et apres.txt
ls -l /srv/demo/partage

# ls -ld   le dossier : drwxrws--- (le « s » à la place du x du groupe, c'est le setgid)
ls -ld /srv/demo/partage
```

**Ils voient :**
- `apres.txt … amina equipe` : avec le setgid, le fichier prend le groupe du dossier ;
- le `s` dans `drwxrws---`.

```bash
# sudo -u jules touch   jules essaie de créer un fichier : Permission denied, le stagiaire reste dehors
sudo -u jules touch /srv/demo/partage/jules.txt
```

### umask : les droits par défaut

```bash
# umask   le « masque » : les droits retirés à chaque nouveau fichier (0022 : on retire w au groupe et aux autres)
umask

# touch   un nouveau fichier
# ;       puis
# ls -l   ses droits : -rw-r--r--, soit 666 - 022 = 644
touch ~/mboa/notes/nouveau.txt ; ls -l ~/mboa/notes/nouveau.txt
```

**Dis :** « Un nouveau fichier part de 666, moins l'umask : 644. »

---

## 9. sudo et le moindre privilège (diapo 21, vers 1:40)

**Dis :** « Pourquoi ne pas tout faire en root ? Parce qu'une erreur en root casse tout, et parce qu'on veut savoir qui a fait quoi. »

```bash
# sudo -l    (list) ce qu'on a le droit de faire avec sudo
# -U amina   pour l'utilisateur amina : « User amina is not allowed to run sudo »
sudo -l -U amina

# sudo -u jules   en tant que jules…
# sudo -n         …essayer sudo ; -n (non-interactive) : ne pas demander de mot de passe, échouer tout de suite
# true            une commande qui ne fait rien : ici, on teste juste le droit
sudo -u jules sudo -n true

# getent group sudo   qui est administrateur ?
getent group sudo
```

**Dis :** « Chaque sudo est enregistré : qui, quand, où, quelle commande. »

```bash
# journalctl    lire le journal du système (systemd)
# _COMM=sudo    seulement les messages écrits par le programme sudo
# -n 5          les 5 derniers
# --no-pager    tout afficher d'un coup, sans passer par less
sudo journalctl _COMM=sudo -n 5 --no-pager
```

**Ils voient :** des lignes `sudo: root : TTY=pts/0 ; PWD=/root ; USER=root ; COMMAND=/usr/sbin/useradd -m -s /bin/bash -G equipe amina`. Ce sont les commandes de tout à l'heure.

```bash
# ls -l /etc/sudoers.d/   les règles sudo, une par fichier
ls -l /etc/sudoers.d/

# visudo   le seul outil pour modifier la configuration de sudo sans risque
# -c       (check) vérifier la syntaxe, sans rien modifier
sudo visudo -c
```

**Dis :** « Une règle sudo peut donner une seule commande, et rien d'autre. Comment l'écrire pour Koffi et `mboa-deploy` ? C'est le défi OPS-106. »

---

## 10. Les tickets et le correcteur (diapos 24 et 25, vers 1:45)

```bash
# less   lire les tickets page par page (q pour sortir)
less /srv/mboamarket/TICKETS.md

# labo-verifier   le correcteur du TP : ✓ ou ✗ pour chaque ticket, un indice, et le score
sudo labo-verifier
```

**Dis :** « Au début, tout est rouge, et c'est normal. Relancez-le après chaque correction : il vous dit ce qui manque, sans rien faire à votre place. Dimanche, on ouvre l'atelier par vos difficultés : postez vos blocages dans le groupe. »

---

## Après le cours : remettre la centrale au propre

```bash
# userdel   (user delete) supprimer un compte
# -r        (remove) avec son dossier personnel
sudo userdel -r amina
sudo userdel -r koffi

# groupdel   supprimer le groupe
sudo groupdel equipe

# rm -r   (recursive) supprimer le dossier et tout ce qu'il contient
# -f      (force) sans rien demander
#         C'est la commande la plus dangereuse de Linux : relis le chemin deux fois avant Entrée.
sudo rm -rf /srv/demo
rm -rf ~/mboa
```
