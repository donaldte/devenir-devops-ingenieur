# Cours 10 · Ansible, l'intro : inventaires, playbooks et idempotence · le déroulé du formateur

> 🎬 **Le déroulé de la séance**, tel que le formateur l'a suivi pendant le cours enregistré : ce qu'il dit,
> ce qu'il tape, et ce qui s'affiche. Pendant la formation, `centrale` était la machine du formateur, et
> chaque élève avait `prénom.formationdevops.xyz` ; chez toi, c'est **ta** machine de labo et **ton** domaine.
> Les commandes `bash tp.sh …` du formateur deviennent `sudo ./labo.sh …` ([DEMARRER.md](../../../DEMARRER.md)).

**Mercredi 2 décembre 2026 · minuit à Douala (18 h à Montréal) · 2 heures sans pause · le labo : TP 10**

À la fin du cours, chaque élève :

1. sait à quoi sert Ansible et comment il marche : un nœud de contrôle, des machines gérées, SSH et
   Python, pas d'agent ;
2. écrit un **inventaire** : des machines, des groupes, des variables de connexion ;
3. lance des **commandes ad hoc** (`ping`, `command`, `setup`) ;
4. écrit et lance un **playbook** : des plays, des tâches, des modules, `become` ; et lit le
   `PLAY RECAP` ;
5. utilise des **variables** (`group_vars`, `inventory_hostname`) et un **template** ;
6. sait ce qu'est l'**idempotence**, la vérifie (le deuxième passage : `changed=0`) et corrige une
   tâche qui ne l'est pas.

**Comment lire ce déroulé.** Chaque bloc a la même forme : **Le but**, **Tu dis** (avec tes mots),
**Je fais** (sur ta VM, au projecteur ; après `#`, ce qui s'affiche), **Ils font** (la même chose sur
leur VM), **Ils retiennent**.

**Où taper.** Tout se fait dans le terminal de la VM, dans `~/tp10`. Toi sur centrale, eux sur la
leur. Le TP 10 leur donne le même labo qu'à toi.

## Le plan

| Heure | Bloc | Ticket |
|---|---|---|
| 0:00 | Accueil : pourquoi Ansible | |
| 0:10 | Les mots, et comment ça marche | |
| 0:20 | Le labo : trois machines, une clé | |
| 0:25 | L'inventaire | OPS-1001 |
| 0:45 | Les commandes ad hoc | |
| 0:55 | Le premier playbook | OPS-1002 |
| 1:15 | Variables et template | OPS-1003, OPS-1004 |
| 1:35 | L'idempotence | OPS-1005 |
| 1:50 | Vérifier, et à retenir | |

## Avant le cours (30 minutes avant, au moins)

1. **Installe le TP 10 sur toutes les machines**, depuis ton ordinateur, dans ton dossier du kit (là où
   il y a `tp.sh`, `machines.csv` et `tp/`) :

   ```bash
   bash tp.sh installer tp10
   # … TP 10 installé : Ansible, les machines web1, web2 et db1, 5 tickets dans /srv/mboamarket/tickets/tp10.md
   ```

   Compte deux à trois minutes par machine : il installe Ansible (`ansible-core`, d'Ubuntu) et
   construit l'image des trois petites machines. Il faut Docker sur la VM (celui du projet 2).
   **Ce qu'il ne touche pas** : le sshd de la VM, son pare-feu, la boutique du projet 2.

2. **Sur ta VM de démo**, vérifie le labo :

   ```bash
   sudo labo-verifier tp10                   # 0/5, normal
   sudo docker ps --filter label=labo=tp10   # tp10-web1, tp10-web2, tp10-db1 : Up
   ls ~/tp10                                 # ansible.cfg  motd.yml
   ansible --version | head -1               # ansible [core 2.16.3]
   ```

3. Garde à portée le corrigé (`corriges/tp10/`, dans ton kit). Il ne va jamais sur leurs machines.

---

## 0:00 · Accueil : pourquoi Ansible (10 min)

**Le but** : le problème avant l'outil.

**Tu dis**

- Jusqu'ici, on a configuré **une** machine à la main : des `apt install`, des fichiers dans `/etc`,
  des `sudo` dans l'ordre. Mboa Market grandit : deux serveurs web, une base, bientôt plus.
- À la main, sur dix machines : dix fois le travail, et des différences qu'on ne voit pas (« sur
  web2, j'avais oublié »). Et dans six mois, personne ne sait plus ce qui a été fait.
- L'idée : **décrire** l'état voulu dans des fichiers (dans Git, relus en PR, comme le code), et
  laisser un outil y amener les machines. On appelle ça la **gestion de configuration**, une partie de
  l'*Infrastructure as Code*.
- Ansible est l'outil le plus répandu pour ça. Ce soir : ses trois idées de base. L'inventaire (quelles
  machines), le playbook (quoi faire), l'idempotence (le refaire sans danger).

**Ils retiennent** : on ne configure plus une machine à la main ; on décrit son état, et on rejoue.

## 0:10 · Les mots, et comment ça marche (10 min)

**Le but** : le vocabulaire, une fois, au tableau.

**Tu dis** (dessine au tableau : ta VM à gauche, trois machines à droite, des flèches SSH)

| Mot | Ce que c'est |
|---|---|
| **nœud de contrôle** | la machine où Ansible est installé, et d'où on lance tout : ta VM |
| **machines gérées** | celles qu'on configure : `web1`, `web2`, `db1`. Rien à y installer, à part Python et un serveur SSH |
| **inventaire** | la liste des machines, rangées en groupes, avec comment les joindre |
| **module** | une action toute faite : `apt` (un paquet), `file` (un dossier), `copy` (un fichier)… |
| **tâche** | un module, avec ses paramètres et un nom |
| **play** | des tâches, pour un groupe de machines |
| **playbook** | un fichier YAML, avec un ou plusieurs plays |

- **Sans agent** : Ansible se connecte en **SSH** (comme toi), envoie un petit programme Python, le
  lance, récupère le résultat, et nettoie. Rien ne tourne en permanence sur les machines gérées.
- **Push** : c'est le nœud de contrôle qui pousse, quand **tu** lances la commande.
- Il réutilise tout ce qu'on sait déjà : les clés SSH, `known_hosts`, `sudo` (cours 3), le YAML
  (GitHub Actions).

**Ils retiennent** : Ansible = SSH + Python + des modules ; rien à installer sur les machines gérées.

## 0:20 · Le labo : trois machines, une clé (5 min)

**Le but** : savoir où on est, avant d'écrire quoi que ce soit.

**Tu dis** : sur chaque VM, le TP 10 a créé trois petites machines (des conteneurs, avec un serveur
SSH). On les joint seulement depuis la VM, sur `127.0.0.1`, chacune sur son port. On y entre avec le
compte `deploy` (il a `sudo`), et une clé faite pour le TP. Leurs empreintes sont déjà dans
`known_hosts` : pas de `yes/no`.

**Je fais**

```bash
cd ~/tp10
ls                                    # ansible.cfg  motd.yml
cat ansible.cfg
ssh -i ~/.ssh/tp10_ed25519 -p 2201 deploy@127.0.0.1 hostname     # web1
```

**Tu dis** : `ansible.cfg` est lu parce qu'il est **dans le dossier où on lance Ansible**. Il dit :
l'inventaire s'appelle `inventaire.ini`, et la clé, c'est `~/.ssh/tp10_ed25519`. Donc : toujours
lancer Ansible depuis `~/tp10`.

**Ils font** : la même chose. Chez eux aussi, `hostname` répond `web1`.

## 0:25 · L'inventaire (20 min) · OPS-1001

**Le but** : décrire les trois machines, et qu'Ansible les joigne toutes.

**Je fais** : `nano inventaire.ini`, en expliquant chaque ligne en l'écrivant.

```ini
# L'inventaire du TP 10 : les machines, leurs groupes, et comment les joindre.
[web]
web1 ansible_host=127.0.0.1 ansible_port=2201
web2 ansible_host=127.0.0.1 ansible_port=2202

[db]
db1 ansible_host=127.0.0.1 ansible_port=2203

[all:vars]
ansible_user=deploy
```

**Tu dis**

- `[web]`, `[db]` : des **groupes**. Une machine peut être dans plusieurs groupes. Il existe toujours
  le groupe `all` (toutes).
- `web1` : le **nom** qu'Ansible lui donne. `ansible_host` et `ansible_port` : comment la joindre. En
  vrai, on mettrait son nom DNS ou son IP, et le port 22.
- `[all:vars]` : des variables pour tout un groupe, ici pour `all` : le compte de connexion.

**Je fais**

```bash
ansible-inventory --graph
# @all:
#   |--@ungrouped:
#   |--@web:
#   |  |--web1
#   |  |--web2
#   |--@db:
#   |  |--db1
ansible web --list-hosts          # hosts (2): web1, web2
ansible all -m ping
# web1 | SUCCESS => { … "ping": "pong" }   (et web2, et db1)
```

**Tu dis** : `ping`, ici, ce n'est pas le ping réseau : Ansible se connecte en SSH, lance Python, et
répond `pong`. Si ça marche, tout marche : l'adresse, le port, le compte, la clé, Python.

**Ils font** : `inventaire.ini`, puis les trois commandes. Trois `SUCCESS` en vert.

**Si ça coince**

| Ce qu'ils voient | La cause, le remède |
|---|---|
| `[WARNING]: provided hosts list is empty` | ils ne sont pas dans `~/tp10` (pas d'`ansible.cfg`), ou le fichier ne s'appelle pas `inventaire.ini` |
| `Permission denied (publickey)` | `ansible_user=deploy` manque : Ansible essaie avec leur propre compte |
| `Connection refused` | une machine est arrêtée : `sudo docker start tp10-web1` |
| `Host key verification failed` | leur `known_hosts` a été modifié : `bash tp.sh installer tp10 <prénom>` le remet |

**Ils retiennent** : l'inventaire dit **quelles** machines et **comment** les joindre ; les groupes
permettent de viser une partie d'entre elles.

## 0:45 · Les commandes ad hoc (10 min)

**Le but** : une commande, sur plusieurs machines à la fois, sans fichier.

**Je fais**

```bash
ansible web -m command -a "hostname"                 # web1 | CHANGED | rc=0 >> web1   (et web2)
ansible all -m command -a "uptime"
ansible db1 -m setup -a "filter=ansible_distribution*"
# "ansible_distribution": "Ubuntu", "ansible_distribution_version": "24.04" …
ansible all -m command -a "whoami"                   # deploy, sur les trois
ansible all -b -m command -a "whoami"                # -b (become) : root, avec sudo
```

**Tu dis**

- `-m` : le module ; `-a` : ses arguments ; la cible : une machine, un groupe, ou `all`.
- `setup` : les **faits** (*facts*), tout ce qu'Ansible sait de la machine (système, IP, mémoire…).
  On s'en servira dans les playbooks.
- `-b`, c'est `become` : devenir root avec `sudo`, sur la machine gérée.
- Remarque `CHANGED` pour `command` : Ansible ne sait pas ce que fait ta commande, alors il dit
  toujours « changé ». Garde ça en tête : on en reparle à l'idempotence.
- L'ad hoc, c'est pour regarder ou dépanner. Pour configurer, on écrit un playbook : il reste, il se
  relit, il se rejoue.

**Ils font** : `hostname` sur `web`, et les faits de `db1`.

**Ils retiennent** : `ansible <cible> -m <module> -a "<arguments>"` ; `-b` pour root.

## 0:55 · Le premier playbook (20 min) · OPS-1002

**Le but** : le même travail, écrit dans un fichier, et rejouable.

**Je fais** : `nano site.yml`. Écris-le lentement : le YAML ne pardonne pas l'indentation (deux
espaces, jamais de tabulation).

```yaml
# site.yml : l'état voulu des machines de Mboa Market.
- name: Les bases, sur toutes les machines
  hosts: all
  become: true
  tasks:
    - name: L'outil htop
      ansible.builtin.apt:
        name: htop
        state: present
        update_cache: true
        cache_valid_time: 3600

    - name: Le dossier de Mboa Market
      ansible.builtin.file:
        path: /opt/mboa
        state: directory
        mode: "0755"
```

**Tu dis**

- Le fichier est une **liste de plays** (le tiret du début). Un play : un nom, des machines
  (`hosts`), `become` (sudo), puis ses tâches.
- Une tâche : un nom (qui s'affiche), un module (son nom complet, `ansible.builtin.apt`), ses
  paramètres.
- On ne dit pas « installe htop ». On dit « **htop doit être présent** » (`state: present`). Et
  « **/opt/mboa doit être un dossier** ». On décrit un état, pas des commandes.

**Je fais**

```bash
ansible-playbook site.yml
```

**Tu dis**, en lisant la sortie avec eux :

- `TASK [Gathering Facts]` : le module `setup`, tout seul, au début de chaque play ;
- pour chaque tâche et chaque machine : `ok` (déjà dans l'état voulu, rien à faire) ou `changed` (il a
  fallu changer quelque chose) ;
- le **PLAY RECAP** : le bilan par machine. `failed=0` partout : c'est réussi.

**Je fais** : relance la même commande.

```bash
ansible-playbook site.yml
# PLAY RECAP
# db1    : ok=3    changed=0    unreachable=0    failed=0 …
# web1   : ok=3    changed=0    unreachable=0    failed=0 …
# web2   : ok=3    changed=0    unreachable=0    failed=0 …
```

**Tu dis** : deuxième passage, `changed=0`. htop est déjà là, le dossier aussi : Ansible regarde,
constate, et ne touche à rien. Retenez ce mot pour la fin : idempotence.

**Ils font** : `site.yml`, lancé deux fois.

**Si ça coince**

| Ce qu'ils voient | La cause, le remède |
|---|---|
| `mapping values are not allowed here`, ou `did not find expected key` | l'indentation : deux espaces par niveau, alignés comme le modèle ; jamais de tabulation |
| `No package matching 'htop' is available` | le cache apt de la machine : `update_cache: true` manque |
| `Missing sudo password` ou `Permission denied` sur l'installation | `become: true` manque dans le play |

**Ils retiennent** : un playbook décrit un état ; le `PLAY RECAP` dit ce qui a changé.

## 1:15 · Variables et template (20 min) · OPS-1003, OPS-1004

**Le but** : une seule description, et pourtant un résultat adapté à chaque machine.

**Tu dis** : deux besoins. Chaque serveur web sert une page qui dit **son** nom. Et chaque machine a
un fichier de configuration avec **son** port : 8080 pour les web, 5432 pour la base.

**Je fais** : les variables de groupe.

```bash
mkdir -p group_vars templates
printf 'port_app: 8080\n' > group_vars/web.yml
printf 'port_app: 5432\n' > group_vars/db.yml
```

**Tu dis** : Ansible lit tout seul `group_vars/<groupe>.yml`, à côté de l'inventaire ou du playbook.
Une machine du groupe `web` a `port_app: 8080`.

**Je fais** : à la fin du premier play de `site.yml`, deux tâches de plus.

```yaml
    - name: Le dossier de la configuration
      ansible.builtin.file:
        path: /etc/mboa
        state: directory
        mode: "0755"

    - name: La configuration, avec le port du groupe
      ansible.builtin.copy:
        dest: /etc/mboa/app.conf
        content: "port={{ port_app }}\n"
        mode: "0644"
```

Puis le template, `nano templates/index.html.j2` :

```html
<h1>Mboa Market</h1>
<p>Servi par {{ inventory_hostname }}</p>
```

Et un **deuxième play**, à la fin de `site.yml`, pour les serveurs web seulement :

```yaml
- name: La page d'accueil, sur les serveurs web
  hosts: web
  become: true
  tasks:
    - name: Le dossier du site
      ansible.builtin.file:
        path: /var/www/mboa
        state: directory
        mode: "0755"

    - name: La page, différente sur chaque serveur
      ansible.builtin.template:
        src: templates/index.html.j2
        dest: /var/www/mboa/index.html
        mode: "0644"
```

```bash
ansible-playbook site.yml
ansible web -m command -a "cat /var/www/mboa/index.html"   # web2 : <p>Servi par web2</p>
ansible all -m command -a "cat /etc/mboa/app.conf"         # web : port=8080 ; db1 : port=5432
```

**Tu dis**

- `{{ … }}` : une variable (c'est du Jinja2). `inventory_hostname` est fournie par Ansible : le nom de
  la machine dans l'inventaire.
- `template` lit le fichier `.j2` **sur ta VM**, remplace les variables pour **chaque** machine, et
  écrit le résultat là-bas. `copy` avec `content:` fait pareil pour une ligne.
- Le deuxième play ne vise que `web` : `db1` n'a pas de page. Un playbook peut viser des groupes
  différents, play par play.

**Ils font** : `group_vars`, le template, les deux tâches et le deuxième play ; le playbook ; les
deux `cat`.

**Si ça coince** : `'port_app' is undefined` : `group_vars` n'est pas dans `~/tp10`, ou le fichier
ne porte pas le nom du groupe (`web.yml`, `db.yml`).

**Ils retiennent** : une tâche, plusieurs résultats ; c'est l'inventaire (les groupes, les noms) qui
fait la différence.

## 1:35 · L'idempotence (15 min) · OPS-1005

**Le but** : comprendre le mot, voir le piège, et le corriger.

**Tu dis** : **idempotent** veut dire qu'on peut lancer une fois, deux fois ou dix fois : le
résultat est le même. Au deuxième passage, rien ne change (`changed=0`). C'est ce qui permet de
rejouer un playbook sans peur : après une panne, sur une machine neuve, ou juste pour vérifier.

**Je fais** : le `motd.yml` donné par le TP.

```bash
cat motd.yml                     # une tâche shell : echo "Bienvenue…" >> /etc/motd
ansible-playbook motd.yml        # changed=1 partout
ansible-playbook motd.yml        # changed=1 partout, encore
ansible web1 -m command -a "cat /etc/motd"
# Bienvenue sur web1, une machine de Mboa Market
# Bienvenue sur web1, une machine de Mboa Market
```

**Tu dis**

- `shell` et `command` lancent une commande : Ansible ne sait pas ce qu'elle fait, ni si c'est déjà
  fait. Ici, `>>` **ajoute** une ligne à chaque passage. Dix passages, dix lignes.
- Les modules comme `apt`, `file`, `copy` ou `template` **décrivent un état** : ils regardent d'abord,
  et ne changent que s'il le faut. Préfère toujours un module à `shell`.

**Je fais** : corrige `motd.yml`, avec `copy` (il décrit le fichier **entier**) :

```yaml
    - name: Le message de bienvenue, une seule fois
      ansible.builtin.copy:
        dest: /etc/motd
        content: "Bienvenue sur {{ inventory_hostname }}, une machine de Mboa Market\n"
        mode: "0644"
```

```bash
ansible-playbook motd.yml --check --diff   # ce qui changerait, sans rien changer : les lignes en trop partent
ansible-playbook motd.yml                  # changed=1 : il réécrit le fichier
ansible-playbook motd.yml                  # changed=0 : idempotent
ansible web1 -m command -a "cat /etc/motd" # le message, une seule fois
```

**Tu dis**

- `--check` : la répétition à blanc, rien n'est changé ; `--diff` : montre la différence. À faire
  avant de lancer sur de vraies machines.
- Si tu dois vraiment utiliser `shell`, rends-le idempotent : `creates:` (ne pas relancer si un
  fichier existe), ou `changed_when:`. On le verra plus tard.
- La règle : **un playbook se lance deux fois ; la deuxième, `changed=0`.**

**Ils font** : le piège (deux passages, le `cat`), puis la correction, deux passages.

**Ils retiennent** : un module décrit un état, `shell` exécute une commande ; idempotent veut dire
que le deuxième passage ne change rien.

## 1:50 · Vérifier, et à retenir (10 min)

**Ils font**

```bash
sudo labo-verifier tp10
#   ✓  ★    OPS-1001  L'inventaire : trois machines, deux groupes
#   ✓  ★    OPS-1002  Le premier playbook : site.yml
#   ✓  ★★   OPS-1003  Une page par serveur web (un template)
#   ✓  ★★   OPS-1004  Les variables de groupe
#   ✓  ★★   OPS-1005  L'idempotence : un deuxième passage ne change rien
#   Score : 5/5
```

Le vérificateur relance leurs playbooks deux fois : c'est le deuxième passage qui compte. Ce qui
n'est pas fini en classe se finit à la maison (les tickets : `less /srv/mboamarket/tickets/tp10.md`).
Toi, tu suis la classe avec `bash tp.sh notes tp10`.

**À retenir** (dis-les, une phrase chacun) :

1. **L'inventaire** : quelles machines, en quels groupes, et comment les joindre.
2. **Ad hoc** pour regarder : `ansible <cible> -m <module> -a "…"`.
3. **Le playbook** décrit un état : des plays (quelles machines), des tâches (quel module).
4. **Les variables** (`group_vars`, `inventory_hostname`) et les **templates** adaptent une même
   description à chaque machine.
5. **L'idempotence** : on rejoue sans peur. Deuxième passage : `changed=0`. Un module plutôt que
   `shell`.

**La suite** : les handlers (redémarrer un service seulement si sa configuration a changé), les
rôles (ranger un playbook qui grandit), et Ansible pour déployer Mboa Market.

## Si ça casse pendant le cours

| Situation | Remède |
|---|---|
| un élève n'a pas `~/tp10`, ou pas `ansible` | `bash tp.sh installer tp10 <prénom>` (deux à trois minutes) |
| une machine ne répond plus (`Connection refused`) | `sudo docker start tp10-web1` (ou `tp10-web2`, `tp10-db1`) |
| un élève veut tout recommencer | `sudo labo-reinitialiser tp10` : `~/tp10` est mis de côté, trois machines neuves |
| `apt` échoue dans `site.yml` (réseau) | relancer : `update_cache` réessaie ; sinon, montrer sur ta VM et passer à la suite |
