# ~/tp14 · Sauvegarder et restaurer

Ton dossier pour le TP 14. Les tickets : `less /srv/mboamarket/tickets/tp14.md`.

| Fichier | Ce que c'est |
|---|---|
| `compose.yaml` | le serveur d'essai (`tp14-essai`) : un PostgreSQL vide, qui voit les sauvegardes de la boutique en lecture seule, dans `/sauvegardes` |
| `.env` | le compte, le dossier des sauvegardes de ta boutique, le mot de passe du serveur d'essai. Il ne va jamais dans Git, ni au projecteur |
| `PLAN-DE-REPRISE.md` | ton plan de reprise : tu le remplis ticket après ticket |
| `essai-restauration.sh` | à écrire (OPS-1403) : l'essai de restauration en une commande |

```bash
docker compose up -d --wait        # le serveur d'essai
docker compose exec essai sh       # dedans : ls -lt /sauvegardes, psql -d boutique…
sudo labo-verifier tp14            # ton score
```

La boutique (`~/mboa-market`) n'est touchée qu'à l'exercice d'OPS-1405, et seulement quand tu lances
`sudo mboa-incident`.
