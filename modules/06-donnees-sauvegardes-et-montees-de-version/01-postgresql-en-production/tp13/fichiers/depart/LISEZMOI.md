# ~/tp13 · la base d'entraînement de la boutique

Une copie de la base de la boutique, en plus grand (20 000 clients, 600 000 commandes), dans des
conteneurs, sur ta VM seulement. La vraie boutique (le projet 2) n'est pas touchée.

| Service | Ce que c'est |
|---|---|
| `primaire` | PostgreSQL 18 : la base `boutique`, qui reçoit les écritures |
| `replique` | une copie en lecture seule du primaire, à démarrer au ticket OPS-1304 |
| `client` | le côté de l'application : psql et pgbench, qui se connectent par le réseau, avec un mot de passe |

```bash
cd ~/tp13
docker compose up -d                 # le primaire et le client ; la première fois, la base se remplit (une minute)
docker compose ps                    # primaire : healthy
docker compose logs -f primaire      # ce que dit PostgreSQL (Ctrl+C pour sortir)
./pg primaire                        # psql en superutilisateur ; \q pour sortir
```

Les fichiers :

| Fichier | Ce qu'il contient |
|---|---|
| `compose.yaml` | les trois services ; aucun port ouvert sur la machine |
| `.env` | les mots de passe du superutilisateur et de la réplication (`chmod 600`, jamais dans Git, jamais au projecteur) |
| `initdb/` | ce que le primaire exécute à son premier démarrage : les tables, les données, le compte de la réplique |
| `sql/` | les scripts de pgbench : `rapport.sql` (le rapport lent), `ecritures.sql` (des commandes) |
| `pg` | psql au bon endroit, avec le bon compte : `./pg primaire`, `./pg replique`, `./pg app`, `./pg lecture` |

Tout recommencer (la base revient à son état de départ) : `sudo labo-reinitialiser tp13`.
