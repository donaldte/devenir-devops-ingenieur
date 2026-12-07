# Projet 2 · Mboa Market : la boutique complète, de Compose à GitHub

Ton dossier : `~/mboa-market`. Le code y est déjà : l'API version 3 (`backend/`), le site
(`frontend/site/`), les premiers produits (`db/init.sql`), le script de sauvegarde
(`sauvegarde/sauvegarder.sh`) et la restauration (`restaurer.sh`).
À toi d'écrire ce qui fait tourner la boutique : `compose.yaml`, les trois `Dockerfile`, la
`crontab`, le `.gitignore`, puis le README.

```text
navigateur ─▶ traefik ─┬─▶ frontend   la page
  (HTTPS)    80 · 443  └─▶ backend    l'API, sous /api ─┬─▶ db      PostgreSQL 18
                                                        └─▶ redis   le cache
sauvegarde : pg_dump chaque minute ─▶ db ; les fichiers dans /var/backups/mboa-market
```

Une étape = un ticket = un commit. À la fin, la boutique est sur Internet, en HTTPS, à ton nom
(`https://boutique.<prénom>.formationdevops.xyz`), et son code sur GitHub, dans TON dépôt public.

Vérifie autant que tu veux : `sudo labo-verifier projet2`.

Cinq règles, comme en entreprise :

- `sudo docker …` pour Docker ; Git **sans** sudo : le dépôt est à toi ;
- une seule porte : Traefik, sur les ports 80 et 443 de la VM (à l'étape 5, le projet 1 les lui
  laisse). Aucun autre service n'a de `ports:`, et le tableau de bord de Traefik reste sur
  `127.0.0.1` ;
- `.gitignore` **avant** `.env` ; `.env` en 600, jamais dans Git, jamais à l'écran
  (`docker compose config` seulement avec `--quiet`) ;
- une base s'arrête avec `docker compose stop` ou `down`, jamais avec `docker rm -f` ;
- les sauvegardes vivent sur la machine (`/var/backups/mboa-market`), jamais dans le dépôt.

Les fichiers complets sont dans le support PDF. Ici : ce qu'il faut faire, et comment savoir que
c'est fait.

---

## P2-01 ★ Le dépôt et les secrets, dès le début (étape 1)

Ton identité dans Git, une fois pour toutes. Le dépôt sera public : pas ton vrai e-mail, mais
l'adresse privée que GitHub te donne (GitHub → Settings → Emails → « Keep my email addresses
private » : `12345678+compte@users.noreply.github.com`).

```bash
git config --global user.name "Ton Prénom Ton Nom"
git config --global user.email "12345678+compte@users.noreply.github.com"
cd ~/mboa-market
git init -b main
nano .gitignore
```

Le `.gitignore`, AVANT que `.env` n'existe :

```text
.env
*.sql.gz
*.sql
sauvegardes/
!db/init.sql
__pycache__/
*.pyc
```

(`*.sql` cacherait aussi `db/init.sql` : qui clonerait ton dépôt n'aurait pas les premiers
produits. Le `!` fait une exception.)

```bash
git add -A
git status                      # db/init.sql est là ; pas de .env (il n'existe pas encore)
git commit -m "Le point de départ : le code et le .gitignore"
cp .env.exemple .env && chmod 600 .env
sed -i "s/^POSTGRES_PASSWORD=.*/POSTGRES_PASSWORD=$(openssl rand -hex 16)/" .env
sed -i "s/^REDIS_PASSWORD=.*/REDIS_PASSWORD=$(openssl rand -hex 16)/" .env
sed -i "s/^MBOA_JETON=.*/MBOA_JETON=$(openssl rand -hex 16)/" .env
git status                      # « nothing to commit » : .env est ignoré
git check-ignore -v .env        # la ligne du .gitignore qui le cache
```

Trois secrets : un mot de passe pour la base, un pour Redis, et le jeton de l'API. La boutique
sera sur Internet : tout le monde pourra la lire, mais pour y ajouter un produit, il faudra ce
jeton.

**Terminé quand** `~/mboa-market` est un dépôt Git (branche `main`, au moins un commit), que
`.env` est à toi, en 600, ignoré par Git, avec trois secrets différents d'au moins 16 caractères
(`POSTGRES_PASSWORD`, `REDIS_PASSWORD`, `MBOA_JETON`), et que `db/init.sql` n'est pas ignoré.

**Indice** : `git status --ignored` montre aussi ce que Git ignore.

## P2-02 ★ La base et Redis, sur le réseau back (étape 2)

Dans `compose.yaml`, sous `services:`, écris `db` puis `redis` ; tout en bas, les réseaux et les
volumes :

```yaml
  db:
    image: postgres:18-alpine
    environment:
      POSTGRES_DB: ${POSTGRES_DB}
      POSTGRES_USER: ${POSTGRES_USER}
      POSTGRES_PASSWORD: ${POSTGRES_PASSWORD:?il manque dans .env, cp .env.exemple .env}
    volumes:
      - pgdata:/var/lib/postgresql
      - ./db/init.sql:/docker-entrypoint-initdb.d/init.sql:ro
    networks: [back]
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -h 127.0.0.1 -U $$POSTGRES_USER -d $$POSTGRES_DB"]
      interval: 5s
      timeout: 3s
      retries: 10
    restart: unless-stopped

  redis:
    image: redis:8.10-alpine
    command:
      - redis-server
      - --requirepass
      - ${REDIS_PASSWORD:?il manque dans .env, cp .env.exemple .env}
      - --save
      - "60"
      - "1"
    environment:
      REDISCLI_AUTH: ${REDIS_PASSWORD}
    volumes:
      - redisdata:/data
    networks: [back]
    healthcheck:
      test: ["CMD-SHELL", "redis-cli ping | grep -q PONG"]
      interval: 5s
      timeout: 3s
      retries: 10
    restart: unless-stopped

networks:
  front:
  back:
    internal: true

volumes:
  pgdata:
  redisdata:
```

```bash
sudo docker compose config --quiet && echo "le fichier est valide"
sudo docker compose up -d db redis
sudo docker compose ps                                           # db et redis : « healthy »
sudo docker compose exec redis redis-cli ping                    # PONG (REDISCLI_AUTH)
# sans le mot de passe, refusé (NOAUTH) :
sudo docker compose exec redis sh -c 'env -u REDISCLI_AUTH redis-cli ping'
sudo docker compose exec db psql -U mboa -d boutique -c 'SELECT nom, prix FROM produits'
git add -A && git commit -m "La base et Redis"
```

**Terminé quand** `db` (`postgres:18-alpine`, le volume `pgdata` sur `/var/lib/postgresql`) et
`redis` (`redis:8…`, le volume `redisdata` sur `/data`, un mot de passe) sont `healthy`, sur le
réseau `back` seulement, qui est interne, et sans aucun port publié.

**Indice** : `$$POSTGRES_USER` : le double `$` dit à Compose « ce `$` n'est pas pour toi », et le
shell du conteneur lit sa propre variable.

## P2-03 ★★ L'API, construite par Compose (étape 3)

`backend/Dockerfile` : les deux étages du TP 7 (ton modèle : `~/tp08/boutique/api/Dockerfile`),
avec un healthcheck toutes les 10 secondes. Puis le service :

```yaml
  backend:
    build: ./backend
    image: mboa-api:3.0
    environment:
      MBOA_DB_HOST: db
      POSTGRES_DB: ${POSTGRES_DB}
      POSTGRES_USER: ${POSTGRES_USER}
      POSTGRES_PASSWORD: ${POSTGRES_PASSWORD}
      MBOA_REDIS_HOST: redis
      REDIS_PASSWORD: ${REDIS_PASSWORD}
      MBOA_JETON: ${MBOA_JETON:?il manque dans .env, cp .env.exemple .env}
    networks: [front, back]
    depends_on:
      db:
        condition: service_healthy
      redis:
        condition: service_healthy
    restart: unless-stopped
```

```bash
sudo docker compose up -d --build backend
sudo docker compose ps backend                                   # healthy après 10 à 20 secondes
sudo docker run --rm --network mboa-market_front alpine:3.22 wget -qO- http://backend:8000/sante
sudo docker run --rm --network mboa-market_front alpine:3.22 wget -qO- http://backend:8000/produits
git add -A && git commit -m "L'API"
```

**Terminé quand** `backend` (`mboa-api:3.0`, un compte sans droits) est `healthy`, sur `front` et
`back`, sans port publié, attend `db` et `redis` (`service_healthy`), a le jeton de `.env`, et que
`/sante` répond `"base":"ok"` et `"cache":"ok"`.

**Indice** : `sudo docker compose logs backend`. « cache : ko », c'est Redis : son nom
(`MBOA_REDIS_HOST`) ou son mot de passe (`REDIS_PASSWORD`).

## P2-04 ★ Le site (étape 4)

`frontend/Dockerfile` (ce qu'il contient est écrit dedans), puis le service :

```yaml
  frontend:
    build: ./frontend
    image: mboa-frontend:1.0
    networks: [front]
    restart: unless-stopped
```

```bash
sudo docker compose up -d --build frontend
sudo docker run --rm --network mboa-market_front alpine:3.22 wget -qO- http://frontend/ | head -n 8
git add -A && git commit -m "Le site"
```

**Terminé quand** `frontend` (`mboa-frontend:1.0`) est `healthy`, sur `front` seulement, sans port
publié, et sert la page de la boutique.

## P2-05 ★★ Traefik en HTTPS, la seule porte (étape 5)

La boutique sort sur Internet : `https://boutique.<prénom>.formationdevops.xyz`. Le formateur a
mis ce nom dans le DNS : un alias (CNAME) vers `<prénom>.formationdevops.xyz`, c'est-à-dire ta
VM. Traefik écoute sur 80 et 443, et va chercher lui-même son certificat chez Let's Encrypt, qui
vérifie que le nom est à toi en venant lire un jeton sur le port 80 (le défi HTTP-01).

Le nom, dans `.env` (cette ligne-là n'a rien de secret : on peut l'afficher), puis le DNS :

```bash
sed -i "s/TON-PRENOM/$(hostname -s)/" .env
grep '^DOMAINE=' .env
getent hosts "$(sed -n 's/^DOMAINE=//p' .env)"          # l'adresse de ta VM : le DNS est prêt
```

Les ports 80 et 443 sont encore au projet 1 (nginx, sur la machine). Il s'arrête, pour de bon :

```bash
sudo ss -ltnp '( sport = :80 or sport = :443 )'         # "nginx"
sudo systemctl disable --now nginx
sudo systemctl disable --now certbot.timer              # son certificat ne se renouvellera plus
sudo ss -ltnp '( sport = :80 or sport = :443 )'         # plus personne
sudo install -d -m 700 /var/lib/mboa-market/letsencrypt # là, Traefik gardera ses certificats
```

Le service :

```yaml
  traefik:
    image: traefik:v3.7
    command:
      - --entrypoints.web.address=:80
      - --entrypoints.web.http.redirections.entrypoint.to=websecure
      - --entrypoints.web.http.redirections.entrypoint.scheme=https
      - --entrypoints.websecure.address=:443
      - --entrypoints.websecure.http.tls.certresolver=letsencrypt
      - --global.aliasheadersstrategy=delete
      - --certificatesresolvers.letsencrypt.acme.httpchallenge.entrypoint=web
      - --certificatesresolvers.letsencrypt.acme.storage=/letsencrypt/acme.json
      - --providers.docker=true
      - --providers.docker.exposedbydefault=false
      - --providers.docker.network=mboa-market_front
      - --api.dashboard=true
      - --api.insecure=true
      - --ping=true
      - --accesslog=true
    ports:
      - "0.0.0.0:80:80"
      - "0.0.0.0:443:443"
      - "127.0.0.1:8084:8080"
    volumes:
      - /var/run/docker.sock:/var/run/docker.sock:ro
      - /var/lib/mboa-market/letsencrypt:/letsencrypt
    networks: [front]
    healthcheck:
      test: ["CMD", "traefik", "healthcheck", "--ping"]
      interval: 10s
      timeout: 3s
      retries: 3
    restart: unless-stopped
```

`0.0.0.0` est écrit exprès : depuis le TP 7, ton `daemon.json` publie sur `127.0.0.1` quand on
ne dit rien. La seule porte publique, on la déclare. Le tableau de bord (8084) reste sur la VM.
Les certificats vivent dans `/var/lib/mboa-market/letsencrypt`, hors des volumes : le `down -v`
de l'étape 7 ne les efface pas (Let's Encrypt n'en donne que 5 par semaine pour un même nom).

Et les étiquettes qui disent à Traefik quoi servir, et sous quel nom. Dans `backend` :

```yaml
    labels:
      - traefik.enable=true
      - traefik.http.routers.api.rule=Host(`${DOMAINE}`) && PathPrefix(`/api`)
      - traefik.http.routers.api.entrypoints=websecure
      - traefik.http.routers.api.middlewares=sans-prefixe-api,limite-api
      - traefik.http.middlewares.sans-prefixe-api.stripprefix.prefixes=/api
      - traefik.http.middlewares.limite-api.ratelimit.average=20
      - traefik.http.middlewares.limite-api.ratelimit.burst=40
      - traefik.http.services.api.loadbalancer.server.port=8000
```

Dans `frontend` :

```yaml
    labels:
      - traefik.enable=true
      - traefik.http.routers.site.rule=Host(`${DOMAINE:?il manque DOMAINE dans .env}`)
      - traefik.http.routers.site.entrypoints=websecure
      - traefik.http.services.site.loadbalancer.server.port=80
```

```bash
sudo docker compose up -d --build
D=$(sed -n 's/^DOMAINE=//p' .env)
curl -sI "http://$D/" | grep -iE '^(HTTP|location)'     # 308 : vers https://
curl -sS "https://$D/api/sante"                         # "etat":"ok" : et curl a cru le certificat
curl -sI "https://$D/api/produits" | grep -i x-cache    # MISS…
curl -sI "https://$D/api/produits" | grep -i x-cache    # …puis HIT
curl -s http://127.0.0.1:8084/api/http/routers | grep -o '"rule":"[^"]*"'   # le tableau de bord
git add -A && git commit -m "Traefik devant, en HTTPS"
```

Le premier certificat arrive en 10 à 30 secondes. Avant, curl répond `SSL certificate problem` :
attends, et recommence. Puis ouvre `https://boutique.<prénom>.formationdevops.xyz` dans ton
navigateur, et sur ton téléphone : elle est sur Internet. Le cadenas : signé par Let's Encrypt.

**Terminé quand** `traefik` (`traefik:v3…`) est `healthy`, sur `front` seulement, publie 80 et 443
sur toutes les adresses (et le reste sur `127.0.0.1` seulement), lit le socket Docker en lecture
seule, ne sert que les services marqués (`exposedbydefault=false`), que personne d'autre ne publie
de port, que `http://` renvoie vers `https://`, que la boutique répond à son nom en HTTPS (la page,
`/api/sante`, et le cache : `X-Cache: HIT`), que ce nom est dans le DNS, et que le certificat est
un vrai, signé par Let's Encrypt.

**Indice** : `address already in use`, c'est nginx, qui tient encore 80 ou 443 (`sudo ss -ltnp`).
`SSL certificate problem` qui dure : Traefik n'a pas de certificat et sert le sien ;
`sudo docker compose logs traefik | grep -i acme` dit pourquoi (le nom n'est pas dans le DNS, ou
Let's Encrypt ne joint pas le port 80). `404 page not found`, c'est Traefik sans route : une
étiquette, le nom (`Host`), ou le service n'est pas encore `healthy`. `Bad Gateway` : un réseau.
Let's Encrypt refuse un nom après 5 échecs en une heure : trouve la cause avant de relancer.

## P2-06 ★★ Une sauvegarde chaque minute (étape 6)

La ligne de `sauvegarde/crontab` :

```text
* * * * * /usr/local/bin/sauvegarder > /proc/1/fd/1 2> /proc/1/fd/2
```

`sauvegarde/Dockerfile` (ce qu'il contient est écrit dedans), puis le service :

```yaml
  sauvegarde:
    build: ./sauvegarde
    image: mboa-sauvegarde:1.0
    environment:
      PGHOST: db
      PGDATABASE: ${POSTGRES_DB}
      PGUSER: ${POSTGRES_USER}
      PGPASSWORD: ${POSTGRES_PASSWORD}
      GARDER_MINUTES: "60"
      TZ: Africa/Douala
    volumes:
      - ${DOSSIER_SAUVEGARDES:-/var/backups/mboa-market}:/sauvegardes
    tmpfs:
      - /var/lib/postgresql
    networks: [back]
    depends_on:
      db:
        condition: service_healthy
    restart: unless-stopped
```

```bash
sudo install -d -m 700 /var/backups/mboa-market
sudo docker compose up -d --build sauvegarde
sudo docker compose logs -f sauvegarde                           # Ctrl+C pour sortir
sudo ls -l /var/backups/mboa-market
git add -A && git commit -m "La sauvegarde chaque minute"
```

**Terminé quand** `sauvegarde` (`mboa-sauvegarde:1.0`) est `healthy`, sur `back` seulement, que sa
crontab dit `* * * * *`, et qu'au moins deux sauvegardes sont arrivées dans un dossier de la
machine hors du dépôt : la dernière a moins de deux minutes, se relit (`gzip -t`), contient la
table `produits`, et personne d'autre que root ne peut la lire.

**Indice** : `sudo docker compose logs sauvegarde`. Les erreurs de `pg_dump` s'y lisent aussi.

## P2-07 ★★ L'exercice d'incendie (étape 7)

Une sauvegarde qu'on n'a jamais restaurée n'existe pas.

```bash
D=$(sed -n 's/^DOMAINE=//p' .env)
curl -s -X POST -H 'Content-Type: application/json' -d '{"nom": "Intrus", "prix": 1}' \
    "https://$D/api/produits"                      # sans le jeton : refusé (401)
sed -n 's/^MBOA_JETON=/Authorization: Bearer /p' .env | curl -s -H @- -X POST \
    -H 'Content-Type: application/json' -d '{"nom": "Savon noir", "prix": 600}' \
    "https://$D/api/produits"                      # avec : ajouté (201)
sudo docker compose logs --tail 2 sauvegarde       # attends la minute : celle-là a le savon noir
sudo docker compose down -v                        # l'incendie : la base ET son volume
sudo docker compose up -d --wait                   # --wait : jusqu'à ce que tout soit « healthy »
curl -s "https://$D/api/produits"                  # les 6 de départ : plus de savon noir
sudo ./restaurer.sh                                # la liste : prends celle d'AVANT le down -v
sudo ./restaurer.sh boutique-AAAAMMJJ-HHMM.sql.gz
curl -s "https://$D/api/produits"                  # le savon noir est revenu
```

Le certificat, lui, n'a pas brûlé : il est dans `/var/lib/mboa-market/letsencrypt`, hors des
volumes.

Le jeton passe par l'entrée de curl (`-H @-`), pas par sa ligne de commande : là, `ps` le
montrerait à tous les comptes de la VM.

**Terminé quand** la base a des produits plus anciens que son volume : ils ne peuvent venir que
d'une sauvegarde. (Une fois réussi, c'est acquis.)

**Indice** : après le `down -v`, la sauvegarde a continué : la plus récente est celle de la base
neuve. L'heure est dans le nom du fichier.

## P2-08 ★ Le README et la licence (étape 8)

`README.md`, c'est la page d'accueil de ton dépôt : celle qu'un recruteur ouvre en premier.
Remplace chaque « À COMPLÉTER » (l'adresse de ta boutique, ton compte GitHub dans l'adresse du
clone, ta phrase, ce que tu as appris, ton nom), et ton nom dans `LICENSE`.

```bash
nano README.md
nano LICENSE
grep -n "COMPLÉTER" README.md LICENSE              # plus rien
git add -A && git commit -m "Le README et la licence"
```

**Terminé quand** `README.md` et `LICENSE` ne disent plus « À COMPLÉTER » (et, une fois ton dépôt
GitHub créé, que l'adresse du clone est la sienne).

## P2-09 ★★ Sur GitHub, sans aucun secret (étape 9)

1. **[GitHub]** New repository : `mboa-market`, **Public**, **sans** README, ni `.gitignore`, ni
   licence (tu les as déjà). Create repository.
2. **[VM]** Une clé rien que pour ce dépôt :
   ```bash
   ssh-keygen -t ed25519 -f ~/.ssh/github_mboa -N "" -C "mboa-market@$(hostname -s)"
   cat ~/.ssh/github_mboa.pub
   ```
3. **[GitHub]** Ton dépôt → Settings → Deploy keys → Add deploy key. Title : `VM <prénom>` ; Key :
   la ligne `ssh-ed25519 …` (la partie PUBLIQUE) ; coche **Allow write access** ; Add key.
4. **[VM]** Dis à SSH quelle clé utiliser pour GitHub :
   ```bash
   cat >> ~/.ssh/config << 'FIN'
   Host github.com
       IdentityFile ~/.ssh/github_mboa
       IdentitiesOnly yes
   FIN
   chmod 600 ~/.ssh/config
   ssh -T git@github.com
   ```
   La première fois, SSH montre l'empreinte de GitHub. Compare-la avec celle que publie GitHub
   (SHA256:+DiY3wvvV6TuJJhbpZisF/zLDA0zPMSvHdkr4UvCOqU), et seulement alors, `yes`. Réponse
   attendue : `Hi <compte>/mboa-market! You've successfully authenticated…`
5. **[VM]** Pousse :
   ```bash
   git remote add origin git@github.com:<ton compte>/mboa-market.git
   git push -u origin main
   ```
6. **[GitHub]** Regarde ton dépôt : le README est sa page d'accueil ; dans les fichiers, ni `.env`,
   ni sauvegarde.

**Terminé quand** `origin` est ton dépôt GitHub public, que tout est commité, que GitHub a ton
dernier commit, que les fichiers du projet y sont tous (dont `db/init.sql`), sans `.env` ni
sauvegarde, et que tes mots de passe ne sont dans **aucun** commit.

**Indice** : `Permission denied (publickey)` : la clé n'est pas dans les Deploy keys (ou SSH ne
prend pas la bonne : `~/.ssh/config`). `The key you are authenticating with has been marked as
read only` : coche « Allow write access ». `rejected … fetch first` : le dépôt GitHub n'était pas
vide (un README créé sur GitHub) : `git pull --rebase origin main`, puis `git push`.

Un mot de passe parti sur GitHub est brûlé : on ne l'efface pas de l'historique, on le change.
Pour la base :

```bash
nouveau=$(openssl rand -hex 16)
sed -i "s/^POSTGRES_PASSWORD=.*/POSTGRES_PASSWORD=$nouveau/" .env
sudo docker compose exec -T db psql -U mboa -d boutique <<< "ALTER USER mboa PASSWORD '$nouveau';"
unset nouveau
sudo docker compose up -d                          # l'API et la sauvegarde reçoivent le nouveau
```

Pour Redis : un nouveau `REDIS_PASSWORD` dans `.env`, puis `sudo docker compose up -d`. Pour le
jeton, pareil : un nouveau `MBOA_JETON`, puis `sudo docker compose up -d`.

C'est fini : la boutique est en ligne, en HTTPS, et son code sur GitHub, avec son README. Mets
l'adresse de ton dépôt sur ton CV.
