# TP 12 · La PKI de Mboa Market

Les tickets : `less /srv/mboamarket/tickets/tp12.md`. Ta note : `sudo labo-verifier tp12`.

| Dossier | Ce qu'il contient |
|---|---|
| `ca/` | l'autorité : la racine et l'intermédiaire, **avec leurs clés privées** (elles ne sortent jamais d'ici) |
| `serveurs/` | les certificats et les clés de `web` et `api`, et `ca-chaine.crt` (pour vérifier les clients) |
| `clients/` | le certificat client d'alice, pour le mTLS |
| `confiance/` | ce qu'on distribue aux postes : la racine, **sans sa clé** |
| `extensions/` | les extensions de chaque certificat, commentées ligne par ligne |
| `nginx/` | la configuration des deux serveurs |
| `compose.yaml` | les trois conteneurs : `web`, `api`, `poste` |
