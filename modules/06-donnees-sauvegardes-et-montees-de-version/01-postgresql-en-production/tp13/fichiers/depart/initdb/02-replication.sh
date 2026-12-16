#!/usr/bin/env bash
# Au premier démarrage seulement : le compte de la réplique, et son slot.
#   replicateur : il peut répliquer (REPLICATION), et rien d'autre : il ne lit aucune table.
#   replique_1  : le slot de la réplique. Le primaire garde les WAL tant qu'elle ne les a pas reçus.
# Le mot de passe vient de .env (MOT_DE_PASSE_REPLICATION), par l'environnement du conteneur :
# \getenv le lit, il n'apparaît ni dans la ligne de commande, ni dans ce fichier.
# (Pas de « set -e » ici : l'image peut lire ce fichier avec « source » ; ON_ERROR_STOP suffit.)
psql -v ON_ERROR_STOP=1 -X -U postgres -d boutique << 'SQL'
\getenv mdp MOT_DE_PASSE_REPLICATION
CREATE ROLE replicateur WITH REPLICATION LOGIN PASSWORD :'mdp';
SELECT pg_create_physical_replication_slot('replique_1', true);
SQL
