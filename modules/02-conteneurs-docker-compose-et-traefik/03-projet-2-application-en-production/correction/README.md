# Corrigé du projet 2 — Mboa Market, la boutique complète, de Compose à GitHub

> **Essaie d'abord sans regarder.** Fais le TP, vérifie avec `sudo labo-verifier projet2`, et ne viens ici
> qu'après, ou quand tu bloques vraiment. Ce corrigé a été écrit pour le formateur de la formation :
> quand il parle de « centrale » (sa machine) ou des « élèves », lis « ta machine » et « toi ».

[`mboa-market/`](mboa-market/) est le projet fini, prêt à pousser. Il est au nom du compte du formateur
(`donaldte`) et de son adresse (`boutique.centrale.formationdevops.xyz`) : mets les tiens.

Le projet tient en 9 étapes : six services dans un `compose.yaml`, la boutique sur Internet en
HTTPS (Traefik et Let's Encrypt), une sauvegarde chaque minute, l'exercice d'incendie, puis le
dépôt public sur GitHub avec son README. Pas de CI : le projet porte sur Docker et Compose.

## Le projet 1 s'arrête

À l'étape 5, chaque élève libère 80 et 443 : `sudo systemctl disable --now nginx`, puis
`sudo systemctl disable --now certbot.timer` (sans nginx, son renouvellement échouerait deux fois par
jour, pour rien). Le site du projet 1 ne répond plus ; ses fichiers et son certificat restent sur la
machine.

- **Ne redéploie plus `serveur-durci`**, et que les élèves ne poussent plus sur ce dépôt : son
  déploiement relance nginx. Il échouerait (Traefik tient les ports), ou, si la boutique était
  arrêtée à ce moment-là, reprendrait 80 et 443, et `docker compose up` dirait `address already in
  use`.
- **Le pare-feu ne bouge pas** : 80 et 443 sont ouverts depuis le projet 1, et Docker passe de toute
  façon à côté d'ufw (TP 7, OPS-706).
- **`labo-verifier tp07`** signale maintenant le conteneur Traefik (« publie sur toutes les
  adresses ») : c'est voulu, c'est la seule porte publique. Le dire en classe.

## Let's Encrypt : ce qu'il faut savoir pendant l'atelier

- **Pas d'e-mail** : il est facultatif, et Let's Encrypt n'envoie plus d'avis d'expiration. Traefik
  renouvelle seul, 30 jours avant la fin.
- **50 certificats par semaine pour `formationdevops.xyz`** (tous les sous-noms comptent) : le projet
  1 en a pris 8, le projet 2 en prend 8. Large, tant que personne ne boucle.
- **5 certificats par semaine pour un même nom.** C'est pour ça que les certificats vivent dans
  `/var/lib/mboa-market/letsencrypt`, hors des volumes : le `down -v` de l'étape 7 ne les efface pas.
  Ne supprime jamais `acme.json` sans raison.
- **5 échecs en une heure pour un même nom**, et Let's Encrypt le refuse pendant une heure (`too many
  failed authorizations recently`). Les causes, dans l'ordre : le nom n'est pas dans le DNS, les
  ports publiés sur `127.0.0.1` (le vérificateur le dit), un `DOMAINE` mal écrit.
- **Pour chercher sans compter** : le serveur de test de Let's Encrypt. Ajoute à la commande de
  traefik
  `--certificatesresolvers.letsencrypt.acme.caserver=https://acme-staging-v02.api.letsencrypt.org/directory`,
  puis `sudo docker compose up -d`. Son certificat est refusé par les navigateurs (le vérificateur
  dit « certificat de TEST ») ; pour revenir : enlève la ligne,
  `sudo rm /var/lib/mboa-market/letsencrypt/acme.json`, `sudo docker compose up -d --force-recreate traefik`.
- **Tout certificat est public** (les journaux de transparence, crt.sh) : dans l'heure, des robots
  visitent les nouveaux noms, et le journal de Traefik les montre :
  `sudo docker compose logs traefik | grep -E 'wp-login|\.env|\.git'`. C'est la meilleure
  démonstration du jour : pourquoi la page ne fait que lire, et pourquoi `.env` ne quitte jamais le
  serveur.

## Les étapes, ce que vérifie `labo-verifier`, et l'erreur qu'on voit le plus

| Ticket | Il vérifie | L'erreur la plus fréquente, et ce que dit le vérificateur |
|---|---|---|
| P2-01 | dépôt Git, branche `main`, au moins un commit ; `.env` ignoré, pas suivi, à l'élève, en 600 ; trois secrets (`POSTGRES_PASSWORD`, `REDIS_PASSWORD`, `MBOA_JETON`) différents, 16 caractères au moins ; `db/init.sql` pas ignoré | `*.sql` dans `.gitignore` sans `!db/init.sql` : « ton .gitignore cache aussi db/init.sql (à cause de *.sql) » ; `.env` en 644 ; la troisième commande `sed` oubliée |
| P2-02 | `db` : `postgres:18-alpine`, volume `mboa-market_pgdata` sur `/var/lib/postgresql` ; `redis` : `redis:8…`, volume `mboa-market_redisdata` sur `/data`, mot de passe (sans lui : `NOAUTH`) ; les deux `healthy`, sur `back` seul, sans port ; `back` interne | Redis sans `--requirepass` : « Redis répond sans mot de passe » |
| P2-03 | `backend` : `mboa-api:3.0`, pas root, `healthy`, sur `front` et `back`, sans port, `depends_on` db et redis `service_healthy` ; `/sante` dit base ok et cache ok ; le jeton de `.env` dans son environnement | `REDIS_PASSWORD` oublié dans `environment:` : « l'API ne joint pas Redis (cache : ko) » ; `MBOA_JETON` oublié : « l'API n'a pas le jeton de .env » |
| P2-04 | `frontend` : `mboa-frontend:1.0`, `healthy`, `front` seul, sans port, sert la page | le HEALTHCHECK oublié : « frontend n'a pas de healthcheck » |
| P2-05 | nginx ne tient plus 80/443 ; `traefik` : `traefik:v3…`, `healthy`, `front` seul ; 80 et 443 publiés sur toutes les adresses, le reste sur `127.0.0.1` ; personne d'autre ne publie ; socket en `:ro` ; `exposedbydefault=false` ; `DOMAINE` réglé et dans la règle `Host` ; `http://` renvoie vers `https://` ; la page, `/api/sante` et `X-Cache: HIT` en HTTPS ; un POST sans jeton refusé (401) ; le nom dans le DNS ; un vrai certificat (curl le vérifie) | `ports: - "80:80"` : « Traefik publie 80 sur 127.0.0.1 seulement » (le `daemon.json` du TP 7) ; nginx pas arrêté ; le CNAME pas encore là ; « Traefik n'a pas encore de certificat » (attendre 30 s, sinon lire `logs traefik`) |
| P2-06 | `sauvegarde` : `mboa-sauvegarde:1.0`, `healthy`, `back` seul ; un dossier de la machine **hors du dépôt** ; crontab `* * * * *` ; deux fichiers au moins, le dernier de moins de 2 min 30, `gzip -t` bon, avec « PostgreSQL database dump » et `produits`, en 600 | `DOSSIER_SAUVEGARDES=./sauvegardes` : « les sauvegardes arrivent dans le dépôt » (Docker y a créé un dossier à root : `sudo rm -r ~/mboa-market/sauvegardes`) |
| P2-07 | des produits **plus anciens que le volume** `mboa-market_pgdata` (ils ne peuvent venir que d'une restauration) ; ensuite **acquis** | restaurer la plus récente, celle d'après le `down -v` (la base neuve) : le savon noir ne revient pas |
| P2-08 | `README.md` et `LICENSE` sans « À COMPLÉTER » ; une fois `origin` connu, l'adresse du clone est celle de son dépôt | la ligne 3 de `LICENSE` ; l'adresse de la boutique oubliée en haut du README |
| P2-09 | `origin` est un dépôt GitHub ; tout est commité ; GitHub a le dernier commit (API) ; les fichiers du projet y sont ; ni `.env` ni `.sql.gz` ; les secrets de `.env` dans **aucun** commit | « la branche main n'est pas sur GitHub » (le push oublié) ; « GitHub ne trouve pas … est-il public ? » |

Le vérificateur lit l'état de Docker (les étiquettes de Compose : projet `mboa-market`, service,
`depends_on`), pas le YAML : un fichier différent du corrigé mais juste passe. Il interroge la
boutique sur la VM elle-même (`--resolve`), et ne vérifie le certificat qu'en dernier. Les réponses
de GitHub réussies sont gardées par commit (`/var/lib/labo-projet2/github-ok-*`) : la limite de 60
questions par heure, sans compte, n'est presque jamais atteinte.

Pour annuler un acquis (P2-07) : `sudo rm /var/lib/labo-projet2/acquis/P2-07` sur sa VM.

## Les pièges, et pourquoi le corrigé est écrit comme ça

- **`0.0.0.0:80:80`, écrit exprès.** Le `daemon.json` du TP 7 publie sur `127.0.0.1` quand on ne
  précise rien (y compris pour les réseaux de Compose, par `default-network-opts`). Avec `"80:80"`,
  tout marche… sur la VM seulement : Let's Encrypt et les navigateurs ne joignent rien.
- **Écrire demande un jeton.** La boutique est sur Internet et son code est public : sans jeton,
  n'importe qui ajouterait des produits (et des noms injurieux) sur une page à ton nom de domaine.
  L'API compare le jeton en temps constant (`hmac.compare_digest`), et la page ne fait que lire.
  Le jeton passe à curl par son entrée (`-H @-`), pas par sa ligne de commande, que `ps` montre à
  tous les comptes de la machine.
- **Traefik attend `healthy`.** Il ne route vers un conteneur qui a un healthcheck que quand il est
  `healthy`. Juste après un `up`, `/api` répond `404 page not found` pendant 10 à 20 secondes. C'est
  voulu, et c'est pour ça que le healthcheck de l'API est à 10 secondes (30 au TP 8). À l'étape 7,
  `up -d --wait` attend pour eux.
- **L'ordre des routes.** `Host(…)` et `Host(…) && PathPrefix(\`/api\`)` se recouvrent ; Traefik
  classe les routes par longueur de règle : la plus longue, celle de l'API, passe d'abord. Le
  tableau de bord le montre, colonne Priority.
- **Le défi passe avant la redirection.** Le port 80 renvoie tout vers 443, sauf
  `/.well-known/acme-challenge/`, que Traefik sert lui-même à Let's Encrypt.
- **`--providers.docker.network`.** L'API est sur deux réseaux ; sans cette option, Traefik peut
  choisir son adresse sur `back`, qu'il ne joint pas : `Bad Gateway` une fois sur deux.
- **Un cache ne doit pas ralentir la boutique.** Par défaut, le client Redis de Python réessaie
  trois fois (4 secondes) ; le healthcheck dépassait son délai, et Traefik retirait l'API dès que
  Redis tombait. Le corrigé coupe les nouveaux essais (`Retry(NoBackoff(), 0)`, une seconde au plus) :
  Redis tombé, l'API répond `"etat":"degrade"` et sert depuis la base.
- **`tmpfs: /var/lib/postgresql` dans `sauvegarde`.** L'image postgres y déclare un `VOLUME` : sans ce
  tmpfs, Docker crée un volume anonyme vide à chaque conteneur de sauvegarde (cours 6).
- **crond tourne en root** dans le conteneur de sauvegarde : busybox crond ne sait pas changer de
  compte sinon. Le conteneur n'a ni port ni Internet (réseau `back`), et ses fichiers sortent en 600.
- **busybox crond passe l'environnement** du conteneur aux tâches (PGHOST, PGPASSWORD…) : vérifié.
  Le cron de Debian, lui, l'efface ; c'est la question classique en entretien.
- **La dernière sauvegarde n'est pas la bonne.** Après `down -v`, la sauvegarde continue : la plus
  récente est celle de la base neuve (6 produits). `restaurer.sh` n'a donc pas de choix « par
  défaut » : il liste, et attend un nom.
- **La rotation garde une heure.** Après une panne, on a une heure pour s'en rendre compte. Le dire :
  en production, une sauvegarde par nuit gardée des semaines, et une copie ailleurs (3-2-1).
- **Le socket Docker en `:ro`** n'empêche pas de donner des ordres à Docker (`:ro` protège le
  fichier, pas l'API). Qui prend Traefik prend la machine, et Traefik est maintenant sur Internet.
  La vraie réponse : un proxy du socket qui ne laisse passer que la lecture (le README le dit).
- **`WARNING Memory overcommit must be enabled!`** dans le journal de Redis : sans conséquence ici
  (Redis n'écrit qu'un petit fichier). Le régler toucherait le noyau de la VM : on ne le fait pas.
- **`docker compose config`** affiche les mots de passe et le jeton : toujours `--quiet` à l'écran.
  La ligne `DOMAINE=` de `.env`, elle, n'a rien de secret : on peut l'afficher.

## L'élève et GitHub

- **L'e-mail des commits** est public. `user.email` = l'adresse `…@users.noreply.github.com`
  (GitHub → Settings → Emails). Avec son vrai e-mail et « Block command line pushes that expose my
  email » coché, le push est refusé : `GH007: Your push would publish a private email address`.
  Correction (avant le premier push, on peut réécrire) : `git config --global user.email "<noreply>"`,
  puis `git rebase -r --root --exec "git commit --amend --no-edit --reset-author"` (tous les
  commits passent à la nouvelle adresse), et `git push`.
- **La clé de déploiement** ne donne accès qu'à ce dépôt, sans mot de passe sur la clé : si la VM
  est prise, on retire la clé dans Settings → Deploy keys, et c'est tout. La partie privée ne quitte
  jamais la VM.
- **`Permission denied (publickey)`** : la clé n'est pas collée dans Deploy keys, ou c'est la partie
  privée qui a été collée (GitHub la refuse), ou « Allow write access » n'est pas coché
  (`ERROR: The key you are authenticating with has been marked as read only`).
- **`! [rejected] main -> main (fetch first)`** : le dépôt a été créé avec un README sur GitHub.
  `git pull --rebase origin main`, puis `git push`.
- **Un secret poussé** : on ne réécrit pas l'historique (le dépôt public a peut-être déjà été copié) ;
  on le change. La procédure (avec `ALTER USER`, sans mettre le mot de passe dans une ligne de
  commande) est dans `projet2.md`, P2-09 ; pour Redis et le jeton, une nouvelle valeur et `up -d`.

## Recommencer de zéro

```bash
sudo labo-reinitialiser projet2      # ton travail est mis de côté, pas effacé
sudo labo-verifier projet2
```
