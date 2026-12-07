# Cours 11 · Ansible, de l'installation aux rôles testés · le déroulé du formateur

> 🎬 **Le déroulé de la séance**, tel que le formateur l'a suivi pendant le cours enregistré : ce qu'il dit,
> ce qu'il tape, et ce qui s'affiche. Pendant la formation, `centrale` était la machine du formateur, et
> chaque élève avait `prénom.formationdevops.xyz` ; chez toi, c'est **ta** machine de labo et **ton** domaine.
> Les commandes `bash tp.sh …` du formateur deviennent `sudo ./labo.sh …` ([DEMARRER.md](../../../DEMARRER.md)).

**Samedi 5 décembre 2026 · 21 h à minuit à Douala · 3 heures, avec 10 minutes de pause · tu fais, ils
regardent leur machine**

Ce cours réunit les deux séances Ansible : *inventaires, modules, playbooks, idempotence, rôles et
Galaxy* puis *rôles et collections, Vault, inventaires par environnement, ansible-lint et Molecule*.
L'exercice ③ (le playbook rangé en deux rôles, durcissement et docker, avec leurs variables) et le
défi (un secret chiffré avec ansible-vault, un rôle testé avec Molecule) sont faits en direct, par toi.

**L'idée de la soirée.** Ta machine, `centrale`, devient le **nœud de contrôle**. Les machines des
élèves sont les **machines gérées**. Tu écris tout le code, au projecteur ; chaque commande que tu
lances change **leur** machine, et ils le vérifient chez eux, dans leur terminal.

À la fin du cours, chaque élève :

1. sait ce que fait Ansible et comment : un nœud de contrôle, SSH et Python, pas d'agent ;
2. lit un **inventaire**, des **commandes ad hoc** et un **playbook**, et le `PLAY RECAP` ;
3. sait ce qu'est l'**idempotence** et pourquoi un module vaut mieux que `shell` ;
4. range un playbook en **rôles**, avec leurs **variables** par défaut ;
5. sait à quoi servent **Galaxy** et les **collections** ;
6. sépare la **préproduction** et la **production** avec deux inventaires ;
7. chiffre un secret avec **ansible-vault** ;
8. fait relire son code par **ansible-lint** et teste un rôle avec **Molecule**.

**Comment lire ce déroulé.** Chaque bloc a la même forme : **Le but**, **Tu dis** (avec tes mots),
**Je fais** (sur centrale, au projecteur ; après `#`, ce qui s'affiche), **Ils voient** (ce qu'ils
tapent sur **leur** machine pour constater le changement), **Ils retiennent**.

**Où taper.** Toi : sur centrale, en root (`ssh labo-centrale`), dans `~/mboa-ansible`, avec
l'environnement Python d'Ansible activé. Eux : un terminal ouvert sur **leur** machine, avec leur
compte, toute la soirée (`ssh <prénom>@<leur IP>`).

## Le plan

| Heure | Bloc | |
|---|---|---|
| 21:00 | Accueil : huit machines, une seule commande | |
| 21:05 | Comment marche Ansible | |
| 21:15 | Installer Ansible sur centrale, pas à pas | |
| 21:30 | Ouvrir leurs machines à Ansible | `connecter.sh` |
| 21:35 | L'inventaire | |
| 21:45 | Les modules et les commandes ad hoc | |
| 22:00 | Le premier playbook, et l'idempotence | |
| 22:20 | **Pause** (10 min) | |
| 22:30 | Exercice ③ : le durcissement, puis deux rôles | ★★ |
| 23:00 | Galaxy : les rôles et les collections des autres | |
| 23:08 | Un inventaire par environnement | |
| 23:20 | Les secrets, avec ansible-vault | défi, 1/2 |
| 23:35 | ansible-lint relit le code | |
| 23:42 | Molecule teste le rôle | défi, 2/2 |
| 23:57 | À retenir | |

## Avant le cours (45 minutes avant, au moins)

**1. Ouvre leurs machines à centrale.** Sur ton ordinateur, dans le dossier du kit (là où il y a
`tp.sh` et `machines.csv`), mets `connecter.sh`, puis :

```bash
bash connecter.sh
# == centrale (203.0.113.x) : la clé d'Ansible
#    ~/.ssh/ansible_ed25519 est prête (ansible@centrale)
# == nora (203.0.113.x, compte root)
#    la clé d'Ansible ouvre le compte root
# …
# == centrale : empreintes, ~/machines.txt et essai
#    centrale   ok (centrale)
#    nora       ok (nora)
#    …
# Prêt : sur centrale, cat ~/machines.txt donne les lignes de l'inventaire.
```

Ce qu'il fait, en une phrase : il crée sur centrale une clé SSH pour Ansible, fait ouvrir par cette
clé ton compte d'administration sur chaque machine (celui de `machines.csv` : `ubuntu`, ou `root`
chez Contabo), et met leurs empreintes dans le `known_hosts` de centrale. **Il ne touche ni au
sshd ni au pare-feu.** Une machine éteinte ? Relance plus tard `bash connecter.sh <prénom>`.

**2. Sur centrale**, vérifie que la place est libre et que Docker Hub répond (Molecule en aura besoin
à 23:42) :

```bash
ssh labo-centrale
cat ~/machines.txt                 # une ligne par machine
ls ~/mboa-ansible ~/ansible-venv   # « No such file or directory » : normal, on part de zéro
docker --version                   # s'il n'y a pas Docker, le rôle docker l'installera à 22:50
```

Si Docker est déjà là, gagne deux minutes ce soir : `docker pull ubuntu:24.04`.

**3. Le projecteur** : police du terminal en grand, fond sombre. Garde à portée ce déroulé et le
dossier `corrige/mboa-ansible` du kit. **Il ne va jamais sur leurs machines.**

**4. Le mot de passe du coffre** (23:20) : choisis-le avant, et tape-le à l'invite, qui ne l'affiche
pas. Il ne s'écrit nulle part, ni au tableau ni dans le chat.

**5. Prévenir les élèves** : ce soir, Ansible va poser sur leur machine `cowsay`, un message
d'accueil, quelques réglages de sécurité et un faux jeton dans `/etc/mboa`. Il ne touche ni à leur
SSH, ni à leur pare-feu, ni à leur Docker, ni à leur boutique du projet 2.

---

## 21:00 · Accueil : huit machines, une seule commande (5 min)

**Le but** : le problème avant l'outil.

**Tu dis**

- Jusqu'ici, on a tout fait à la main, machine par machine : des `apt install`, des fichiers dans
  `/etc`, des `sudo`. Vous êtes sept, avec la mienne ça fait huit machines.
- Si je dois installer un outil chez vous tous, c'est huit connexions SSH et huit fois les mêmes
  commandes. Avec des oublis. Et dans six mois, personne ne sait plus ce qui a été fait où.
- Ce soir, je ne me connecte à aucune de vos machines à la main. J'écris des fichiers sur la mienne,
  je lance une commande, et **vos** machines changent. Vous le vérifiez chez vous.
- L'outil s'appelle **Ansible**. C'est de l'*Infrastructure as Code* : l'état voulu des machines est
  décrit dans des fichiers, qu'on range dans Git et qu'on relit, comme le code.

**Ils font** : ouvrir un terminal sur leur machine et le garder ouvert toute la soirée.

**Ils retiennent** : on ne configure plus une machine à la main ; on décrit son état, et on rejoue.

## 21:05 · Comment marche Ansible (10 min)

**Le but** : le vocabulaire, une fois, au tableau.

**Tu dis** (dessine : centrale à gauche, leurs sept machines à droite, des flèches SSH)

| Mot | Ce que c'est, ce soir |
|---|---|
| **nœud de contrôle** | la machine où Ansible est installé, d'où on lance tout : centrale |
| **machines gérées** | celles qu'on configure : les vôtres. Rien à y installer, il y a déjà SSH et Python |
| **inventaire** | la liste des machines, rangées en groupes, avec comment les joindre |
| **module** | une action toute faite : `apt` (un paquet), `copy` (un fichier), `file` (un dossier)… |
| **tâche** | un module, avec ses paramètres et un nom |
| **playbook** | un fichier YAML : sur quelles machines, quelles tâches, dans quel ordre |
| **rôle** | un dossier rangé de tâches et de variables, réutilisable |

- **Sans agent** : Ansible se connecte en **SSH**, comme vous. Il envoie un petit programme Python,
  le lance, lit le résultat, et efface tout. Rien ne tourne en permanence chez vous.
- **Push** : c'est centrale qui pousse, quand **je** lance la commande.
- Il réutilise ce que vous connaissez : les clés SSH, `known_hosts`, `sudo` (cours 3), le YAML
  (GitHub Actions).

**Ils retiennent** : Ansible = SSH + Python + des modules. Rien à installer sur les machines gérées.

## 21:15 · Installer Ansible sur centrale, pas à pas (15 min)

**Le but** : installer les outils de la soirée, en comprenant chaque ligne.

**Tu dis** : sur les machines gérées, il ne faut rien. Sur le nœud de contrôle, il faut Ansible.
On l'installe avec `pip`, l'installateur de Python, dans un **environnement virtuel** : un dossier
qui a son propre Python et ses propres paquets. Pourquoi pas `apt install ansible` ? Ubuntu 24.04 a
Ansible, mais une version ancienne, et pas Molecule. Et pourquoi pas `pip install` tout court ?
Ubuntu l'interdit : on casserait le Python du système (vous verrez le message
`externally-managed-environment`).

**Je fais**, une ligne à la fois, en expliquant :

```bash
python3 --version
# Python 3.12.3                       ← Python est déjà là, comme sur vos machines

apt update
apt install -y python3-venv rsync     # venv : de quoi créer l'environnement ; rsync : pour Molecule

python3 -m venv ~/ansible-venv        # le dossier de l'environnement
source ~/ansible-venv/bin/activate    # on y entre : le prompt commence par (ansible-venv)
pip install ansible-core==2.21.7 cryptography==50.0.2
ansible --version | head -1
# ansible [core 2.21.7]
```

**Tu dis** : on écrit les versions, comme dans `package-lock.json` : demain, la même commande
installe la même chose. `cryptography` est un paquet dont Ansible a besoin ; sa version 51 affiche
un avertissement inutile à chaque commande, on prend la 50.

Puis les outils de qualité, qui serviront à la fin de la soirée :

```bash
pip install ansible-lint==26.11.1 molecule==26.12.0 "molecule-plugins[docker]==26.11.0"
ansible-lint --version
# ansible-lint 26.11.1 using ansible-core:2.21.7 …
molecule --version | head -1
# molecule 26.12.0 using python 3.12
```

| Outil | À quoi il sert |
|---|---|
| `ansible-core` | Ansible lui-même : les commandes `ansible`, `ansible-playbook`, `ansible-galaxy`, `ansible-vault` |
| `ansible-lint` | relit le code et signale ce qui n'est pas propre |
| `molecule` (+ son module docker) | teste un rôle dans un conteneur neuf, jeté après |

Deux réglages de confort, une fois pour toutes :

```bash
echo 'source ~/ansible-venv/bin/activate' >> ~/.bashrc   # l'environnement à chaque connexion
printf 'set tabsize 2\nset tabstospaces\nset autoindent\n' > ~/.nanorc
```

**Tu dis** : le YAML refuse les tabulations. Avec ce `.nanorc`, la touche Tab de nano met deux
espaces.

**Ils retiennent** : Ansible s'installe sur **une** machine, le nœud de contrôle ; dans un
environnement virtuel, avec des versions écrites.

## 21:30 · Ouvrir leurs machines à Ansible (5 min)

**Le but** : comprendre comment centrale entre chez eux, sans mot de passe.

**Tu dis** : avant le cours, j'ai lancé un script depuis mon ordinateur, `connecter.sh`. Il a créé
sur centrale une clé SSH faite pour Ansible, et il l'a ajoutée au compte d'administration de chacune
de vos machines (celui que j'utilise déjà pour installer vos TP). Il a aussi noté vos empreintes,
pour qu'Ansible ne demande jamais « yes/no ». Votre SSH et votre pare-feu n'ont pas bougé.

**Je fais**

```bash
ls ~/.ssh/ansible_ed25519*
# /root/.ssh/ansible_ed25519  /root/.ssh/ansible_ed25519.pub
cat ~/machines.txt
# centrale ansible_host=203.0.113.x ansible_user=root
# nora ansible_host=203.0.113.x ansible_user=root
# diane ansible_host=198.51.100.x ansible_user=ubuntu
# …
ssh -i ~/.ssh/ansible_ed25519 root@<IP de nora> hostname
# nora                                 ← centrale entre chez nora avec la clé d'Ansible
```

**Ils retiennent** : Ansible passe par SSH, avec une clé, comme nous.

## 21:35 · L'inventaire (10 min)

**Le but** : dire à Ansible quelles machines existent, et comment les joindre.

**Je fais**

```bash
mkdir ~/mboa-ansible && cd ~/mboa-ansible
cat ~/machines.txt          # on va copier ces lignes
nano inventaire.ini
```

```ini
[formateur]
centrale ansible_host=203.0.113.x ansible_user=root

[eleves]
nora ansible_host=203.0.113.x ansible_user=root
omar ansible_host=203.0.113.x ansible_user=root
diane ansible_host=198.51.100.x ansible_user=ubuntu
bruno ansible_host=198.51.100.x ansible_user=ubuntu
carine ansible_host=198.51.100.x ansible_user=ubuntu
elise ansible_host=198.51.100.x ansible_user=ubuntu
ulysse ansible_host=198.51.100.x ansible_user=ubuntu
```

**Tu dis** : entre crochets, un **groupe**. Puis une machine par ligne : un nom (celui qu'on veut),
son adresse (`ansible_host`), le compte (`ansible_user`). Il y a aussi deux groupes qu'on n'écrit
pas : `all` (tout le monde) et `ungrouped`.

```bash
nano ansible.cfg
```

```ini
[defaults]
inventory = inventaire.ini
private_key_file = ~/.ssh/ansible_ed25519
interpreter_python = auto_silent
```

**Tu dis** : `ansible.cfg` est lu **dans le dossier où on lance la commande** : on lance toujours
Ansible depuis `~/mboa-ansible`. Il dit où est l'inventaire, quelle clé prendre, et de trouver Python
tout seul sans le signaler.

```bash
ansible-inventory --graph
# @all:
#   |--@ungrouped:
#   |--@formateur:
#   |  |--centrale
#   |--@eleves:
#   |  |--nora
#   |  |--omar
#   |  …
ansible all -m ping
# nora | SUCCESS => {
#     "changed": false,
#     "ping": "pong"
# }
# diane | SUCCESS => { … "ping": "pong" }
# …
```

**Tu dis** : `ping` n'est pas le ping réseau. C'est un **module** : Ansible entre en SSH, lance
Python, et répond `pong`. Vert sur toutes les machines : Ansible peut travailler chez chacun.
Une machine éteinte serait `UNREACHABLE`, en rouge, et n'arrêterait pas les autres.

**Ils voient** : leur prénom dans la liste, en vert, au projecteur.

**Ils retiennent** : l'inventaire = les machines, en groupes. `ansible <groupe> -m <module>`.

## 21:45 · Les modules et les commandes ad hoc (15 min)

**Le but** : agir sur toutes les machines en une commande, et rencontrer l'idempotence.

**Je fais**

```bash
ansible eleves -m command -a "uptime"
# nora | CHANGED | rc=0 >>
#  21:47:02 up 12 days,  3:10,  1 user,  load average: 0.02, 0.03, 0.00
# …
```

**Tu dis** : `-m` choisit le module, `-a` ses arguments. Le module `command` lance une commande.
Ansible dit `CHANGED` parce qu'il ne peut pas savoir ce que fait une commande : il suppose qu'elle a
changé quelque chose.

```bash
ansible eleves -m setup -a "filter=ansible_distribution*"
# nora | SUCCESS => {
#     "ansible_facts": {
#         "ansible_distribution": "Ubuntu",
#         "ansible_distribution_release": "noble",
#         "ansible_distribution_version": "24.04",
# …
```

**Tu dis** : `setup` collecte les **faits** (*facts*) : le système, la mémoire, les adresses… Un
playbook les collecte tout seul au début, et on peut s'en servir.

Maintenant, un vrai changement chez eux :

```bash
ansible eleves -b -m apt -a "name=cowsay state=present update_cache=true"
# diane | CHANGED => { … "changed": true, … }
# nora | CHANGED => { … }
```

**Tu dis** : `-b` (*become*) passe par `sudo`, parce qu'installer un paquet demande root. Le module
`apt` ne lance pas une commande : il décrit un **état** : `cowsay` doit être présent.

**Ils voient**

```bash
cowsay "Mboa Market"
```

Puis **je relance exactement la même commande** :

```bash
ansible eleves -b -m apt -a "name=cowsay state=present update_cache=true"
# diane | SUCCESS => { … "changed": false, … }
```

**Tu dis** : vert, `changed: false`. Le module a regardé, `cowsay` était déjà là, il n'a rien fait.
C'est l'**idempotence** : relancer ne change rien si l'état est déjà le bon. On y revient tout de
suite.

Un dernier coup d'œil, avant de toucher à Docker plus tard :

```bash
ansible eleves -m command -a "docker --version"
# nora | CHANGED | rc=0 >>
# Docker version 29.…                  ← le Docker du TP 7, chez chacun
ansible-doc copy                       # la documentation d'un module (q pour sortir)
```

**Ils retiennent** : un module décrit un état ; `ok`/`SUCCESS` en vert = rien à faire, `changed` en
jaune = Ansible a changé quelque chose.

## 22:00 · Le premier playbook, et l'idempotence (20 min)

**Le but** : écrire l'état voulu dans un fichier, le rejouer, et voir pourquoi `shell` est un piège.

**Tu dis** : les commandes ad hoc, c'est pour un coup d'œil. Ce qu'on veut garder, on l'écrit dans
un **playbook**. Premier essai : je fais comme en bash.

**Je fais**

```bash
nano site.yml
```

```yaml
# site.yml : l'état voulu des machines de Mboa Market.
- name: Les machines de Mboa Market
  hosts: all
  become: true
  tasks:
    - name: Le dossier de Mboa Market
      file:
        path: /etc/mboa
        state: directory
        mode: "0755"

    - name: Le message d'accueil, à la façon bash
      shell: echo "Bonjour {{ inventory_hostname }}, cette machine est gérée par Ansible." >> /etc/motd
```

**Tu dis** : un **play** = sur quelles machines (`hosts`), en root ou pas (`become`), et une liste de
**tâches**. Chaque tâche : un nom, un module, ses paramètres. `{{ inventory_hostname }}` est une
variable : le nom de la machine dans l'inventaire. Attention à l'indentation : deux espaces, jamais
de tabulation.

```bash
ansible-playbook site.yml
# TASK [Le dossier de Mboa Market] ***********************
# changed: [nora]
# …
# TASK [Le message d'accueil, à la façon bash] ***********
# changed: [nora]
# …
# PLAY RECAP *********************************************
# nora     : ok=3    changed=2    unreachable=0    failed=0  …
```

**Ils voient**

```bash
cat /etc/motd
# Bonjour nora, cette machine est gérée par Ansible.
ls -ld /etc/mboa
```

**Tu dis** : on relance, comme on relancera ce playbook toute la soirée.

```bash
ansible-playbook site.yml
# TASK [Le dossier de Mboa Market] → ok        ← déjà là : rien à faire
# TASK [Le message d'accueil…]     → changed   ← encore ?
# PLAY RECAP : changed=1
```

**Ils voient** : `cat /etc/motd` : la phrase est là **deux fois**. Et ce sera trois à la prochaine.

**Tu dis** : voilà le piège. `shell` lance une commande, il ne décrit pas un état : il **ajoute** à
chaque passage. Ce n'est pas idempotent. Le module `copy` dit, lui : « ce fichier doit contenir
exactement ceci ».

**Je fais** : je remplace la deuxième tâche.

```yaml
    - name: Le message d'accueil
      copy:
        dest: /etc/motd
        content: |
          Bonjour {{ inventory_hostname }}, cette machine est gérée par Ansible.
        mode: "0644"
```

```bash
ansible-playbook site.yml      # changed=1 : le fichier est réécrit, propre
ansible-playbook site.yml      # changed=0 partout
# PLAY RECAP
# nora     : ok=3    changed=0    unreachable=0    failed=0  …
```

**Ils voient** : `cat /etc/motd` : une seule phrase. Copy a remis le fichier dans l'état décrit.

**Tu dis** : `changed=0` au deuxième passage, c'est la preuve qu'un playbook est idempotent. On peut
le relancer cent fois, à toute heure, sans danger.

**Avant d'appliquer, regarder.** J'ajoute une ligne au message, avec deux faits :

```yaml
        content: |
          Bonjour {{ inventory_hostname }}, cette machine est gérée par Ansible.
          Système : {{ ansible_facts['distribution'] }} {{ ansible_facts['distribution_version'] }}
```

```bash
ansible-playbook site.yml --check --diff --limit diane
# --- before: /etc/motd
# +++ after: /etc/motd
# @@ -1 +1,2 @@
#  Bonjour diane, cette machine est gérée par Ansible.
# +Système : Ubuntu 24.04
# changed: [diane]
ansible-playbook site.yml
```

**Tu dis** : `--check` simule sans rien changer, `--diff` montre ce qui changerait, `--limit` vise une
machine. On s'en sert avant chaque changement en production.

**Ils voient** : `cat /etc/motd` : la ligne `Système : Ubuntu 24.04`.

**Ils retiennent** : un playbook décrit un état ; le relancer ne change rien s'il est atteint.
`shell` et `command` ne sont pas idempotents : un module d'abord, toujours.

## 22:20 · Pause (10 min)

---

## 22:30 · Exercice ③ : le durcissement, puis deux rôles (30 min)

**Le but** : écrire le playbook du durcissement et de Docker, et le ranger en deux rôles, avec leurs
variables.

### Le durcissement, d'abord dans le playbook (10 min)

**Tu dis** : on durcit nos serveurs, comme au projet 1, mais en Ansible. Ce soir, on ne touche ni à
SSH ni au pare-feu : un oubli, et plus personne n'entre. On prend quatre mesures sans risque.

**Je fais** : j'ajoute ces tâches à la fin de `site.yml`.

```yaml
    - name: Les mises à jour de sécurité, installées toutes seules
      apt:
        name: unattended-upgrades
        state: present

    - name: Chaque jour
      copy:
        dest: /etc/apt/apt.conf.d/20auto-upgrades
        content: |
          APT::Periodic::Update-Package-Lists "1";
          APT::Periodic::Unattended-Upgrade "1";
        mode: "0644"

    - name: Pas de telnet, qui envoie tout en clair
      apt:
        name: telnet
        state: absent

    - name: Un mot de passe expire
      lineinfile:
        path: /etc/login.defs
        regexp: "^PASS_MAX_DAYS"
        line: "PASS_MAX_DAYS   90"

    - name: Pas de copie de la mémoire quand un programme plante
      copy:
        dest: /etc/security/limits.d/90-mboa.conf
        content: "* hard core 0\n"
        mode: "0644"
```

**Tu dis** : `lineinfile` remplace la ligne qui commence par `PASS_MAX_DAYS`, ou l'ajoute. C'est
l'idempotence en une ligne : le contraire du `echo >>`. Une copie de la mémoire (*core dump*) peut
contenir des mots de passe : on n'en veut pas.

```bash
ansible-playbook site.yml
# TASK [Chaque jour] → ok                      ← Ubuntu l'avait déjà réglé ainsi
# TASK [Pas de telnet…] → changed
# TASK [Un mot de passe expire] → changed
# PLAY RECAP : changed=3 (à peu près) partout
```

**Ils voient**

```bash
grep ^PASS_MAX_DAYS /etc/login.defs     # PASS_MAX_DAYS   90
cat /etc/apt/apt.conf.d/20auto-upgrades
which telnet                            # /usr/bin/telnet… encore là ?
```

**Tu dis** : surprise : `telnet` répond encore. Sur Ubuntu 24.04, le paquet `telnet` est une
coquille vide ; la commande est dans `inetutils-telnet`. Il faut enlever les deux. Une liste, donc :
gardez ça en tête, ce sera notre première variable.

### Le rôle durcissement (10 min)

**Tu dis** : `site.yml` grossit. Et Docker va ajouter cinq tâches. Surtout, ce durcissement, on le
voudra sur d'autres projets que Mboa Market. Un **rôle** range des tâches dans un dossier connu
d'Ansible, avec leurs valeurs par défaut.

**Je fais** : d'abord, la forme complète d'un rôle, générée par Galaxy, pour voir :

```bash
ansible-galaxy role init /tmp/exemple
ls /tmp/exemple
# README.md  defaults  files  handlers  meta  tasks  templates  tests  vars
```

| Dossier | Ce qu'on y met |
|---|---|
| `tasks/main.yml` | les tâches (le seul obligatoire) |
| `defaults/main.yml` | les variables, avec leur valeur par défaut |
| `templates/`, `files/` | les fichiers à poser sur les machines |
| `handlers/` | les actions déclenchées par un changement (redémarrer un service) |
| `meta/` | l'auteur, la licence, les dépendances (pour Galaxy) |

**Tu dis** : on ne garde que ce qui sert : `tasks` et `defaults`.

```bash
mkdir -p roles/durcissement/tasks roles/durcissement/defaults
nano roles/durcissement/tasks/main.yml
```

Je **coupe** les cinq tâches du durcissement dans `site.yml` et je les colle ici, deux crans plus à
gauche. Je remplace `telnet` par une variable :

```yaml
# Le durcissement : ce qu'on applique à toutes les machines.
- name: Les mises à jour de sécurité, installées toutes seules
  apt:
    name: unattended-upgrades
    state: present

- name: Chaque jour
  copy:
    dest: /etc/apt/apt.conf.d/20auto-upgrades
    content: |
      APT::Periodic::Update-Package-Lists "1";
      APT::Periodic::Unattended-Upgrade "1";
    mode: "0644"

- name: Pas de telnet, qui envoie tout en clair
  apt:
    name: "{{ durcissement_paquets_interdits }}"
    state: absent

- name: Un mot de passe expire
  lineinfile:
    path: /etc/login.defs
    regexp: "^PASS_MAX_DAYS"
    line: "PASS_MAX_DAYS   {{ durcissement_jours_mot_de_passe }}"

- name: Pas de copie de la mémoire quand un programme plante
  copy:
    dest: /etc/security/limits.d/90-mboa.conf
    content: "* hard core 0\n"
    mode: "0644"
```

> **Astuce nano** pour décaler un bloc : place-toi au début, `Alt+A` pour marquer, descends à la
> fin, puis `Alt+{` (un cran à gauche) ; `Ctrl+K` coupe, `Ctrl+U` colle.

```bash
nano roles/durcissement/defaults/main.yml
```

```yaml
# Les valeurs par défaut du rôle : on peut les changer sans toucher aux tâches.
durcissement_paquets_interdits:
  - telnet
  - inetutils-telnet
durcissement_jours_mot_de_passe: 90
```

**Tu dis** : les variables d'un rôle commencent par son nom (`durcissement_…`) : on sait d'où elles
viennent, et deux rôles ne se marchent pas dessus.

### Le rôle docker (10 min)

**Tu dis** : Docker, vous l'avez installé au TP 7 avec la méthode officielle : la clé du dépôt, le
fichier `docker.sources`, puis `apt install`. Ce sont exactement les mêmes étapes, en modules.

```bash
mkdir -p roles/docker/tasks roles/docker/defaults
nano roles/docker/tasks/main.yml
```

```yaml
# Docker Engine, avec la méthode officielle de Docker (comme au TP 7).
- name: Le dossier des clés de apt
  file:
    path: /etc/apt/keyrings
    state: directory
    mode: "0755"

- name: La clé du dépôt de Docker
  get_url:
    url: https://download.docker.com/linux/ubuntu/gpg
    dest: /etc/apt/keyrings/docker.asc
    mode: "0644"

- name: Le dépôt de Docker
  copy:
    dest: /etc/apt/sources.list.d/docker.sources
    content: |
      Types: deb
      URIs: https://download.docker.com/linux/ubuntu
      Suites: {{ ansible_facts['distribution_release'] }}
      Components: stable
      Architectures: {{ docker_architecture }}
      Signed-By: /etc/apt/keyrings/docker.asc
    mode: "0644"

- name: Docker Engine
  apt:
    name: "{{ docker_paquets }}"
    state: present
    update_cache: true

- name: Docker tourne, et démarre avec la machine
  service:
    name: docker
    state: started
    enabled: true
```

```bash
nano roles/docker/defaults/main.yml
```

```yaml
docker_architecture: amd64
docker_paquets:
  - docker-ce
  - docker-ce-cli
  - containerd.io
  - docker-buildx-plugin
  - docker-compose-plugin
```

**Tu dis** : `ansible_facts['distribution_release']` vaut `noble` : c'est le fait qu'on a vu à
21:45. Le contenu de `docker.sources` est **mot pour mot** celui du TP 7 : chez vous, Ansible va le
trouver déjà juste.

Et `site.yml` maigrit : les rôles d'abord, puis nos deux tâches.

```yaml
# site.yml : l'état voulu des machines de Mboa Market.
- name: Les machines de Mboa Market
  hosts: all
  become: true
  roles:
    - durcissement
    - docker
  tasks:
    - name: Le dossier de Mboa Market
      file:
        path: /etc/mboa
        state: directory
        mode: "0755"

    - name: Le message d'accueil
      copy:
        dest: /etc/motd
        content: |
          Bonjour {{ inventory_hostname }}, cette machine est gérée par Ansible.
          Système : {{ ansible_facts['distribution'] }} {{ ansible_facts['distribution_version'] }}
        mode: "0644"
```

Et une ligne dans `ansible.cfg`, sous `[defaults]` : où sont nos rôles.

```ini
roles_path = roles
```

**Avant de toucher à leur Docker, regarder :**

```bash
ansible-playbook site.yml --check --diff --limit eleves
# TASK [durcissement : Pas de telnet…]
# The following packages will be REMOVED:
#   inetutils-telnet
# changed: [diane]
# TASK [docker : Le dépôt de Docker] → ok
# TASK [docker : Docker Engine] → ok
# TASK [docker : Docker tourne…] → ok
```

**Tu dis** : seul `inetutils-telnet` va partir. Côté Docker : `ok` partout, leur Docker du TP 7 est
déjà dans l'état décrit. Si une machine montre un changement sur Docker, on s'arrête et on regarde
avant d'appliquer.

```bash
ansible-playbook site.yml
# TASK [docker : La clé du dépôt de Docker]
# ok: [nora]  …  changed: [centrale]        ← si centrale n'avait pas Docker, il l'installe
# PLAY RECAP
# centrale : ok=13   changed=4  …
# nora     : ok=13   changed=1  …
ansible-playbook site.yml           # changed=0 partout : les rôles sont idempotents
```

**Ils voient**

```bash
which telnet          # plus rien
sudo docker ps        # leurs conteneurs du projet 2 tournent toujours
```

**Ils retiennent** : un rôle = `tasks/` + `defaults/`, rangé dans `roles/`. Les variables portent le
nom du rôle. Avant d'appliquer en production : `--check --diff`.

## 23:00 · Galaxy : les rôles et les collections des autres (8 min)

**Le but** : savoir où trouver le travail des autres, et l'installer proprement.

**Tu dis** : Galaxy (galaxy.ansible.com) est le dépôt public d'Ansible, comme Docker Hub pour les
images. On y trouve des **rôles** et des **collections**. Une collection, c'est un paquet de modules,
de rôles et de plugins, avec un nom en trois parties : `community.docker.docker_container`.
Ce qu'on a installé (`ansible-core`) n'a que les modules `ansible.builtin` : `apt`, `copy`, `file`…

**Je fais** : un rôle célèbre, juste pour le lire.

```bash
ansible-galaxy role install geerlingguy.docker -p /tmp/galaxy
ls /tmp/galaxy/geerlingguy.docker
# defaults  handlers  meta  tasks  templates  …
head -20 /tmp/galaxy/geerlingguy.docker/defaults/main.yml
```

**Tu dis** : le même rôle que le nôtre, écrit pour Debian, Ubuntu, Fedora…, avec des dizaines de
variables. On ne l'applique pas chez vous : on lit, on compare, et on décide si on lui fait confiance.

Puis les collections dont le projet aura besoin (Molecule, à 23:42), dans un fichier versionné :

```bash
nano requirements.yml
```

```yaml
# Les collections dont le projet a besoin, prises sur Galaxy.
collections:
  - name: community.docker
    version: 5.4.1
  - name: ansible.posix
    version: 2.2.2
```

```bash
ansible-galaxy collection install -r requirements.yml
# … community.docker:5.4.1 was installed successfully
# … ansible.posix:2.2.2 was installed successfully
ansible-galaxy collection list
# Collection       Version
# ansible.posix    2.2.2
# community.docker 5.4.1
```

> Si Galaxy ne répond pas : `pip install ansible==14.7.0` apporte d'un coup plus de cent
> collections, dont ces deux-là.

**Ils retiennent** : Galaxy = les rôles et les collections des autres. `requirements.yml` les liste,
avec leurs versions, comme `requirements.txt` en Python.

## 23:08 · Un inventaire par environnement (12 min)

**Le but** : tester sur la préproduction, puis livrer en production, avec les mêmes fichiers.

**Tu dis** : en entreprise, on ne livre jamais directement en production. On essaie d'abord sur la
**préproduction**, une copie. Ce soir : ma machine est la préproduction, les vôtres sont la
production. Même playbook, même rôles ; seuls l'inventaire et quelques variables changent.

**Je fais**

```bash
mkdir -p inventaires/preprod/group_vars/all inventaires/prod/group_vars/all
nano inventaires/preprod/hosts.ini       # le groupe [formateur] de inventaire.ini
nano inventaires/prod/hosts.ini          # le groupe [eleves]
rm inventaire.ini
```

```ini
# inventaires/preprod/hosts.ini
[formateur]
centrale ansible_host=203.0.113.x ansible_user=root
```

```ini
# inventaires/prod/hosts.ini
[eleves]
nora ansible_host=203.0.113.x ansible_user=root
omar ansible_host=203.0.113.x ansible_user=root
diane ansible_host=198.51.100.x ansible_user=ubuntu
…
```

Les variables de chaque environnement, dans `group_vars/all/` (`all` : toutes ses machines) :

```yaml
# inventaires/preprod/group_vars/all/env.yml
env_nom: préproduction
durcissement_jours_mot_de_passe: 365
```

```yaml
# inventaires/prod/group_vars/all/env.yml
env_nom: production
```

**Tu dis** : la préproduction est plus souple sur les mots de passe : sa valeur passe **devant**
celle du rôle (`defaults`, c'est le plus faible). En production, on garde celle du rôle : 90.

Dans `ansible.cfg`, l'inventaire par défaut devient la préproduction. Pour toucher la production, il
faudra l'écrire :

```ini
inventory = inventaires/preprod
```

Et le message d'accueil dit où on est (dans `site.yml`, la deuxième ligne du `content`) :

```yaml
          Mboa Market · {{ env_nom }}
```

```bash
ansible-inventory --graph                       # centrale seulement
ansible-playbook site.yml                       # la préproduction : centrale
# centrale : ok=13   changed=2  …                ← le message, et 365 jours
ansible-playbook -i inventaires/prod site.yml   # puis la production : eux
# nora     : ok=13   changed=1  …
```

**Ils voient**

```bash
cat /etc/motd
# Bonjour nora, cette machine est gérée par Ansible.
# Mboa Market · production
grep ^PASS_MAX_DAYS /etc/login.defs     # 90 chez eux ; 365 chez moi
```

**Ils retiennent** : un dossier d'inventaire par environnement, avec ses `group_vars`. La production
se vise exprès : `-i inventaires/prod`.

## 23:20 · Les secrets, avec ansible-vault (15 min) · défi, 1/2

**Le but** : mettre un secret dans le dépôt sans qu'on puisse le lire.

**Tu dis** : l'API de Mboa Market a besoin d'un jeton (le `MBOA_JETON` du projet 2). Un jeton différent
en préproduction et en production. Ces fichiers iront dans Git : le jeton ne peut pas y être en clair.
`ansible-vault` chiffre un fichier avec un mot de passe (AES-256). Le jeton de ce soir est faux, fait
pour la démonstration : on n'affiche jamais un vrai secret au projecteur.

**Je fais**

```bash
export EDITOR=nano
ansible-vault create inventaires/prod/group_vars/all/vault.yml
# New Vault password:            ← je tape le mot de passe : rien ne s'affiche
# Confirm New Vault password:
```

Dans nano qui s'ouvre :

```yaml
mboa_jeton: prod-9b3e7f42
```

```bash
cat inventaires/prod/group_vars/all/vault.yml
# $ANSIBLE_VAULT;1.1;AES256
# 35636630383536666463666236363132303334613631396233313163356634313266366132313735
# …
ansible-vault create inventaires/preprod/group_vars/all/vault.yml    # même mot de passe
#   mboa_jeton: preprod-2f8a6c1d
```

**Tu dis** : voilà ce qui part dans Git : illisible sans le mot de passe. Ansible le déchiffre en
mémoire, au moment de jouer.

Dans `site.yml`, une tâche de plus, à la fin :

```yaml
    - name: Le jeton de l'API, lisible par root seulement
      copy:
        dest: /etc/mboa/api.env
        content: "MBOA_JETON={{ mboa_jeton }}\n"
        mode: "0600"
      no_log: true
```

**Tu dis** : `mode: "0600"` : seul root lit le fichier. `no_log: true` : Ansible n'écrit pas le
contenu à l'écran, même en cas d'erreur.

```bash
ansible-playbook site.yml
# [ERROR]: Attempting to decrypt but no vault secrets found.     ← sans le mot de passe, rien
ansible-playbook site.yml --ask-vault-pass
# Vault password:
# TASK [Le jeton de l'API, lisible par root seulement] → changed: [centrale]
ansible-playbook -i inventaires/prod site.yml --ask-vault-pass
# changed: [nora] …
```

**Ils voient**

```bash
ls -l /etc/mboa/api.env         # -rw------- 1 root root … /etc/mboa/api.env
cat /etc/mboa/api.env           # Permission denied : il faut être root
sudo cat /etc/mboa/api.env      # MBOA_JETON=prod-9b3e7f42
```

Pour relire ou changer le secret :

```bash
ansible-vault view inventaires/prod/group_vars/all/vault.yml
ansible-vault edit inventaires/prod/group_vars/all/vault.yml
```

**Ils retiennent** : un secret va dans un fichier chiffré par `ansible-vault` ; le mot de passe du
coffre, lui, ne va jamais dans Git.

## 23:35 · ansible-lint relit le code (7 min)

**Le but** : un relecteur automatique, comme en CI.

**Je fais**

```bash
ansible-lint
# fqcn[action-core]: Use FQCN for builtin module actions (copy).
# site.yml:16:7 Use `ansible.builtin.copy` or `ansible.legacy.copy` instead.
# …
# Failed: 13 failure(s), 0 warning(s) in 10 files processed …
```

**Tu dis** : une seule règle, partout : `fqcn`, le nom complet. On a écrit `copy`, la bonne forme est
`ansible.builtin.copy` : la collection, puis le module. Avec des dizaines de collections installées,
`copy` pourrait être ambigu. On a écrit court pour aller vite ; ansible-lint sait corriger seul.

```bash
ansible-lint --fix
# Modified … files.
head -12 site.yml          # ansible.builtin.file, ansible.builtin.copy, et --- en tête
ansible-lint
# WARNING  Ignored exception … vault.yml … Decryption failed …   ← il ne lit pas le coffre : normal
# Passed: 0 failure(s), 0 warning(s) … Last profile that met the validation criteria was 'production'.
ansible-playbook -i inventaires/prod site.yml --ask-vault-pass --check   # rien ne change
```

**Ils retiennent** : `ansible-lint` avant chaque commit ; en CI, il bloque une PR mal écrite.

## 23:42 · Molecule teste le rôle (15 min) · défi, 2/2

**Le but** : tester un rôle sur une machine **neuve**, jetée après.

**Tu dis** : notre rôle marche chez vous. Mais vos machines ne sont pas neuves : elles ont un passé.
Molecule crée un conteneur Ubuntu 24.04 tout neuf, y applique le rôle, le rejoue pour vérifier
l'idempotence, vérifie le résultat, puis jette le conteneur. Trois petits fichiers, dans le rôle.

**Je fais**

```bash
cd roles/durcissement
mkdir -p molecule/default
nano molecule/default/molecule.yml
```

```yaml
driver:
  name: docker
platforms:
  - name: ubuntu
    image: ubuntu:24.04
    pre_build_image: false
ansible:
  env:
    ANSIBLE_ROLES_PATH: ${MOLECULE_PROJECT_DIRECTORY}/..
```

**Tu dis** : un conteneur `ubuntu:24.04` (Molecule y ajoute Python), et où trouver le rôle : le
dossier parent de celui où on lance Molecule, donc `roles/`.

```bash
nano molecule/default/converge.yml
```

```yaml
- name: Appliquer le rôle
  hosts: all
  roles:
    - durcissement
```

```bash
nano molecule/default/verify.yml
```

```yaml
- name: Vérifier
  hosts: all
  tasks:
    - name: La liste des paquets installés
      ansible.builtin.package_facts:

    - name: Les mises à jour automatiques sont là, telnet non
      ansible.builtin.assert:
        that:
          - "'unattended-upgrades' in ansible_facts.packages"
          - "'telnet' not in ansible_facts.packages"

    - name: Lire la durée des mots de passe
      ansible.builtin.command: grep "^PASS_MAX_DAYS" /etc/login.defs
      register: durcissement_mots_de_passe
      changed_when: false

    - name: 90 jours au plus
      ansible.builtin.assert:
        that: durcissement_mots_de_passe.stdout == "PASS_MAX_DAYS   90"
```

```bash
molecule test
# INFO  [default > create] Executing          ← le conteneur (1 à 2 minutes la première fois)
# INFO  [default > converge] Executing
# fatal: [ubuntu]: FAILED! => {"msg": "No package matching 'unattended-upgrades' is available"}
```

**Tu dis** (c'est le moment de la soirée) : **un vrai bogue**. Chez vous, `apt` avait déjà sa liste de
paquets. Sur une machine neuve, la liste est vide : il faut d'abord la mettre à jour. Nos machines ne
l'ont jamais montré ; Molecule l'a trouvé en deux minutes. Le jour où on installe un nouveau serveur,
le rôle aurait échoué.

**Je fais** : dans `tasks/main.yml`, la première tâche reçoit une ligne :

```yaml
- name: Les mises à jour de sécurité, installées toutes seules
  ansible.builtin.apt:
    name: unattended-upgrades
    state: present
    update_cache: true
```

```bash
molecule test
# INFO  [default > converge] … ubuntu : ok=6    changed=3  …
# INFO  [default > idempotence] … ubuntu : ok=6    changed=0  …   ← le deuxième passage : rien
# INFO  [default > verify] … "msg": "All assertions passed"
# INFO  [default > destroy] Executed: Successful
```

**Tu dis** : `molecule test` a tout fait : créer, appliquer, **rejouer pour l'idempotence**, vérifier,
détruire. Pour chercher un problème, on va pas à pas : `molecule converge`, puis `molecule login`
(on entre dans le conteneur), et `molecule destroy` à la fin.

```bash
cd ~/mboa-ansible
ansible-playbook -i inventaires/prod site.yml --ask-vault-pass    # le rôle corrigé, chez eux
```

**Ils retiennent** : Molecule teste un rôle sur une machine neuve, et vérifie l'idempotence tout
seul. Ce qui marche « chez moi » n'est pas testé.

## 23:57 · À retenir (3 min)

```text
~/mboa-ansible
├── ansible.cfg                  où sont l'inventaire, la clé, les rôles
├── requirements.yml             les collections de Galaxy, avec leurs versions
├── site.yml                     l'état voulu : deux rôles et trois tâches
├── inventaires/
│   ├── preprod/                 centrale ; env.yml ; vault.yml (chiffré)
│   └── prod/                    vos machines ; env.yml ; vault.yml (chiffré)
└── roles/
    ├── durcissement/            tasks, defaults, et molecule/ pour le tester
    └── docker/                  tasks, defaults
```

- Ansible = un nœud de contrôle, SSH, Python et des **modules**. Rien à installer chez les autres.
- Un playbook **décrit un état** : le relancer ne change rien (`changed=0`). Un module, pas `shell`.
- Un rôle range les tâches et leurs variables ; Galaxy partage rôles et collections.
- La préproduction d'abord, la production exprès (`-i inventaires/prod`), `--check --diff` avant.
- Les secrets dans `ansible-vault` ; le mot de passe du coffre jamais dans Git.
- `ansible-lint` relit, `molecule test` teste sur une machine neuve.

**Pour la suite** : ce dossier va dans un dépôt Git. Les `vault.yml` peuvent y aller : ils sont
chiffrés.

## Après le cours

- Ce qui reste sur leurs machines : `cowsay`, le message d'accueil, `/etc/mboa/api.env` (un faux
  jeton), les réglages du durcissement, plus de telnet. Rien n'empêche leurs TP.
- Quand centrale n'a plus besoin d'entrer chez eux, sur ton ordinateur : `bash connecter.sh retirer`.
  La clé d'Ansible n'ouvre plus aucun compte ; elle reste sur centrale, sans rien ouvrir.
- Le corrigé complet est dans le kit (`corrige/mboa-ansible`), sans `vault.yml` : ceux de ce soir
  sont chiffrés avec **ton** mot de passe.

## Si ça coince

| Ce que tu vois | Ce qui se passe | Ce que tu fais |
|---|---|---|
| `UNREACHABLE` sur une machine | éteinte, ou la clé d'Ansible pas encore posée | les autres continuent ; plus tard : `bash connecter.sh <prénom>` |
| `ERROR! … mapping values are not allowed here` | une indentation de travers, ou une tabulation | regarder la ligne indiquée ; deux espaces par cran |
| `Missing sudo password` | `become` sur un compte qui demande un mot de passe | le compte de `machines.csv` ; `preparer.sh` l'a mis sans mot de passe |
| `the role 'durcissement' was not found` | `roles_path` absent, ou lancé hors de `~/mboa-ansible` | `cd ~/mboa-ansible` ; la ligne `roles_path = roles` |
| `Attempting to decrypt but no vault secrets found` | le coffre sans mot de passe | ajouter `--ask-vault-pass` |
| Molecule : `Failed to find required executable "rsync"` | rsync manque sur centrale | `apt install -y rsync` |
| Molecule : `couldn't resolve module/action 'community.docker…'` | les collections manquent | `ansible-galaxy collection install -r requirements.yml` (depuis `~/mboa-ansible`) |
| Le terminal ne connaît plus `ansible` | l'environnement n'est pas activé | `source ~/ansible-venv/bin/activate` |

## Testé avant le cours

Tout ce déroulé a été joué de bout en bout, sur Ubuntu 24.04, avec les versions de l'installation
(ansible-core 2.21.7, ansible-lint 26.11.1, Molecule 26.12.0) : une centrale en root et trois
machines d'élèves comme les vôtres (root chez Contabo, `ubuntu` chez OVH), passées par le vrai
`preparer.sh`, avec Docker posé exactement comme au TP 7. Chaque sortie de ce document vient de ces
essais, y compris le bogue que Molecule trouve à 23:42.

Ce qui a été remplacé, parce que le bac à sable ne joint pas ces sites : `download.docker.com` (un
faux dépôt aux mêmes adresses, avec de faux paquets `docker-ce`), Galaxy (les deux collections sont
venues du paquet `ansible` 14.7.0 de PyPI, qui contient ces mêmes versions) et Docker Hub (une image
`ubuntu:24.04` construite localement). `ansible-galaxy role install geerlingguy.docker` n'a donc pas
pu être essayé : s'il échoue ce soir, passe, rien n'en dépend.
