# Atelier — Projet 6 : des sauvegardes prouvées par la restauration

<sub>[Sommaire](../../../README.md#programme) › [Module 6 · Données, sauvegardes et montées de version](../) › Séance 3 sur 6</sub>

Ta boutique fait une sauvegarde chaque minute, mais sur le même disque que la base : si la VM disparaît, tout part avec elle. Ce projet sort la sauvegarde de la machine avec deux pipelines GitHub Actions. Le premier, **Sauvegarde**, récupère chaque nuit la dernière sauvegarde de la VM, la chiffre, et la range dans une release GitHub. Le second, **Restauration**, la redescend dans la boutique, à la demande. Puis on prouve que ça marche : on casse la boutique, et on la répare depuis GitHub.

```mermaid
flowchart LR
    s["Pipeline Sauvegarde<br/>chaque nuit, ou à la main"] -- "ssh livreur@VM sauvegarde<br/>la clé du gardien" --> vm["Ta VM<br/>mboa-gardien"]
    vm -- "la dernière sauvegarde" --> s
    s -- "chiffrée avec gpg" --> rel["Release GitHub<br/>sauvegarde-AAAAMMJJ-HHMM"]
    rel --> r["Pipeline Restauration<br/>à la main"]
    r -- "ssh livreur@VM restauration" --> vm
```

> **Une release GitHub n'est pas un vrai stockage de sauvegardes** : pas de durée de conservation, et elle est publique si ton dépôt l'est (d'où le chiffrement). On s'en sert ici pour voir le principe : **une sauvegarde vit hors de la machine qu'elle protège**. En entreprise : un stockage objet, au module 10.

## Ce qu'il te faut

- la boutique du projet 2, avec son service `sauvegarde` (une sauvegarde chaque minute dans `/var/backups/mboa-market`) ;
- le projet 3 : la production dans `/srv/mboa-market`, le compte `livreur`, les variables `SERVEUR` et `HOTE_CONNU` ;
- ton dépôt `mboa-market` sur GitHub, cloné dans `~/mboa-market`.

## Les étapes

| Étape | Ce que tu fais | Où |
|---|---|---|
| 1 | Le gardien : le script que GitHub lancera, et sa règle sudo | la VM |
| 2 | La clé du gardien : elle ne sait faire que deux choses | la VM |
| 3 | Les secrets et les variables du dépôt | GitHub |
| 4 | Les deux pipelines dans ton dépôt | la VM, puis GitHub |
| 5 | La première sauvegarde hors de la VM | GitHub |
| 6 | La preuve : casser la boutique, et la restaurer depuis GitHub | la VM, puis GitHub |

### Étape 1 · Le gardien

`mboa-gardien` fait deux choses, et rien d'autre : `sauvegarde` écrit la dernière sauvegarde de la VM sur sa sortie ; `restauration` lit une sauvegarde sur son entrée et la restaure dans la boutique, en une seule transaction (tout, ou rien). Comme `mboa-deployer` au projet 3, il est protégé par trois verrous : la clé, la règle sudo, le script.

```bash
cd ~/mboa-market && git pull
P6=https://raw.githubusercontent.com/donaldte/devenir-devops-ingenieur/main/modules/06-donnees-sauvegardes-et-montees-de-version/03-projet-6-des-sauvegardes-prouvees-par-la-restauration/fichiers
mkdir -p deploiement .github/workflows
curl -fsSLo deploiement/mboa-gardien "$P6/mboa-gardien"
curl -fsSLo deploiement/sudoers-gardien "$P6/sudoers-gardien"
curl -fsSLo .github/workflows/sauvegarde.yml "$P6/sauvegarde.yml"
curl -fsSLo .github/workflows/restauration.yml "$P6/restauration.yml"

less deploiement/mboa-gardien                    # lis-le : c'est lui que GitHub va lancer
sudo install -o root -g root -m 755 deploiement/mboa-gardien /usr/local/sbin/mboa-gardien
sudo visudo -cf deploiement/sudoers-gardien && sudo install -m 440 deploiement/sudoers-gardien /etc/sudoers.d/mboa-gardien
sudo mboa-gardien sauvegarde | gzip -t && echo "la sauvegarde sort, entière"
```

### Étape 2 · La clé du gardien

Une nouvelle clé, rien que pour les sauvegardes. Dans les clés autorisées du compte `livreur`, elle est bridée : elle ne lance que `mboa-gardien`, avec le mot demandé.

```bash
ssh-keygen -t ed25519 -N '' -C gardien -f ~/gardien
cle=$(cat ~/gardien.pub)
sudo tee -a ~livreur/.ssh/authorized_keys > /dev/null << FIN
restrict,command="sudo /usr/local/sbin/mboa-gardien \"\$SSH_ORIGINAL_COMMAND\"" $cle
FIN
sudo tail -n 1 ~livreur/.ssh/authorized_keys     # restrict,command="sudo /usr/local/sbin/mboa-gardien \"$SSH_ORIGINAL_COMMAND\"" ssh-ed25519 … gardien

ssh -i ~/gardien -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new livreur@localhost sauvegarde | gzip -t && echo "par ssh : OK"
ssh -i ~/gardien -o IdentitiesOnly=yes livreur@localhost whoami   # refusé : la clé ne sait faire que deux choses
```

### Étape 3 · Les secrets et les variables du dépôt

Sur GitHub, dans ton dépôt `mboa-market` : **Settings → Secrets and variables → Actions**.

| Onglet | Nom | Valeur |
|---|---|---|
| Secrets | `CLE_SAUVEGARDE` | toute la clé privée : `cat ~/gardien`, de `-----BEGIN` à `END …-----` compris |
| Secrets | `PHRASE_SAUVEGARDE` | une phrase tirée au hasard : `openssl rand -base64 24` |
| Variables | `SERVEUR` | la même valeur que dans l'environnement `production` (projet 3) |
| Variables | `HOTE_CONNU` | la même valeur que dans l'environnement `production` (projet 3) |

Puis, sur la VM, efface la clé privée : GitHub en a la seule copie.

```bash
rm ~/gardien ~/gardien.pub
```

Garde la phrase dans ton gestionnaire de mots de passe : sans elle, personne ne peut relire les sauvegardes, toi compris.

### Étape 4 · Les deux pipelines

Lis-les : `.github/workflows/sauvegarde.yml` (chaque nuit à 2 h, heure de Douala, et à la demande) et `.github/workflows/restauration.yml` (à la main seulement, avec le nom de la sauvegarde et le mot `RESTAURER`). Aucun n'a besoin du code du dépôt : ils parlent à la VM par ssh, et aux releases par `gh`.

```bash
cd ~/mboa-market
git add deploiement/mboa-gardien deploiement/sudoers-gardien .github/workflows/sauvegarde.yml .github/workflows/restauration.yml
git commit -m "Projet 6 : la sauvegarde hors de la VM, et sa restauration depuis GitHub"
git push
```

Si `main` est protégée, passe par une branche et une pull request, comme d'habitude.

### Étape 5 · La première sauvegarde hors de la VM

Sur GitHub : **Actions → Sauvegarde → Run workflow**. Le pipeline passe au vert en moins d'une minute. Dans **Releases**, une nouvelle release `sauvegarde-AAAAMMJJ-HHMM`, avec un fichier : `boutique.sql.gz.gpg`. Télécharge-le et essaie de l'ouvrir : illisible sans la phrase. Sur la VM, le gardien l'a noté :

```bash
sudo tail -n 3 /var/log/mboa-gardien.log         # … sauvegarde envoyée : boutique-20261220-1431.sql.gz
```

### Étape 6 · La preuve : casser, puis restaurer depuis GitHub

On casse la boutique pour de vrai : tous les prix à 0.

```bash
cd /srv/mboa-market
sudo docker compose exec db sh -c 'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -c "UPDATE produits SET prix = 0"'
sudo docker compose exec redis redis-cli DEL produits
```

Le site de la boutique affiche tout à 0 F. Puis, sur GitHub : **Actions → Restauration → Run workflow**, avec le nom de la release de l'étape 5 et `RESTAURER`. Quand le pipeline est vert, les prix sont revenus sur le site.

```bash
sudo tail -n 3 /var/log/mboa-gardien.log         # … restauration faite : 6 produits
```

Note l'heure de la casse, l'heure de la réparation, et ce qui a été perdu : tout ce qui a changé entre la sauvegarde de l'étape 5 et la casse.

## Bon à savoir

- La sauvegarde quitte la VM **chiffrée** (gpg, AES-256) : la release peut être publique, son contenu ne l'est pas.
- Une sauvegarde par nuit, c'est un RPO de 24 heures pour la copie hors de la VM ; les sauvegardes de la minute restent sur la VM, une heure.
- Les tags `sauvegarde-…` ne déclenchent pas la livraison du projet 3 : elle ne réagit qu'aux tags `vX.Y.Z`.
- La restauration se fait en une seule transaction : si la sauvegarde est abîmée ou incomplète, la boutique n'est pas touchée.
- Le gardien note chaque sauvegarde sortie et chaque restauration dans `/var/log/mboa-gardien.log`.

## Correction

Les quatre fichiers du dossier [`fichiers/`](fichiers) sont la solution complète : [`mboa-gardien`](fichiers/mboa-gardien), [`sudoers-gardien`](fichiers/sudoers-gardien), [`sauvegarde.yml`](fichiers/sauvegarde.yml) et [`restauration.yml`](fichiers/restauration.yml).

---

<sub>[← Séance 2 · Sauvegarder et restaurer : RPO, RTO et plan de reprise](../02-sauvegarder-et-restaurer) · [Module 6](../) · [Sommaire](../../../README.md#programme)</sub>
