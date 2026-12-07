# Corrigés du cours 6 · TP 8 (la boutique : réseaux, volumes, Compose)

> **Essaie d'abord sans regarder.** Fais le TP, vérifie avec `sudo labo-verifier tp08`, et ne viens ici
> qu'après, ou quand tu bloques vraiment. Ce corrigé a été écrit pour le formateur de la formation :
> quand il parle de « centrale » (sa machine) ou des « élèves », lis « ta machine » et « toi ».

Tout a été vérifié avec le vérificateur, sur Ubuntu 24.04 avec Docker Engine 29.9 et Compose 5.7 :
0/6 à l'installation, puis 6/6, chaque message d'échec vu au moins une fois.

Les fichiers corrigés sont dans `tp08/` :

- `reponses.txt` : les réponses d'OPS-801 ;
- `a-la-main.sh` : les commandes d'OPS-802 et OPS-803, dans l'ordre (à lire, pas à lancer d'un bloc) ;
- `compose.yaml` : la boutique complète (OPS-804 et OPS-805) ;
- `compose-secrets.yaml` : le pas suivant du support (les secrets), testé, hors TP.

## OPS-801 · les réponses

| Question | Réponse | Ce que l'élève a vu |
|---|---|---|
| 1. Sur le réseau par défaut, `un` joint `deux` par son nom ? | `non` | `ping: bad address 'deux'` |
| 2. Et par son IP ? | `oui` | `64 bytes from 172.17.0.x` |
| 3. Le DNS que voit `trois` sur `labo` ? | `127.0.0.11` | `cat /etc/resolv.conf` |
| 4. `cinq` (labo-isole) joint `quatre` par son IP ? | `non` | `100% packet loss` |
| 5. La commande qui branche `cinq` sur `labo` ? | `docker network connect labo cinq` | `sudo` devant est accepté |
| 6. Faut-il publier 5432 pour que l'API joigne sa base ? | `non` | entre conteneurs, le port du conteneur, directement |

Le vérificateur ignore les majuscules, les espaces, les guillemets, un `sudo` devant et un point
final ; il prend la dernière réponse non vide de chaque ligne `N=`.

## OPS-802 et OPS-803 · à la main

Les commandes : `tp08/a-la-main.sh`. Ce que vérifie le vérificateur, et l'erreur qu'on voit le plus :

| Ticket | Il vérifie | L'erreur la plus fréquente |
|---|---|---|
| OPS-802 | réseau `boutique` ; `db` (`postgres:18-alpine`) et `api` (`mboa-api:2.0`) dessus, sans port publié ; `MBOA_DB_HOST` n'est pas une IP ; `api` est `healthy` ; `db.env` en 600, mot de passe ≠ `a-changer` (12 caractères au moins) | `--network boutique` oublié sur `api` : `/sante` dit `failed to resolve host 'db'` |
| OPS-803 | `db` a le volume nommé `pgdata` sur `/var/lib/postgresql` ; la base a un produit plus ancien que le conteneur `db` (la preuve qu'il a été recréé, et que les données ont survécu) | le volume sur `/var/lib/postgresql/data` (les vieux tutoriels) : l'image 18 refuse de démarrer |

Une fois validés, ils restent **acquis** (`/var/lib/labo-tp08/acquis/OPS-802` et `OPS-803`, avec la
date) : la boutique à la main est faite pour être supprimée quand Compose arrive. Pour annuler un
acquis (un élève a triché ?) : `sudo rm /var/lib/labo-tp08/acquis/OPS-80N` sur sa VM.

Le mot de passe est fixé au premier démarrage du volume. Un élève qui change `db.env` après coup
obtient `password authentication failed for user "mboa"` : il remet l'ancien, ou repart d'un volume neuf.

## OPS-804 et OPS-805 · Compose

`tp08/compose.yaml`. Le modèle de l'élève a le service `db` complet ; il écrit `api` et
`web` (OPS-804), puis les réseaux (OPS-805).

| Ticket | Il vérifie | L'erreur la plus fréquente |
|---|---|---|
| OPS-804 | les trois services du projet `boutique` tournent, `restart` = `unless-stopped` (ou `always`) ; `db` : `postgres:18-alpine`, volume `boutique_pgdata`, `healthy` ; `api` : `mboa-api:2.0`, `depends_on` db `service_healthy`, `healthy`, aucun port ; `web` : nginx, `depends_on` api `service_healthy`, publie **seulement** `127.0.0.1:8082` ; `/sante` répond `ok` à travers nginx ; au moins un produit | `ports: - "8082:80"` sans `127.0.0.1` ; une tabulation dans le YAML ; `MBOA_DB_HOST` oublié (l'API cherche `db` par défaut : ça marche quand même, tant que le service s'appelle `db`) |
| OPS-805 | `web` sur `boutique_front` seul, `db` sur `boutique_back` seul, `api` sur les deux ; `back` est `internal` ; seul `web` publie | `api` mise sur `back` seulement : nginx répond `502 Bad Gateway` |

Le vérificateur lit l'état de Docker (les étiquettes de Compose sur les conteneurs, dont
`com.docker.compose.depends_on`), pas le YAML : un fichier différent du corrigé mais juste passe.

Le nom du projet est fixé par `name: boutique` dans le fichier : le dossier peut s'appeler autrement.

Le port est **8082** : sur chaque VM, le 8080 est déjà la boutique du TP 5 (derrière le nginx HTTPS du
projet 1). Un élève qui met 8080 obtient `failed to bind host port 127.0.0.1:8080/tcp: address already in use`.

## OPS-806 · l'exercice d'incendie

```bash
cd ~/tp08/boutique
curl -s -X POST -H 'Content-Type: application/json' -d '{"nom": "Savon noir", "prix": 600}' http://127.0.0.1:8082/produits
sudo docker compose exec -T db pg_dump -U mboa -d boutique --clean --if-exists > ~/tp08/sauvegardes/boutique-$(date +%F-%H%M).sql
sudo docker compose down -v
sudo docker compose up -d
sudo docker compose exec -T db psql -U mboa -d boutique < ~/tp08/sauvegardes/boutique-AAAA-MM-JJ-HHMM.sql
```

La preuve, pour le vérificateur : une sauvegarde (`.sql` avec « PostgreSQL database dump » et
« produits ») **plus ancienne** que le volume `boutique_pgdata`, et des produits **plus anciens** que
ce volume dans la base. Ils ne peuvent venir que de la restauration.

Les deux erreurs qu'on voit : la restauration sans `-T` (`cannot attach stdin to a TTY-enabled
container because stdin is not a terminal`) ; une sauvegarde faite sans `--clean --if-exists`, qui
se bat avec la table qu'`init.sql` vient de recréer (`duplicate key value violates unique constraint`).

## Ce qui n'est pas dans le TP, mais dans le support

- **Les secrets** (`compose-secrets.yaml`) : sans Swarm, un secret Compose est un simple montage qui
  garde les droits de la VM. L'API tourne en 10001 : `sudo chown 10001:10001` et `chmod 400` sur
  `secrets/db_password.txt`. Les options `uid`/`gid`/`mode` du secret sont ignorées hors Swarm
  (Compose le dit : `uid is not supported outside Swarm mode and will be ignored`).
- **Trois API** : `sudo docker compose up -d --scale api=3`. nginx les prend à tour de rôle grâce à
  `resolver 127.0.0.11 valid=10s` et `set $api http://api:8000;` dans `web/default.conf`.

## Une remarque sur l'image du TP 7

Le Dockerfile du TP 8 lance gunicorn avec `--no-control-socket`. Sans cette option, gunicorn
(depuis la version 25.1) essaie de créer une prise de contrôle dans `$HOME/.gunicorn`, et le compte
`mboa` n'a pas de dossier personnel : le journal affiche une ligne
`[ERROR] Control server error: [Errno 13] Permission denied: '/home/mboa'`. Elle est **sans
conséquence** (l'API marche), mais elle apparaît aussi dans l'image `mboa-api:1.0` du TP 7. Si un
élève la signale : c'est normal, et l'option la fait disparaître.

## Recommencer de zéro

```bash
sudo labo-reinitialiser tp08      # ton travail est mis de côté, pas effacé
sudo labo-verifier tp08
```
