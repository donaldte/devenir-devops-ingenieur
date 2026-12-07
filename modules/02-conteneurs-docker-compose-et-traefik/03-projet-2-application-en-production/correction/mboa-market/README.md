# Mboa Market

La boutique en ligne d'un marché de quartier : six conteneurs, décrits dans un seul fichier,
`compose.yaml`. Projet 2 de la formation « Devenir ingénieur DevOps ».

**En ligne : https://boutique.centrale.formationdevops.xyz**

La boutique de démonstration du formateur : construite pas à pas, devant les élèves, pendant l'atelier du projet 2.

## Ce qu'il y a dedans

```mermaid
flowchart LR
    nav([Navigateur]) -- "HTTPS (443)" --> traefik
    subgraph front [réseau front]
        traefik[Traefik v3.7]
        frontend[frontend : nginx]
    end
    backend[backend : API Python]
    subgraph back [réseau back, interne]
        db[(PostgreSQL 18)]
        redis[(Redis 8)]
        sauvegarde[sauvegarde : cron]
    end
    traefik -- "/" --> frontend
    traefik -- "/api" --> backend
    backend --> db
    backend --> redis
    sauvegarde -- "pg_dump chaque minute" --> db
    sauvegarde -- ".sql.gz" --> disque[("/var/backups/mboa-market")]
```

| Service | Image | Son rôle | Réseau | Port publié |
|---|---|---|---|---|
| `traefik` | `traefik:v3.7` | la seule porte, en HTTPS : `/` vers le site, `/api` vers l'API | front | `80` et `443` (la boutique), `127.0.0.1:8084` (le tableau de bord) |
| `frontend` | `mboa-frontend:1.0`, construite ici | la page de la boutique (nginx) | front | aucun |
| `backend` | `mboa-api:3.0`, construite ici | l'API : les produits, le cache, le compteur de visites | front et back | aucun |
| `db` | `postgres:18-alpine` | les données, dans le volume `pgdata` | back | aucun |
| `redis` | `redis:8.10-alpine` | la liste des produits en cache (30 s), le compteur | back | aucun |
| `sauvegarde` | `mboa-sauvegarde:1.0`, construite ici | `pg_dump` chaque minute ; la dernière heure est gardée | back | aucun |

## La démarrer

Il faut un serveur Linux avec Docker Engine et le plugin Compose (`docker compose version`), ses
ports 80 et 443 libres et ouverts sur Internet, et un nom qui pointe vers lui (un enregistrement
DNS A, ou un CNAME). Traefik demande le certificat HTTPS à Let's Encrypt tout seul.

```bash
git clone https://github.com/donaldte/mboa-market.git
cd mboa-market
cp .env.exemple .env && chmod 600 .env
sed -i "s/^POSTGRES_PASSWORD=.*/POSTGRES_PASSWORD=$(openssl rand -hex 16)/" .env
sed -i "s/^REDIS_PASSWORD=.*/REDIS_PASSWORD=$(openssl rand -hex 16)/" .env
sed -i "s/^MBOA_JETON=.*/MBOA_JETON=$(openssl rand -hex 16)/" .env
nano .env                                     # DOMAINE : le nom de ta boutique
sudo install -d -m 700 /var/backups/mboa-market /var/lib/mboa-market/letsencrypt
sudo docker compose up -d --build
sudo docker compose ps                        # six services, « healthy »
```

Puis https://ton-domaine dans un navigateur. Le tableau de bord de Traefik n'écoute que sur le
serveur : `curl -s http://127.0.0.1:8084/api/http/routers`.

Ajouter un produit demande le jeton. Il passe par un fichier (`-H @-`), pas par la ligne de
commande, où les autres comptes du serveur le verraient (`ps`) :

```bash
sed -n 's/^MBOA_JETON=/Authorization: Bearer /p' .env | curl -s -H @- \
    -H 'Content-Type: application/json' -d '{"nom": "Savon noir", "prix": 600}' \
    https://ton-domaine/api/produits
```

## Les sauvegardes

- Le service `sauvegarde` lance `pg_dump` chaque minute (`sauvegarde/crontab`). Le fichier est
  compressé, relu (`gzip -t`), et ne prend son nom en `.sql.gz` qu'une fois complet.
- Les fichiers arrivent dans `/var/backups/mboa-market` (réglable dans `.env` :
  `DOSSIER_SAUVEGARDES`), hors du dépôt : ils ne partent jamais sur GitHub. Droits 600 : root
  seul les lit.
- La dernière heure est gardée (`GARDER_MINUTES`). Le service est `healthy` tant que la dernière
  sauvegarde a moins de 2 minutes.

Restaurer :

```bash
sudo ./restaurer.sh                                                          # la liste
sudo ./restaurer.sh /var/backups/mboa-market/boutique-AAAAMMJJ-HHMM.sql.gz   # celle-ci
```

Choisis la sauvegarde d'**avant** l'incident : juste après une panne, la plus récente peut être
celle d'une base vide.

Chaque minute, c'est pour voir les fichiers arriver. En production : une sauvegarde par nuit,
gardée plusieurs semaines, et une copie hors du serveur (la règle 3-2-1).

## La sécurité

- **Une seule porte** : Traefik, sur 80 et 443. Le port 80 ne fait que renvoyer vers HTTPS. Ni la
  base, ni Redis, ni l'API ne publient de port, et le réseau `back` est interne (pas d'Internet).
- **HTTPS** : un certificat Let's Encrypt, renouvelé tout seul par Traefik. Il est rangé dans
  `/var/lib/mboa-market/letsencrypt` (clé privée comprise, droits 600), hors du dépôt.
- **L'API est sur Internet** : lire est permis à tous, écrire demande le jeton (`MBOA_JETON`,
  comparé en temps constant) ; la page ne fait que lire. Traefik limite chaque adresse à 20
  requêtes par seconde, et l'API refuse les requêtes de plus de 4 Ko.
- **Les secrets** sont dans `.env` (droits 600), jamais dans Git : `.gitignore` le refuse. Un secret
  poussé par erreur est public : on ne l'efface pas de l'historique, on le change.
- **L'API** tourne sous un compte sans droits (uid 10001). **Redis** demande un mot de passe.
- **Traefik lit le socket Docker**, en lecture seule (`:ro`). Attention : `:ro` empêche de
  remplacer le fichier, pas de donner des ordres à Docker. Qui contrôle Traefik contrôle le
  serveur. En production, on met devant un proxy du socket qui ne laisse passer que la lecture.
- **Le tableau de bord** de Traefik n'a pas de mot de passe (`--api.insecure`) : il reste sur
  `127.0.0.1`, jamais sur Internet.

## Ce que j'ai appris

- Un service = un conteneur = un rôle ; Compose les décrit tous, et Traefik les relie par leurs étiquettes.
- Une sauvegarde ne compte que si on l'a restaurée : l'exercice d'incendie le prouve.
- Un secret ne va jamais dans Git : `.gitignore` d'abord, `.env` ensuite.

## Auteur

donaldte, formateur de « Devenir ingénieur DevOps » : https://github.com/donaldte

Licence MIT : voir `LICENSE`.
