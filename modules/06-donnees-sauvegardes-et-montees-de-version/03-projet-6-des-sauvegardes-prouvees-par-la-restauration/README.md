# Atelier — Projet 6 : des sauvegardes prouvées par la restauration

<sub>[Sommaire](../../../README.md#programme) › [Module 6 · Données, sauvegardes et montées de version](../) › Séance 3 sur 6</sub>

Ta boutique fait une sauvegarde chaque minute, mais sur le même disque que la base : si la VM disparaît, tout part avec elle. Ce projet sort la sauvegarde de la machine, dans **un dépôt GitHub à part, `mboa-sauvegardes`**, avec deux pipelines GitHub Actions. Le premier, **Sauvegarde**, récupère chaque nuit la dernière sauvegarde de la VM, la chiffre, et la range dans une release du dépôt. Le second, **Restauration**, la redescend dans la boutique, à la demande. Puis on prouve que ça marche : on casse la boutique, et on la répare depuis GitHub.

```mermaid
flowchart LR
    s["mboa-sauvegardes<br/>pipeline Sauvegarde<br/>chaque nuit, ou à la main"] -- "ssh livreur@VM sauvegarde<br/>la clé du gardien" --> vm["Ta VM<br/>mboa-gardien"]
    vm -- "la dernière sauvegarde" --> s
    s -- "chiffrée avec gpg" --> rel["Releases de mboa-sauvegardes<br/>sauvegarde-AAAAMMJJ-HHMM"]
    rel --> r["mboa-sauvegardes<br/>pipeline Restauration<br/>à la main"]
    r -- "ssh livreur@VM restauration" --> vm
```

> **Pourquoi un dépôt à part ?** Les sauvegardes n'ont rien à faire avec le code de la boutique : un dépôt privé, ses propres secrets, ses propres droits. Et **une release GitHub n'est pas un vrai stockage de sauvegardes** (pas de durée de conservation, pas de copie immuable) : on s'en sert ici pour voir le principe, **une sauvegarde vit hors de la machine qu'elle protège**. En entreprise : un stockage objet, au module 10.

## Ce qu'il te faut

- la boutique du projet 2, avec son service `sauvegarde` (une sauvegarde chaque minute dans `/var/backups/mboa-market`) ;
- le projet 3 : la production dans `/srv/mboa-market`, le compte `livreur`, et les valeurs de `SERVEUR` et `HOTE_CONNU` (dans l'environnement `production` de ton dépôt `mboa-market`).

## Les étapes

| Étape | Ce que tu fais | Où |
|---|---|---|
| 1 | Le dépôt du projet : `mboa-sauvegardes`, privé | GitHub, puis la VM |
| 2 | Le gardien : le script que GitHub lancera, et sa règle sudo | la VM |
| 3 | La clé du gardien : elle ne sait faire que deux choses | la VM |
| 4 | Les secrets et les variables du dépôt | GitHub |
| 5 | Le projet sur GitHub : les deux pipelines | la VM, puis GitHub |
| 6 | La première sauvegarde hors de la VM | GitHub |
| 7 | La preuve : casser la boutique, et la restaurer depuis GitHub | la VM, puis GitHub |

### Étape 1 · Le dépôt du projet

Sur GitHub : **New repository**, nom `mboa-sauvegardes`, **Private**, sans README. Copie son adresse
(**Code**, la même forme que celle de ton dépôt `mboa-market`), puis, sur la VM :

```bash
git clone <l'adresse de mboa-sauvegardes> ~/mboa-sauvegardes
cd ~/mboa-sauvegardes
P6=https://raw.githubusercontent.com/donaldte/devenir-devops-ingenieur/main/modules/06-donnees-sauvegardes-et-montees-de-version/03-projet-6-des-sauvegardes-prouvees-par-la-restauration/mboa-sauvegardes
mkdir -p gardien .github/workflows
for f in README.md gardien/mboa-gardien gardien/sudoers-gardien .github/workflows/sauvegarde.yml .github/workflows/restauration.yml; do
  curl -fsSLo "$f" "$P6/$f"
done
find . -path ./.git -prune -o -type f -print       # les cinq fichiers du projet
```

### Étape 2 · Le gardien

`mboa-gardien` fait deux choses, et rien d'autre : `sauvegarde` écrit la dernière sauvegarde de la VM sur sa sortie ; `restauration` lit une sauvegarde sur son entrée et la restaure dans la boutique, en une seule transaction (tout, ou rien). Comme `mboa-deployer` au projet 3, il est protégé par trois verrous : la clé, la règle sudo, le script.

```bash
cd ~/mboa-sauvegardes
less gardien/mboa-gardien                        # lis-le : c'est lui que GitHub va lancer
sudo install -o root -g root -m 755 gardien/mboa-gardien /usr/local/sbin/mboa-gardien
sudo visudo -cf gardien/sudoers-gardien && sudo install -m 440 gardien/sudoers-gardien /etc/sudoers.d/mboa-gardien
sudo mboa-gardien sauvegarde | gzip -t && echo "la sauvegarde sort, entière"
```

### Étape 3 · La clé du gardien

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

### Étape 4 · Les secrets et les variables du dépôt

Sur GitHub, dans **`mboa-sauvegardes`** : **Settings → Secrets and variables → Actions**.

| Onglet | Nom | Valeur |
|---|---|---|
| Secrets | `CLE_SAUVEGARDE` | toute la clé privée : `cat ~/gardien`, de `-----BEGIN` à `END …-----` compris |
| Secrets | `PHRASE_SAUVEGARDE` | une phrase tirée au hasard : `openssl rand -base64 24` |
| Variables | `SERVEUR` | la même valeur que dans l'environnement `production` de `mboa-market` |
| Variables | `HOTE_CONNU` | la même valeur que dans l'environnement `production` de `mboa-market` |

Puis, sur la VM, efface la clé privée : GitHub en a la seule copie.

```bash
rm ~/gardien ~/gardien.pub
```

Garde la phrase dans ton gestionnaire de mots de passe : sans elle, personne ne peut relire les sauvegardes, toi compris.

### Étape 5 · Le projet sur GitHub

Lis les deux pipelines : `.github/workflows/sauvegarde.yml` (chaque nuit à 2 h, heure de Douala, et à la demande) et `.github/workflows/restauration.yml` (à la main seulement, avec le nom de la sauvegarde et le mot `RESTAURER`). Aucun n'a besoin du code du dépôt : ils parlent à la VM par ssh, et aux releases par `gh`.

```bash
cd ~/mboa-sauvegardes
git add .
git commit -m "Projet 6 : la sauvegarde de Mboa Market hors de la VM, et sa restauration"
git branch -M main
git push -u origin main
```

### Étape 6 · La première sauvegarde hors de la VM

Sur GitHub, dans `mboa-sauvegardes` : **Actions → Sauvegarde → Run workflow**. Le pipeline passe au vert en moins d'une minute. Dans **Releases**, une nouvelle release `sauvegarde-AAAAMMJJ-HHMM`, avec un fichier : `boutique.sql.gz.gpg`. Télécharge-le et essaie de l'ouvrir : illisible sans la phrase. Sur la VM, le gardien l'a noté :

```bash
sudo tail -n 3 /var/log/mboa-gardien.log         # … sauvegarde envoyée : boutique-20261220-1431.sql.gz
```

### Étape 7 · La preuve : casser, puis restaurer depuis GitHub

On casse la boutique pour de vrai : tous les prix à 0.

```bash
cd /srv/mboa-market
sudo docker compose exec db sh -c 'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -c "UPDATE produits SET prix = 0"'
sudo docker compose exec redis redis-cli DEL produits
```

Le site de la boutique affiche tout à 0 F. Puis, sur GitHub, dans `mboa-sauvegardes` : **Actions → Restauration → Run workflow**, avec le nom de la release de l'étape 6 et `RESTAURER`. Quand le pipeline est vert, les prix sont revenus sur le site.

```bash
sudo tail -n 3 /var/log/mboa-gardien.log         # … restauration faite : 6 produits
```

Note l'heure de la casse, l'heure de la réparation, et ce qui a été perdu : tout ce qui a changé entre la sauvegarde de l'étape 6 et la casse.

## Bon à savoir

- Le dépôt est **privé**, et la sauvegarde le quitte quand même **chiffrée** (gpg, AES-256) : qui récupère le fichier sans la phrase ne lit rien.
- Une sauvegarde par nuit, c'est un RPO de 24 heures pour la copie hors de la VM ; les sauvegardes de la minute restent sur la VM, une heure.
- La restauration se fait en une seule transaction : si la sauvegarde est abîmée ou incomplète, la boutique n'est pas touchée.
- Le gardien note chaque sauvegarde sortie et chaque restauration dans `/var/log/mboa-gardien.log`.

## Correction

Le dossier [`mboa-sauvegardes/`](mboa-sauvegardes) est le dépôt du projet, complet : [`README.md`](mboa-sauvegardes/README.md), [`gardien/mboa-gardien`](mboa-sauvegardes/gardien/mboa-gardien), [`gardien/sudoers-gardien`](mboa-sauvegardes/gardien/sudoers-gardien), [`sauvegarde.yml`](mboa-sauvegardes/.github/workflows/sauvegarde.yml) et [`restauration.yml`](mboa-sauvegardes/.github/workflows/restauration.yml).

---

<sub>[← Séance 2 · Sauvegarder et restaurer : RPO, RTO et plan de reprise](../02-sauvegarder-et-restaurer) · [Module 6](../) · [Sommaire](../../../README.md#programme) · [Séance 4 · Montées de version : préparer, répéter, basculer, revenir →](../04-montees-de-version)</sub>
