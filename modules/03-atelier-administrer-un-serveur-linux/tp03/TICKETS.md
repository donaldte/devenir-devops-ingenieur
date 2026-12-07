# Mboa Market — tes tickets de l'atelier

Dimanche 8 novembre, atelier « administrer un serveur Linux ». La boutique en ligne de Mboa Market arrive sur ce serveur de **pré-production** : son site doit être servi par **Nginx**, avec l'API du stock derrière. Nadia, la webdesigneuse, rejoint l'équipe. Puis Koffi publie la version de novembre…

**Comment on travaille pendant l'atelier.** Quatorze tickets, un à la fois, tous ensemble :
1. le formateur fait le ticket sur sa machine, en expliquant chaque commande ;
2. tu le fais sur la tienne ;
3. tu vérifies avec `sudo labo-verifier tp03` : le ticket passe au vert, et on passe au suivant.

- Les tickets s'enchaînent : chacun s'appuie sur le précédent.
- Le critère d'acceptation de chaque ticket, c'est ce que vérifie `labo-verifier`.
- Le support de l'atelier (PDF) reprend chaque commande et chaque fichier de configuration.

**Ce qui n'est pas fini pendant l'atelier : d'ici mercredi 11 novembre, 18 h à Montréal (minuit à Douala).** Le TP 2 est à rendre en même temps : `cat /srv/mboamarket/tickets/tp02.md`, et `sudo labo-verifier tp02`.

**Règle d'équipe.** Note chaque commande dans ton `devops-journal`, dans l'ordre où tu la tapes. Mercredi, ces commandes deviendront un script Bash qui refait l'atelier tout seul.

**Ton projet de la semaine.** Tout ce que tu fais aujourd'hui finit dans un vrai projet, sur ton GitHub : `mboa-market-serveur`, avec la configuration de ton serveur, son README et le post-mortem de l'incident, poussé en SSH (OPS-314).

---

# Partie 1 — Les comptes, Nginx et la boutique

## OPS-301 ★ — Le compte de Nadia

**Contexte.** Nadia, webdesigneuse, arrive demain. C'est elle qui mettra à jour les pages du site, sans être administratrice du serveur.

**À faire.**
1. Crée le groupe de l'équipe web : `sudo groupadd web`.
2. Crée le compte de Nadia, avec son dossier personnel, le shell bash, membre du groupe web :
   `sudo useradd -m -s /bin/bash -G web nadia`
3. Vérifie : `id nadia`, puis `getent passwd nadia`.

**Critère d'acceptation.** `nadia` existe : UID 1000 ou plus, un dossier personnel, `/bin/bash`, membre de `web`, et pas de `sudo`.

## OPS-302 ★ — Le dossier du site

**Contexte.** Le site vivra dans `/srv/mboamarket/site`. L'équipe web y écrit, Nginx doit pouvoir le lire, et personne d'autre n'y écrit.

**À faire.**
1. Crée le dossier : `sudo mkdir /srv/mboamarket/site`.
2. Donne-le à root et au groupe web : `sudo chown root:web /srv/mboamarket/site`.
3. Ses droits : `sudo chmod 2775 /srv/mboamarket/site`, puis `ls -ld /srv/mboamarket/site`.
   - `2` : le setgid, tout fichier créé dedans appartient au groupe `web` ;
   - `7` : root a tous les droits ;
   - `7` : le groupe `web` a tous les droits ;
   - `5` : les autres, dont Nginx, lisent et traversent, sans écrire.
4. Prouve-le : `sudo -u nadia touch /srv/mboamarket/site/essai`, puis `ls -l /srv/mboamarket/site` (le fichier est au groupe `web`), puis `sudo rm /srv/mboamarket/site/essai`.
5. Regarde ton umask : `umask`, puis `sudo bash -c umask`. Note les deux valeurs dans ton journal : elles serviront dans l'incident.

**Critère d'acceptation.**
- `/srv/mboamarket/site` appartient à `root:web`, en `2775`.
- Un fichier créé par nadia dans le dossier appartient au groupe `web`.

## OPS-303 ★ — Nginx sur le serveur

**Contexte.** L'équipe a choisi Nginx comme serveur web : il sert les pages du site, et passe les appels d'API au bon service.

**À faire.**
1. Mets à jour la liste des paquets, puis installe Nginx : `sudo apt update`, puis `sudo apt install -y nginx`.
2. Vérifie qu'il tourne et qu'il redémarrera avec la machine : `systemctl status nginx`.
3. Trouve qui écoute sur le port 80 : `sudo ss -tlnp | grep ':80 '`.
4. Appelle-le : `curl -I http://localhost`. Puis ouvre `http://<ton IP>/` dans ton navigateur.
5. Regarde ses processus : `ps -o user,pid,ppid,cmd -C nginx`. Note dans ton journal sous quel compte tournent le processus maître et les workers.

**Critère d'acceptation.**
- Le paquet `nginx` est installé ; le service est actif et activé.
- Nginx écoute sur le port 80, et ses workers tournent sous `www-data`.

## OPS-304 ★ — Nadia livre la boutique

**Contexte.** Nadia a livré la première version du site : `/srv/mboamarket/livraisons/site-v1/`. C'est elle qui la dépose dans le dossier du site : les fichiers seront à elle, et au groupe `web`.

**À faire.**
1. Copie le contenu de la livraison, en tant que nadia (le `/.` à la fin de la source copie le contenu du dossier, pas le dossier) :
   `sudo -u nadia cp -r /srv/mboamarket/livraisons/site-v1/. /srv/mboamarket/site/`
2. Regarde le résultat : `ls -l /srv/mboamarket/site /srv/mboamarket/site/images`. À qui sont les fichiers ? À quel groupe ?

**Critère d'acceptation.**
- `index.html`, `style.css`, `stock.js` et `images/logo.svg` sont dans `/srv/mboamarket/site`.
- Ils sont au groupe `web`, Nadia peut les modifier, et Nginx peut les lire.

## OPS-305 ★★ — La boutique en ligne, avec ses journaux

**Contexte.** La boutique doit remplacer la page « Welcome to nginx », avec ses propres journaux : ses visites et ses erreurs à part, pour la retrouver facilement.

**À faire.**
1. Écris le site Nginx de la boutique : `sudo nano /etc/nginx/sites-available/mboamarket`.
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
2. Active-le, avec un lien dans `sites-enabled` :
   `sudo ln -s /etc/nginx/sites-available/mboamarket /etc/nginx/sites-enabled/`
3. Teste la configuration : `sudo nginx -t`. Lis l'erreur : deux sites veulent être le serveur par défaut. Retire le lien du site `default` (`sudo rm /etc/nginx/sites-enabled/default`), puis reteste.
4. Recharge Nginx : `sudo systemctl reload nginx`.
5. Vérifie : `curl -s http://localhost/ | grep '<title>'`, puis ton navigateur. En bas de la page, « l'API ne répond pas » : c'est normal, c'est pour OPS-309.
6. Les journaux : dans un deuxième terminal, `sudo tail -f /var/log/nginx/mboamarket.access.log`. Recharge la page dans ton navigateur et lis une ligne. `Ctrl+C` pour arrêter.

**Critère d'acceptation.**
- `nginx -t` ne trouve aucune erreur, et le site `default` n'est plus activé.
- `sites-enabled/mboamarket` est un lien vers `sites-available/mboamarket`.
- `http://localhost/` répond 200 avec la boutique, et la visite apparaît dans `mboamarket.access.log`.
- Le site a son propre journal d'erreurs, `mboamarket.error.log`.

---

# Partie 2 — Ton service systemd, derrière Nginx

## OPS-306 ★ — Le compte de l'API du stock

**Contexte.** L'équipe a écrit une petite API qui donne le stock de chaque produit : `/srv/mboamarket/stock/stock.py`, sur le port 8090. On va en faire un service. D'abord, son compte : un service, un compte. Si l'API est piratée, l'attaquant n'a que les droits de ce compte.

**À faire.**
1. Crée un compte système, sans dossier personnel ni shell de connexion :
   `sudo useradd --system --no-create-home --shell /usr/sbin/nologin stock`
2. Compare-le avec celui de Nadia : `getent passwd stock nadia`.
3. Essaie d'y entrer : `sudo -iu stock`. C'est refusé, et c'est voulu.

**Critère d'acceptation.** `stock` est un compte système (UID inférieur à 1000), sans shell de connexion.

## OPS-307 ★★ — L'API du stock devient un service

**Contexte.** Jusqu'ici, quelqu'un lançait l'API à la main dans son terminal : elle s'arrêtait à sa déconnexion, et personne ne la relançait quand elle plantait.

**À faire.**
1. Écris son unité : `sudo nano /etc/systemd/system/mboa-stock.service`.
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
2. Fais relire ses fichiers à systemd, puis active et démarre le service en une commande :
   `sudo systemctl daemon-reload`, puis `sudo systemctl enable --now mboa-stock`.
3. Vérifie : `systemctl status mboa-stock`, puis `curl http://127.0.0.1:8090/stock`.
4. Regarde sur quelle adresse elle écoute : `sudo ss -tlnp | grep 8090`.

**Critère d'acceptation.** `mboa-stock` est actif et activé, tourne sous le compte `stock`, et `http://127.0.0.1:8090/stock` répond.

## OPS-308 ★ — La preuve : systemd relance l'API

**Contexte.** `Restart=on-failure`, ça se prouve : on tue l'API comme le ferait un plantage, et on regarde systemd la relancer.

**À faire.**
1. `systemctl status mboa-stock` : note le **Main PID**.
2. Tue-la : `sudo kill -9 <Main PID>`.
3. `systemctl status mboa-stock` : un nouveau PID.
4. Lis ce qui s'est passé : `sudo journalctl -u mboa-stock -n 10`. Copie dans ton journal la ligne qui le prouve.

**Critère d'acceptation.** Le service a une règle `Restart=`, et son journal montre l'API tuée par le signal 9, puis relancée par systemd.

## OPS-309 ★★ — Nginx devant l'API

**Contexte.** L'API n'écoute que sur la machine (`127.0.0.1`), et c'est voulu : les visiteurs passent par Nginx, qui reçoit `/api/stock` et le transmet à l'API.

**À faire.**
1. Dans ton site (`sudo nano /etc/nginx/sites-available/mboamarket`), ajoute ce bloc à côté de `location /` :
   ```nginx
       location /api/ {
           proxy_pass http://127.0.0.1:8090/;
       }
   ```
2. Teste, puis recharge : `sudo nginx -t && sudo systemctl reload nginx`.
3. Vérifie : `curl http://localhost/api/stock`. Recharge la boutique dans ton navigateur : le stock s'affiche.

**Critère d'acceptation.** `http://localhost/api/stock` répond avec le stock, à travers Nginx.

---

# Partie 3 — L'incident de la version de novembre

## OPS-310 ★ — Publier la version de novembre

**Contexte.** Koffi a préparé la version de novembre de la boutique : une page des promotions, et une nouvelle version de l'API du stock. Il te demande de la publier avec l'outil de l'équipe, `mboa-publier`.

**À faire.**
1. Publie : `sudo mboa-publier`. Lis ce qu'il affiche.
2. Constate : `curl -I http://localhost/`, `curl -I http://localhost/promo.html`, puis `curl -I http://localhost/api/stock`. Recharge la boutique dans ton navigateur.

**Critère d'acceptation.** La version de novembre est publiée. Une minute après, le service client appelle : c'est l'objet des deux tickets suivants.

## OPS-311 ★★ — Incident : les promotions en 403

**Contexte.** Le service client appelle : la page des promotions affiche « 403 Forbidden ».

**À faire.**
1. Constate le code exact : `curl -I http://localhost/promo.html`.
2. Lis le journal d'erreurs de ton site : `sudo tail -n 5 /var/log/nginx/mboamarket.error.log`.
3. Regarde les droits des fichiers que le journal cite, et compare-les avec ceux qui marchent : `ls -l`.
4. Corrige avec le moins de droits possible : lisible par Nginx, modifiable par l'équipe web, et rien de plus. Pas de 777.
5. Prouve-le : `curl -I http://localhost/promo.html`, ton navigateur, puis `sudo labo-verifier tp03`.

**Critère d'acceptation.**
- La page des promotions et son affiche répondent 200.
- Nginx lit les nouveaux fichiers, Nadia peut les modifier, et personne d'autre ne peut y écrire.

## OPS-312 ★★ — Incident : le stock en 502

**Contexte.** Plus aucun stock ne s'affiche sur la boutique : `/api/stock` répond « 502 Bad Gateway ».

**À faire.**
1. Constate : `curl -I http://localhost/api/stock`.
2. Situe : un 502, c'est Nginx qui n'arrive pas à joindre le service derrière lui. Le journal d'erreurs de ton site le confirme.
3. Lis l'état et le journal du service : `systemctl status mboa-stock`, puis `sudo journalctl -u mboa-stock -n 30 --no-pager`. Une trace Python se lit par la fin.
4. Lis les notes de version de Koffi : `cat /srv/mboamarket/livraisons/novembre/NOTES-VERSION.md`.
5. Corrige en configurant le service, sans toucher au code de l'API. Après une modification de l'unité : `daemon-reload`, `reset-failed` si systemd avait abandonné, puis `restart`.
6. Prouve-le : `curl http://localhost/api/stock`, ton navigateur, puis `sudo labo-verifier tp03`.

**Critère d'acceptation.** `http://localhost/api/stock` répond avec la version de novembre de l'API, servie par le service `mboa-stock`, sans que son code ait été modifié.

## OPS-313 ★★★ — Défi : corriger l'outil de publication

**Contexte.** Si Koffi publie en décembre une version avec de nouvelles pages, elles casseront de la même façon : la cause est dans l'outil.

**À faire.**
1. Lis l'outil : `less /usr/local/bin/mboa-publier`. Qu'est-ce qui décide des droits des fichiers qu'il crée ?
2. Essaie-le sans rien casser : `sudo mboa-publier --essai` publie dans un dossier temporaire et affiche les droits obtenus.
3. Corrige l'outil (`sudo nano /usr/local/bin/mboa-publier`), puis relance l'essai.

**Critère d'acceptation.** Une publication d'essai, que le vérificateur lance lui-même, donne des fichiers lisibles par tous et modifiables par le groupe, et rien de modifiable par tout le monde.

## OPS-314 ★★ — Le projet sur GitHub

**Contexte.** Chez Mboa Market, la configuration d'un serveur vit dans un dépôt Git : si le serveur disparaît, on le reconstruit à partir du dépôt, et chacun voit ce qui a changé, quand, et pourquoi. Ton dépôt `mboa-market-serveur` est aussi ton projet de la semaine : sur ton GitHub, il montre ce que tu sais faire. Son README est la première page que lira un recruteur.

Une panne réparée n'est pas finie tant qu'elle n'est pas écrite : le post-mortem fait partie du projet. Il ne cherche pas de coupable : il cherche ce qui a laissé passer l'erreur.

**À faire.**
1. Crée le projet dans ton home, avec la configuration de ton serveur et les deux modèles :
   ```bash
   mkdir ~/mboa-market-serveur
   cd ~/mboa-market-serveur
   mkdir nginx systemd docs
   git init -b main
   cp /etc/nginx/sites-available/mboamarket nginx/
   cp /etc/systemd/system/mboa-stock.service systemd/
   cp /srv/mboamarket/modeles/README.md README.md
   cp /srv/mboamarket/modeles/post-mortem.md docs/post-mortem-2026-11-08.md
   ```
2. Écris le post-mortem : `nano docs/post-mortem-2026-11-08.md`. Ses cinq parties : Impact, Chronologie, Causes racines, Correction, Pour que ça ne revienne pas. Pour chaque symptôme, le 403 et le 502 : ce que les journaux ont montré, et ce qui a rendu l'erreur possible.
3. Complète le README : `nano README.md`. Remplace chaque `<à compléter …>`, et `<ton-compte>` par ton compte GitHub. Écris pour quelqu'un qui ne connaît pas la formation.
4. Enregistre : `git add .`, puis `git commit -m "Configuration du serveur Mboa Market et post-mortem du 8 novembre"`.
5. Sur GitHub, crée le dépôt `mboa-market-serveur`, public et **vide** : ne coche ni README, ni .gitignore, ni licence. Dans *About*, mets une description (« Mise en production d'une boutique en ligne sur Ubuntu : Nginx, systemd, reverse proxy, post-mortem ») et des topics : `linux`, `nginx`, `systemd`, `devops`.
6. Relie-le et pousse-le en SSH, avec la clé de ta VM (celle d'OPS-101) :
   ```bash
   ssh -T git@github.com
   git remote add origin git@github.com:<ton-compte>/mboa-market-serveur.git
   git push -u origin main
   ```
   `ssh -T` doit répondre « Hi <ton-compte>! You've successfully authenticated » : ta clé est reconnue.
7. Ouvre la page du dépôt sur GitHub : le README s'affiche, avec le schéma de l'architecture.

Ne mets jamais dans un dépôt public l'adresse IP de ton serveur, un mot de passe ou une clé.

**Critère d'acceptation.** `~/mboa-market-serveur` contient la configuration de ton serveur, à jour (le site Nginx et l'unité du service), un README complet et le post-mortem dans `docs/`, avec ses cinq parties et les deux symptômes (le 403 et le 502). Tout est enregistré dans Git, et poussé sur GitHub en SSH.

---

## Vérifier ton travail

```
sudo labo-verifier tp03
```

Relance-le après chaque ticket. Il ne corrige rien à ta place : il te dit ce qui manque.
