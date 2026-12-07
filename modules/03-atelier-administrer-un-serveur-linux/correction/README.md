# Corrigé du TP 3 — l'atelier « administrer un serveur Linux »

> **Essaie d'abord sans regarder.** Fais le TP, vérifie avec `sudo labo-verifier tp03`, et ne viens ici
> qu'après, ou quand tu bloques vraiment. Ce corrigé a été écrit pour le formateur de la formation :
> quand il parle de « centrale » (sa machine) ou des « élèves », lis « ta machine » et « toi ».

Le déroulé de l'atelier, minute par minute, avec chaque commande expliquée morceau par morceau, est dans le script de l'atelier (`atelier-0811-demo.md`). Ici, l'essentiel de chaque ticket : les commandes, ce qu'elles répondent, et les erreurs fréquentes.

## Partie 1 — Les comptes, Nginx et la boutique

### OPS-301 ★ — Le compte de Nadia

```bash
sudo groupadd web
sudo useradd -m -s /bin/bash -G web nadia
id nadia                     # uid=1002(nadia) gid=1003(nadia) groups=1003(nadia),1002(web)
getent passwd nadia          # nadia:x:1002:1003::/home/nadia:/bin/bash
```

**Erreurs fréquentes**
- Oublier `-m` (pas de dossier personnel) ou `-s /bin/bash` (le shell devient `/bin/sh`).
- `useradd` avant `groupadd` : `useradd: group 'web' does not exist`.
- `usermod -G web nadia` sans `-a` : nadia perd ses autres groupes.
- Mettre nadia dans `sudo` : elle n'en a pas besoin pour modifier des pages.

### OPS-302 ★ — Le dossier du site

```bash
sudo mkdir /srv/mboamarket/site
sudo chown root:web /srv/mboamarket/site
sudo chmod 2775 /srv/mboamarket/site
ls -ld /srv/mboamarket/site                      # drwxrwsr-x 2 root web …

sudo -u nadia touch /srv/mboamarket/site/essai
ls -l /srv/mboamarket/site                       # -rw-rw-r-- 1 nadia web 0 … essai   (le groupe web : c'est le setgid)
sudo rm /srv/mboamarket/site/essai

umask                                            # 0002 chez eux ; 0022 sur centrale, où tu es root
sudo bash -c umask                               # 0022
```

Lecture de `2775` :
- `2` : setgid. Tout fichier créé dans le dossier prend le groupe `web`.
- `7` : root a tous les droits.
- `7` : le groupe `web` a tous les droits.
- `5` : les autres lisent et traversent, sans écrire. Nginx est un « autre » : ses workers tournent sous `www-data`, qui n'est pas dans `web`.

**Erreurs fréquentes**
- `2770` : tout marche pour Nadia, mais Nginx ne pourra pas entrer dans le dossier. Plus tard, l'accueil répondrait 403, les autres fichiers 404, avec `stat() "/srv/mboamarket/site/style.css" failed (13: Permission denied)` dans le journal d'erreurs. Le vérificateur le dit dès OPS-302.
- Ajouter `www-data` au groupe `web` « pour que Nginx lise » : Nginx pourrait alors aussi **modifier** le site.
- `775` sans le `2` : les fichiers de Nadia seraient au groupe `nadia`.

**Ne fais pas encore le lien entre l'umask et la suite** : c'est la clé d'OPS-313.

### OPS-303 ★ — Nginx sur le serveur

```bash
sudo apt update
sudo apt install -y nginx
systemctl status nginx                           # active (running) ; enabled
sudo ss -tlnp | grep ':80 '                      # 0.0.0.0:80 et [::]:80, users:(("nginx",…))
curl -I http://localhost                         # HTTP/1.1 200 OK — Server: nginx/1.24.0 (Ubuntu)
ps -o user,pid,ppid,cmd -C nginx
# USER       PID  PPID CMD
# root      1132     1 nginx: master process /usr/sbin/nginx -g daemon on; master_process on;
# www-data  1134  1132 nginx: worker process
# www-data  1135  1132 nginx: worker process
```

**Le point pro.** Le maître tourne en root parce qu'il doit ouvrir le port 80 (un port sous 1024) et lire sa configuration. Les workers, ceux qui parlent aux visiteurs et lisent les fichiers, tournent sous `www-data`, sans droits : c'est la séparation des privilèges.

Si la page ne s'ouvre pas dans le navigateur d'un élève alors que `curl` répond sur sa VM, c'est le réseau de son école ou de son entreprise. Qu'il essaie depuis son téléphone, sans le Wi-Fi.

### OPS-304 ★ — Nadia livre la boutique

```bash
sudo -u nadia cp -r /srv/mboamarket/livraisons/site-v1/. /srv/mboamarket/site/
ls -l /srv/mboamarket/site /srv/mboamarket/site/images
# drwxr-sr-x 2 nadia web … images
# -rw-r--r-- 1 nadia web … index.html     (644 : cp reprend les droits de la source, moins l'umask)
```

**Erreurs fréquentes**
- Sans le `/.` final : la livraison atterrit dans `site/site-v1/`. Réparer : `sudo -u nadia mv /srv/mboamarket/site/site-v1/* /srv/mboamarket/site/`, puis `sudo rmdir /srv/mboamarket/site/site-v1`.
- `sudo cp` sans `-u nadia` : les fichiers sont à root, Nadia ne peut plus les modifier. Réparer : `sudo chown -R nadia:web /srv/mboamarket/site/*`.

### OPS-305 ★★ — La boutique en ligne, avec ses journaux

`/etc/nginx/sites-available/mboamarket` :

```nginx
server {
    listen 80 default_server;
    server_name _;

    root /srv/mboamarket/site;
    index index.html;

    access_log /var/log/nginx/mboamarket.access.log;
    error_log  /var/log/nginx/mboamarket.error.log;

    location / {
        try_files $uri $uri/ =404;
    }
}
```

```bash
sudo nano /etc/nginx/sites-available/mboamarket
sudo ln -s /etc/nginx/sites-available/mboamarket /etc/nginx/sites-enabled/
sudo nginx -t        # [emerg] a duplicate default server for 0.0.0.0:80 in /etc/nginx/sites-enabled/mboamarket:2
sudo rm /etc/nginx/sites-enabled/default
sudo nginx -t        # syntax is ok / test is successful
curl -s http://localhost/ | grep '<title>'       # encore « Welcome to nginx! » : pas encore rechargé
sudo systemctl reload nginx
curl -s http://localhost/ | grep '<title>'       # <title>Mboa Market — la boutique</title>
sudo tail -f /var/log/nginx/mboamarket.access.log
```

**Erreurs fréquentes, et ce que dit `nginx -t`**

| Ce qu'il dit | La cause |
|---|---|
| `a duplicate default server for 0.0.0.0:80 in …/mboamarket:2` | le site `default` est encore activé |
| `invalid number of arguments in "root" directive in …:6` | `;` oublié en fin de ligne `root` |
| `unexpected "}" in …` | `;` oublié sur la ligne juste avant une accolade |
| `unexpected end of file, expecting "}"` | une accolade fermante oubliée |
| `unknown directive "try_file"` | faute de frappe |
| rien, mais les visites ne vont pas dans `mboamarket.access.log` | `;` oublié après `index index.html` : Nginx prend la ligne `access_log` pour une liste de pages d'index, sans erreur. Le vérificateur le voit. |

- Oublier `reload` : Nginx sert toujours « Welcome to nginx ». Juste après un `reload`, un `curl` peut encore tomber sur un ancien worker : relancer une seconde après.
- Modifier une copie dans `sites-enabled/` au lieu du fichier de `sites-available/` : le vérificateur demande un lien.

**Le point pro.** `reload` relit la configuration sans couper les visiteurs en cours ; `restart` coupe tout. Et toujours `nginx -t` avant : un `reload` avec une configuration fausse est refusé, mais un `restart` arrête Nginx pour de bon.

### OPS-306 ★ — Le compte de l'API du stock

```bash
sudo useradd --system --no-create-home --shell /usr/sbin/nologin stock
getent passwd stock nadia
# stock:x:996:996::/home/stock:/usr/sbin/nologin
# nadia:x:1002:1003::/home/nadia:/bin/bash
sudo -iu stock
# sudo: unable to change directory to /home/stock: No such file or directory
# This account is currently not available.
```

**Erreurs fréquentes**
- `--system` oublié : un UID humain. Réparer : `sudo userdel -r stock`, puis la commande complète.
- `--shell` oublié : le shell est `/bin/sh`. Réparer : `sudo usermod -s /usr/sbin/nologin stock`.

---

## Partie 2 — Ton service systemd, derrière Nginx

### OPS-307 ★★ — L'API du stock devient un service

`/etc/systemd/system/mboa-stock.service` :

```ini
[Unit]
Description=API du stock de Mboa Market
After=network.target

[Service]
User=stock
Group=stock
ExecStart=/usr/bin/python3 /srv/mboamarket/stock/stock.py
Restart=on-failure

[Install]
WantedBy=multi-user.target
```

```bash
sudo systemctl daemon-reload
sudo systemctl enable --now mboa-stock     # Created symlink …/multi-user.target.wants/mboa-stock.service → …
sudo systemctl status mboa-stock           # active (running) — Main PID: 2065 (python3)
curl http://127.0.0.1:8090/stock           # {"version": "v1", "produits": [{"id": "poivre-penja", …
sudo ss -tlnp | grep 8090                  # 127.0.0.1:8090 : l'API n'écoute que sur la machine
ps -o user,pid,cmd -C python3              # stock … /usr/bin/python3 /srv/mboamarket/stock/stock.py
```

**Erreurs fréquentes**
- `daemon-reload` oublié après une modification : `Warning: The unit file … changed on disk`, et systemd garde l'ancienne version.
- `start` au lieu d'`enable --now` : il tourne, mais ne redémarrera pas avec la machine.
- `status=217/USER` : le compte n'existe pas, ou faute dans `User=`.
- `status=203/EXEC` : le programme d'`ExecStart=` n'existe pas (`/usr/bin/python` au lieu de `python3`).
- `status=2/INVALIDARGUMENT` et `can't open file` dans le journal : faute dans le chemin de `stock.py`.

### OPS-308 ★ — La preuve : systemd relance l'API

```bash
systemctl status mboa-stock                # Main PID: 2065
sudo kill -9 2065
systemctl status mboa-stock                # active (running), un nouveau Main PID
sudo journalctl -u mboa-stock -n 10
# mboa-stock.service: Main process exited, code=killed, status=9/KILL
# mboa-stock.service: Failed with result 'signal'.
# mboa-stock.service: Scheduled restart job, restart counter is at 1.   ← la preuve
# Started mboa-stock.service - API du stock de Mboa Market.
```

Le vérificateur cherche dans le journal du service, depuis l'installation du TP, un arrêt par le signal 9 suivi d'une relance.

**Erreurs fréquentes**
- `kill` sans `-9` : SIGTERM, un arrêt propre. `Restart=on-failure` ne relance pas un service arrêté proprement (`Deactivated successfully`), et OPS-307 repasse au rouge. Réparer : `sudo systemctl start mboa-stock`, puis refaire avec `-9`. Bonne question à poser à la classe.
- Taper le PID affiché sur ton écran : `No such process`.

### OPS-309 ★★ — Nginx devant l'API

Dans le site `mboamarket`, au-dessus de `location /` :

```nginx
    location /api/ {
        proxy_pass http://127.0.0.1:8090/;
    }
```

```bash
sudo nginx -t && sudo systemctl reload nginx
curl http://localhost/api/stock            # le même JSON, à travers Nginx
sudo journalctl -u mboa-stock -n 3         # 127.0.0.1 "GET /stock HTTP/1.0" 200 - : l'API reçoit /stock
```

Dans le navigateur, la boutique affiche le stock de chaque produit, et « Stock : API v1 » en bas. `http://<IP>:8090/stock` ne répond pas depuis Internet, et c'est voulu.

**Le `/` final de `proxy_pass`.** Avec `http://127.0.0.1:8090/`, Nginx remplace `/api/` par `/` : `/api/stock` devient `/stock`. Sans le `/`, l'API reçoit `/api/stock` et répond 404 (`introuvable`). Le vérificateur reconnaît ce cas et le dit.

---

## Partie 3 — L'incident de la version de novembre

### OPS-310 ★ — Publier la version de novembre

```bash
sudo mboa-publier
# Publication de la version novembre de Mboa Market…
#   ✓ site : 6 fichiers copiés dans /srv/mboamarket/site
#   ✓ API du stock : nouvelle version copiée dans /srv/mboamarket/stock
#   ✓ mboa-stock redémarré
# Version novembre publiée.
curl -I http://localhost/                  # HTTP/1.1 200 OK
curl -I http://localhost/promo.html        # HTTP/1.1 403 Forbidden
curl -I http://localhost/api/stock         # HTTP/1.1 502 Bad Gateway
```

Après la publication, le vérificateur remet OPS-307 et OPS-309 au rouge : il a vu tomber le service, comme une supervision. Ils reviennent au vert avec OPS-312.

### OPS-311 ★★ — Incident : les promotions en 403

```
$ sudo tail -n 5 /var/log/nginx/mboamarket.error.log
[error] … connect() failed (111: Connection refused) while connecting to upstream … upstream: "http://127.0.0.1:8090/stock" …
[error] … open() "/srv/mboamarket/site/promo.html" failed (13: Permission denied) …
[error] … open() "/srv/mboamarket/site/images/novembre.svg" failed (13: Permission denied) …

$ ls -l /srv/mboamarket/site /srv/mboamarket/site/images
-rw-r--r-- 1 nadia web … index.html          ← déjà là : remplacé, il garde son propriétaire et ses droits
-rw------- 1 root  web … promo.html          ← nouveau : 600
-rw------- 1 root  web … novembre.svg        ← nouveau : 600

$ sudo -u www-data cat /srv/mboamarket/site/promo.html
cat: /srv/mboamarket/site/promo.html: Permission denied
```

```bash
sudo chmod 664 /srv/mboamarket/site/promo.html /srv/mboamarket/site/images/novembre.svg
curl -I http://localhost/promo.html        # HTTP/1.1 200 OK
```

`664` : Nginx lit (les autres ont `r`), Nadia modifie (le groupe `web` a `w`), personne d'autre n'écrit. Pour tout un dossier d'un coup : `sudo chmod -R g+rwX,o+rX,o-w /srv/mboamarket/site` (le `X` majuscule ne donne `x` qu'aux dossiers).

Ce que dit le vérificateur aux mauvaises corrections :
- `chmod 644` : « Nginx lit promo.html, mais Nadia, de l'équipe web, ne peut pas le modifier (-rw-r--r--) ».
- `chmod 777` : « Tout le monde peut modifier … (-rwxrwxrwx) : c'est trop ».
- `chmod 775` : « promo.html est exécutable (-rwxrwxr-x) : une page ou une image n'a besoin que de r et de w ».

### OPS-312 ★★ — Incident : le stock en 502

```
$ systemctl status mboa-stock
× mboa-stock.service - API du stock de Mboa Market
     Active: failed (Result: exit-code) …
   Duration: 66ms
   Main PID: 3315 (code=exited, status=1/FAILURE)

$ sudo journalctl -u mboa-stock -n 30 --no-pager
python3[3315]: Traceback (most recent call last):
python3[3315]:   File "/srv/mboamarket/stock/stock.py", line 21, in <module>
python3[3315]:     FICHIER = pathlib.Path(os.environ["STOCK_FICHIER"])
python3[3315]:   File "<frozen os>", line 685, in __getitem__
python3[3315]: KeyError: 'STOCK_FICHIER'
systemd[1]: mboa-stock.service: Main process exited, code=exited, status=1/FAILURE
systemd[1]: mboa-stock.service: Scheduled restart job, restart counter is at 6.
systemd[1]: mboa-stock.service: Start request repeated too quickly.
systemd[1]: Failed to start mboa-stock.service - API du stock de Mboa Market.
```

Une trace Python se lit par la fin : `KeyError: 'STOCK_FICHIER'`, une variable d'environnement manque. Les notes de version le disaient (`/srv/mboamarket/livraisons/novembre/NOTES-VERSION.md`). `Restart=on-failure` l'a relancée en boucle, puis systemd a abandonné.

Dans `[Service]` de `/etc/systemd/system/mboa-stock.service`, au-dessus d'`ExecStart=` :

```ini
Environment=STOCK_FICHIER=/srv/mboamarket/stock/stock.csv
```

```bash
sudo systemctl daemon-reload
sudo systemctl reset-failed mboa-stock
sudo systemctl restart mboa-stock
curl http://localhost/api/stock            # {"version": "novembre", "produits": …
```

`sudo systemctl edit mboa-stock` marche aussi : il crée un complément (`mboa-stock.service.d/override.conf`) avec `[Service]` et la ligne `Environment=`. Le vérificateur refuse qu'on modifie `stock.py` (on configure une application, on ne corrige pas son code en production), et que l'API tourne hors de son service.

**Erreurs fréquentes**
- `daemon-reload` oublié : systemd relance l'ancienne unité, sans la variable, avec le `Warning: The unit file … changed on disk`.
- Faute dans le nom de la variable (`STOCK_FICHER`) ou dans le chemin : le journal le dit.
- `Job for mboa-stock.service failed` juste après : systemd avait abandonné il y a moins de 10 secondes. `reset-failed`, puis `restart`.

### OPS-313 ★★★ — Défi : corriger l'outil de publication

```bash
sudo mboa-publier --essai                  # tout en -rw------- et drwx------
grep -n umask /usr/local/bin/mboa-publier  # 13:umask 077
sudo nano /usr/local/bin/mboa-publier      # umask 002, et le commentaire au-dessus
sudo mboa-publier --essai
# Essai : la version novembre publiée dans /tmp/tmp…, avec ces droits :
#   drwxrwxr-x  images
#   -rw-rw-r--  images/logo.svg
#   -rw-rw-r--  promo.html
#   …
```

Pourquoi : `mboa-publier` fixe `umask 077`, et copie avec `cp --no-preserve=mode,ownership`. Les nouveaux fichiers prennent donc les droits par défaut, `666` moins l'umask : `600`. Les fichiers qui existaient déjà gardent les leurs.

| umask | fichiers | dossiers | ce que dit le vérificateur |
|---|---|---|---|
| `077` | `600` | `700` | Nginx ne pourra pas les lire |
| `022` (ou la ligne supprimée : l'umask de sudo) | `644` | `755` | l'équipe web ne pourra pas les modifier |
| `000` | `666` | `777` | modifiables par tout le monde : trop |
| `002` | `664` | `775` | ✓ |

Le vérificateur ne regarde ce ticket qu'une fois le 403 réparé (OPS-311) : son indice donnerait sinon la cause du 403.

La version pro : ne pas dépendre de l'umask, et poser les droits explicitement après la copie (`chmod -R g+rwX,o+rX,o-w`). Puis faire vérifier les pages et l'API par l'outil, et l'arrêter en erreur si l'une ne répond pas.

### OPS-314 ★★ — Le projet sur GitHub

Le projet de la semaine : `~/mboa-market-serveur`, sur le GitHub de l'élève, poussé en SSH.

```
mkdir ~/mboa-market-serveur && cd ~/mboa-market-serveur
mkdir nginx systemd docs
git init -b main
cp /etc/nginx/sites-available/mboamarket nginx/
cp /etc/systemd/system/mboa-stock.service systemd/
cp /srv/mboamarket/modeles/README.md README.md
cp /srv/mboamarket/modeles/post-mortem.md docs/post-mortem-2026-11-08.md
nano docs/post-mortem-2026-11-08.md
nano README.md
git add .
git commit -m "Configuration du serveur Mboa Market et post-mortem du 8 novembre"
```

Sur GitHub : le dépôt `mboa-market-serveur`, public et vide (sans README, sans .gitignore, sans licence), avec une description et des topics. Puis :

```
ssh -T git@github.com
git remote add origin git@github.com:<compte>/mboa-market-serveur.git
git push -u origin main
```

Le post-mortem, `docs/post-mortem-2026-11-08.md`, a cinq parties titrées `##` :

- **Impact :** de la publication à la correction, la page des promotions en 403, et plus aucun stock affiché sur la boutique (502 sur `/api/stock`).
- **Chronologie :** l'heure de la publication, des symptômes, de chaque commande de diagnostic et de chaque correction.
- **Causes racines :**
  1. `mboa-publier` crée les nouveaux fichiers en `600` (`umask 077`) ;
  2. la nouvelle API exige `STOCK_FICHIER`, que le service ne donnait pas, et personne n'a lu les notes de version avant de publier ;
  3. l'outil annonce « publiée » sans rien vérifier.
- **Correction :** les deux fichiers en `664` ; `Environment=` dans le service.
- **Pour que ça ne revienne pas :**
  - `umask 002` dans l'outil (OPS-313) ;
  - lire les notes de version avant de publier ;
  - faire vérifier par l'outil, après la publication, que l'accueil, les nouvelles pages et l'API répondent 200 ;
  - une alerte sur les erreurs 5xx (on la verra avec la supervision).

Le vérificateur regarde, dans cet ordre, dans `~/mboa-market-serveur` de l'élève (`/root/mboa-market-serveur` sur `centrale`) :

1. `nginx/mboamarket` et `systemd/mboa-stock.service` sont identiques aux fichiers du serveur : le dépôt décrit le serveur tel qu'il tourne. Si l'élève change sa configuration plus tard, le ticket repasse au rouge tant qu'il ne l'a pas recopiée et poussée.
2. Une fiche `.md` de `docs/` parle du 403 et du 502, a les cinq titres, et ne garde aucun `<à compléter …>` du modèle.
3. Le README a un titre `#`, les parties Architecture, Installer, Vérifier, l'incident et Ce que j'ai appris (avec ses propres mots, s'il le veut), et plus aucun `<à compléter …>` ni `<ton-compte>`.
4. Tout est enregistré dans Git : au moins un commit, ces fichiers suivis, `git status` propre.
5. `origin` est une adresse SSH de GitHub (`git@github.com:…`) : une adresse `https://` est refusée, avec la commande `git remote set-url` qui la corrige. La branche suit GitHub, et aucun commit n'attend d'être poussé.

Le vérificateur ne se connecte pas à GitHub : il regarde ce que Git sait du dernier push. Pour voir le projet lui-même, ouvre `https://github.com/<compte>/mboa-market-serveur` : le README s'affiche, avec le schéma de l'architecture. Le texte complet de ton post-mortem et de ton README de démonstration est dans le script de l'atelier.

---

## Recommencer de zéro

```bash
sudo labo-reinitialiser tp03      # ton travail est mis de côté, pas effacé
sudo labo-verifier tp03
```
