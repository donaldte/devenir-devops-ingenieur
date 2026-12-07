# Corrigés du TP 6 (rattrapage shell) et du TP 7 (Docker)

> **Essaie d'abord sans regarder.** Fais le TP, vérifie avec `sudo labo-verifier tp06` (puis `tp07`), et ne viens ici
> qu'après, ou quand tu bloques vraiment. Ce corrigé a été écrit pour le formateur de la formation :
> quand il parle de « centrale » (sa machine) ou des « élèves », lis « ta machine » et « toi ».

Tout a été vérifié avec les vérificateurs, sur Ubuntu 24.04 : 6/6 au TP 6 ; au TP 7, les
tickets 702 à 706 avec Docker Engine 29 (l'installation, OPS-701, se vérifie en direct).

## TP 6

Les scripts corrigés sont dans `tp06/` : `bonjour.sh`, `ventes.sh`, `top-ip.sh`,
`ranger.sh`, `sante.sh`, et `reponses.txt`.

### OPS-601 · les réponses

| Question | Réponse | Où on la trouve |
|---|---|---|
| 1. Combien d'archives gardées ? | `7` | `GARDER=${GARDER:-7}` |
| 2. Le code si SOURCE n'existe pas ? | `3` | l'en-tête, et la ligne `[[ -d $SOURCE ]]` qui appelle `erreur 3` |
| 3. L'option d'essai ? | `-n` | l'en-tête, `getopts ':ng:h'`, `ESSAI=1` |
| 4. La fonction lancée à la sortie ? | `nettoyer` | `trap nettoyer EXIT` |
| 5. La variable du journal ? | `JOURNAL` | `readonly JOURNAL=${JOURNAL:-$HOME/sauvegarde.log}` |
| 6. Archives après trois `-g 2` ? | `2` | la partie 4 du script : `tail -n +$((GARDER + 1))` |

### Ce que chaque ticket apprend, et l'erreur qu'on voit le plus

| Ticket | Ce qu'il apprend | L'erreur la plus fréquente |
|---|---|---|
| OPS-602 | `"$@"`, l'usage sur `>&2`, le code 2 | `echo Bonjour $prenom !` sans guillemets : le prénom `*` devient la liste des fichiers |
| OPS-603 | `while IFS=, read -r`, un tableau associatif, `sort -k2,2nr` | la dernière ligne sans retour à la ligne est oubliée : il faut `[[ -n $ville ]]` en plus de `read` |
| OPS-604 | `getopts`, un tube, la validation d'un nombre | `head` en fin de tube avec `pipefail` : sur un gros fichier, `sort` meurt de SIGPIPE. `awk 'NR <= n'` lit tout |
| OPS-605 | `${f##*.}`, `${ext,,}`, `case`, `mv -n --`, l'idempotence | écraser `images/doublon.gif` ; oublier les noms avec espaces |
| OPS-606 | le plan d'un vrai script : en-tête, `set`, configuration, fonctions, programme | compter les alertes dans une variable modifiée dans un tube vers `tee` : le tube est un sous-shell, le compte est perdu. On compte dans la sortie |

## TP 7

Les fichiers corrigés sont dans `tp07/` : `Dockerfile`, `.dockerignore`, `daemon.json`.

### OPS-701 · installer Docker

Les commandes du ticket (la méthode officielle de Docker). Puis `sudo docker run --rm hello-world`.
ufw ne bouge pas : Docker n'ajoute pas de règle ufw (il écrit les siennes dans le noyau, d'où OPS-706).

### OPS-702 à 706, dans l'ordre

```bash
cd ~/tp07/api
sudo docker build -f Dockerfile.naif -t mboa-api:naif .
# écrire Dockerfile et .dockerignore (corriges/tp07/)
sudo docker build -t mboa-api:1.0 .
sudo docker image ls mboa-api                      # 1.0 : environ 7 fois plus légère

sudo cp daemon.json /etc/docker/daemon.json       # tp07/daemon.json
sudo systemctl restart docker

sudo docker volume create mboa-donnees
sudo docker run -d --name mboa-api --restart unless-stopped \
    -v mboa-donnees:/donnees -p 127.0.0.1:8081:8000 mboa-api:1.0
curl -s -X POST -H 'Content-Type: application/json' -d '{"nom": "savon", "prix": 450}' http://127.0.0.1:8081/produits
sleep 15; sudo docker ps                           # (healthy)
sudo labo-verifier tp07
```

### Les pièges vus en test

- Le volume `mboa-donnees` créé avec l'image naïve (root) : `/donnees` appartient à root, et
  l'image non root ne peut plus écrire (`unable to open database file`). Réparer sans rien perdre :
  `sudo docker run --rm -v mboa-donnees:/donnees alpine:3.22 chown -R 10001:10001 /donnees`.
- `useradd --system --uid 10001` seul donne un groupe système (gid 999 environ) : on crée le groupe
  avec `groupadd --gid 10001` d'abord, pour avoir les mêmes numéros partout.
- `"ip"` dans `daemon.json` ne vaut que pour le réseau par défaut ; un réseau créé (`docker network
  create mboa`) publie encore sur `0.0.0.0` sans `default-network-opts`.
- Un `-p 0.0.0.0:8081:8000` écrit exprès passe outre `daemon.json` : le vérificateur regarde les
  ports réellement publiés.
- Docker Hub limite les téléchargements anonymes : `sudo docker login` avec un compte gratuit si
  `toomanyrequests` apparaît.
