# Corrigé du TP 12 — la PKI de Mboa Market : HTTPS et mTLS

> Essaie d'abord sans regarder : fais les tickets, vérifie avec `sudo labo-verifier tp12`, puis compare.

[`solution.sh`](solution.sh) fait tout le TP d'un coup, dans l'ordre des tickets, et ne refait que ce qui
manque. Lance-le avec ton compte (pas en root) : `bash solution.sh`. Il finit par `sudo labo-verifier
tp12`, qui doit donner 5/5.

| Ticket | Ce qu'il faut retenir |
|---|---|
| OPS-1201 | la racine est auto-signée (sujet = émetteur), `CA:TRUE` ; sa clé en `600` (en vrai : chiffrée, hors ligne) |
| OPS-1202 | l'intermédiaire est signée par la racine, `CA:TRUE, pathlen:0`, et limitée à `mboa.internal` par `nameConstraints` |
| OPS-1203 | le certificat du serveur porte le nom dans le SAN et l'usage `serverAuth` ; `web-chaine.crt` = le certificat, puis l'intermédiaire |
| OPS-1204 | `curl --cacert ca/racine.crt` suffit, parce que le serveur envoie l'intermédiaire ; le poste client fait confiance après `update-ca-certificates` |
| OPS-1205 | `ssl_verify_client on` : sans certificat client, nginx répond 400 ; celui d'alice (`clientAuth`, signé par l'intermédiaire) ouvre la porte |

**Les erreurs fréquentes**

| Ce qui se passe | Pourquoi |
|---|---|
| `unable to get local issuer certificate` | la racine n'est pas fournie, ou la chaîne envoyée par le serveur n'a pas l'intermédiaire |
| `permitted subtree violation` | un nom hors de `mboa.internal` : la contrainte de noms fait son travail |
| `unsuitable certificate purpose` | un certificat serveur utilisé comme certificat client, ou l'inverse |
| `400 The SSL certificate error` | le certificat client n'est pas signé par une autorité de `serveurs/ca-chaine.crt` |
| un fichier est devenu un dossier | `docker compose up` a été lancé avant de créer le fichier monté ; ici, on ne monte que des dossiers |
