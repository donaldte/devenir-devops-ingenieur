# Déroulé de la séance · Linux en profondeur : processus, services systemd, paquets, journaux et disques

> **Le déroulé de la séance**, tel que le formateur l'a suivi pendant le cours enregistré : ce qu'il dit,
> ce qu'il tape, et ce qui s'affiche. Pendant la formation, `centrale` était la machine du formateur, et
> chaque élève avait `prénom.formationdevops.xyz` ; chez toi, c'est **ta** machine de labo et **ton** domaine.
> Les commandes `bash tp.sh …` du formateur deviennent `sudo ./labo.sh …` ([DEMARRER.md](../../../../DEMARRER.md)).

**Le fil rouge.** Lundi matin, le serveur de pré-production de Mboa Market va mal : le site rame, l'API ne répond plus, une sauvegarde manque, un paiement a échoué, le disque se remplit. Ta machine `centrale` a le TP 2 installé comme chez eux : ces incidents tournent pour de vrai.

**Comment lire cette fiche**
- **Dis** : la phrase à dire avant de taper.
- Dans chaque bloc de code, les lignes `#` au-dessus d'une commande expliquent chacun de ses morceaux. Lis-les à voix haute, puis tape la commande, qui est la seule ligne sans `#`. Si tu copies-colles un bloc entier, les lignes `#` sont ignorées par le terminal.
- **Ils voient** : la sortie à faire remarquer.
- **À vous** : une ou deux minutes où les élèves tapent la même chose sur leur VM.

Tu es `root` sur la centrale, mais garde les `sudo` : ce sont les commandes que tes élèves taperont avec leur compte.

**Ce qu'on fait en direct, et ce qu'on laisse aux tickets.**
- En direct, on résout OPS-201 (le processus fou) : c'est l'exemple parfait, et un ticket ★.
- Pour systemd, apt, les journaux et le disque, on fait la démo sur d'autres exemples : `bonjour.service`, le paquet `tree`, des messages `cours2`, un fichier dans `/tmp`.
- On ne répare pas mboa-api, on ne filtre pas mboa-paiement et on ne touche pas à `exports/` : ce sont leurs tickets.

---

## 0. Avant le cours (30 minutes avant)

Depuis ton ordinateur, dans le dossier `labo-preparation` :

```bash
# bash tp.sh installer tp02   installe le TP 2 sur les 8 machines, la tienne comprise
#                             (le TP 1 reste en place : sudo labo-verifier tp01 le vérifie toujours)
bash tp.sh installer tp02

# bash tp.sh notes tp01       le tableau des scores du TP 1 : repère les tickets les plus ratés
bash tp.sh notes tp01
```

Puis sur ta machine :

```bash
# ssh labo-centrale   ouvrir un terminal sur ta machine
ssh labo-centrale

# uptime   la charge doit déjà être haute : mboa-miniatures tourne depuis l'installation
uptime

# clear   effacer l'écran
clear
```

Agrandis la police du terminal (Ctrl + +). Ouvre **deux** terminaux sur la centrale : un pour la démo, un pour suivre un journal en direct quand il le faut.

---

## 1. Ton TP 1 (diapo 3, vers 0:05)

**Dis :** « Le TP 1 se rend demain matin. Je ne le corrige pas ce soir, c'est l'atelier de demain. Juste les trois erreurs que je vois le plus. »

Cite les tickets les plus ratés d'après `bash tp.sh notes tp01`, puis les trois erreurs de la diapo : `usermod -G` sans `-a`, un `chmod 777` « pour tester », un journal pas poussé.

```bash
# sudo labo-verifier tp01   vérifier le TP 1 : il reste vérifiable à côté du TP 2
sudo labo-verifier tp01
```

---

## 2. Les processus (diapos 5 à 9, de 0:10 à 0:40)

### Qui tourne sur la machine

**Dis :** « Un programme, c'est un fichier. Un processus, c'est ce fichier en train de tourner : il a un numéro, un propriétaire, et un parent. »

```bash
# ps         (process status) lister les processus
# -e         tous les processus, pas seulement ceux de mon terminal
# -f         format complet : l'utilisateur (UID), le PID, le parent (PPID), la commande
# --forest   dessiner l'arbre : qui a lancé qui
# | less     lire page par page (espace pour avancer, q pour sortir)
ps -ef --forest | less

# pstree   l'arbre des processus, plus lisible
# -p       avec les PID
# | head -20   les 20 premières lignes
pstree -p | head -20
```

**Ils voient :** `systemd(1)` tout en haut, puis `sshd`, puis ton `bash`, puis la commande que tu viens de taper.

**Dis :** « Le PID 1, c'est systemd : le premier processus, lancé par le noyau. Tous les autres en descendent. Ma commande, son parent, c'est mon bash, lancé par sshd quand je me suis connecté. »

```bash
# echo $$   le PID de mon shell ($$ est une variable spéciale de bash)
echo $$

# ps -o pid,ppid,user,cmd -p <PID>   afficher seulement ces colonnes pour ce PID
#   -o     choisir les colonnes : pid, ppid (le parent), user, cmd (la commande)
#   -p     pour le processus de ce numéro
ps -o pid,ppid,user,cmd -p $$
```

### Le serveur rame : on cherche

**Dis :** « Le support nous dit que le site rame depuis vendredi. Première chose : la charge. »

```bash
# uptime   la charge moyenne sur 1, 5 et 15 minutes
uptime

# nproc   le nombre de processeurs de la machine : la charge se compare à ce nombre
nproc
```

**Ils voient :** une charge proche de 1 (ou plus), alors que la machine ne fait rien de spécial.

```bash
# top   le tableau de bord en direct
#   dans top : P trie par processeur, M par mémoire, q pour sortir
top
```

**Ils voient :** `mboa-miniatures` en tête, utilisateur `mboa`, autour de 60 % de processeur (l'installation l'a limité pour ne pas bloquer la machine).

**Dis :** « Lisez de haut en bas : la charge, la ligne %Cpu (us : ce sont des programmes, pas le noyau ni le disque), la mémoire, puis la liste. Le coupable est en tête. »

Fais lire les colonnes : PID, USER, %CPU, %MEM, TIME+, S (R : en cours).

```bash
# ps aux                   tous les processus, avec %CPU et %MEM
# --sort=-%cpu             trier par processeur, le plus gros d'abord (le - veut dire décroissant)
# | head -5                garder l'en-tête et les 4 premiers
ps aux --sort=-%cpu | head -5

# pgrep -a mboa   les processus dont le nom contient mboa, avec leur commande complète (-a)
pgrep -a mboa
```

**Dis :** « Avant de tuer quoi que ce soit : à qui c'est, et depuis quand. »

```bash
# ps -o user,etime,cmd -p <PID>   remplace <PID> par le numéro vu dans top
#   etime   (elapsed time) depuis combien de temps il tourne
ps -o user,etime,cmd -p <PID>

# systemctl status <PID>   systemd sait à quel service appartient chaque processus
systemctl status <PID>
```

**Ils voient :** `mboa-miniatures.service`, une unité temporaire, « lancé à la main ».

### Les signaux

**Dis :** « Pour arrêter un processus, on lui envoie un signal. D'abord on demande poliment : SIGTERM. »

```bash
# kill <PID>   envoie SIGTERM (15) : « arrête-toi proprement »
#   sudo       le processus appartient à mboa, pas à moi
sudo kill <PID>

# pgrep -a mboa-miniatures   vérifier qu'il n'est plus là (aucune ligne = parti)
pgrep -a mboa-miniatures

# uptime   la charge sur 1 minute redescend ; celle sur 15 minutes mettra plus de temps
uptime
```

**Dis :** « Vous venez de voir le ticket OPS-201. Faites-le maintenant sur votre VM, et notez le PID et l'utilisateur dans votre devops-journal. »

**À vous :** `uptime`, `top`, `ps -o user,etime,cmd -p <PID>`, `sudo kill <PID>`, puis `sudo labo-verifier` : OPS-201 passe au vert.

Démo de SIGKILL, sur un processus sans importance :

```bash
# sleep 600 &   un processus qui attend 10 minutes, lancé en arrière-plan (&)
#               bash affiche son numéro de job [1] et son PID
sleep 600 &

# jobs   les processus lancés depuis ce terminal
jobs

# kill -9 %1   SIGKILL au job 1 : le noyau le tue, sans lui laisser le temps de rien faire
#   %1       le job numéro 1 (on peut aussi donner son PID)
kill -9 %1

# jobs   « Killed » : il n'a pas eu le choix
jobs
```

**Dis :** « kill -9, c'est le dernier recours : le programme n'a pas le temps de fermer ses fichiers. Une base de données tuée comme ça peut avoir besoin d'être réparée. »

### Arrière-plan et nohup (diapo 9)

```bash
# sleep 300 &   en arrière-plan
sleep 300 &

# Ctrl+Z puis bg, fg : montre-les avec un sleep 300 lancé sans &
#   Ctrl+Z    suspend le processus (SIGTSTP)
#   bg        le relance en arrière-plan
#   fg        le ramène au premier plan (Ctrl+C pour l'arrêter)
sleep 300
```

**Dis :** « nohup permet de garder un programme après la déconnexion. Mais sur un serveur, un programme qui doit durer devient un service systemd : surveillé, relancé, avec un journal. C'est la partie suivante. »

---

## 3. systemd : les services (diapos 11 à 15, de 0:40 à 1:05)

### Lire l'état d'un service

```bash
# systemctl status ssh   l'état du service SSH : chargé ? activé ? démarré ? depuis quand ?
systemctl status ssh

# systemctl --failed   tous les services tombés, d'un coup d'œil
systemctl --failed
```

**Ils voient :** `mboa-api.service` dans `--failed`.

**Dis :** « L'API de Mboa Market est tombée. C'est votre ticket OPS-203, je ne la répare pas. Mais je vais vous apprendre à écrire et réparer un service, sur un autre exemple. »

```bash
# systemctl cat ssh   afficher le fichier qui décrit le service, tel que systemd le lit
systemctl cat ssh
```

### Écrire un service de zéro

**Dis :** « Un service, c'est un fichier texte dans /etc/systemd/system. On va écrire le plus petit service possible : il dit bonjour toutes les 10 secondes. »

```bash
# sudo nano /etc/systemd/system/bonjour.service   créer le fichier du service
sudo nano /etc/systemd/system/bonjour.service
```

Tape ce contenu en l'expliquant ligne par ligne :

```ini
[Unit]
Description=Un service qui dit bonjour

[Service]
User=mboa
ExecStart=/bin/bash -c 'while true; do echo "bonjour de Mboa Market"; sleep 10; done'
Restart=on-failure

[Install]
WantedBy=multi-user.target
```

```bash
# daemon-reload   systemd relit ses fichiers : obligatoire après chaque modification
sudo systemctl daemon-reload

# enable --now   activer au démarrage ET démarrer tout de suite
sudo systemctl enable --now bonjour

# status   active (running), Main PID, et les dernières lignes du journal
systemctl status bonjour
```

Dans le deuxième terminal :

```bash
# journalctl -u bonjour -f   suivre en direct ce que le service écrit
#   sudo   le journal du système n'est lisible qu'avec sudo
#   -u     (unit) un seul service
#   -f     (follow) en direct, comme tail -f
sudo journalctl -u bonjour -f
```

**Ils voient :** une ligne « bonjour de Mboa Market » toutes les 10 secondes, datée par le journal.

**Dis :** « Trois remarques. Le journal date chaque ligne : pas besoin de mettre l'heure dans le message. Dans un fichier d'unité, le % a un sens pour systemd : date +%T y afficherait /tmp ; pour un vrai %, on écrit %%, ou on met la commande dans un script. Et le journal du système n'est lisible qu'avec sudo : sans, journalctl répond No journal files were opened due to insufficient permissions. »

```bash
# ps -o user,cmd -C bash   sous quel compte tourne-t-il ? mboa, comme demandé par User=
#   -C bash   les processus dont le nom est bash
ps -o user,cmd -C bash | grep bonjour
```

### Le casser exprès

**Dis :** « Maintenant je fais une faute de frappe, comme on en fait tous, et on regarde ce que systemd nous dit. »

```bash
# sed -i 's#/bin/bash#/bin/bashh#' …   remplacer /bin/bash par /bin/bashh dans le fichier
#   -i   modifier le fichier sur place
sudo sed -i 's#/bin/bash#/bin/bashh#' /etc/systemd/system/bonjour.service

# restart sans daemon-reload : systemd prévient que le fichier a changé sur le disque
sudo systemctl restart bonjour
```

**Ils voient :** « Warning: The unit file … changed on disk. Run 'systemctl daemon-reload' ». Et le service redémarre… avec l'ancienne version.

```bash
sudo systemctl daemon-reload
sudo systemctl restart bonjour

# status : status=203/EXEC, le programme est introuvable
systemctl status bonjour

# le journal donne la cause exacte : on lit la PREMIÈRE erreur
#   -n 20        les 20 dernières lignes
#   --no-pager   tout afficher d'un coup
sudo journalctl -u bonjour -n 20 --no-pager
```

**Ils voient :** « Failed to locate executable /bin/bashh: No such file or directory », puis status=203/EXEC, relancé plusieurs fois, et « Start request repeated too quickly ».

**Dis :** « 203/EXEC : systemd n'a pas trouvé le programme. Regardez la diapo des codes : chaque code vous dit où chercher. »

Montre la diapo 15, puis répare :

```bash
sudo sed -i 's#/bin/bashh#/bin/bash#' /etc/systemd/system/bonjour.service
sudo systemctl daemon-reload
sudo systemctl restart bonjour
systemctl status bonjour
```

**À vous :** écrivez `bonjour.service` sur votre VM, démarrez-le, suivez-le avec `sudo journalctl -u bonjour -f`. Sans sudo, `systemctl status` n'affiche pas les dernières lignes du journal : `sudo systemctl status bonjour` les montre. Puis lancez `systemctl status mboa-api` : lisez son code d'erreur, mais gardez la réparation pour le ticket.

### Le timer (diapo 16)

```bash
# sudo nano /etc/systemd/system/coucou.service   le service qu'un timer va déclencher
sudo nano /etc/systemd/system/coucou.service
```

```ini
[Unit]
Description=Dire coucou au journal

[Service]
Type=oneshot
ExecStart=/usr/bin/logger -t coucou "coucou, c'est le timer"
```

```bash
sudo nano /etc/systemd/system/coucou.timer
```

```ini
[Unit]
Description=Coucou toutes les 2 minutes

[Timer]
OnCalendar=*:0/2

[Install]
WantedBy=timers.target
```

```bash
# systemd-analyze calendar '*:0/2'   tester la date AVANT de l'écrire : « Next elapse »
systemd-analyze calendar '*:0/2'

sudo systemctl daemon-reload

# enable --now sur le TIMER, pas sur le service
sudo systemctl enable --now coucou.timer

# list-timers   les prochains déclenchements, et le dernier
systemctl list-timers coucou*

# journalctl -t coucou   les messages écrits par logger -t coucou (avec sudo : c'est le journal du système)
sudo journalctl -t coucou
```

**Dis :** « Le timer réveille le service du même nom. Leur ticket OPS-204 fait la même chose, toutes les 5 minutes, avec un vrai script de sauvegarde. »

Après la démo, nettoie :

```bash
sudo systemctl disable --now bonjour coucou.timer
sudo rm /etc/systemd/system/bonjour.service /etc/systemd/system/coucou.service /etc/systemd/system/coucou.timer
sudo systemctl daemon-reload
```

---

## Pause (1:15, 10 minutes)

Laisse `top` affiché, ou la diapo de l'agenda.

---

## 4. Les paquets (diapos 18 et 19, de 1:25 à 1:40)

```bash
# apt update   rafraîchir la liste des paquets disponibles (ne met rien à jour !)
sudo apt update

# apt list --upgradable   les paquets qui ont une nouvelle version
apt list --upgradable | head

# apt show tree   la description, la version et la taille d'un paquet
apt show tree

# apt install -y tree   installer, -y pour répondre oui
sudo apt install -y tree

# dpkg -L tree   les fichiers que le paquet a posés
dpkg -L tree

# dpkg -S /usr/bin/top   quel paquet a posé ce fichier ? (procps)
dpkg -S /usr/bin/top

# tail /var/log/apt/history.log   qui a installé quoi, et quand
tail /var/log/apt/history.log
```

**Dis :** « update ne met rien à jour : il télécharge la liste. C'est upgrade qui installe les nouvelles versions. Et en entreprise, on n'upgrade jamais la production sans être passé par la préproduction. »

```bash
# /var/run/reboot-required   s'il existe, un redémarrage est nécessaire (nouveau noyau…)
cat /var/run/reboot-required 2>/dev/null || echo "pas de redémarrage requis"

# unattended-upgrades   les correctifs de sécurité installés chaque nuit, tout seuls
systemctl status unattended-upgrades --no-pager
```

**À vous :** installez `tree`, puis `tree -L 2 /srv/mboamarket`. Les paquets du ticket OPS-202, c'est pour vous.

---

## 5. Les journaux (diapos 21 à 23, de 1:40 à 2:00)

```bash
# ls /var/log   les fichiers de journaux
ls /var/log

# sudo tail /var/log/auth.log   les connexions SSH et les sudo : on voit sa propre connexion
sudo tail /var/log/auth.log

# journalctl -u ssh --since today   le journal du service ssh, depuis ce matin
sudo journalctl -u ssh --since today --no-pager | tail

# journalctl -p err -b   les erreurs (et plus grave) depuis le démarrage
#   -p err   priorité err et au-dessus
#   -b       (boot) depuis le dernier démarrage
sudo journalctl -p err -b --no-pager | tail
```

**Dis :** « Les journaux ont des niveaux de priorité, de 0 (le système est mort) à 7 (debug). En incident, on commence par -p err. Je vous montre avec des messages à moi. »

```bash
# logger   écrire un message dans le journal, comme le ferait un programme
#   -t cours2      l'étiquette : le nom du « programme »
#   -p user.info   la priorité : info, warning, err…
logger -t cours2 -p user.info "tout va bien"
logger -t cours2 -p user.warning "le disque se remplit"
logger -t cours2 -p user.err "la sauvegarde a échoué"

# journalctl -t cours2   tous les messages de l'étiquette cours2
sudo journalctl -t cours2

# avec un filtre de priorité : seulement l'erreur
sudo journalctl -t cours2 -p err
```

**Ils voient :** trois lignes, puis une seule, en rouge.

**Dis :** « Le module de paiement de Mboa Market écrit dans le journal sous le nom mboa-paiement. Une transaction a échoué cette semaine : la retrouver, c'est OPS-205. Vous savez maintenant comment. »

**À vous :** `sudo journalctl -t cours2` sur votre VM, après vos propres `logger`.

---

## 6. Disque, mémoire et charge (diapos 25 à 29, de 2:00 à 2:30)

### Le disque

```bash
# df -h   la place libre sur chaque disque (-h : en Go, Mo, lisible par un humain)
df -h

# du -sh /var/* | sort -h   la taille de chaque dossier de /var, triée
#   du -s   un total par dossier ;  -h  lisible
#   2>/dev/null   cacher les erreurs « permission denied »
#   sort -h   trier des tailles lisibles (K, M, G)
sudo du -sh /var/* 2>/dev/null | sort -h

# find / -xdev -size +100M   les fichiers de plus de 100 Mo
#   -xdev   rester sur ce disque (ne pas fouiller /proc ni les autres disques)
sudo find / -xdev -size +100M 2>/dev/null
```

**Ils voient :** sans doute le gros fichier d'`exports/` dans la liste du find. **Ne le supprime pas** : c'est leur défi.

### Le piège : supprimé, mais toujours là

**Dis :** « Le grand classique des incidents : on supprime un gros journal, et le disque reste plein. Je vous le montre. »

```bash
# fallocate -l 500M /tmp/gros.log   créer un fichier de 500 Mo d'un coup
sudo fallocate -l 500M /tmp/gros.log

df -h /

# tail -n 0 -f /tmp/gros.log &   un programme qui garde le fichier ouvert, comme une application avec son journal
#   -n 0   ne rien afficher de ce qui existe déjà (sinon tail affiche 500 Mo de zéros)
#   -f     rester ouvert et attendre la suite
#   &      en arrière-plan
tail -n 0 -f /tmp/gros.log &

# rm   on supprime le fichier…
sudo rm /tmp/gros.log

# …et la place ne revient pas
df -h /

# lsof +L1   les fichiers supprimés encore ouverts (+L1 : moins d'un lien sur le disque)
#   s'il manque : sudo apt install -y lsof
sudo lsof +L1
```

**Ils voient :** `tail … /tmp/gros.log (deleted)`.

```bash
# on arrête le programme qui le tenait : la place revient
kill %1
df -h /
```

**Dis :** « La bonne façon de vider un journal ouvert : truncate -s 0 fichier. Le fichier reste, il est vide, et la place revient tout de suite. »

### La mémoire et la charge

```bash
# free -h   la mémoire : regardez la colonne available, pas free
free -h

# journalctl -k | grep -i oom   le noyau a-t-il tué un processus faute de mémoire ?
sudo journalctl -k | grep -i oom

# uptime ; nproc   la charge, à comparer au nombre de processeurs
uptime ; nproc
```

### La checklist (diapo 28)

**Dis :** « Quand on arrive sur un serveur malade, on ne devine pas : on déroule la checklist. »

Fais-la dérouler par un élève qui partage son écran : `uptime`, `top`, `free -h`, `df -h`, `systemctl --failed`, `sudo journalctl -p err -b`, `sudo journalctl -k | tail`. Sur leur VM, la checklist montre déjà mboa-api tombé et le disque d'exports.

---

## 7. Les tickets (diapos 31 et 32, de 2:30 à 2:45)

```bash
# cat /srv/mboamarket/TICKETS.md   les tickets de la semaine 2
cat /srv/mboamarket/TICKETS.md | less

# sudo labo-verifier   le score du TP 2 (OPS-201 est déjà vert si tu l'as fait en démo)
sudo labo-verifier
```

**Dis :** « Six tickets d'ici mercredi. Vous avez déjà fermé OPS-201 ce soir. OPS-203 se répare en lisant le journal : il y a deux erreurs. OPS-206, c'est le défi : df et du ne disent pas la même chose… »

---

## 8. Questions (2:45)

Rappelle l'atelier de demain, dimanche 8 novembre, à 8 h à Montréal (14 h à Douala), et la checklist des 60 secondes à copier dans le devops-journal.

Après le cours, poste dans le groupe le support PDF des élèves, `Runbookly-Cours-02-Linux-en-profondeur.pdf` : il reprend tout le cours, avec les mêmes exemples.

Puis, depuis ton ordinateur :

```bash
# demain matin, avant l'atelier : où en est la classe sur le TP 1 ?
bash tp.sh notes tp01

# mardi soir : où en est la classe sur le TP 2 ?
bash tp.sh notes tp02
```
