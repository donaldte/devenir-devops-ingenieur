# Atelier · Projet 2 : Mboa Market, la boutique complète, de Compose à GitHub · le déroulé du formateur

> 🎬 **Le déroulé de la séance**, tel que le formateur l'a suivi pendant le cours enregistré : ce qu'il dit,
> ce qu'il tape, et ce qui s'affiche. Pendant la formation, `centrale` était la machine du formateur, et
> chaque élève avait `prénom.formationdevops.xyz` ; chez toi, c'est **ta** machine de labo et **ton** domaine.
> Les commandes `bash tp.sh …` du formateur deviennent `sudo ./labo.sh …` ([DEMARRER.md](../../../DEMARRER.md)).

**Dimanche 22 novembre 2026 · 4 heures, dont 1 heure de pause · 33 diapos · Module 2, le projet**

À la fin de l'atelier, chaque élève :

1. a construit, étape par étape, la boutique Mboa Market en six services, dans un seul `compose.yaml` :
   Traefik, le site, l'API, PostgreSQL, Redis et la sauvegarde ;
2. sait dire pourquoi chaque service est où il est : une seule porte (Traefik, en HTTPS), la base
   et Redis sur un réseau interne, les données dans des volumes, les secrets dans `.env` ;
3. a sa boutique **sur Internet**, à son nom (`https://boutique.<prénom>.formationdevops.xyz`), avec
   un vrai certificat Let's Encrypt ;
4. a une sauvegarde de la base chaque minute, dans un dossier de sa VM, et l'a **prouvée** en
   restaurant après avoir tout détruit ;
5. a poussé son code dans **son** dépôt GitHub public, avec son README, sans aucun secret.

Pas de CI dans ce projet : il porte sur Docker et Compose.

**Comment lire ce déroulé.** Chaque bloc a la même forme :

- **Le but** : ce qu'ils doivent avoir compris à la fin du bloc.
- **Tu dis** : l'explication, à dire avec tes mots.
- **Tu montres** : les commandes à taper. Après `#`, ce qui s'affiche ou ton commentaire.
- **Ils retiennent** : à répéter à la fin du bloc.

**Où taper** : **[centrale]** = ton terminal sur centrale (`ssh labo-centrale`) ; **[Git Bash]** = ton
ordinateur ; **[GitHub]** = ton navigateur, sur github.com.

**La boucle de chaque étape** : tu montres sur centrale → ils font sur leur VM →
`sudo labo-verifier projet2` → `git commit`. On passe à l'étape suivante quand la majorité a son ✓.
Les fichiers complets sont dans le support (à copier) et dans `corriges/mboa-market/` (pour toi).

**Ce qui a été testé.** Le projet a été joué de bout en bout dans le bac à sable (Ubuntu 24.04,
Docker 29.9, Compose 5.7, et le `daemon.json` du TP 7), avec le vrai `installer.sh` et le chemin
d'un élève, commit par commit, jusqu'au push ; chaque message d'erreur provoqué une fois ; les
sorties notées après `#` sont réelles. Traefik est le vrai binaire v3.7.19 ; Redis et PostgreSQL
ont les vrais scripts de leurs images officielles, mais des serveurs d'Ubuntu (Docker Hub n'est pas
joignable d'ici). GitHub a été remplacé par un dépôt local à la même adresse et une fausse API. Le
bac à sable n'a ni DNS public ni Internet entrant : **le vrai certificat Let's Encrypt n'a pas pu
être obtenu ici**. Tu le vérifies sur centrale avant l'atelier (étape 3 ci-dessous).

## Le plan

| Heure | Durée | Bloc | Diapos |
|---|---|---|---|
| 0:00 | 10 min | Accueil : ce qu'on construit, les règles | 1–5 |
| 0:10 | 15 min | **Étape 1** : le dépôt et les secrets | 6–7 |
| 0:25 | 20 min | **Étape 2** : la base et Redis | 8–9 |
| 0:45 | 25 min | **Étape 3** : l'API, et son cache | 10–12 |
| 1:10 | 15 min | **Étape 4** : le site | 13 |
| 1:25 | 5 min | Le point, avant la pause | 14 |
| 1:30 | 60 min | **Pause** | 15 |
| 2:30 | 30 min | **Étape 5** : Traefik en HTTPS, sur Internet | 16–22 |
| 3:00 | 20 min | **Étape 6** : une sauvegarde chaque minute | 23–25 |
| 3:20 | 10 min | **Étape 7** : l'exercice d'incendie | 26 |
| 3:30 | 20 min | **Étapes 8 et 9** : le README, GitHub | 27–29 |
| 3:50 | 10 min | Bonus (trois API), à retenir, la suite | 30–33 |

## Avant l'atelier (la veille, 45 minutes)

1. **Huit noms chez Namecheap** (10 minutes) : un CNAME par machine, `boutique.<prénom>` →
   `<prénom>.formationdevops.xyz.`, TTL 5 min (le tableau est dans `corriges/projet2.md`). Fais-le
   **la veille** : un nom demandé avant d'exister est retenu « absent » un moment, par les VM et par
   Let's Encrypt. Vérifie dans Git Bash :
   ```bash
   nslookup boutique.nora.formationdevops.xyz    # un alias, puis l'adresse de nora
   ```
2. **Le kit sur les VM.** Dézippe `projet2-kit.zip` à côté de `tp.sh` : il ajoute `tp/projet2/` et
   `corriges/` (rien d'autre ne change). Puis, dans Git Bash :
   ```bash
   bash tp.sh installer projet2      # « Projet 2 installé : 9 étapes … », et l'avis : nginx tient encore 80 et 443
   bash tp.sh notes projet2          # tout le monde à 0/9
   ```
   L'installateur pose `~/mboa-market` (le code, et les fichiers à compléter), les étapes dans
   `/srv/mboamarket/tickets/projet2.md`, le vérificateur, et lance en fond le téléchargement des
   images qui manquent (Traefik et Redis surtout) : la VM ne les attendra pas pendant l'atelier.
   L'avis sur nginx est normal : c'est l'étape 5 qui l'arrête.
3. **Le vrai certificat, sur centrale** (15 minutes, la marche à suivre est dans
   `corriges/projet2.md`) : le corrigé démarré sur centrale, puis
   https://boutique.centrale.formationdevops.xyz dans ton navigateur : le cadenas doit dire Let's
   Encrypt. Rien ? Envoie-moi `sudo docker compose logs traefik | grep -i acme`. Puis
   `sudo docker compose down -v` : le certificat reste, et resservira devant eux. Ce sera aussi
   l'occasion de voir arriver les robots dans le journal de Traefik.
4. **Sur centrale**, ensuite :
   ```bash
   sudo docker images | grep -E 'traefik|redis|postgres|nginx'   # les quatre sont là
   sudo ss -ltnp '( sport = :80 or sport = :443 )'               # rien : le projet 1 est arrêté
   ls ~/mboa-market                                               # le point de départ est posé
   ```
   La boutique du TP 8 (port 8082) peut rester allumée : les noms et les ports ne se croisent pas.
5. **Le message aux élèves, la veille** : venir avec leur compte GitHub (le mot de passe, et le
   téléphone si la double authentification est active) ; trouver leur adresse « noreply » (GitHub →
   Settings → Emails → cocher « Keep my email addresses private ») ; vérifier que `ssh labo` marche
   dans Git Bash. Et leur dire que la boutique s'ouvrira sur leur téléphone.
6. **Tes fenêtres** : [GitHub], [Git Bash], deux `ssh labo-centrale` (une pour taper, une pour
   `docker compose logs -f`), et `corriges/mboa-market/` ouvert dans un éditeur, pour copier si une
   étape coince.

> **En partage d'écran** : jamais `cat .env`, jamais `docker compose config` sans `--quiet`, jamais
> `docker inspect` brut (il affiche l'environnement), jamais `~/.ssh/github_mboa` (la clé privée) :
> on ne montre que le `.pub`.

---

# Partie 1 · Construire (0:00 → 1:30)

# 0:00 · Accueil : ce qu'on construit, les règles (10 min) · diapos 1 à 5

**Le but** : qu'ils voient le résultat avant de taper la première ligne, et les règles du jeu.

**Tu dis**

- Diapo 2 : neuf étapes, neuf commits. Avant la pause, on monte la boutique ; après, on l'ouvre
  sur Internet, en HTTPS, on sauvegarde, on casse tout, on restaure, et on publie le code.
- Diapo 3, le schéma : rien de nouveau dans les cases, sauf deux pièces. **Traefik** : un reverse
  proxy comme le nginx du TP 5, mais qui se règle tout seul en lisant Docker. **cron** : le
  planificateur, qui lancera la sauvegarde chaque minute. Et Let's Encrypt, que Traefik appelle
  tout seul. Le reste, ils l'ont fait au TP 8.
- Diapo 4, la boutique finie : le code (l'API, la page) est fourni, ce n'est pas un cours de
  programmation. Ce qu'ils écrivent, c'est **tout ce qui la fait tourner** : `compose.yaml`, les
  `Dockerfile`, la crontab, le `.gitignore`, le README.
- Diapo 5, les règles. Insiste sur deux : `.gitignore` **avant** `.env` (le dépôt sera public), et
  une étape = un commit.

**Tu montres** [centrale] :

```bash
cd ~/mboa-market && ls -a
less /srv/mboamarket/tickets/projet2.md       # les étapes ; q pour sortir
sudo labo-verifier projet2                    # 0/9, avec la raison de chaque ✗
```

**Ils retiennent** : on construit un service à la fois, on vérifie, on commit.

# 0:10 · Étape 1 : le dépôt et les secrets (15 min) · diapos 6 et 7

**Le but** : un dépôt Git propre dès le premier commit, et un `.env` qui ne peut pas y entrer.

**Tu montres** [centrale] (eux, sur leur VM) :

```bash
git config --global user.name "Ton Prénom Ton Nom"
git config --global user.email "ID+compte@users.noreply.github.com"   # GitHub → Settings → Emails
cd ~/mboa-market
git init -b main
nano .gitignore                       # les 7 lignes de la diapo 6
git add -A
git status                            # db/init.sql est dans la liste ; pas de .env
git commit -m "Le point de départ : le code et le .gitignore"
cp .env.exemple .env && chmod 600 .env
sed -i "s/^POSTGRES_PASSWORD=.*/POSTGRES_PASSWORD=$(openssl rand -hex 16)/" .env
sed -i "s/^REDIS_PASSWORD=.*/REDIS_PASSWORD=$(openssl rand -hex 16)/" .env
sed -i "s/^MBOA_JETON=.*/MBOA_JETON=$(openssl rand -hex 16)/" .env
git status                            # nothing to commit, working tree clean
git check-ignore -v .env              # .gitignore:2:.env	.env
sudo labo-verifier projet2            # P2-01 ✓
```

**Tu dis**

- L'e-mail : il est écrit dans chaque commit, et le dépôt sera public. L'adresse « noreply » de
  GitHub le garde privé. (Avec leur vrai e-mail et la protection de GitHub cochée, le push sera
  refusé plus tard : `GH007`. Autant le régler maintenant.)
- `.gitignore` d'abord : à ce moment, `.env` n'existe pas encore. Il ne pourra jamais être ajouté
  par accident, même avec `git add -A`.
- Le piège montré exprès : `*.sql` cache **aussi** `db/init.sql`. Sans la ligne `!db/init.sql`, tout
  marche sur la VM… mais GitHub ne reçoit jamais ce fichier : qui clone le dépôt a une boutique
  vide. Le vérificateur le dit dès maintenant.
- `openssl rand -hex 16` : 32 caractères au hasard. Trois secrets : la base, Redis, et le jeton de
  l'API. La boutique sera sur Internet : tout le monde pourra la lire ; pour y ajouter un produit, il
  faudra le jeton. Personne ne les tape, personne ne les retient : ils vivent dans `.env`, en 600.

**Ils retiennent** : `.gitignore` avant le secret ; `git status` ne montre pas `.env` : c'est la preuve.

# 0:25 · Étape 2 : la base et Redis (20 min) · diapos 8 et 9

**Le but** : les deux services de données, healthy, sur un réseau interne, sans aucun port.

**Tu montres** [centrale] : dans `compose.yaml`, sous `services:`, écris `db` puis `redis`, puis en
bas `networks:` et `volumes:` (diapo 8 ; le texte exact est dans le support, partie 2). Puis :

```bash
sudo docker compose config --quiet && echo "le fichier est valide"
sudo docker compose up -d db redis
sudo docker compose ps                                  # db et redis : (healthy) au bout de 10 secondes
sudo docker compose exec redis redis-cli ping           # PONG
sudo docker compose exec redis sh -c 'env -u REDISCLI_AUTH redis-cli ping'   # NOAUTH Authentication required.
sudo docker compose exec db psql -U mboa -d boutique -c 'SELECT nom, prix FROM produits'   # les 6 produits
sudo docker run --rm --network mboa-market_back alpine:3.22 wget -qO- -T 3 http://example.com
# wget: bad address 'example.com'        ← le réseau back n'a pas Internet
sudo labo-verifier projet2                              # P2-02 ✓
git add -A && git commit -m "La base et Redis"
```

**Tu dis**

- `db`, ils l'ont écrit au TP 8. Une différence : les variables viennent de `.env` par
  `environment:` et `${…}`, plus par `env_file`. Chaque service ne reçoit que ce dont il a besoin.
- `${POSTGRES_PASSWORD:?…}` : si la variable manque, Compose refuse de démarrer, avec notre message.
- `$$POSTGRES_USER` dans le healthcheck : le double `$` dit à Compose « pas pour toi » ; c'est le
  shell du conteneur qui lit sa propre variable.
- Redis : `--requirepass` exige un mot de passe ; `REDISCLI_AUTH` le donne à `redis-cli` dans le
  conteneur. `--save 60 1` : une copie sur disque chaque minute s'il y a du neuf (le compteur de
  visites survivra à un redémarrage, grâce au volume `redisdata`).
- Pourquoi le mot de passe ET le réseau interne : un Redis sans mot de passe avec un port ouvert sur
  Internet est pris en quelques minutes. Deux protections valent mieux qu'une.
- Le `WARNING Memory overcommit must be enabled!` dans `docker compose logs redis` : sans
  conséquence ici. Le régler toucherait le noyau de la VM : on ne le fait pas.

**Ils retiennent** : `healthy`, sur `back`, sans `ports:` ; `config --quiet` avant chaque `up`.

# 0:45 · Étape 3 : l'API, et son cache (25 min) · diapos 10 à 12

**Le but** : Compose construit l'image, l'API attend ses deux dépendances, et le cache se voit.

**Tu montres** [centrale] :

```bash
cp ~/tp08/boutique/api/Dockerfile backend/Dockerfile
nano backend/Dockerfile               # --interval=30s → --interval=10s : c'est la seule différence
nano compose.yaml                     # le service backend (diapo 11)
sudo docker compose up -d --build backend      # 1 à 2 minutes la première fois : pip
sudo docker compose ps backend                 # (healthy) au bout de 10 à 20 secondes
sudo docker run --rm --network mboa-market_front alpine:3.22 wget -qO- http://backend:8000/sante
# {"etat":"ok","base":"ok","cache":"ok"}
sudo docker run --rm --network mboa-market_front alpine:3.22 wget -qO- http://backend:8000/produits
sudo labo-verifier projet2                     # P2-03 ✓
git add -A && git commit -m "L'API"
```

**Tu dis**

- Diapo 10 : le Dockerfile du TP 8, tel quel (deux étages, un compte sans droits, uid 10001). La
  seule différence : le healthcheck toutes les 10 secondes, parce que Traefik (étape 5) ne route vers
  un conteneur que quand il est `healthy`. À 30 secondes, la boutique mettrait 30 secondes à
  apparaître.
- Diapo 11 : `build: ./backend` et `image: mboa-api:3.0` : Compose construit, et nomme l'image. Le
  contexte de construction, c'est `backend/` : `.env` n'entre jamais dans l'image.
- `depends_on` avec `service_healthy` pour **les deux** : plus de « connection refused » au démarrage.
- `MBOA_JETON` : le jeton qui permet d'écrire. Sans lui, l'API refuse tout ajout (401) ; le `:?`
  arrête Compose s'il manque dans `.env`.
- Deux réseaux : `front` (Traefik viendra la chercher là) et `back` (la base et Redis).
- Diapo 12, le cache. Montre-le à la main :

```bash
sudo docker compose exec redis redis-cli get produits    # (nil) : rien en cache
sudo docker run --rm --network mboa-market_front alpine:3.22 wget -qO- http://backend:8000/produits > /dev/null
sudo docker compose exec redis redis-cli ttl produits    # 28, 27… : Redis l'oublie seul dans 30 secondes
```

- La règle d'or du cache, et une histoire vraie de la préparation : le client Redis de Python
  réessaie trois fois par défaut, 4 secondes. Quand Redis tombait, `/sante` dépassait le délai du
  healthcheck, l'API devenait `unhealthy`, et Traefik la retirait : **le cache faisait tomber la
  boutique**. Le code coupe les nouveaux essais (une seconde au plus) : sans Redis, `/sante` répond
  `"etat":"degrade"`, et la boutique sert depuis la base. Montre-le :

```bash
sudo docker compose stop redis
sudo docker run --rm --network mboa-market_front alpine:3.22 wget -qO- http://backend:8000/sante
# {"etat":"degrade","base":"ok","cache":"ko","raison":"Redis : …"}
sudo docker compose start redis
```

**Ils retiennent** : `build` + `image` ; `service_healthy` ; un cache ne fait jamais tomber ce qu'il accélère.

# 1:10 · Étape 4 : le site (15 min) · diapo 13

**Le but** : la deuxième image construite par Compose, sur `front` seulement.

**Tu montres** [centrale] :

```bash
nano frontend/Dockerfile          # 4 lignes : FROM, COPY nginx.conf, COPY site/, HEALTHCHECK (diapo 13)
nano compose.yaml                 # le service frontend
sudo docker compose up -d --build frontend
sudo docker run --rm --network mboa-market_front alpine:3.22 wget -qO- http://frontend/ | head -n 6
sudo labo-verifier projet2        # P2-04 ✓
git add -A && git commit -m "Le site"
```

**Tu dis**

- `nginx.conf` est fourni : ouvre-le. `server_tokens off` (nginx ne dit pas sa version, comme au
  projet 1) et une `Content-Security-Policy` : le navigateur n'exécute que ce qui vient de la
  boutique elle-même.
- Ouvre `frontend/site/app.js` : les adresses sont **relatives** (`api/produits`, sans `/` devant),
  donc la page marche à n'importe quelle adresse ; et les noms de produits sont posés avec
  `textContent`, jamais `innerHTML` : un produit qui s'appellerait `<script>…` reste du texte.
- Pour l'instant, personne ne peut ouvrir la page dans un navigateur : aucun port publié. C'est voulu.

**Ils retiennent** : le site ne parle jamais à la base ; il appelle `/api`.

# 1:25 · Le point, avant la pause (5 min) · diapo 14

**Tu montres** : `git log --oneline` (quatre commits) et, dans Git Bash, `bash tp.sh notes projet2`
à l'écran, sans commenter les prénoms.

**Tu dis** : ceux qui ne sont pas à 4/9 rattrapent pendant la pause, avec le support. La boutique
peut rester allumée : `restart: unless-stopped`.

---

# 1:30 · Pause (1 heure) · diapo 15

Pendant la pause, ceux qui veulent : ouvrir GitHub dans leur navigateur et vérifier qu'ils sont
connectés, et retrouver leur adresse « noreply ».

---

# Partie 2 · Ouvrir, sauvegarder, publier (2:30 → 4:00)

# 2:30 · Étape 5 : Traefik en HTTPS, sur Internet (30 min) · diapos 16 à 22

**Le but** : une seule porte, en HTTPS, qui se règle toute seule ; la boutique sur Internet, à leur
nom, avec un vrai certificat ; et le projet 1 arrêté proprement.

**Tu dis** (diapo 16) : les quatre mots de Traefik, dans l'ordre où une requête les traverse. Les
**entrypoints** : `web` (80) ne fait que renvoyer vers `websecure` (443, HTTPS). Le **router** : une
règle, `Host(…) && PathPrefix(\`/api\`)`. Les **middlewares** : enlever `/api` (l'API ne connaît que
`/sante`), et limiter le débit. Le **service** : les conteneurs de `backend`, port 8000. nginx, au
TP 5, il fallait lui écrire sa configuration ; Traefik regarde Docker, lit les **étiquettes**
(labels), se reconfigure seul, et va chercher lui-même son certificat.

**Tu montres** [centrale] (diapo 17) : le nom, puis les ports.

```bash
sed -i "s/TON-PRENOM/$(hostname -s)/" .env
grep '^DOMAINE=' .env                                   # DOMAINE=boutique.centrale.formationdevops.xyz
getent hosts boutique.centrale.formationdevops.xyz      # l'adresse de centrale : le DNS est prêt
sudo ss -ltnp '( sport = :80 or sport = :443 )'         # eux : "nginx" (sur centrale : plus rien, depuis l'essai)
sudo systemctl disable --now nginx
sudo systemctl disable --now certbot.timer
sudo install -d -m 700 /var/lib/mboa-market/letsencrypt
```

**Tu dis** (diapo 17)

- `boutique.<prénom>` est un alias (CNAME) de `<prénom>.formationdevops.xyz`, posé la veille chez
  Namecheap. Un seul enregistrement A par VM : si l'adresse change, on ne corrige que lui.
- `DOMAINE` n'a rien de secret : on peut l'afficher. Les mots de passe et le jeton, jamais.
- nginx s'arrête pour de bon (`disable --now`) : le projet 1 a fini son travail. Son site, sa
  configuration et son certificat restent sur la machine. On ne pousse plus sur `serveur-durci` :
  son déploiement relancerait nginx.

**Tu dis** (diapo 18), Let's Encrypt en trois temps : Traefik demande un certificat ; Let's Encrypt
donne un jeton, et vient le lire sur le port 80, à l'adresse que donne le DNS (le défi HTTP-01) ; le
certificat (90 jours) arrive, Traefik le range dans `acme.json` et le renouvelle seul. Les limites :
5 certificats par semaine pour un même nom (d'où le dossier hors des volumes : le `down -v` de
l'étape 7 ne l'efface pas), et 5 échecs en une heure bloquent le nom une heure. On ne relance pas en
boucle : on lit le journal.

**Tu montres** [centrale] : le service `traefik` (diapo 19), puis les `labels:` de `backend` et de
`frontend` (diapo 20). Puis :

```bash
sudo docker compose config --quiet && sudo docker compose up -d --build
D=$(sed -n 's/^DOMAINE=//p' .env)
curl -sI "http://$D/" | grep -iE '^(HTTP|location)'     # 308, vers https://
curl -sS "https://$D/api/sante"
# 404 page not found                    ← trop rapide : Traefik attend que l'API soit healthy
# curl: (60) SSL certificate problem    ← le certificat n'est pas encore là (10 à 30 secondes)
curl -sS "https://$D/api/sante"
# {"etat":"ok","base":"ok","cache":"ok"}
curl -sI "https://$D/api/produits" | grep -i x-cache     # x-cache: MISS, puis HIT
curl -s -X POST "https://$D/api/produits"                # 401 : il faut le jeton
curl -s http://127.0.0.1:8084/api/http/routers | grep -o '"rule":"[^"]*"'   # le tableau de bord
sudo labo-verifier projet2                                # P2-05 ✓
git add -A && git commit -m "Traefik devant, en HTTPS"
```

**Puis le navigateur** (diapo 21) : https://boutique.centrale.formationdevops.xyz au projecteur, le
cadenas, « Émis par : Let's Encrypt ». Et chacun ouvre la sienne **sur son téléphone** : c'est le
moment du projet, laisse-leur une minute.

**Tu dis**

- `0.0.0.0` (diapo 19) : le `daemon.json` du TP 7 publie sur `127.0.0.1` si on ne dit rien. Avec
  `"80:80"`, la boutique marcherait… depuis la VM seulement, et Let's Encrypt ne joindrait rien ;
  le vérificateur le dit. Docker passe devant ufw : `0.0.0.0` ouvre vraiment au monde, c'est pour ça
  qu'on ne l'écrit que pour Traefik.
- `exposedbydefault=false` : sans lui, Traefik publierait **tous** les conteneurs, la base comprise.
  Avec lui, seuls ceux qui le demandent (`traefik.enable=true`).
- `--providers.docker.network=mboa-market_front` : l'API a deux adresses ; sans cette ligne, Traefik
  prend parfois celle de `back`, qu'il ne joint pas : `Bad Gateway` une fois sur deux.
- La priorité : `Host(…)` et `Host(…) && PathPrefix(\`/api\`)` se recouvrent ; la règle la plus
  longue gagne, celle de l'API.
- `v3.7` : Traefik 3.5 et plus ancien ne parlent pas à Docker 29 (`client version 1.24 is too old`).
  C'est pour ça qu'on épingle une version suivie.
- Diapo 22, **la sécurité**, à dire lentement. Le socket Docker, c'est la clé de la maison : qui
  parle à `/var/run/docker.sock` commande Docker, donc peut lancer un conteneur qui monte `/` : il
  est root. Le `:ro` protège le fichier, pas les ordres. Et Traefik est maintenant sur Internet. En
  production : un proxy du socket qui ne laisse passer que la lecture, et Traefik toujours à jour.
  C'est une vraie question d'entretien.
- **Le jeton** : sans lui, n'importe qui ajouterait des produits (et des noms injurieux) sur une page
  à notre nom de domaine. Lire est public ; écrire est réservé. La page ne fait que lire.
- **Tout certificat est public** (les journaux de transparence) : dans l'heure, des robots viennent.
  Garde-le pour la fin : `sudo docker compose logs traefik | grep -E 'wp-login|\.env|\.git'`.

**Ils retiennent** : `web` renvoie vers `websecure` ; `Host(…)` ; le port 80 pour Let's Encrypt ;
`0.0.0.0` seulement pour la porte ; le socket Docker = root.

# 3:00 · Étape 6 : une sauvegarde chaque minute (20 min) · diapos 23 à 25

**Le but** : un conteneur qui ne fait qu'une chose, prouvée par son healthcheck.

**Tu dis** (diapo 23) : cron, le planificateur. Cinq champs, puis la commande. `* * * * *`, c'est
chaque minute : aujourd'hui, pour voir les fichiers arriver. En production : `30 2 * * *`, chaque
nuit à 2 h 30. Kubernetes (module 3) a le même format, dans ses CronJob.

**Tu montres** [centrale] :

```bash
cat sauvegarde/sauvegarder.sh         # fourni : lis-le avec eux (diapo 24)
nano sauvegarde/crontab               # la ligne : * * * * * /usr/local/bin/sauvegarder > /proc/1/fd/1 2> /proc/1/fd/2
nano sauvegarde/Dockerfile            # FROM postgres:18-alpine, deux COPY, HEALTHCHECK, ENTRYPOINT crond
nano compose.yaml                     # le service sauvegarde
sudo install -d -m 700 /var/backups/mboa-market
sudo docker compose up -d --build sauvegarde
sudo docker compose logs -f sauvegarde                   # dans ta deuxième fenêtre ; attends la minute
# crond: crond (busybox 1.37.0) started, log level 8
# crond: USER root pid  70 cmd /usr/local/bin/sauvegarder > /proc/1/fd/1 2> /proc/1/fd/2
# 2026-11-22 01:47:00 sauvegarde boutique-20261122-0147.sql.gz : 4.0K, 1 au total
sudo ls -l /var/backups/mboa-market
# -rw------- 1 root root 1068 Nov 22 00:47 boutique-20261122-0147.sql.gz
sudo labo-verifier projet2             # P2-06 ✓ au bout de deux minutes (deux fichiers)
git add -A && git commit -m "La sauvegarde chaque minute"
```

**Tu dis**, en lisant `sauvegarder.sh` :

- **La même image que la base** : même `pg_dump`, rien à télécharger. `pg_dump` lit tout seul
  `PGHOST`, `PGUSER`, `PGPASSWORD`… que Compose donne au conteneur.
- **Un fichier `.part`, `gzip -t`, puis `mv`** : un `.sql.gz` n'existe que complet. Une sauvegarde
  coupée au milieu ne passera jamais pour bonne.
- **`umask 077`** : 600, root seul. Une sauvegarde, c'est **toutes** les données.
- **La rotation** : une heure gardée (`GARDER_MINUTES`). Le healthcheck dit `healthy` tant que la
  dernière a moins de 2 minutes : il prouve que le job tourne.
- **busybox crond passe l'environnement** du conteneur à la tâche : vérifié. Le cron de Debian
  l'efface : si un jour une tâche cron « ne trouve pas sa variable », c'est ça.
- **`/proc/1/fd/1`** : la sortie va au processus 1 du conteneur (crond), donc dans `docker compose logs`.
- **`tmpfs: /var/lib/postgresql`** : l'image postgres déclare un `VOLUME` à cet endroit ; sans le
  tmpfs, Docker créerait un volume anonyme vide à chaque conteneur (cours 6, les volumes orphelins).
- L'heure du nom de fichier est celle de Douala (`TZ`) ; celle de `ls`, celle de la VM (UTC). Le dire,
  sinon quelqu'un demandera pourquoi il y a une heure d'écart.

**Ils retiennent** : `* * * * *` ; une sauvegarde n'existe que complète, relue, et en 600 ; hors du dépôt.

# 3:20 · Étape 7 : l'exercice d'incendie (10 min) · diapo 26

**Le but** : la phrase du cours 6, prouvée sur leur projet : une sauvegarde qu'on n'a jamais
restaurée n'existe pas.

**Tu montres** [centrale] :

```bash
D=$(sed -n 's/^DOMAINE=//p' .env)
sed -n 's/^MBOA_JETON=/Authorization: Bearer /p' .env | curl -s -H @- -X POST \
    -H 'Content-Type: application/json' -d '{"nom": "Savon noir", "prix": 600}' "https://$D/api/produits"
sudo docker compose logs --tail 2 sauvegarde     # attends la minute : cette sauvegarde-là contient le savon noir
sudo docker compose down -v                      # l'incendie : la base ET son volume
sudo docker compose up -d --wait                 # jusqu'à ce que tout soit « healthy »
curl -s "https://$D/api/produits"                # 6 produits : le savon noir a disparu
sudo ./restaurer.sh                              # attends encore une minute, puis relance-le :
#   boutique-20261122-0150.sql.gz                ← APRÈS l'incendie : la base neuve
#   boutique-20261122-0149.sql.gz                ← AVANT : c'est elle
sudo ./restaurer.sh boutique-20261122-0149.sql.gz
# La base va être remplacée par boutique-20261122-0149.sql.gz. Tape « oui » pour continuer : oui
# Restauré : boutique-20261122-0149.sql.gz
curl -s "https://$D/api/produits"                # le savon noir est revenu
sudo labo-verifier projet2                       # P2-07 ✓ (et il reste acquis)
```

**Tu dis**

- Le piège, et c'est pour ça que `restaurer.sh` n'a pas de choix « par défaut » : après l'incendie,
  la sauvegarde a **continué**. La plus récente est celle de la base neuve, vide de nos produits.
  On choisit l'heure d'avant l'incident, qui est dans le nom du fichier.
- `restaurer.sh` (fourni, à lire avec eux) : il arrête la sauvegarde pendant la restauration, rejoue
  le fichier avec `psql`, vide le cache Redis (sinon la page garde l'ancienne liste 30 secondes), et
  relance la sauvegarde, même si la restauration échoue (`trap`).
- Le jeton passe par l'**entrée** de curl (`-H @-`), pas par sa ligne de commande : `ps` montre les
  lignes de commande à tous les comptes de la machine.
- `down -v` a aussi effacé `redisdata` : le compteur de visites repart à zéro. Ce n'est qu'un cache.
  Le certificat, lui, a survécu : il est dans `/var/lib/mboa-market/letsencrypt`, hors des volumes.
- La rotation garde une heure : après une panne, on a une heure pour s'en apercevoir. En production :
  une par nuit, gardée des semaines, et une copie ailleurs (la règle 3-2-1 du cours 6).

**Ils retiennent** : on restaure la sauvegarde d'**avant** l'incident ; on l'a fait une fois, donc on sait le faire.

# 3:30 · Étapes 8 et 9 : le README, GitHub (20 min) · diapos 27 à 29

**Le but** : le code sur GitHub, avec un README qui donne envie de l'ouvrir, et sans aucun secret.

**Étape 8** (5 min, diapo 27) : ils remplacent chaque « À COMPLÉTER » du README et de la licence
(l'adresse de leur boutique, tout en haut ; leur compte dans l'adresse du clone ; une phrase à eux ;
trois choses apprises ; leur nom). `grep -n "COMPLÉTER" README.md LICENSE` ne doit plus rien
afficher. Commit. P2-08 ✓.

**Étape 9** (15 min, diapos 28 et 29). **Tu montres**, étape par étape, et ils suivent :

1. [GitHub] **New repository** : `mboa-market`, **Public**, **sans** README, sans `.gitignore`, sans
   licence. Create repository.
2. [centrale] Une clé rien que pour ce dépôt :
   ```bash
   ssh-keygen -t ed25519 -f ~/.ssh/github_mboa -N "" -C "mboa-market@$(hostname -s)"
   cat ~/.ssh/github_mboa.pub          # la partie PUBLIQUE, celle qu'on colle
   ```
3. [GitHub] Dans le dépôt : **Settings → Deploy keys → Add deploy key**. Title : `VM centrale` ;
   Key : la ligne `ssh-ed25519 …` ; coche **Allow write access** ; **Add key**.
4. [centrale] :
   ```bash
   cat >> ~/.ssh/config << 'FIN'
   Host github.com
       IdentityFile ~/.ssh/github_mboa
       IdentitiesOnly yes
   FIN
   chmod 600 ~/.ssh/config
   ssh -T git@github.com
   # ED25519 key fingerprint is SHA256:+DiY3wvvV6TuJJhbpZisF/zLDA0zPMSvHdkr4UvCOqU.  ← compare, puis yes
   # Hi donaldte/mboa-market! You've successfully authenticated, but GitHub does not provide shell access.
   git remote add origin git@github.com:donaldte/mboa-market.git
   git push -u origin main
   sudo labo-verifier projet2           # P2-09 ✓ : 9/9
   ```
5. [GitHub] Rafraîchis : le README en page d'accueil, son schéma dessiné, l'adresse de la boutique
   en haut ; dans les fichiers, **ni `.env` ni sauvegarde**.

**Tu dis**

- Pourquoi une **clé de déploiement** : elle n'ouvre **que** ce dépôt. Si la VM est prise, on la
  retire dans Deploy keys, et c'est fini. La partie privée ne quitte jamais la VM. Pas de phrase de
  passe (c'est une clé de serveur) : c'est justement pour ça qu'elle n'ouvre qu'un dépôt.
- **L'empreinte** : la première connexion montre l'empreinte de github.com. On la compare avec celle
  que GitHub publie (docs.github.com, « GitHub's SSH key fingerprints ») avant de taper `yes`. C'est
  ce qui empêche quelqu'un de se faire passer pour GitHub.
- **Un secret poussé est brûlé** : on ne l'efface pas de l'historique (le dépôt est public, il a
  peut-être déjà été copié), on le **change**. La procédure est dans le support et dans `projet2.md`.

**Ils retiennent** : une clé par dépôt ; on compare l'empreinte ; le README est la vitrine du projet.

# 3:50 · Bonus, à retenir, la suite (10 min) · diapos 30 à 33

**Le bonus** (diapo 30), s'il reste 3 minutes :

```bash
sudo docker compose up -d --scale backend=3
for i in 1 2 3 4 5 6; do curl -s -o /dev/null -D - "https://$D/api/" | grep -i x-servi; done | sort | uniq -c
#       2 x-servi-par: 5da732461ccb
#       2 x-servi-par: b81127036fc3
#       2 x-servi-par: bc82b16d2b4d
sudo docker compose up -d --scale backend=1
```

**Tu dis** : au TP 8, il fallait un `resolver` et une variable dans nginx. Traefik suit Docker en
direct : trois conteneurs avec les mêmes labels, c'est un service à trois serveurs, servis chacun
son tour. C'est la porte vers Kubernetes.

**Puis** : diapo 31 (les neuf étapes), `bash tp.sh notes projet2` à l'écran ; diapo 32, à retenir ;
diapo 33, la suite : les neuf étapes à 9/9 cette semaine, et le dépôt propre, c'est leur projet de
portfolio. S'il reste une minute : les robots dans le journal de Traefik
(`sudo docker compose logs traefik | grep -E 'wp-login|\.env|\.git'`).

---

## Si ça casse

| Ce qui arrive | Quoi faire |
|---|---|
| `error while interpolating services.db.environment.POSTGRES_PASSWORD: required variable POSTGRES_PASSWORD is missing a value: il manque POSTGRES_PASSWORD dans .env (cp .env.exemple .env)` | pas de `.env` dans `~/mboa-market` (ou lancé depuis un autre dossier) : `cp .env.exemple .env`, `chmod 600`, les trois `sed` |
| `go-yaml load error in scanner … found character that cannot start any token` | une **tabulation** dans `compose.yaml` (le numéro de ligne est dans le message) : des espaces seulement |
| `go-yaml load error in parser … did not find expected key` | une **indentation** fausse : deux espaces par niveau, alignés sur le service du dessus |
| `dependency failed to start: container mboa-market-db-1 is unhealthy` | `sudo docker compose logs db` ; le plus souvent, un volume d'un essai précédent avec un autre mot de passe |
| `password authentication failed for user "mboa"` dans `/sante` | le mot de passe de `.env` a changé après le premier démarrage de la base : remettre l'ancien, ou `ALTER USER` (support), ou `down -v` si les données ne comptent pas |
| `/api` répond `404 page not found` | Traefik n'a pas de route : l'API n'est pas encore `healthy` (attendre 20 secondes), ou ses labels (`traefik.enable=true`) |
| `/api/sante` répond une page HTML « 404 Not Found » | la requête arrive à l'API avec `/api` devant : le middleware stripprefix manque dans les labels |
| `Bad Gateway` | Traefik ne joint pas le conteneur : `--providers.docker.network=mboa-market_front`, ou le service pas sur `front` |
| traefik ne démarre pas : `failed to bind host port for 0.0.0.0:80 … address already in use` | nginx (le projet 1) tient encore le port : `sudo systemctl disable --now nginx`, puis `sudo docker compose up -d` |
| `getent hosts boutique.<prénom>…` ne répond rien | le CNAME manque (Namecheap), ou la VM a retenu « absent » : `sudo resolvectl flush-caches` |
| `curl: (60) SSL certificate problem` qui dure, ou le cadenas barré | Traefik n'a pas de certificat et sert le sien : `sudo docker compose logs traefik \| grep -i acme`. Le DNS, le port 80 publié sur `127.0.0.1` (le `0.0.0.0` oublié : le vérificateur le dit), ou un `DOMAINE` mal écrit. Après la correction : `sudo docker compose up -d --force-recreate traefik` |
| `too many failed authorizations recently` | 5 échecs en une heure pour ce nom : corriger la cause, puis attendre l'heure ; l'élève continue les étapes 6 à 9 en attendant |
| `401` au POST de l'étape 7 | le jeton : la ligne `sed -n 's/^MBOA_JETON=…'` copiée telle quelle, et `MBOA_JETON` dans `environment:` de backend (P2-03 le vérifie) |
| `sauvegarde` redémarre en boucle | `sudo docker compose logs sauvegarde` : la crontab, ou l'`ENTRYPOINT` (`["crond", "-f", "-d", "8"]`) |
| Pas de fichier dans `/var/backups/mboa-market` | attendre la minute ; `DOSSIER_SAUVEGARDES` dans `.env` ; un dossier `sauvegardes` apparu **dans** le dépôt (Docker l'a créé, à root) : `sudo rm -r ~/mboa-market/sauvegardes` |
| `Permission denied (publickey)` au push | la clé n'est pas dans Deploy keys, ou c'est la partie privée qui a été collée (GitHub la refuse) ; `ssh -vT git@github.com` dit quelle clé est essayée |
| `ERROR: The key you are authenticating with has been marked as read only` | « Allow write access » pas coché : supprimer la clé dans Deploy keys et la rajouter, cochée |
| `! [rejected] main -> main (fetch first)` | le dépôt a été créé avec un README : `git pull --rebase origin main`, puis `git push` |
| `remote: error: GH007: Your push would publish a private email address` | `git config --global user.email "<noreply>"`, puis `git rebase -r --root --exec "git commit --amend --no-edit --reset-author"` et `git push` |
| `labo-verifier` : « GitHub limite les questions sans compte » | 60 questions par heure et par adresse : attendre quelques minutes (une réponse verte est gardée) |
| Un élève veut tout recommencer | `bash tp.sh reinitialiser projet2 <prénom>` (voir `corriges/projet2.md`) |

## Si on te pose la question

- **« Pourquoi Traefik et pas nginx, comme au TP 5 ? »** nginx est très bien quand les adresses ne
  bougent pas. Avec des conteneurs qui arrivent, partent et se multiplient, Traefik lit Docker et se
  règle seul. Les deux font le même métier ; le TP 5 nous a appris ce métier.
- **« Pourquoi le port 80 reste ouvert, si tout est en HTTPS ? »** Pour Let's Encrypt (il vient y
  lire son jeton) et pour renvoyer ceux qui tapent `http://` vers `https://`. Rien d'autre n'y répond.
- **« Pourquoi un jeton pour ajouter un produit ? »** La boutique est sur Internet, et son code est
  public : sans jeton, n'importe qui écrirait sur une page à notre nom de domaine. Lire est public ;
  écrire est réservé. C'est la différence entre une vitrine et un back-office.
- **« Une sauvegarde chaque minute, en vrai ? »** Non : c'est pour voir les fichiers arriver. En
  production, une par nuit, gardée des semaines, copiée hors du serveur ; et pour ne rien perdre
  entre deux, l'archivage des journaux de PostgreSQL (WAL), qui permet de revenir à la seconde près.
- **« Pourquoi crond tourne en root ? »** busybox crond ne sait pas changer de compte sinon. Le
  conteneur n'a ni port ni Internet, et ne fait qu'une chose. En entreprise, on le ferait souvent
  avec un cron du serveur, un CronJob Kubernetes, ou un outil fait pour (supercronic).
- **« Pourquoi Redis, si la base répond déjà ? »** Ici, pour apprendre : la liste ne change pas
  souvent, et des milliers de visiteurs la demandent. Le cache épargne la base ; s'il tombe, la
  boutique marche quand même. C'est exactement ce qu'on a vérifié.
- **« Un dépôt public, avec le compose.yaml, ce n'est pas dangereux ? »** Non, s'il n'y a pas de
  secret dedans : il dit comment la boutique est faite, pas comment y entrer. Les secrets sont dans
  `.env`, sur la VM ; `.gitignore` le refuse, et le vérificateur le contrôle.

## Le plan de secours si tu es en retard

- **Étape 3 trop longue** (le `pip install` lent) : pendant la construction, passe à l'explication
  du cache (diapo 12) ; montre la démo « Redis arrêté » à la fin seulement si tu as le temps.
- **Étape 5 trop longue** : les diapos 18 (Let's Encrypt) et 22 (la sécurité) en deux phrases
  chacune ; le tableau de bord, une seule commande.
- **Let's Encrypt coince pour un élève** (DNS, limite d'échecs) : il continue les étapes 6 à 9 ;
  P2-05 se validera quand le certificat arrivera (après la correction,
  `sudo docker compose up -d --force-recreate traefik`).
- **Étape 6** : `sauvegarder.sh` en trois idées (le `.part`, `gzip -t`, la rotation) ; le reste est
  dans le support.
- **Étapes 8 et 9** : si l'heure tourne, fais la clé de déploiement et le push avec eux, et laisse
  le README pour la semaine : P2-08 se valide chez eux (un commit, un push).
- Garde dans tous les cas l'**exercice d'incendie** (étape 7) : c'est la leçon du jour.
