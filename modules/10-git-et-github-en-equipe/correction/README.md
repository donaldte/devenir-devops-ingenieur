# Corrigé du cours 7 · Git en équipe, le TP 9, et la commande labo-reinitialiser

> **Essaie d'abord sans regarder.** Fais le TP, vérifie avec `sudo labo-verifier tp09`, et ne viens ici
> qu'après, ou quand tu bloques vraiment. Ce corrigé a été écrit pour le formateur de la formation :
> quand il parle de « centrale » (sa machine) ou des « élèves », lis « ta machine » et « toi ».

## labo-reinitialiser : ce que voient les élèves

```text
$ sudo labo-reinitialiser
Les TP que tu peux remettre à zéro sur cette machine :
  projet2   remet ~/mboa-market à neuf (l'ancien est mis de côté) ; supprime la boutique dans Docker
  tp07      remet ~/tp07 à neuf (l'ancien est mis de côté) ; supprime son conteneur, son volume, ses images
  tp08      remet ~/tp08 à neuf (l'ancien est mis de côté) ; supprime ses conteneurs, réseaux, volumes
  tp09      remet ~/tp09 à neuf (l'ancien est mis de côté), le dépôt d'équipe compris

$ sudo labo-reinitialiser tp08
Remise à zéro de tp08 : remet ~/tp08 à neuf (l'ancien est mis de côté) ; supprime ses conteneurs…
Ton dossier de travail est mis de côté (renommé en …avant-<date>), pas effacé. Le score repart de zéro.
Tape tp08 pour confirmer : tp08
   TP 8 remis à zéro : l'ancien ~/tp08 est mis de côté ; ses conteneurs, réseaux, volumes et l'image mboa-api:2.0 sont supprimés

C'est fait : tp08 est remis à zéro. Ton score : sudo labo-verifier tp08
```

Elle relance l'installateur du TP avec `--reinitialiser` : **exactement** ce que fait
`sudo ./labo.sh reinitialiser <tp>`. Elle demande de taper le nom du TP, refuse de tourner sans
terminal, et note chaque remise à zéro dans `/var/log/labo-reinitialiser.log` (date, compte, TP,
résultat) : `sudo cat /var/log/labo-reinitialiser.log` sur une VM, ou via `tp.sh`.

## Ce que retire chaque remise à zéro

| TP | Retiré | Gardé, et pourquoi |
|---|---|---|
| TP 4 | les comptes du TP, la passerelle SSH (127.0.0.1:2222), ses clés et ses fichiers | le sshd principal (le port 22 est la porte de tout le monde) |
| TP 5 | les trois services du TP et leurs configurations ; `~/tp05` mis de côté | nginx et les certificats (le projet 1 les utilisait) |
| TP 6 | `~/tp06` mis de côté | ShellCheck (un outil, posé par l'installateur) |
| TP 7 | `~/tp07` mis de côté ; le conteneur `mboa-api`, le volume `mboa-donnees`, les images `mboa-api:1.0` et `:naif` | **Docker et `/etc/docker/daemon.json`** : le TP 8 et le projet 2 tournent dessus. Désinstaller Docker détruirait leur travail |
| TP 8 | `~/tp08` mis de côté ; la boutique de Compose (conteneurs, réseaux, volumes) ; ce qui a été fait à la main (`un` à `cinq`, `db`, `api`, les réseaux `labo`, `labo-isole`, `boutique`, le volume `pgdata`) ; l'image `mboa-api:2.0` | les images de base (postgres, nginx, alpine) : partagées, et longues à télécharger |
| TP 9 | `~/tp09` mis de côté (le dépôt d'équipe compris) ; un scénario neuf | les réglages Git globaux de l'élève (son identité sert aux autres projets) |
| Projet 1 | le pare-feu coupé, les fichiers posés par son dépôt retirés (sshd seulement s'il reste valide), `/opt/serveur-durci` mis de côté | nginx et les certificats |
| Projet 2 | `~/mboa-market` et `/var/backups/mboa-market` mis de côté ; les six conteneurs, les réseaux, les volumes, les trois images construites | le certificat (`/var/lib/mboa-market/letsencrypt` : 5 par semaine pour un même nom), le dépôt GitHub de l'élève, sa clé de déploiement ; nginx n'est pas rallumé |
| TP 1 à 3 | ce que prévoit **leur** installateur avec `--reinitialiser` (ton kit d'origine) | non testé ici : ces installateurs ne sont pas dans mes fichiers |

Le travail de l'élève n'est jamais effacé : chaque dossier est renommé en `…avant-<date>`. S'il
regrette : `mv ~/tp08.avant-<date> ~/tp08` (après avoir mis de côté le nouveau).

**Testé** sur la machine d'essai (Ubuntu 24.04, Docker 29.9, Compose 5.7), par le vrai `tp.sh`
(un faux `ssh` qui lance les commandes sur place) : installation de `tp07`, `tp08`, `projet2`,
`tp09` et de la copie de chaque TP ; puis `sudo labo-reinitialiser` pour chacun : la liste, le refus
sans sudo, sans terminal, sur un nom invalide, sur une mauvaise confirmation ; et les quatre remises
à zéro, chacune revenue à 0 (TP 8 : 6/6 → 0/6 ; projet 2 : 0/9 ; TP 7 : 0/6, sauf OPS-701 qui
reste vert sur une vraie VM, Docker étant gardé ; TP 9 : 1/7, les réglages Git gardés).

## Le TP 9, ticket par ticket

L'installateur prépare `~/tp09`, sous le compte de l'élève :

- `origine.git` : un dépôt nu, le « GitHub » de l'équipe. Son crochet `hooks/update` refuse sur
  `main` tout push qui réécrit l'histoire, et la suppression de `main` (comme une règle de
  protection). Les autres branches sont libres : le `--force-with-lease` d'OPS-903 passe.
- `boutique` : le clone de l'élève, fait **avant** qu'Awa pousse deux commits (le café, en fin de
  `catalogue.csv`, et l'erreur du riz à 45 000) ; `feature/livraison` avec trois commits brouillons ;
  et un commit `fix: TVA à 19,25 %` dont la branche a été supprimée (il n'est plus que dans le reflog).

Les dates des commits sont fixes : l'histoire est la même chez tous.

| Ticket | La solution | L'erreur fréquente |
|---|---|---|
| OPS-901 | `git config --global` : `user.name`, `user.email`, `pull.rebase true`, `core.editor nano`, `alias.lg "log --oneline --graph --all"` | `pull.rebase` écrit sans `--global` (dans le dépôt seulement) |
| OPS-902 | `git switch -c feature/promo-noel`, la ligne en fin de fichier, `git commit -m "feat: …"`, `git push -u origin feature/promo-noel` | un message sans type (« ajout panettone ») : `git commit --amend -m "feat: …"` |
| OPS-903 | `git fetch && git rebase origin/main`, garder les deux lignes, `git add`, `git rebase --continue`, `git push --force-with-lease` | `git pull` sans `pull.rebase` : un commit de fusion (le vérificateur le dit) ; ou une seule des deux lignes gardée |
| OPS-904 | `git switch feature/livraison`, `git rebase -i main` : `pick`, `fixup`, `fixup` ; `git commit --amend -m "feat: livraison gratuite dès 20 000 FCFA"` | `squash` au lieu de `fixup`, et le message reste « wip » |
| OPS-905 | `git switch main && git pull && git merge --ff-only feature/promo-noel && git push`, puis `git tag -a v1.1.0 -m "…" && git push origin v1.1.0` | un tag léger (`git tag v1.1.0`) : le vérificateur demande un tag annoté |
| OPS-906 | `git revert <id du riz à 45 000>`, `git push` | `git reset --hard HEAD~…` puis `git push --force` : refusé par `main` (c'est la leçon) |
| OPS-907 | `git reflog`, puis `git branch fix/tva <id>` | chercher dans `git log --all` : le commit n'y est plus, seul le reflog le connaît |

Les tickets faits sur une branche (902, 903, 904, 907) restent **acquis** une fois validés : une
branche fusionnée puis supprimée ne fait pas perdre le ticket. Si la branche de la promo est
supprimée avant la première vérification, le vérificateur juge le commit de la promo dans `main`.

## L'atelier GitHub : ce qui peut coincer

- **L'invitation** : un élève qui n'a pas accepté l'invitation voit `Repository not found` au clone.
  github.com/orgs/`<org>`/invitation, ou l'e-mail de GitHub.
- **CODEOWNERS ignoré** : l'équipe `relecteurs` doit avoir au moins Write sur le dépôt, et le
  fichier doit être dans `.github/` (ou à la racine, ou dans `docs/`) sur `main`.
- **« Review required » alors qu'un élève a approuvé** : il n'est pas dans l'équipe `relecteurs`
  (Code Owners), ou il est l'auteur de la PR.
- **Les conflits dans EQUIPE.md** : voulus. Chacun ajoute sa ligne au même endroit ; la deuxième PR
  doit rebaser. Montre-le sur un écran d'élève : c'est la meilleure démonstration du rebase.
- **Après la séance** : tu peux garder l'organisation pour les projets suivants (un dépôt par
  projet d'équipe), et retirer les droits Write en fin de formation (People → Remove).

## Recommencer de zéro

```bash
sudo labo-reinitialiser tp09      # ton travail est mis de côté, pas effacé
sudo labo-verifier tp09
```
