# Déroulé de la séance · Docker Compose et Traefik : publier une application en HTTPS sur un vrai domaine

> **Le déroulé de la séance**, tel que le formateur l'a suivi pendant le cours enregistré : ce qu'il dit,
> ce qu'il tape, et ce qui s'affiche. Pendant la formation, `centrale` était la machine du formateur, et
> chaque élève avait `prénom.formationdevops.xyz` ; chez toi, c'est **ta** machine de labo et **ton** domaine.
> Les commandes `bash tp.sh …` du formateur deviennent `sudo ./labo.sh …` ([DEMARRER.md](../../../../DEMARRER.md)).

**Samedi 21 novembre 2026 · minuit à Douala (18 h à Montréal) · 3 heures sans pause · 36 diapos · Module 2, leçon 2**

Trois parties, dans l'ordre que tu as demandé : les **réseaux avec Docker seul** (deux conteneurs qui s'appellent par leur nom), puis les **volumes**, puis **Docker Compose**. Un seul fil rouge : la boutique Mboa Market version 2, en trois conteneurs (nginx → l'API → PostgreSQL). Chaque partie finit par ses tickets du TP 8, rangés comme les autres dans `/srv/mboamarket/tickets/`.

À la fin de la soirée, chaque élève :

1. explique pourquoi `localhost` ne marche pas entre deux conteneurs, et comment Docker les branche (un pont, une IP, un câble virtuel) ;
2. fait parler deux conteneurs par leur nom sur un réseau qu'il a créé, dans les deux sens, et sait pourquoi le réseau par défaut n'a pas de noms ;
3. sait qu'entre conteneurs on ne publie aucun port, et qu'une seule porte s'ouvre, sur `127.0.0.1` ;
4. choisit entre volume nommé, bind mount et tmpfs, connaît les pièges (PostgreSQL 18, `init.sql`, `rm -f`), et sait sauvegarder et restaurer une base ;
5. décrit toute la boutique dans un `compose.yaml` (services, réseaux front et back, volume, healthchecks, `depends_on`), la lance, la suit, et sait ce que `down -v` détruit.

**Comment lire ce déroulé.** Chaque bloc a la même forme :

- **Le but** : ce qu'ils doivent avoir compris à la fin du bloc.
- **Tu dis** : l'explication, à dire avec tes mots.
- **Tu montres** : les commandes à taper. Après `#`, ce qui s'affiche ou ton commentaire.
- **Ils retiennent** : à répéter à la fin du bloc.

**Où taper** : **[centrale]** = ton terminal sur centrale, **connecté comme un élève** : `ssh labo-centrale`, puis `sudo -iu centrale`. Tu es alors dans `/home/centrale`, avec `~/tp08/boutique` comme eux.

**Ce qui a été testé.** Tout a été joué de bout en bout avec Docker Engine 29.9 et Docker Compose 5.7 sur Ubuntu 24.04, avec le kit du TP 8 (le vérificateur passe de 0/6 à 6/6). Les sorties après `#` sont réelles ; sur centrale, **les adresses IP, les identifiants de conteneurs et les heures seront différents**. Une limite : Docker Hub était fermé dans le bac à sable. `alpine:3.22` est la vraie image (depuis l'archive officielle d'Alpine) ; `postgres:18-alpine` et `nginx:1.30-alpine` ont été remplacées par des équivalents (le même script de démarrage que l'image officielle de PostgreSQL 18, donc les mêmes messages ; nginx d'Ubuntu). Les tailles d'images ne sont donc pas notées.

## Le plan

| Heure | À Douala | Durée | Bloc | Diapos |
|---|---|---|---|---|
| 0:00 | minuit | 8 min | Accueil, Docker sur toutes les VM ?, le fil rouge | 1–3 |
| | | | **Partie 1 · Réseaux, Docker seul** | |
| 0:08 | 00 h 08 | 7 min | **localhost, le piège** | 4–5 |
| 0:15 | 00 h 15 | 7 min | **Sous le capot** : un pont, une IP, un câble | 6 |
| 0:22 | 00 h 22 | 20 min | **Trois démos** : le réseau par défaut, un réseau à toi et son DNS, l'isolation | 7–10 |
| 0:42 | 00 h 42 | 13 min | **La boutique à la main** : la base et l'API ; pas de `-p` | 11–14 |
| 0:55 | 00 h 55 | 12 min | **Exercices** : OPS-801 et OPS-802 | 15 |
| | | | **Partie 2 · Volumes** | |
| 1:07 | 01 h 07 | 8 min | **Sans volume, tout se perd** | 16–17 |
| 1:15 | 01 h 15 | 12 min | **Les trois montages**, puis un volume nommé | 18–19 |
| 1:27 | 01 h 27 | 6 min | **Les pièges** | 20 |
| 1:33 | 01 h 33 | 6 min | **Sauvegarder et restaurer** | 21 |
| 1:39 | 01 h 39 | 8 min | **Exercice** : OPS-803 | 22 |
| | | | **Partie 3 · Docker Compose** | |
| 1:47 | 01 h 47 | 10 min | **Pourquoi Compose**, le fichier | 23–25 |
| 1:57 | 01 h 57 | 10 min | **Démo** : `up`, et l'ordre de démarrage | 26–27 |
| 2:07 | 02 h 07 | 8 min | **Front et back**, les noms | 28–29 |
| 2:15 | 02 h 15 | 8 min | **Le cycle de vie**, les secrets | 30–31 |
| 2:23 | 02 h 23 | 10 min | **Bonus : trois API** ; **l'exercice d'incendie** | 32–33 |
| 2:33 | 02 h 33 | 20 min | **TP 8** : OPS-804 en classe | 34 |
| 2:53 | 02 h 53 | 7 min | À retenir, la suite, les questions | 35–36 |

## Avant le cours (25 minutes)

1. **Le TP 8 sur toutes les machines.** Dézippe `cours-06-kit.zip` à côté de `tp.sh` : il ajoute `tp/tp08/` (et `corriges/`, qui reste sur ton ordinateur). Puis, dans Git Bash :
   ```bash
   bash tp.sh installer tp08          # quelques secondes par machine
   bash tp.sh notes tp08              # tout le monde à 0/6
   bash tp.sh notes tp07              # la colonne 701 : qui a déjà Docker ?
   ```
   Chaque machine reçoit les tickets dans `/srv/mboamarket/tickets/tp08.md`, et la boutique dans `~/tp08/boutique`. L'installateur n'installe pas Docker et ne touche à aucun conteneur.
2. **Qui n'a pas encore Docker ?** La colonne 701 de `tp.sh notes tp07`. Ceux-là font OPS-701 en arrivant (les commandes de la diapo 26 du cours 5, cinq minutes) : sans Docker, pas de TP 8.
3. **Les images sur centrale**, pour que les démos n'attendent pas (environ 400 Mo de plus que mercredi) :
   ```bash
   for image in postgres:18-alpine nginx:1.30-alpine alpine:3.22 python:3.12 python:3.12-slim; do sudo docker pull "$image"; done
   ```
4. **L'image de l'API, construite à l'avance** (comme élève, sur centrale), pour que le `docker build` de 0:42 soit instantané :
   ```bash
   cd ~/tp08/boutique && sudo docker build -t mboa-api:2.0 api
   ```
   Ne crée **pas** `db.env` : tu le fais devant eux.
5. **La place est libre ?** `sudo docker ps -a` et `sudo docker network ls` : aucun conteneur `un`, `deux`… `db`, `api`, aucun réseau `labo` ni `boutique`. Le conteneur `mboa-api` de mercredi peut rester (il publie sur 127.0.0.1:8081). La boutique Docker publie sur **127.0.0.1:8082** : le **8080 est déjà pris** sur chaque VM par la boutique du TP 5, que le nginx HTTPS du projet 1 sert. Vérifie : `sudo ss -ltnp | grep -E ':808[0-2]'`.
6. **Deux fenêtres** : PowerShell sur ton ordinateur, et `ssh labo-centrale` puis `sudo -iu centrale`. Ouvre aussi `corriges/tp08/compose.yaml` sur ton ordinateur : tu le colleras à 1:47.

---

# 0:00 · Accueil (8 min) · diapos 1 à 3

**Tu dis** : « Mercredi, on a construit **un** conteneur, proprement. Une vraie application, c'est plusieurs conteneurs qui travaillent ensemble : un serveur web devant, le code au milieu, une base de données derrière. Ce soir, trois questions : comment ils se **trouvent** (le réseau), comment les données **survivent** (les volumes), et comment on décrit tout ça **dans un fichier** (Compose). On fait tout à la main d'abord, avec `docker` seul. Compose arrive à la fin : vous comprendrez chaque ligne de son fichier, parce que vous l'aurez tapée à la main avant. »

**Tu montres** (diapo 3) : l'arbre du dossier.

```bash
ls -R ~/tp08/boutique
# api/  (app.py, Dockerfile, requirements.txt) · db/init.sql · web/default.conf · db.env.exemple · compose.yaml
```

« L'API passe en version 2 : elle range ses produits dans PostgreSQL, un **autre** conteneur. Elle lit les mêmes variables que l'image postgres (`POSTGRES_USER`, `POSTGRES_DB`, `POSTGRES_PASSWORD`) : un seul fichier `db.env` servira aux deux. »

---

# Partie 1 · Réseaux, Docker seul (0:08 → 1:07)

## 0:08 · localhost, le piège (7 min) · diapos 4 et 5

**Le but** : comprendre pourquoi un conteneur ne joint pas l'autre par `localhost`.

**Tu dis** : « Sur une VM, l'API et la base sont sur la même machine : l'API appelle `localhost:5432`, et ça marche. Dans des conteneurs, chacun a **son** réseau à lui : sa carte, son IP, et son `localhost`, qui ne contient que lui. C'est le namespace réseau de mercredi. L'API qui appelle `localhost:5432` frappe à sa propre porte : personne. »

Montre la sortie de la diapo (elle est réelle) ; tu la feras **en vrai** à 0:50, quand la boutique tournera.

**Ils retiennent** : un conteneur en appelle un autre par son **nom**, sur un réseau commun. Jamais `localhost`, jamais une IP.

## 0:15 · Sous le capot (7 min) · diapo 6

**Le but** : voir qu'un réseau Docker est un petit réseau privé, comme ceux du cours 4.

**Tu dis** : « Docker crée sur ta VM un **pont** (bridge) : un switch virtuel. Chaque conteneur reçoit une carte `eth0`, une IP dans le réseau du pont, et un câble virtuel (`veth`) jusqu'au pont. Pour sortir sur Internet : du NAT, exactement comme ta box à la maison. Pour entrer depuis dehors : seulement par `-p`, qui passe avant ufw (le piège de mercredi). »

**Tu montres** [centrale] :

```bash
ip -br addr | grep -E 'docker0|br-'
# docker0          UP             172.17.0.1/16      ← le réseau par défaut, « bridge »
# br-3df3608d396c  UP             172.22.0.1/16      ← un réseau créé (son nom : l'ID du réseau)
sudo docker network ls
# bridge, host, none : les trois de base
```

« Trois pilotes à connaître : `bridge` (le défaut), `host` (le conteneur partage le réseau de la VM : plus d'isolation), `none` (aucun réseau). »

**Ils retiennent** : un réseau Docker = un pont, un CIDR, une passerelle en `.1`, du NAT pour sortir.

## 0:22 · Trois démos (20 min) · diapos 7 à 10

**Le but** : voir de leurs yeux ce qui marche et ce qui ne marche pas. C'est le ticket OPS-801 : **ils tapent en même temps que toi**.

### Démo 1 · Le réseau par défaut (5 min) · diapo 7

```bash
sudo docker run -d --name un alpine:3.22 sleep 1d
sudo docker run -d --name deux alpine:3.22 sleep 1d
sudo docker exec un ping -c 1 deux
# ping: bad address 'deux'                    ← « je ne connais pas ce nom »
sudo docker exec deux hostname -i
# 172.17.0.4
sudo docker exec un ping -c 1 172.17.0.4      # mets l'IP que tu viens de lire
# 64 bytes from 172.17.0.4: seq=0 ttl=64 time=0.158 ms
```

**Tu dis** : « Par l'IP, oui ; par le nom, non. Le réseau par défaut est l'ancien réseau de Docker, gardé pour la compatibilité : **il n'a pas de DNS**. Et l'IP change à chaque conteneur recréé : on ne l'écrit jamais dans une config. » Les noms font au moins deux lettres : `--name a` est refusé (`name must be at least 2 characters`), d'où `un` et `deux`.

### Démo 2 · Un réseau à toi (6 min) · diapos 8 et 9

```bash
sudo docker network create labo
sudo docker run -d --name trois --network labo alpine:3.22 sleep 1d
sudo docker run -d --name quatre --network labo alpine:3.22 sleep 1d
sudo docker exec trois ping -c 1 quatre
# PING quatre (172.19.0.3): 56 data bytes
# 64 bytes from 172.19.0.3: seq=0 ttl=64 time=0.098 ms
sudo docker exec quatre ping -c 1 trois       # l'autre sens
# 64 bytes from 172.19.0.2: seq=0 ttl=64 time=0.088 ms
sudo docker exec trois cat /etc/resolv.conf
# nameserver 127.0.0.11
sudo docker exec trois nslookup quatre
# Server:    127.0.0.11
# Name:      quatre
# Address:   172.19.0.3
```

**Tu dis** : « Un seul changement : `--network labo`. Sur un réseau **créé**, Docker met dans chaque conteneur un petit DNS, à l'adresse `127.0.0.11`. Il connaît le nom de chaque conteneur du réseau. Les deux sens marchent : le réseau ne choisit pas qui appelle qui ; c'est le **port qui écoute** qui décide. Pour un nom qu'il ne connaît pas (google.com), il passe la question au DNS de la VM. »

Si tu as le temps (sinon c'est dans le support) : un deuxième nom.

```bash
sudo docker run -d --name six --network labo --network-alias base alpine:3.22 sleep 1d
sudo docker exec trois ping -c 1 base
# PING base (172.19.0.4): 56 data bytes
```

### Démo 3 · L'isolation (6 min) · diapo 10

```bash
sudo docker network create labo-isole
sudo docker run -d --name cinq --network labo-isole alpine:3.22 sleep 1d
sudo docker exec cinq ping -c 1 quatre
# ping: bad address 'quatre'
sudo docker exec quatre hostname -i
# 172.19.0.3
sudo docker exec cinq ping -c 1 -W 2 172.19.0.3
# 1 packets transmitted, 0 packets received, 100% packet loss   ← même par l'IP
sudo docker network connect labo cinq         # un deuxième câble, sans redémarrer
sudo docker exec cinq ping -c 1 quatre
# 64 bytes from 172.19.0.3: seq=0 ttl=64 time=0.097 ms
sudo docker exec cinq hostname -i
# 172.20.0.2 172.19.0.4                       ← une adresse par réseau
sudo docker network disconnect labo cinq
```

**Tu dis** : « Un réseau est une pièce fermée : Docker bloque le trafic entre deux réseaux. Un conteneur peut être dans plusieurs pièces : c'est comme ça qu'on protégera la base, avec Compose. »

**Range** (des `-f` sans risque : ces conteneurs n'ont aucune donnée) :

```bash
sudo docker rm -f un deux trois quatre cinq six
sudo docker network rm labo labo-isole
```

**Ils retiennent** : toujours un réseau créé ; on s'appelle par le nom ; deux réseaux ne se voient pas.

## 0:42 · La boutique à la main (13 min) · diapos 11 à 14

**Le but** : l'API trouve sa base par son nom, sans aucun port publié.

**Tu montres** [centrale] (diapo 11) :

```bash
cd ~/tp08/boutique
cp db.env.exemple db.env && chmod 600 db.env
sed -i "s/^POSTGRES_PASSWORD=.*/POSTGRES_PASSWORD=$(openssl rand -hex 16)/" db.env
ls -l db.env
# -rw------- 1 centrale centrale … db.env      ← toi seul ; et on ne l'affiche jamais à l'écran
sudo docker build -t mboa-api:2.0 api           # instantané : construite avant le cours
sudo docker network create boutique
sudo docker run -d --name db --network boutique --env-file db.env postgres:18-alpine
sudo docker run -d --name api --network boutique --env-file db.env -e MBOA_DB_HOST=db mboa-api:2.0
sleep 8; sudo docker ps --format '{{.Names}}  {{.Status}}  {{.Ports}}'
# api  Up 7 seconds (healthy)  8000/tcp
# db  Up 7 seconds  5432/tcp                     ← 8000/tcp, 5432/tcp : rien n'est publié
```

**Tu dis** : « `--env-file` : les variables viennent d'un fichier, pas de la ligne de commande, qui finit dans l'historique. `MBOA_DB_HOST=db` : l'API cherche sa base à l'adresse `db`, le nom du conteneur. `healthy` : le HEALTHCHECK de l'image (mercredi) interroge `/sante`, qui fait un `SELECT 1` dans la base. »

**Tu montres** (diapo 12) : on teste depuis un troisième conteneur, sur le même réseau.

```bash
sudo docker run --rm --network boutique alpine:3.22 wget -qO- http://api:8000/sante
# {"etat":"ok"}
sudo docker run --rm --network boutique alpine:3.22 wget -qO- http://api:8000/
# {"service":"mboa-api","version":"2.0","conteneur":"dad924f3a57c","base":"db","uid":10001}
sudo docker exec api python3 -c "import socket; print(socket.gethostbyname('db'))"
# 172.19.0.2                                     ← l'API trouve sa base par son nom
sudo docker exec db ping -c 1 api                # et la base voit l'API
# 64 bytes from 172.19.0.3: seq=0 ttl=64 time=0.120 ms
```

**Maintenant, le piège de 0:08, en vrai** :

```bash
sudo docker run -d --name api-local --network boutique --env-file db.env -e MBOA_DB_HOST=localhost mboa-api:2.0
sleep 5; sudo docker run --rm --network boutique alpine:3.22 wget -qO- http://api-local:8000/sante
# wget: server returned error: HTTP/1.1 503 SERVICE UNAVAILABLE
sudo docker exec api-local python3 -c "import urllib.request as u, urllib.error as e
try: u.urlopen('http://127.0.0.1:8000/sante')
except e.HTTPError as r: print(r.read().decode())"
# {"etat":"ko","raison":"connection failed: connection to server at \"127.0.0.1\", port 5432 failed: Connection refused …"}
sudo docker rm -f api-local
```

**Tu dis** (diapo 13) : « Aucun `-p`, et tout se parle. Entre conteneurs d'un même réseau, on appelle **le port du conteneur** directement : `db:5432`, `api:8000`. Le `-p`, c'est une **porte vers dehors**. Un `-p 5432:5432` sur une base, c'est ta base sur Internet, en passant avant ufw : des bases MongoDB, Redis, Elasticsearch se font vider chaque jour comme ça. Et `EXPOSE` dans un Dockerfile n'ouvre rien : c'est de la documentation. »

Diapo 14 : l'aide-mémoire, à lire avec eux (une minute). « `docker inspect` ne donne plus `.NetworkSettings.IPAddress` depuis Docker 29 : `hostname -i` dans le conteneur, c'est plus simple. »

**Ils retiennent** : `MBOA_DB_HOST=db` ; entre conteneurs, pas de `-p` ; une seule porte, sur `127.0.0.1`.

## 0:55 · Exercices : OPS-801 et OPS-802 (12 min) · diapo 15

**Tu montres** : `less /srv/mboamarket/tickets/tp08.md`, `nano ~/tp08/reponses.txt`, `sudo labo-verifier tp08`.

**Tu dis** : « OPS-801 : refaites les trois démos et répondez aux six questions, une réponse après chaque `=`. OPS-802 : la boutique à la main, comme je viens de le faire. Le vérificateur garde OPS-802 et OPS-803 **acquis** une fois validés : on supprimera la boutique à la main quand Compose prendra le relais. »

Les erreurs que tu vas voir : un `-p` en trop ; `--network boutique` oublié sur l'un des deux ; `db.env` encore lisible par tous (`chmod 600`) ; le mot de passe d'exemple `a-changer` (la commande `sed`).

---

# Partie 2 · Volumes (1:07 → 1:47)

## 1:07 · Sans volume, tout se perd (8 min) · diapos 16 et 17

**Le but** : voir qu'un conteneur recréé repart de zéro.

**Tu montres** [centrale] :

```bash
sudo docker run --rm --network boutique alpine:3.22 wget -qO- \
    --header 'Content-Type: application/json' \
    --post-data '{"nom": "Savon", "prix": 450}' http://api:8000/produits
# {"id":1,"nom":"Savon","prix":450,"cree_le":"2026-11-21T18:22:18+00:00"}
sudo docker stop db && sudo docker rm db
sudo docker run -d --name db --network boutique --env-file db.env postgres:18-alpine
sleep 4; sudo docker run --rm --network boutique alpine:3.22 wget -qO- http://api:8000/produits
# []                                               ← le savon a disparu
sudo docker volume ls
# DRIVER    VOLUME NAME
# local     d8225a68faad6528e468671532083f1e60ea8044a2313011223921b836e0c7be
# local     f9b4406e4c8a954784928b77b31ce7a48b8a4dbca3eac039a47ee823fdc6068f
```

**Tu dis** : « Ces noms en hexadécimal sont des **volumes anonymes**. L'image postgres déclare `VOLUME` : Docker en crée un neuf à chaque conteneur, et garde l'ancien, orphelin. Le savon est dans l'un d'eux, mais lequel ? Personne ne sait. Une donnée qui compte a un **nom**. »

« Et j'ai fait `docker stop` avant `docker rm` : une base, on l'arrête proprement. `docker rm -f`, c'est débrancher la prise. »

## 1:15 · Les trois montages, puis un volume nommé (12 min) · diapos 18 et 19

**Tu dis** (diapo 18) : « Trois façons de donner un dossier à un conteneur. Le **volume nommé** : Docker le gère, dans `/var/lib/docker/volumes/` ; c'est pour les données d'une base. Le **bind mount** : un fichier ou un dossier de la VM, tel quel ; c'est pour une config, un script, et souvent en lecture seule (`:ro`). Le **tmpfs** : en mémoire, rien sur le disque ; pour le jetable. Le même `-v` fait les deux premiers : un mot (`pgdata`), c'est un volume ; un chemin (`./…` ou `/…`), c'est un bind mount. »

**Tu montres** (diapo 19) :

```bash
sudo docker volume create pgdata
sudo docker stop db && sudo docker rm db
sudo docker run -d --name db --network boutique --env-file db.env \
    -v pgdata:/var/lib/postgresql \
    -v ./db/init.sql:/docker-entrypoint-initdb.d/init.sql:ro \
    postgres:18-alpine
sleep 5; sudo docker run --rm --network boutique alpine:3.22 wget -qO- http://api:8000/produits
# [{"id":1,"nom":"Savon de Marseille","prix":450,…},{"id":2,"nom":"Riz parfumé 5 kg",…},{"id":3,"nom":"Huile de palme 1 L",…}]
sudo docker run --rm --network boutique alpine:3.22 wget -qO- \
    --header 'Content-Type: application/json' \
    --post-data '{"nom": "Savon noir", "prix": 600}' http://api:8000/produits
# {"id":4,"nom":"Savon noir","prix":600,"cree_le":"2026-11-21T18:22:58+00:00"}
sudo docker stop db && sudo docker rm db       # puis exactement le même docker run
sudo docker run -d --name db --network boutique --env-file db.env \
    -v pgdata:/var/lib/postgresql \
    -v ./db/init.sql:/docker-entrypoint-initdb.d/init.sql:ro \
    postgres:18-alpine
sudo docker logs db 2>&1 | grep Skipping
# PostgreSQL Database directory appears to contain a database; Skipping initialization
sleep 3; sudo docker run --rm --network boutique alpine:3.22 wget -qO- http://api:8000/produits
# … les 4 produits, Savon noir compris
sudo docker volume inspect pgdata --format '{{.Mountpoint}}'
# /var/lib/docker/volumes/pgdata/_data
sudo ls /var/lib/docker/volumes/pgdata/_data
# 18                                               ← PostgreSQL 18 range sa base dans 18/docker
```

**Tu dis** : « `init.sql` a posé les trois premiers produits, **au premier démarrage seulement** : le volume était vide. Au deuxième, la base existait : « Skipping initialization ». Le conteneur est neuf, la base est la même. »

**Ils retiennent** : une donnée qui compte vit dans un volume nommé ; une config, dans un bind mount en `:ro`.

## 1:27 · Les pièges (6 min) · diapo 20

**Tu dis** les six, et montres les deux premiers en vrai.

```bash
# 1. PostgreSQL 18 : le volume se monte sur /var/lib/postgresql (plus …/data)
sudo docker run --rm --env-file db.env -v /var/lib/postgresql/data postgres:18-alpine
# Error: in 18+, these Docker images are configured to store database data in a
#        format which is compatible with "pg_ctlcluster" …
#        Counter to that, there appears to be PostgreSQL data in:
#          /var/lib/postgresql/data (unused mount/volume)
# 2. un bind mount d'un fichier qui n'existe pas : Docker crée un DOSSIER, à root
sudo docker run --rm -v ./absent.conf:/etc/absent.conf alpine:3.22 ls -ld /etc/absent.conf
# drwxr-xr-x    2 root     root          4096 … /etc/absent.conf
ls -ld absent.conf
# drwxr-xr-x 2 root root 4096 … absent.conf
sudo rmdir absent.conf
```

« Les tutoriels d'avant 2025 montent tous `/var/lib/postgresql/data` : avec la 18, l'image refuse de démarrer. Trois autres pièges : `init.sql` modifié après coup ne change rien (le volume n'est plus vide) ; `docker rm -f` sur une base, c'est une coupure de courant (elle se répare au démarrage, mais les numéros de produits sautent de 32) ; et `docker volume prune --all` supprime aussi les volumes **nommés** qui ne servent pas en ce moment. Le sixième, vous le connaissez : `-v /:/hote` ou le socket de Docker dans un conteneur, c'est être root sur la VM. »

## 1:33 · Sauvegarder et restaurer (6 min) · diapo 21

**Tu dis** : « Une sauvegarde qu'on n'a jamais restaurée n'existe pas. Pour une base : **pg_dump**, pendant qu'elle tourne. Il écrit du SQL, qu'on rejoue avec `psql`. »

```bash
sudo docker exec db pg_dump -U mboa -d boutique --clean --if-exists \
    > ~/tp08/sauvegardes/boutique-$(date +%F-%H%M).sql
head -n 2 ~/tp08/sauvegardes/boutique-*.sql
# --
# -- PostgreSQL database dump
grep -c 'Savon noir' ~/tp08/sauvegardes/boutique-*.sql
# 1
# la restauration : -i, le fichier entre par l'entrée standard
sudo docker exec -i db psql -U mboa -d boutique < ~/tp08/sauvegardes/boutique-….sql
```

« `--clean --if-exists` : la sauvegarde supprime puis recrée la table, au lieu de se battre avec celle qui existe. Le dossier `~/tp08/sauvegardes` est en 700 : une sauvegarde, c'est **toutes** tes données. La copie brute du volume avec `tar` (sur la diapo) marche aussi, mais **base arrêtée** seulement. »

## 1:39 · Exercice : OPS-803 (8 min) · diapo 22

**Tu dis** : « OPS-803 : ce que je viens de faire. La preuve pour le vérificateur : un produit **plus ancien** que le conteneur `db`. Une fois validé, rangez la boutique à la main. »

Toi aussi, range la tienne, pour laisser la place à Compose :

```bash
sudo docker stop api db && sudo docker rm api db
sudo docker network rm boutique
```

(Le volume `pgdata` peut rester : Compose créera le sien, `boutique_pgdata`.)

---

# Partie 3 · Docker Compose (1:47 → 3:00)

## 1:47 · Pourquoi Compose, le fichier (10 min) · diapos 23 à 25

**Tu dis** (diapo 24) : « Pour la boutique complète, il faut six commandes, dans le bon ordre, avec toutes leurs options. Personne ne les retient, et personne ne les tape deux fois pareil. Compose les écrit **une fois**, dans un fichier qui va dans Git : `compose.yaml`. `docker compose` est le plugin installé avec Docker (OPS-701) ; `docker-compose` avec un tiret, l'ancien, est mort depuis 2023. Et plus de `version:` en haut du fichier. »

**Tu montres** (diapo 25) : `nano ~/tp08/boutique/compose.yaml`. Le service `db` est déjà complet : lis-le ligne par ligne avec eux, et traduis chaque clé en option de `docker run` (`env_file` = `--env-file`, `volumes` = `-v`, `networks` = `--network`, `restart` = `--restart`, `ports` = `-p`). Puis **colle** les services `api` et `web`, et les `networks`, depuis `corriges/tp08/compose.yaml` sur ton ordinateur (le même texte que la diapo).

« Le YAML se lit à l'indentation : deux espaces, jamais de tabulation. `build: ./api` construit l'image, `image: mboa-api:2.0` lui donne son nom. `MBOA_DB_HOST: db` : `db`, c'est le nom du **service**, qui devient son nom sur le réseau. »

## 1:57 · Démo : up, et l'ordre de démarrage (10 min) · diapos 26 et 27

```bash
cd ~/tp08/boutique
sudo docker compose config --quiet && echo "fichier valide"
# fichier valide
sudo docker compose up -d --build
#  Network boutique_front Created
#  Network boutique_back Created
#  Volume boutique_pgdata Created
#  Container boutique-db-1 Started
#  Container boutique-db-1 Healthy
#  Container boutique-api-1 Started
#  Container boutique-api-1 Healthy
#  Container boutique-web-1 Started
sudo docker compose ps
# NAME             IMAGE                …   SERVICE   STATUS                    PORTS
# boutique-api-1   mboa-api:2.0         …   api       Up 5 seconds (healthy)    8000/tcp
# boutique-db-1    postgres:18-alpine   …   db        Up 11 seconds (healthy)   5432/tcp
# boutique-web-1   nginx:1.30-alpine    …   web       Up Less than a second     127.0.0.1:8082->80/tcp
curl -s http://127.0.0.1:8082/
# {"service":"mboa-api","version":"2.0","conteneur":"74f056bfaca2","base":"db","uid":10001}
curl -s http://127.0.0.1:8082/produits
# [{"id":1,"nom":"Savon de Marseille",…},{"id":2,…},{"id":3,…}]
sudo docker compose logs api | tail -n 3
```

**Tu dis** : « Le port 8082, et pas 8080 : le 8080 est déjà la boutique du TP 5, derrière votre nginx HTTPS. Deux programmes ne peuvent pas écouter sur la même porte. Regardez les noms : `boutique-db-1`, c'est projet-service-numéro ; `boutique_front`, projet_réseau. Et regardez les durées : db depuis 11 secondes, l'API depuis 5, nginx à l'instant. Chacun a **attendu** que le précédent soit en bonne santé. »

**Tu dis** (diapo 27) : « `depends_on` tout seul n'attend que le **démarrage** : Compose lancerait l'API pendant que la base s'initialise encore, et l'API échouerait. Avec `condition: service_healthy`, Compose attend le healthcheck. Celui de la base, `pg_isready -h 127.0.0.1` : on teste en TCP, comme l'API se connecte (pendant l'initialisation, la base temporaire n'écoute pas en TCP). Celui de l'API vient de son image. `restart: unless-stopped` : elle redémarre après un plantage et au boot de la VM, mais pas si tu l'as arrêtée toi-même. »

## 2:07 · Front et back, les noms (8 min) · diapos 28 et 29

**Tu montres** (diapo 28) :

```bash
sudo docker compose exec web ping -c 1 db
# ping: bad address 'db'                       ← nginx ne voit même pas la base
sudo docker compose exec web wget -qO- http://api:8000/sante
# {"etat":"ok"}
sudo docker network inspect boutique_back --format '{{.Internal}}'
# true                                         ← pas de route vers Internet
```

**Tu dis** : « Deux réseaux : `front` pour nginx et l'API, `back` pour l'API et la base, avec `internal: true`. L'API est sur les deux. Si nginx est un jour piraté, il ne voit pas la base ; si la base l'est, elle ne peut rien envoyer dehors. C'est OPS-805. »

**Tu dis** (diapo 29) : « Le projet préfixe tout : sans `name:`, ce serait le nom du dossier. Le volume s'appelle `boutique_pgdata` : ce n'est **pas** le `pgdata` d'à la main. La commande qui sauve quand ça casse : `docker compose config`, qui affiche le fichier tel que Compose le comprend. **Ne la lance pas en entier devant eux** : elle affiche aussi le contenu de `db.env`, mot de passe compris. `--quiet` vérifie sans rien afficher. »

## 2:15 · Le cycle de vie, les secrets (8 min) · diapos 30 et 31

**Tu montres** (diapo 30) :

```bash
sudo docker compose down
#  Container boutique-web-1 Removed … Network boutique_front Removed …
sudo docker volume ls | grep boutique
# local     boutique_pgdata                    ← le volume est resté
sudo docker compose up -d
curl -s http://127.0.0.1:8082/produits         # tout est là
```

« `down` supprime conteneurs et réseaux, **pas** les volumes. `down -v` supprime **aussi** les volumes : toutes les données. On le fera tout à l'heure, exprès, avec une sauvegarde avant. »

**Tu dis** (diapo 31, pour aller plus loin) : « Un mot de passe dans une variable d'environnement se lit avec `docker inspect`. » Montre-le **masqué** :

```bash
sudo docker inspect boutique-db-1 --format '{{range .Config.Env}}{{println .}}{{end}}' | grep PASSWORD | sed 's/=.*/=…masqué…/'
# POSTGRES_PASSWORD=…masqué…                    ← sans le sed, il s'affiche en clair
```

« Les **secrets** de Compose mettent le mot de passe dans un fichier, monté dans `/run/secrets/` : `docker inspect` ne montre plus que le chemin. Sans Swarm, c'est un simple montage qui garde les droits de la VM : l'API tourne en 10001, donc `sudo chown 10001:10001` et `chmod 400` sur le fichier. Ce n'est pas dans le TP : c'est dans le support, pour ceux qui veulent la marche suivante. »

## 2:23 · Bonus : trois API ; l'exercice d'incendie (10 min) · diapos 32 et 33

**Bonus, si tu as 3 minutes** (diapo 32) :

```bash
sudo docker compose up -d --scale api=3
sleep 12; for i in 1 2 3 4 5 6; do curl -s http://127.0.0.1:8082/ | grep -o '"conteneur":"[^"]*"'; done | sort | uniq -c
#       3 "conteneur":"2a86e92a07fe"
#       1 "conteneur":"74f056bfaca2"
#       2 "conteneur":"ae0abeec292c"
sudo docker compose exec web nslookup api | grep Address
# Address: 172.19.0.5 / 172.19.0.4 / 172.19.0.2   ← un nom, trois adresses
sudo docker compose up -d                       # retour à une seule API (le fichier dit une)
```

« Un nom de service, plusieurs conteneurs derrière, nginx les prend à tour de rôle : c'est ce que font Kubernetes et Swarm, en grand. Le `resolver 127.0.0.11 valid=10s` de `web/default.conf` sert à ça : nginx redemande l'adresse de `api` toutes les 10 secondes. Sans lui, il garde l'ancienne IP quand l'API est recréée : 502 Bad Gateway. »

**L'exercice d'incendie** (diapo 33), en vrai, devant eux :

```bash
curl -s -X POST -H 'Content-Type: application/json' -d '{"nom": "Savon noir", "prix": 600}' http://127.0.0.1:8082/produits
# {"id":4,"nom":"Savon noir","prix":600,"cree_le":"2026-11-21T18:24:59+00:00"}
sudo docker compose exec -T db pg_dump -U mboa -d boutique --clean --if-exists \
    > ~/tp08/sauvegardes/boutique-$(date +%F-%H%M).sql
sudo docker compose down -v
#  Volume boutique_pgdata Removed
sudo docker compose up -d
curl -s http://127.0.0.1:8082/produits         # les 3 produits d'init.sql ; plus de Savon noir
sudo docker compose exec db psql -U mboa -d boutique < ~/tp08/sauvegardes/boutique-….sql
# cannot attach stdin to a TTY-enabled container because stdin is not a terminal
sudo docker compose exec -T db psql -U mboa -d boutique < ~/tp08/sauvegardes/boutique-….sql
curl -s http://127.0.0.1:8082/produits         # les 4, avec leurs dates d'origine
```

**Tu dis** : « `-T` : pas de terminal. `docker compose exec` en ouvre un par défaut ; dès qu'un fichier entre (`<`) ou sort (`>`), ou dans un script, on met `-T`. Et voilà ce qu'est une sauvegarde : un fichier qu'on a **déjà** réussi à restaurer. C'est OPS-806. »

## 2:33 · TP 8 : OPS-804 en classe (20 min) · diapo 34

| Ticket | | Pour quand ? |
|---|---|---|
| OPS-801 | ★ Deux conteneurs qui s'appellent par leur nom | **prochain cours** |
| OPS-802 | ★★ À la main : l'API appelle sa base par son nom | **prochain cours** |
| OPS-803 | ★★ À la main : les données survivent au conteneur | **prochain cours** |
| OPS-804 | ★★ La boutique en un fichier : Compose | **prochain cours**, à commencer maintenant |
| OPS-805 | ★★ Chacun son réseau : front et back | la semaine |
| OPS-806 | ★★★ Sauvegarder, tout casser, restaurer | la semaine |

**Tu dis** : « Maintenant, à vous : `compose.yaml`, le service `db` est complet, écrivez `api` et `web`. Puis `sudo docker compose up -d --build` et `sudo labo-verifier tp08`. » Passe dans les rangs (ou dans le chat). Les erreurs typiques : une tabulation (`found character that cannot start any token`), `MBOA_DB_HOST` oublié, `ports` sans `127.0.0.1`, `db.env` qui manque, et l'oubli de `--build` après une modification de l'API.

## 2:53 · À retenir, la suite (7 min) · diapos 35 et 36

- **Réseaux** : un conteneur, son `localhost` : lui seul. Toujours un réseau créé (DNS `127.0.0.11`). On s'appelle par le nom, jamais par l'IP. Entre conteneurs, pas de `-p`. Une seule porte, sur `127.0.0.1`.
- **Volumes** : les données dans un volume nommé ; une config dans un bind mount `:ro` ; PostgreSQL 18 sur `/var/lib/postgresql` ; `docker stop` avant `rm` pour une base ; `pg_dump`, et une restauration essayée.
- **Compose** : un fichier dans Git ; `healthcheck` + `condition: service_healthy` ; front et back, back interne ; `down` garde les volumes, `down -v` les détruit ; `-T` quand un fichier entre ou sort.
- **Pour le prochain cours** : OPS-801 à OPS-804. Dans la semaine : OPS-805 et OPS-806. Et toujours ① et ② du TP 7 pour dimanche.

Les notes, depuis ton ordinateur : `bash tp.sh notes tp08`.

---

# Si ça casse

| Ce qui arrive | Quoi faire |
|---|---|
| `docker: command not found`, ou `labo-verifier tp08` dit « Docker n'est pas installé » | OPS-701 du TP 7 d'abord : les commandes de la diapo 26 du cours 5 |
| `permission denied while trying to connect to the Docker daemon socket` | `sudo docker …` (pas de groupe `docker` : c'est root) |
| `invalid container name (a): name must be at least 2 characters` | un nom de conteneur fait au moins deux caractères |
| `network boutiqe not found` | une faute de frappe : `sudo docker network ls` |
| `ping: bad address 'db'`, ou `/sante` dit `failed to resolve host 'db'` | les deux conteneurs ne sont pas sur le même réseau : `sudo docker network connect boutique api`, ou relancer avec `--network boutique` |
| `/sante` dit `failed to resolve host 'base': [Errno -2] Name or service not known` | `MBOA_DB_HOST` n'est pas le nom du conteneur de la base |
| `/sante` dit `connection to server at "127.0.0.1", port 5432 failed: Connection refused` | `MBOA_DB_HOST=localhost` : le piège n°1. Mettre `db` |
| `/sante` dit `password authentication failed for user "mboa"` | le mot de passe de `db.env` a changé après le premier démarrage : il est fixé dans le volume. Remettre l'ancien, ou repartir d'un volume neuf (sauvegarde d'abord) |
| `api` en `starting` | attendre 10 secondes (le délai de démarrage du healthcheck), puis relancer le vérificateur |
| `db` s'arrête : `Error: in 18+, these Docker images are configured…` | le volume est sur `/var/lib/postgresql/data` : le mettre sur `/var/lib/postgresql` |
| `init.sql` modifié, mais rien ne change | normal : il ne tourne qu'avec un volume vide |
| `Are you trying to mount a directory onto a file (or vice-versa)?` | le fichier du bind mount n'existe pas (faute dans le chemin) : Docker a créé un **dossier** à sa place. `sudo rmdir` ce dossier, corriger le chemin |
| `go-yaml load error … found character that cannot start any token` | une tabulation dans `compose.yaml` : que des espaces |
| `go-yaml load error … mapping values are not allowed in this context` | une indentation décalée (la ligne est dans le message : `L11.C13`) |
| `env file …/db.env not found` | `cp db.env.exemple db.env && chmod 600 db.env`, puis la commande `sed` |
| `Bind for 127.0.0.1:8082 failed: port is already allocated` | un autre conteneur tient déjà le 8082 : `sudo docker ps --format '{{.Names}} {{.Ports}}'` |
| `failed to bind host port 127.0.0.1:8080/tcp: address already in use` | l'élève a mis 8080 : c'est la boutique du TP 5 (un programme de la VM). La boutique Docker est sur **8082** ; `sudo ss -ltnp` montre qui tient quel port |
| `dependency failed to start: container boutique-api-1 is unhealthy` | `sudo docker compose logs api`, puis `logs db` : l'API ne joint pas sa base |
| `cannot attach stdin to a TTY-enabled container because stdin is not a terminal` | `-T` après `exec` |
| La restauration finit sur `duplicate key value violates unique constraint` | la sauvegarde a été faite sans `--clean --if-exists` : la refaire avec |
| `toomanyrequests: You have reached your pull rate limit` | `sudo docker login` avec un compte Docker Hub gratuit, ou attendre |
| La VM rame | `free -m` ; arrêter ce qui ne sert plus : la boutique à la main une fois OPS-802 et 803 acquis, `sudo docker stop mboa-api` (TP 7) |
| Le vérificateur dit qu'un ticket « à la main » n'est plus validé | il ne l'a jamais été : une fois validés, OPS-802 et 803 restent acquis (`/var/lib/labo-tp08/acquis`) |
| Trop long | coupe l'alias (diapo 9), la copie `tar` (21), les secrets (31) et les trois API (32) : tout est dans le support. Garde l'exercice d'incendie |
