# Atelier · Le CI/CD de Mboa Market, de `git push` à la production · le déroulé du formateur

> 🎬 **Le déroulé de la séance**, tel que le formateur l'a suivi pendant le cours enregistré : ce qu'il dit,
> ce qu'il tape, et ce qui s'affiche. Pendant la formation, `centrale` était la machine du formateur, et
> chaque élève avait `prénom.formationdevops.xyz` ; chez toi, c'est **ta** machine de labo et **ton** domaine.
> Les commandes `bash tp.sh …` du formateur deviennent `sudo ./labo.sh …` ([DEMARRER.md](../../../DEMARRER.md)).

**Dimanche 29 novembre 2026 · 4 heures, dont 1 heure de pause · 18 diapos · Module 2, le projet (suite)**

À la fin de l'atelier, chaque élève a, sur **son** dépôt `mboa-market` et **sa** VM :

1. une **CI** : à chaque push et à chaque pull request, une machine neuve démarre la boutique à
   partir du dépôt seul, et vérifie qu'elle répond ;
2. **sa propre action**, `attendre-reponse`, écrite une fois, utilisée dans la CI et après chaque
   livraison ;
3. une **livraison** qui part d'un tag SemVer (`v1.0.0`) : les trois images sur `ghcr.io`, au
   numéro de la version, et une **release** avec ses notes ;
4. sur sa VM, un compte **`livreur`** dont la clé ne sait faire qu'une chose : mettre une version en
   production ;
5. la **production** qui se met à jour toute seule, **après son approbation**, et qui se vérifie
   depuis Internet ;
6. un **retour arrière** en une relance ;
7. et il sait montrer où est la **sécurité** à chaque étape.

Hier, au cours 8, on a vu chaque pièce sur le dépôt de démo. Aujourd'hui, on les assemble sur leur
projet, une à une, et chacun repart avec sa chaîne complète.

**Comment lire ce déroulé.** Chaque étape a la même forme :

- **Le but** : ce qu'ils ont à la fin de l'étape.
- **Tu dis** : l'explication, avec tes mots.
- **Je fais** : ce que tu tapes, au projecteur. Après `#`, ce qui s'affiche, ou ton commentaire.
- **Ils font** : la même chose chez eux, et ce qui change pour eux.
- **Attendu** : ce qu'ils doivent voir avant de passer à la suite.
- **Si ça coince** : les erreurs qu'on voit vraiment, et leur remède.
- **Ils retiennent** : la phrase à répéter à la fin de l'étape.

**Où taper.** **[centrale]** = ton terminal sur centrale (`ssh labo-centrale`), dans
`~/mboa-market`. Pour eux, **[VM]** = `ssh labo`, dans `~/mboa-market`. **[GitHub]** = le
navigateur, sur `github.com/donaldte/mboa-market` (eux : leur dépôt).

**La boucle de chaque étape.** Je fais (5 à 10 minutes, au projecteur) → ils font (10 minutes, tu
passes de poste en poste) → on regarde ensemble l'onglet **Actions** de deux ou trois élèves → ils
retiennent. On passe à la suite quand la majorité est au vert. **Un élève perdu** copie le fichier
depuis ton dépôt sur GitHub (le fichier → bouton **Raw**, ou l'icône **Copy raw file**) : les
workflows sont les mêmes pour tous ; seul `compose.yaml` porte un nom de compte.

**Ce qui a été testé.** Toute la chaîne a été jouée dans le bac à sable (Ubuntu 24.04, Docker 29.9,
Compose 5.7, sudo 1.9.15, OpenSSH 9.6), sur ton dépôt tel qu'il est aujourd'hui sur GitHub, étape
par étape, un commit par étape. Un runner local a rejoué chaque workflow commande par commande : la
CI de l'étape 1, de l'étape 2 (les six services démarrent, l'action voit l'API et le site) et la CI
finale ; ses refus (un `.env` dans Git ; l'ancien `.env.exemple`) ; les livraisons `v1.0.0`,
`v1.0.1` et `v1.1.0` (images, release, production). Sur la VM : le compte `livreur`, la règle sudo,
la clé bridée, le premier déploiement à la main (la boutique du projet 2 reprise, ses produits
intacts), six refus (`id`, `v1.0.0; id`, un terminal, `1.0.0`, `v9.9.9`, un tunnel), la production
par le workflow, le retour arrière et le retour, une empreinte fausse refusée, le message clair
quand les secrets manquent. `actionlint` et `zizmor` : rien à signaler. Ce qui a été remplacé :
GitHub (un dépôt servi en `git://`, un faux `gh` pour la release), `ghcr.io` (un registre local) et
Let's Encrypt (le certificat de test de Traefik : dans l'essai local, la vérification de la
production ignorait le certificat). **Pas joué** : un vrai run sur GitHub (la syntaxe `$/`, les
paquets de `ghcr.io` et leur visibilité, l'environnement et son approbation) ; d'où la répétition,
point 3 d'« Avant l'atelier ».

## Le plan

| Heure | Durée | Étape | Diapos | Version |
|---|---|---|---|---|
| 0:00 | 10 min | Accueil : ce qu'on construit, les règles | 1–3 | |
| 0:10 | 10 min | **Étape 0** : le point de départ | 4 | |
| 0:20 | 20 min | **Étape 1** : la première CI | 5 | |
| 0:40 | 25 min | **Étape 2** : la boutique démarre en CI, et notre action | 6–7 | |
| 1:05 | 25 min | **Étape 3** : les images, la release, la première version | 8–10 | `v1.0.0` |
| 1:30 | 60 min | **Pause** | | |
| 2:30 | 35 min | **Étape 4** : la VM prête à recevoir : le livreur | 11–12 | `v1.0.0` à la main |
| 3:05 | 20 min | **Étape 5** : la production, par GitHub | 13–14 | `v1.0.1` |
| 3:25 | 20 min | **Étape 6** : la boucle complète, et le retour arrière | 15–16 | `v1.1.0` |
| 3:45 | 10 min | **Étape 7** : la sécurité, verrou par verrou ; Dependabot | 17 | |
| 3:55 | 5 min | À retenir, la suite | 18 | |

**Le rythme.** Une CI dure 2 à 3 minutes, une livraison complète 5 à 7. Lance toujours **ton**
push en premier, puis explique pendant que ça tourne : quand tu as fini, ton run est vert et tu
le montres. Les élèves poussent ensuite.

Tu n'as que 2 heures ? Le plan court est à la fin, avant « Si ça casse ».

## Avant l'atelier (la veille ou le matin, 45 minutes)

Le zip `atelier-cicd-kit.zip` contient : `reference/` (le dépôt tel qu'il sera à la fin, chez toi),
`etapes/` (chaque fichier à chaque étape, pour copier si une étape coince), `essai/` (la répétition
sur GitHub, ci-dessous) et un `LISEZMOI.md`.

1. **Ton dépôt, sur centrale** (5 minutes). Ton dépôt GitHub a été créé avec la **première**
   version du kit du projet 2 : son `.env.exemple` n'a ni `DOMAINE` ni `MBOA_JETON`, et la CI le
   refusera (c'est l'étape 0, en direct : garde-le tel quel). Vérifie seulement :

   ```bash
   cd ~/mboa-market
   git remote -v                     # origin  git@github.com:donaldte/mboa-market.git
   git status && git pull            # propre, et à jour (la PR #1 du cours 7)
   sudo docker compose ps --format 'table {{.Service}}\t{{.Status}}'   # six services, healthy
   curl -s https://boutique.centrale.formationdevops.xyz/api/sante      # {"etat":"ok",…}
   ```

   Si `git remote -v` ne montre pas ton dépôt : `~/mboa-market` n'est pas ton clone. Clone-le
   (`git clone git@github.com:donaldte/mboa-market.git ~/mboa-market-cicd`) et fais l'atelier
   dedans, après y avoir copié ton `.env` (`install -m 600 ~/mboa-market/.env ~/mboa-market-cicd/`).

2. **Centrale, côté SSH** (5 minutes). GitHub entrera sur centrale par le port 22, depuis Internet :

   ```bash
   sudo sshd -T | grep -Ei '^(allowusers|allowgroups|denyusers|denygroups) '   # rien : tout compte peut entrer
   sudo ufw status | grep -E '^22/tcp'      # 22/tcp ALLOW Anywhere (ou ufw inactif)
   sudo --version | head -1                 # Sudo version 1.9.15 : il faut 1.9.10 ou plus (les règles avec ^…$)
   getent passwd livreur                    # rien : le compte n'existe pas encore (étape 4)
   ```

   Si `sshd -T` montre un `AllowUsers` : ajoute `livreur` à la liste **avant** l'atelier, avec
   ta session SSH ouverte (`sudo sshd -t` avant `sudo systemctl reload ssh`).

3. **La répétition sur GitHub** (20 minutes, presque toutes à attendre). Elle vérifie ce que le bac
   à sable n'a pas pu jouer : la syntaxe `$/`, Traefik et Compose sur un runner GitHub, l'envoi des
   images sur `ghcr.io`, leur visibilité, la release, et le port 22 de centrale vu de GitHub.
   Sur **ton ordinateur** (Git Bash, avec ta clé SSH de GitHub, celle du cours 7) :

   - **[GitHub]** **New repository** → `mboa-cicd-essai`, **Public**, vide (ni README, ni licence).
   - ```bash
     unzip atelier-cicd-kit.zip
     bash atelier-cicd/essai/preparer-essai.sh git@github.com:donaldte/mboa-cicd-essai.git
     ```
     Il pousse la chaîne finie, avec des images nommées `essai-mboa-*` (pour ne pas réserver les
     vrais noms), puis le tag `v0.0.1`.
   - **[GitHub]** **Actions** : **CI** vert ; **Les VM, vues de GitHub** vert (l'empreinte de
     centrale, à comparer avec `ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub` sur centrale) ;
     **Livraison** : Tests, Images et Release verts, **Production rouge** avec « il manque le secret
     CLE_DEPLOIEMENT » (normal : ce dépôt n'a pas de secrets).
   - **[GitHub]** ton profil → **Packages** : `essai-mboa-api`, `essai-mboa-frontend`,
     `essai-mboa-sauvegarde`, avec le badge **Public**. S'ils sont **Private**, retiens-le : en
     classe, il faudra rendre publics les vrais (étape 3, « Si ça coince »).
   - Après : supprime le dépôt d'essai (Settings → General → Delete this repository) et les trois
     paquets `essai-mboa-*` (Package settings → Delete this package).

   Un run dit **Invalid workflow file** sur une ligne `uses: $/…` ? Remplace partout `uses: $/`
   par `uses: ./` dans les fichiers d'`etapes/` et de `reference/`, et dans le job **Production**,
   ajoute une première étape `actions/checkout` (la même qu'ailleurs) et `contents: read`. Les deux
   formes disent « ce dépôt-ci » ; `./` a seulement besoin du code récupéré.

4. **Le message aux élèves**, la veille :

   > Demain, on fait le CI/CD de votre boutique, jusqu'à votre VM. Venez avec : votre VM qui
   > répond (`ssh labo`), votre boutique en ligne (https://boutique.VOTRE-PRÉNOM.formationdevops.xyz),
   > votre dépôt `mboa-market` **public** sur GitHub, à jour, et votre mot de passe GitHub (et le
   > téléphone, si la double authentification est active) : on va ajouter des secrets.

5. **Tes fenêtres** : [GitHub] sur ton dépôt (onglets Code, Actions, Settings) ; deux
   `ssh labo-centrale` (une pour taper, une pour `sudo docker compose logs -f`) ; `atelier-cicd/`
   ouvert dans un éditeur ; le navigateur zoomé à 125 % (les journaux des runs sont petits).

> **En partage d'écran** : jamais `cat .env`, jamais `docker compose config` sans `--quiet` ou
> `--images`, jamais la clé privée (`~/cle-livreur`, étape 5 : coupe le projecteur pendant que tu
> la copies). Un secret affiché une fois est un secret à changer.

---

# Partie 1 · La CI, puis la livraison (0:00 → 1:30)

# 0:00 · Accueil : ce qu'on construit, les règles (10 min) · diapos 1 à 3

**Le but** : qu'ils voient le résultat avant d'écrire la première ligne.

**Tu dis**

- Diapo 2, le schéma. Aujourd'hui, personne ne tape plus `sudo docker compose up -d --build` sur
  la VM. Un **push** déclenche la CI : la boutique démarre sur une machine neuve, chez GitHub, et on
  vérifie qu'elle répond. Un **tag** `vX.Y.Z` déclenche la livraison : les tests encore, les trois
  images sur `ghcr.io`, la release, puis la production **attend ton accord**, et GitHub met la
  version sur ta VM. Si ça casse : on relance l'ancienne version.
- C'est de la **livraison continue** (cours 8) : la machine prépare tout, l'humain dit « go ».
- Diapo 3, les règles : je fais, vous faites ; une étape = un commit et un push ; jamais un secret
  à l'écran ; perdu ? le fichier est dans mon dépôt sur GitHub.

**Ils retiennent** : un push → la CI ; un tag → la livraison ; ton accord → la production.

# 0:10 · Étape 0 : le point de départ (10 min) · diapo 4

**Le but** : tout le monde part du même endroit : le dépôt propre et à jour, la boutique en ligne,
nano réglé pour le YAML, et le modèle `.env.exemple` complet.

**Je fais** [centrale] :

```bash
cd ~/mboa-market
git status                                # nothing to commit, working tree clean
git pull                                  # à jour
sudo docker compose ps --format 'table {{.Service}}\t{{.Status}}'   # six services, healthy
curl -s https://boutique.centrale.formationdevops.xyz/api/sante      # {"etat":"ok","base":"ok","cache":"ok"}
ls .github 2> /dev/null                   # rien (un vieux ci.yml ? on le remplace à l'étape 1)
printf 'set tabsize 2\nset tabstospaces\n' >> ~/.nanorc    # nano : Tab = deux espaces (le YAML refuse les tabulations)
grep -cE '^(DOMAINE|MBOA_JETON)=' .env.exemple             # 2 attendu ; chez moi : 0
```

Chez toi, `grep` répond `0` : le modèle date de la première version du kit. **Tu dis** : c'est le
genre de trou que la CI va trouver : `compose.yaml` exige `DOMAINE` et `MBOA_JETON`, mais
quelqu'un qui clone le dépôt et suit le README ne les a pas. On le répare maintenant :

```bash
cat >> .env.exemple << 'FIN'

# Le jeton qui permet d'ajouter un produit (POST /api/produits) : la boutique est sur Internet.
MBOA_JETON=a-changer

# Le nom de la boutique sur Internet. Traefik demande son certificat HTTPS à Let's Encrypt.
DOMAINE=boutique.TON-PRENOM.formationdevops.xyz
FIN
grep -cE '^(DOMAINE|MBOA_JETON)=' .env.exemple             # 2
git commit -am "fix: le modèle .env.exemple a tous les réglages de compose.yaml"
git push
```

**Ils font** [VM] la même chose. Le bloc `cat >> .env.exemple` seulement si leur `grep` répond
moins de 2.

**Attendu** : `git status` propre, la boutique `healthy`, le `grep` à 2.

**Si ça coince**

| Ce qu'ils voient | La cause, le remède |
|---|---|
| `git pull` : *Your local changes would be overwritten* | du travail pas commité : `git status`, puis commit (ou `git restore` si c'est un essai) |
| `git push` : *Permission denied (publickey)* | la clé du dépôt (projet 2) : `ssh -T git@github.com` doit dire `Hi <compte>/mboa-market!` ; sinon `~/.ssh/config`, bloc `Host github.com` |
| la boutique ne répond pas | `sudo docker compose up -d` dans `~/mboa-market` (pour aujourd'hui seulement : après l'étape 4, c'est la livraison qui la démarre) |
| leur dépôt GitHub est **Private** | Settings → General → Danger Zone → **Change visibility** → Public (l'approbation de la production est gratuite sur un dépôt public) |

**Ils retiennent** : on part d'un dépôt propre ; le dépôt seul doit suffire à démarrer la boutique.

# 0:20 · Étape 1 : la première CI (20 min) · diapo 5

**Le but** : un premier workflow vert, et le vocabulaire : `on`, `jobs`, `runs-on`, `steps`,
`uses`, `run`, `permissions`.

**Tu dis** (en tapant le fichier, bloc par bloc)

- GitHub lit tous les fichiers `.yml` du dossier **`.github/workflows/`**. Un fichier = un workflow.
- **`on:`** : quand. Ici, à chaque pull request, et à chaque push sur `main`.
- **`permissions: {}`** en haut : par défaut, le jeton que GitHub donne au run (`GITHUB_TOKEN`) n'a
  **aucun** droit ; chaque job demande ce qu'il lui faut. Ce job : lire le code (`contents: read`).
- **`jobs:`** → `tests:` (l'identifiant) ; `name: Tests` (le nom affiché, et le nom du check qu'on
  exigera sur `main` à l'étape 6).
- **`runs-on: ubuntu-24.04`** : une machine neuve, chez GitHub, effacée à la fin du job. Ubuntu
  24.04, comme nos VM. Rien de ta VM n'y est : ni `.env`, ni images, ni volumes.
- **`steps:`** : dans l'ordre. **`uses:`** = une action toute faite : `actions/checkout` récupère le
  code. Épinglée par **SHA** (40 caractères), pas par `@v7` : un tag se déplace, un SHA jamais
  (tj-actions, cours 8). `persist-credentials: false` : le jeton ne reste pas sur le disque.
- **`run:`** = nos commandes, en bash. `|` : plusieurs lignes. La première erreur arrête l'étape,
  et le job est rouge.
- Les trois étapes : aucun `.env` ni sauvegarde dans Git ; un `.env` **de test**, avec des mots de
  passe jetables (`openssl rand`), jamais les vrais ; `docker compose config --quiet` vérifie la
  syntaxe, et que chaque `${…:?}` de `compose.yaml` a une valeur.

**Je fais** [centrale] :

```bash
mkdir -p .github/workflows
nano .github/workflows/ci.yml
```

```yaml
# La CI de Mboa Market, première version : à chaque pull request et à chaque push sur main,
# une machine neuve récupère le dépôt et le vérifie.
name: CI

on:
  pull_request:
  push:
    branches: [main]

permissions: {}                        # par défaut, le jeton du run n'a aucun droit

jobs:
  tests:
    name: Tests
    runs-on: ubuntu-24.04
    timeout-minutes: 15                # au-delà, quelque chose est bloqué : on arrête
    permissions:
      contents: read                   # ce job n'a besoin que de lire le code
    steps:
      - name: Récupérer le code
        uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          persist-credentials: false   # le jeton ne reste pas sur le disque

      - name: Aucun secret dans le dépôt
        run: |
          if git ls-files | grep -E '(^|/)\.env$|\.sql\.gz$'; then
            echo "::error::Un secret est dans Git (au-dessus) : git rm --cached, puis change les mots de passe."
            exit 1
          fi

      - name: Un .env de test, avec des mots de passe jetables
        run: |
          cp .env.exemple .env
          sed -i "s/^POSTGRES_PASSWORD=.*/POSTGRES_PASSWORD=$(openssl rand -hex 16)/" .env
          sed -i "s/^REDIS_PASSWORD=.*/REDIS_PASSWORD=$(openssl rand -hex 16)/" .env
          sed -i "s/^MBOA_JETON=.*/MBOA_JETON=$(openssl rand -hex 16)/" .env
          sed -i "s|^DOMAINE=.*|DOMAINE=localhost|" .env
          sed -i "s|^DOSSIER_SAUVEGARDES=.*|DOSSIER_SAUVEGARDES=$RUNNER_TEMP/sauvegardes|" .env

      - name: compose.yaml est valide
        run: docker compose config --quiet
```

```bash
git add .github/workflows/ci.yml
git commit -m "ci: une première CI, le dépôt vérifié à chaque push"
git push
```

**[GitHub]** → **Actions** → **CI** → le run (le titre du commit) → le job **Tests** : chaque étape
s'ouvre et montre son journal. Vert en 20 secondes. Puis l'onglet **Code** : la coche verte à côté
du dernier commit.

**Ils font** [VM] : le même fichier, le même commit, le même push.

**Attendu** : la coche verte dans **Actions**, et à côté de leur commit.

**Si ça coince**

| Ce qu'ils voient | La cause, le remède |
|---|---|
| rien dans **Actions** | le fichier n'est pas dans `.github/workflows/` (une faute : `.github/workflow/`), ou pas poussé (`git log origin/main -1`) |
| **Invalid workflow file** | l'indentation : 2 espaces par niveau, jamais de tabulation ; GitHub donne la ligne |
| *Unable to resolve action actions/checkout@…* | le SHA mal copié : copie la ligne entière depuis ton dépôt |
| *required variable MBOA_JETON is missing a value* | le modèle `.env.exemple` : l'étape 0 |
| *Un secret est dans Git* | un `.env` commité : `git rm --cached .env`, commit, push ; puis **changer** les mots de passe (le dépôt est public) |

**Ils retiennent** : un workflow = un fichier YAML ; `on` = quand ; un job = une machine neuve ; un
step = une commande ou une action.

# 0:40 · Étape 2 : la boutique démarre en CI, et notre action (25 min) · diapos 6 et 7

**Le but** : la vraie question de la CI : la boutique démarre-t-elle sur une machine neuve, à
partir du dépôt seul, et répond-elle ? Et une action à nous, pour le vérifier.

**Tu dis**

- Diapo 6. « Ça marche chez moi » ne compte pas : la CI démarre les six services, sur une machine
  qui n'a jamais vu la boutique. C'est un test **de bout en bout** (cours 8).
- `docker compose up --build --wait` : construit, démarre, et attend que les six soient `healthy`.
  La sauvegarde aussi : elle n'est `healthy` qu'après sa première sauvegarde, dans la minute.
- Diapo 7, **notre action**. On va vérifier « telle adresse répond telle chose » trois fois :
  l'API et le site en CI, puis la vraie boutique après chaque livraison. On l'écrit **une** fois :
  une **action composite**, dans `.github/actions/attendre-reponse/action.yml`.
  - `inputs:` : ses entrées (`adresse`, `contient`, `certificat`).
  - `runs: using: composite` : des steps, comme dans un job.
  - Les entrées passent par **`env:`**, jamais collées dans le script : une valeur collée devient
    du code (l'injection, cours 8).
  - `curl --fail` : un code HTTP d'erreur compte comme un échec. 30 essais, toutes les 2 secondes.
- `uses: $/.github/actions/attendre-reponse` : `$/` veut dire « ce dépôt-ci, au commit qui tourne »
  (cours 8).
- `certificat: ignorer` : en CI, Let's Encrypt ne peut pas venir vérifier `localhost` ; Traefik
  sert son certificat de test. En production, on vérifiera le vrai.
- `if: failure()` : les journaux, seulement si quelque chose a cassé. `if: always()` : on range,
  même après un échec.

**Je fais** [centrale]. D'abord l'action :

```bash
mkdir -p .github/actions/attendre-reponse
nano .github/actions/attendre-reponse/action.yml
```

```yaml
# Notre action : attendre qu'une adresse réponde, avec le texte attendu.
# Elle sert deux fois : dans la CI (la boutique de test) et après la livraison (la vraie boutique).
name: Attendre une réponse
description: "Interroge une adresse toutes les 2 secondes, une minute au plus, jusqu'à ce que la réponse contienne le texte attendu"

inputs:
  adresse:
    description: "L'adresse à interroger, par exemple https://localhost/api/sante"
    required: true
  contient:
    description: "Le texte que la réponse doit contenir"
    required: true
  certificat:
    description: "verifier (par défaut) ou ignorer (en CI, où Traefik n'a pas de vrai certificat)"
    default: verifier

runs:
  using: composite
  steps:
    - shell: bash
      env:                             # les valeurs entrent par env, jamais collées dans le script
        ADRESSE: ${{ inputs.adresse }}
        CONTIENT: ${{ inputs.contient }}
        CERTIFICAT: ${{ inputs.certificat }}
      run: |
        options=(--silent --show-error --fail --max-time 5)
        if [ "$CERTIFICAT" = ignorer ]; then options+=(--insecure); fi
        for essai in $(seq 1 30); do
          reponse=$(curl "${options[@]}" "$ADRESSE" 2>&1 | tr '\n' ' ') || true
          if grep -qF -- "$CONTIENT" <<< "$reponse"; then
            echo "✅ $ADRESSE répond : ${reponse:0:160}"
            exit 0
          fi
          echo "Essai $essai/30 : pas encore (${reponse:0:160})"
          sleep 2
        done
        echo "::error::$ADRESSE ne répond pas « $CONTIENT », même après une minute"
        exit 1
```

Puis, dans `ci.yml`, **sous** l'étape « compose.yaml est valide », les cinq dernières étapes. Le
fichier complet :

```yaml
# La CI de Mboa Market : sur une machine neuve, la boutique démarre à partir du dépôt seul,
# et on vérifie qu'elle répond. À chaque pull request et à chaque push sur main.
name: CI

on:
  pull_request:
  push:
    branches: [main]

permissions: {}                        # par défaut, le jeton du run n'a aucun droit

jobs:
  tests:
    name: Tests
    runs-on: ubuntu-24.04
    timeout-minutes: 15                # au-delà, quelque chose est bloqué : on arrête
    permissions:
      contents: read                   # ce job n'a besoin que de lire le code
    steps:
      - name: Récupérer le code
        uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          persist-credentials: false   # le jeton ne reste pas sur le disque

      - name: Aucun secret dans le dépôt
        run: |
          if git ls-files | grep -E '(^|/)\.env$|\.sql\.gz$'; then
            echo "::error::Un secret est dans Git (au-dessus) : git rm --cached, puis change les mots de passe."
            exit 1
          fi

      - name: Un .env de test, avec des mots de passe jetables
        run: |
          cp .env.exemple .env
          sed -i "s/^POSTGRES_PASSWORD=.*/POSTGRES_PASSWORD=$(openssl rand -hex 16)/" .env
          sed -i "s/^REDIS_PASSWORD=.*/REDIS_PASSWORD=$(openssl rand -hex 16)/" .env
          sed -i "s/^MBOA_JETON=.*/MBOA_JETON=$(openssl rand -hex 16)/" .env
          sed -i "s|^DOMAINE=.*|DOMAINE=localhost|" .env
          sed -i "s|^DOSSIER_SAUVEGARDES=.*|DOSSIER_SAUVEGARDES=$RUNNER_TEMP/sauvegardes|" .env

      - name: compose.yaml est valide
        run: docker compose config --quiet

      - name: Construire et démarrer les six services
        run: docker compose up --detach --build --wait --wait-timeout 240

      - name: L'API répond, à travers Traefik
        uses: $/.github/actions/attendre-reponse
        with:
          adresse: https://localhost/api/sante
          contient: '"etat":"ok"'
          certificat: ignorer          # en CI, Traefik n'a pas de vrai certificat

      - name: Le site répond
        uses: $/.github/actions/attendre-reponse
        with:
          adresse: https://localhost/
          contient: Mboa Market
          certificat: ignorer

      - name: Les journaux, si quelque chose a cassé
        if: failure()
        run: |
          docker compose ps --all
          docker compose logs --no-color --tail 50

      - name: Tout arrêter
        if: always()
        run: docker compose down --volumes
```

```bash
git add .github
git commit -m "ci: la boutique démarre en CI, et notre action vérifie qu'elle répond"
git push
```

**Pendant que ça tourne** (2 à 3 minutes) : ouvre l'étape « Construire et démarrer » en direct :
les images se construisent, puis `Waiting`, puis `Healthy` service par service. La sauvegarde est
la dernière. Puis l'étape « L'API répond » :

```text
✅ https://localhost/api/sante répond : {"etat":"ok","base":"ok","cache":"ok"}
```

**Ils font** [VM] : l'action, puis `ci.yml`, puis le push.

**Attendu** : CI verte en 2 à 3 minutes ; dans le journal, les deux ✅.

**Si ça coince**

| Ce qu'ils voient | La cause, le remède |
|---|---|
| *Can't find 'action.yml'* | le chemin : `.github/actions/attendre-reponse/action.yml`, exactement ; et `git add .github` (pas seulement `ci.yml`) |
| `Essai 30/30 : pas encore (curl: (7) Failed to connect…)` puis rouge | la boutique n'a pas démarré : l'étape « Les journaux » (en bas) dit quel service |
| *dependency failed to start: container mboa-market-db-1 is unhealthy* | voir les journaux de `db` dans le run ; souvent une variable vide dans le `.env` de test (un `sed` mal copié) |
| *Invalid workflow file* sur `uses: $/…` | le run n'accepte pas `$/` (voir « Avant l'atelier », point 3) : `uses: ./.github/actions/attendre-reponse` marche aussi ici, le code est déjà récupéré |
| une description d'`action.yml` refusée | une valeur YAML qui contient `: ` doit être entre guillemets |

**Bonus, si tu es en avance** : le badge de la CI dans le README. Chez toi, il est déjà en haut :
remplace `À-COMPLÉTER` par ton compte. Chez eux, une ligne à ajouter sous le titre :

```markdown
[![CI](https://github.com/<compte>/mboa-market/actions/workflows/ci.yml/badge.svg)](https://github.com/<compte>/mboa-market/actions/workflows/ci.yml)
```

Poussé : le badge **CI passing** s'affiche sur la page du dépôt.

**Ils retiennent** : la CI démarre la vraie boutique ; une action = un petit outil à nous, avec
des entrées, écrit une fois.

# 1:05 · Étape 3 : les images, la release, la première version (25 min) · diapos 8 à 10

**Le but** : un tag `v1.0.0` poussé, et la machine fait le reste : les tests, les trois images sur
`ghcr.io` au numéro `v1.0.0`, la release avec ses notes.

**Tu dis**

- Diapo 8, **SemVer** : `vMAJEUR.MINEUR.CORRECTIF`. Pour la boutique : `v1.0.1`, un correctif
  (rien ne change pour le client) ; `v1.1.0`, une nouveauté qui ne casse rien (un nouveau slogan) ;
  `v2.0.0`, une rupture (l'API change ses adresses : les anciens clients cassent). Le numéro dit à
  celui qui l'utilise ce que la version change pour **lui**.
- Diapo 9, le nom d'une image : `ghcr.io/donaldte/mboa-api:v1.0.0` = **où** (le registre de
  GitHub, gratuit pour un dépôt public) / **chez qui** (le compte, en minuscules) / **quoi** /
  **quelle version**. Dans `compose.yaml` : `${MBOA_VERSION:-dev}` = la version si on la donne,
  sinon `dev`. Le même `compose.yaml` sert en CI (`dev`), à la livraison et sur la VM (`v1.0.0`).
- L'API dira quelle version tourne : `MBOA_VERSION` arrive dans son environnement.
- Diapo 10, **la livraison** (`livraison.yml`) :
  - `on: push: tags: ["v[0-9]+.[0-9]+.[0-9]+"]` : seuls les tags SemVer la déclenchent ;
  - **Tests** : `uses: $/.github/workflows/ci.yml`, la **même** CI, appelée (on ajoute
    `workflow_call:` dans `ci.yml`). On ne livre que ce qui est testé ;
  - **Images** (`needs: tests`) : `packages: write`, rien que dans ce job. On se connecte à
    `ghcr.io` avec `github.token`, qui meurt à la fin du job ; on construit et on pousse les trois ;
  - **Release** (`needs: images`) : `contents: write`, rien que dans ce job ; `gh release create`
    écrit les notes à partir des commits et des PR (`--generate-notes`), et refuse un tag qui
    n'existe pas sur GitHub (`--verify-tag`) ;
  - `needs` = en série. `concurrency` : une livraison à la fois, et on n'en coupe jamais une.
- Le tag **annoté** (`git tag -a`) garde l'auteur, la date et un message. Un tag publié ne bouge
  plus jamais : une erreur ? on livre la version suivante.

**Je fais** [centrale]. 1) `compose.yaml` : les trois lignes `image:` deviennent (avec **ton**
compte, en minuscules), et `backend` reçoit `MBOA_VERSION` :

```yaml
  backend:
    build: ./backend
    image: ghcr.io/donaldte/mboa-api:${MBOA_VERSION:-dev}          # chez qui, quoi, quelle version
    environment:
      # … les lignes d'avant, puis :
      MBOA_VERSION: ${MBOA_VERSION:-dev}                              # l'API dit quelle version tourne

  frontend:
    build: ./frontend
    image: ghcr.io/donaldte/mboa-frontend:${MBOA_VERSION:-dev}

  sauvegarde:
    build: ./sauvegarde
    image: ghcr.io/donaldte/mboa-sauvegarde:${MBOA_VERSION:-dev}
```

```bash
sudo docker compose config --images                        # ghcr.io/donaldte/mboa-api:dev … (et les trois images officielles)
sudo MBOA_VERSION=v1.0.0 docker compose config --images    # …:v1.0.0 : la variable passe (après sudo, pas avant)
```

2) `backend/app.py`, la ligne `VERSION = "3.0"` devient :

```python
VERSION = os.environ.get("MBOA_VERSION", "dev")  # la version livrée : compose.yaml la donne
```

3) `ci.yml` : sous `on:`, une ligne de plus, `workflow_call:` (la livraison l'appelle) :

```yaml
on:
  pull_request:
  push:
    branches: [main]
  workflow_call:
```

4) La livraison :

```bash
nano .github/workflows/livraison.yml
```

```yaml
# La livraison de Mboa Market. Elle démarre quand un tag de version arrive sur GitHub :
#   git tag -a v1.0.0 -m "Mboa Market v1.0.0"
#   git push origin v1.0.0
# Tests (la CI) → Images (ghcr.io) → Release. (La production arrive à l'étape 5.)
name: Livraison

on:
  push:
    tags: ["v[0-9]+.[0-9]+.[0-9]+"]    # SemVer seulement : v1.2.3 ; ni v1.2, ni « essai »

permissions: {}

concurrency:
  group: livraison                     # une livraison à la fois…
  cancel-in-progress: false            # …et on n'en coupe jamais une au milieu

jobs:
  tests:
    name: Tests
    uses: $/.github/workflows/ci.yml   # la même CI que pour les pull requests
    permissions:
      contents: read

  images:
    name: Images
    needs: tests
    runs-on: ubuntu-24.04
    timeout-minutes: 20
    permissions:
      contents: read
      packages: write                  # pousser les images sur ghcr.io
    env:
      MBOA_VERSION: ${{ github.ref_name }}   # le tag (v1.2.3) devient le numéro des trois images
    steps:
      - name: Récupérer le code
        uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          persist-credentials: false

      - name: Se connecter à ghcr.io, avec le jeton du run
        env:
          JETON: ${{ github.token }}   # valable jusqu'à la fin du job, pour ce dépôt seulement
        run: echo "$JETON" | docker login ghcr.io --username "$GITHUB_ACTOR" --password-stdin

      - name: Construire et pousser les trois images
        run: |
          cp .env.exemple .env         # compose veut des valeurs ; aucune n'entre dans les images
          docker compose build backend frontend sauvegarde
          docker compose push backend frontend sauvegarde

  release:
    name: Release
    needs: images
    runs-on: ubuntu-24.04
    timeout-minutes: 5
    permissions:
      contents: write                  # créer la release
    steps:
      - name: Créer la release, avec ses notes
        env:
          GH_TOKEN: ${{ github.token }}
          GH_REPO: ${{ github.repository }}
          VERSION: ${{ github.ref_name }}
        run: |
          if gh release view "$VERSION" > /dev/null 2>&1; then
            echo "La release $VERSION existe déjà."
          else
            gh release create "$VERSION" --verify-tag --generate-notes --title "Mboa Market $VERSION"
          fi
```

5) Le commit, puis le tag :

```bash
git add compose.yaml backend/app.py .github
git commit -m "ci: la livraison : les images sur ghcr.io, puis la release"
git push                                  # la CI tourne sur main (verte en 3 minutes)
git tag -a v1.0.0 -m "Mboa Market v1.0.0 : la première version livrée par GitHub Actions"
git push origin v1.0.0                    # la livraison démarre
```

**[GitHub]** → **Actions** → **Livraison** → le run `v1.0.0` : le graphe **Tests → Images →
Release**. Pendant les 5 minutes, diapo 8 (SemVer) : fais-leur choisir le numéro de trois
changements imaginaires.

Quand c'est vert :

- **Releases** (page d'accueil du dépôt, à droite) : **Mboa Market v1.0.0**, avec ses notes.
- **Packages** (juste en dessous) : `mboa-api`, `mboa-frontend`, `mboa-sauvegarde`. Clique sur
  l'un : le tag `v1.0.0`, la commande `docker pull`, et le badge **Public**.

**Ils font** [VM] : avec **leur** compte GitHub dans les trois `image:` (en minuscules : `JeanP237`
→ `jeanp237`).

**Attendu** : Livraison verte ; la release `v1.0.0` ; trois paquets **publics**, au tag `v1.0.0`.

**Si ça coince**

| Ce qu'ils voient | La cause, le remède |
|---|---|
| le tag est poussé, mais aucune livraison | le tag ne suit pas SemVer (`v1.0`, `1.0.0`, `V1.0.0`), ou il pointe un commit sans `livraison.yml` (tag posé avant le commit) : supprime-le **tant que rien n'est publié** (`git tag -d v1.0.0 && git push origin :v1.0.0`), puis refais-le sur le bon commit |
| *repository name must be lowercase* | une majuscule dans `image:` (le compte) |
| *denied: permission_denied: write_package* | `packages: write` manque dans le job Images, ou le nom d'image a un autre compte que le leur |
| *HTTP 403: Resource not accessible by integration* (Release) | `contents: write` manque dans le job Release |
| les paquets sont **Private** | chaque paquet → **Package settings** → Danger Zone → **Change visibility** → Public (sinon, la VM ne pourra pas les tirer, étape 4) |
| *required variable … is missing* (Images) | le modèle `.env.exemple` (étape 0) : `cp .env.exemple .env` doit suffire à compose |

**Ils retiennent** : un tag `vX.Y.Z` = une livraison ; le même numéro partout : le tag, la release,
les images, et bientôt l'API.

# 1:30 · Pause (60 min)

Pendant la pause, ouvre `Actions` de chacun (leurs dépôts sont publics) : qui a sa `v1.0.0` ?
Ceux qui n'y sont pas reprennent l'étape 3 en début de partie 2, pendant que tu introduis la VM.

---

# Partie 2 · Jusqu'à la VM (2:30 → 4:00)

# 2:30 · Étape 4 : la VM prête à recevoir : le livreur (35 min) · diapos 11 et 12

**Le but** : sur la VM, tout ce qu'il faut pour que GitHub y livre une version, et rien de plus.
On le prouve à la main : la `v1.0.0` de `ghcr.io` tourne en production, par la clé du livreur.

**Tu dis**

- Diapo 11. GitHub est une machine dans un centre de données. Pour entrer sur ta VM, il passera par
  SSH, comme toi. Mais **pas avec ta clé**, pas avec ton compte : un compte à lui, **`livreur`**,
  et une clé qui ne sait faire **qu'une chose**. Trois verrous, l'un derrière l'autre :
  1. **`authorized_keys`** : devant la clé, `restrict,command="…"`. Quoi qu'on demande, sshd lance
     cette commande, et rien d'autre : pas de terminal, pas de tunnel. Ce qu'on a demandé arrive
     dans `$SSH_ORIGINAL_COMMAND`.
  2. **`sudoers`** : `livreur` peut lancer `mboa-deployer` en root, sans mot de passe, et seulement
     avec un argument de la forme `vX.Y.Z`.
  3. **le script** revérifie la version, et ne fait que livrer.
  Comme au projet 1 (le défi P1-10). Et pas le groupe `docker` : le groupe docker, c'est root
  (TP 7).
- Diapo 12, **deux dossiers** : `~/mboa-market`, ton dossier de travail (tu y codes, tu commits) ;
  `/srv/mboa-market`, la production : un clone de GitHub, au tag livré, à root, que **personne ne
  modifie à la main**. Son `.env`, c'est celui de ta boutique d'aujourd'hui : la base a été créée
  avec ce mot de passe-là.
- Le script (`deploiement/mboa-deployer`), quatre temps : le code du tag depuis GitHub ; le numéro
  dans `.env` (`MBOA_VERSION`) ; les trois images de ce numéro depuis `ghcr.io` ; `up --wait` :
  seuls les services qui changent redémarrent, et on attend qu'ils soient `healthy`. Les données
  restent : mêmes volumes, même projet (`name: mboa-market`).
- Le script et sa règle sont **dans le dépôt** : relus en PR, et testés par la CI (`shellcheck`,
  `visudo -c`) avant d'arriver sur une VM.
- À partir de maintenant, on ne démarre plus la boutique à la main : un `sudo docker compose up`
  dans `~/mboa-market` la remplacerait par des images `:dev`. Pour essayer un changement : une
  branche, une PR, et la CI.

**Je fais** [centrale]. 1) Les deux fichiers du dépôt :

```bash
mkdir -p deploiement
nano deploiement/mboa-deployer
```

```bash
#!/usr/bin/env bash
# mboa-deployer : met une version de Mboa Market en production, sur cette VM.
#
#   sudo mboa-deployer v1.2.0
#
# GitHub Actions le lance par ssh, sous le compte livreur. Trois verrous :
#   1. authorized_keys : la clé de livreur ne lance que ce script, rien d'autre ;
#   2. sudoers : livreur ne le lance en root qu'avec une version vX.Y.Z ;
#   3. ce script : il revérifie la version, et ne fait que livrer.
# Posé sur la VM par : sudo install -m 755 deploiement/mboa-deployer /usr/local/sbin/mboa-deployer
set -euo pipefail

PRODUCTION=/srv/mboa-market # le dossier de la production : personne n'y modifie rien à la main
version=${1:-}

erreur() {
	echo "mboa-deployer : $*" >&2
	exit 1
}

[[ "$version" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || erreur "il faut une version, comme v1.2.0 (reçu : « $version »)"
[ "$(id -u)" -eq 0 ] || erreur "lance-le avec sudo"
[ -f "$PRODUCTION/.env" ] || erreur "il manque $PRODUCTION/.env (le dossier de la production, étape 4)"
cd "$PRODUCTION"

echo "1. Le code de $version, depuis GitHub"
git fetch --quiet --tags origin
git rev-parse --quiet --verify "refs/tags/$version" > /dev/null || erreur "le tag $version n'existe pas sur GitHub"
git -c advice.detachedHead=false checkout --quiet --force "refs/tags/$version"

echo "2. Le numéro de version, dans .env"
sed -i '/^MBOA_VERSION=/d' .env
echo "MBOA_VERSION=$version" >> .env

echo "3. Les trois images $version, depuis ghcr.io"
docker compose pull --quiet backend frontend sauvegarde

echo "4. Les services qui changent redémarrent (les autres ne bougent pas)"
docker compose up --detach --no-build --remove-orphans --wait --wait-timeout 180

echo "Fait : $version est en production."
docker compose ps --format 'table {{.Service}}\t{{.Image}}\t{{.Status}}'
```

```bash
nano deploiement/sudoers
```

```text
# La règle sudo du livreur. Sur la VM, vérifiée puis posée :
#   sudo visudo -cf deploiement/sudoers && sudo install -m 440 deploiement/sudoers /etc/sudoers.d/mboa-deployer
# livreur lance mboa-deployer en root, sans mot de passe, avec une version vX.Y.Z, et rien d'autre.
livreur ALL=(root) NOPASSWD: /usr/local/sbin/mboa-deployer ^v[0-9]+[.][0-9]+[.][0-9]+$
```

Dans `ci.yml`, une étape de plus, **avant** « Un .env de test » :

```yaml
      - name: Le script et la règle sudo de la VM
        run: |
          shellcheck deploiement/mboa-deployer
          visudo -cf deploiement/sudoers
```

```bash
chmod +x deploiement/mboa-deployer
git add deploiement .github/workflows/ci.yml
git commit -m "ci: le livreur : le script de déploiement et sa règle sudo"
git push                                  # la CI vérifie le script et la règle
```

2) Pendant que la CI tourne, sur la VM : le compte, la règle, le script, le dossier de production.

```bash
sudo useradd --create-home --shell /bin/bash livreur
sudo passwd -S livreur                    # livreur L … : verrouillé, sans mot de passe ; on n'entre que par clé
sudo visudo -cf deploiement/sudoers && sudo install -m 440 deploiement/sudoers /etc/sudoers.d/mboa-deployer
# deploiement/sudoers: parsed OK
sudo -l -U livreur                        # la règle, telle que sudo la comprend
# User livreur may run the following commands on centrale:
#     (root) NOPASSWD: /usr/local/sbin/mboa-deployer ^v[0-9]+[.][0-9]+[.][0-9]+$
sudo install -m 755 deploiement/mboa-deployer /usr/local/sbin/mboa-deployer
sudo git clone https://github.com/donaldte/mboa-market.git /srv/mboa-market
sudo install -m 600 .env /srv/mboa-market/.env      # le .env d'aujourd'hui : mêmes mots de passe, même base
```

**Tu dis** : `visudo -cf` **avant** `install` : une règle sudo cassée, et plus personne ne peut
utiliser sudo sur la machine. Le `&&` ne pose le fichier que s'il est juste.

3) La clé du livreur : une paire neuve, rien que pour lui.

```bash
ssh-keygen -t ed25519 -N "" -C "github-actions@mboa-market" -f ~/cle-livreur
sudo install -d -m 700 -o livreur -g livreur /home/livreur/.ssh
bride='restrict,command="sudo -n /usr/local/sbin/mboa-deployer \"$SSH_ORIGINAL_COMMAND\""'
echo "$bride $(cat ~/cle-livreur.pub)" | sudo install -m 600 -o livreur -g livreur /dev/stdin /home/livreur/.ssh/authorized_keys
sudo cat /home/livreur/.ssh/authorized_keys        # une ligne : la bride, puis la clé PUBLIQUE
```

**Tu dis** : les guillemets **simples** autour de `bride` : `$SSH_ORIGINAL_COMMAND` doit arriver tel
quel dans le fichier ; c'est sshd qui le remplacera, à chaque connexion.

4) **La preuve** : toi, avec la clé du livreur, comme le fera GitHub :

```bash
ssh -i ~/cle-livreur -o IdentitiesOnly=yes livreur@localhost v1.0.0
# The authenticity of host 'localhost (127.0.0.1)' can't be established.
# ED25519 key fingerprint is SHA256:…   ← la même que : ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub ; puis yes
# 1. Le code de v1.0.0, depuis GitHub
# 2. Le numéro de version, dans .env
# 3. Les trois images v1.0.0, depuis ghcr.io
#  Image ghcr.io/donaldte/mboa-api:v1.0.0 Pulled          (et les deux autres)
# 4. Les services qui changent redémarrent (les autres ne bougent pas)
#  Container mboa-market-redis-1 Running                   (Redis et Traefik ne bougent pas)
#  Container mboa-market-db-1 Recreate                     (cette fois seulement : son init.sql vient de /srv)
#  Container mboa-market-backend-1 Recreate …   puis, service par service : Healthy
# Fait : v1.0.0 est en production.
# SERVICE      IMAGE                                     STATUS
# backend      ghcr.io/donaldte/mboa-api:v1.0.0          Up 5 seconds (healthy)
# db           postgres:18-alpine                        Up 11 seconds (healthy)
# frontend     ghcr.io/donaldte/mboa-frontend:v1.0.0     Up 11 seconds (healthy)
# redis        redis:8.10-alpine                         Up 35 seconds (healthy)
# sauvegarde   ghcr.io/donaldte/mboa-sauvegarde:v1.0.0   Up 5 seconds (healthy)
# traefik      traefik:v3.7                              Up 36 seconds (healthy)
curl -s https://boutique.centrale.formationdevops.xyz/api/          # {"service":"mboa-api","version":"v1.0.0",…}
```

Ouvre la boutique dans le navigateur : les produits sont toujours là. La production tourne
maintenant sur les images de `ghcr.io`, au numéro `v1.0.0`.

5) **Ce que la clé refuse** :

```bash
ssh -i ~/cle-livreur -o IdentitiesOnly=yes livreur@localhost id                 # une autre commande
# sudo: a password is required
ssh -i ~/cle-livreur -o IdentitiesOnly=yes livreur@localhost 'v1.0.0; id'       # une version, et une commande derrière
# sudo: a password is required
ssh -i ~/cle-livreur -o IdentitiesOnly=yes livreur@localhost                    # un terminal
# PTY allocation request failed on channel 0
# sudo: a password is required
# Connection to localhost closed.
```

**Tu dis** : trois refus, et la production n'a pas bougé. Si la clé fuit un jour, le voleur peut…
remettre en production une version qui existe déjà sur GitHub. C'est tout.

6) Note, pour l'étape 5 (ce n'est pas secret, ça peut s'afficher) :

```bash
echo "$(hostname -s).formationdevops.xyz"                     # → la variable SERVEUR
echo "$(hostname -s).formationdevops.xyz $(cut -d' ' -f1-2 /etc/ssh/ssh_host_ed25519_key.pub)"   # → la variable HOTE_CONNU
```

**Ils font** [VM] : tout, avec **leur** compte dans l'adresse du `git clone`.

**Attendu** : la `v1.0.0` déployée par la clé du livreur (`"version":"v1.0.0"`), leurs produits
toujours là, et les trois refus.

**Si ça coince**

| Ce qu'ils voient | La cause, le remède |
|---|---|
| `visudo` : *syntax error* | une faute dans `deploiement/sudoers` : rien n'est posé (c'est le rôle du `&&`) ; corrige le fichier |
| *Permission denied (publickey)* | `authorized_keys` : propriétaire et droits (`sudo ls -la /home/livreur/.ssh` : `livreur`, 700 et 600), ou pas la bonne clé (`-i ~/cle-livreur`) |
| *sudo: a password is required* sur `v1.0.0` | la règle n'est pas posée (`sudo -l -U livreur`), ou le script n'est pas à `/usr/local/sbin/mboa-deployer` |
| *mboa-deployer : il manque /srv/mboa-market/.env* | l'`install` du `.env` |
| *unauthorized* ou *denied* au point 3 | les paquets sont privés : étape 3, « Change visibility » |
| *le tag v1.0.0 n'existe pas sur GitHub* | le tag n'a pas été poussé (`git push origin v1.0.0`), ou `/srv` clone un autre dépôt (`sudo git -C /srv/mboa-market remote -v`) |
| *port is already allocated* | un autre service tient 80 ou 443 : `sudo ss -ltnp '( sport = :80 or sport = :443 )'` |
| `id` **répond** `uid=…(livreur)` | la bride manque devant la clé : refais le point 3 |

**Ils retiennent** : GitHub entrera chez moi avec une clé qui ne sait faire qu'une chose ; la
production a son dossier, que personne ne touche.

# 3:05 · Étape 5 : la production, par GitHub (20 min) · diapos 13 et 14

**Le but** : le job **Production** dans la livraison. Un tag `v1.0.1`, ton approbation, et GitHub
met la version sur ta VM, puis vérifie depuis Internet que c'est bien elle qui répond.

**Tu dis**

- Diapo 13, l'**environnement** `production` (Settings → Environments) :
  - **Required reviewers** : le job attend ton accord. **Deployment branches and tags** : seuls
    les tags `v*` peuvent y livrer ;
  - un **secret** : `CLE_DEPLOIEMENT`, la clé privée du livreur. C'est la seule chose qui ouvre la
    VM. GitHub ne la montre plus jamais, même à toi, et la remplace par `***` dans les journaux ;
    elle ne sort que dans un job de cet environnement, après ton accord ;
  - deux **variables**, pas secrètes : `SERVEUR` (où livrer), `HOTE_CONNU` (l'empreinte de la VM).
- Pourquoi `HOTE_CONNU` : SSH vérifie aussi **le serveur** (`known_hosts`, cours 3). Sans elle,
  ssh demanderait « yes/no ? » (et personne ne répond dans un job), ou, avec
  `StrictHostKeyChecking=no`, il croirait n'importe quelle machine qui se fait passer pour ta VM, et
  lui donnerait la clé.
- Diapo 14, le job : `permissions: {}` (aucun droit sur GitHub : il n'a que la clé) ; la clé écrite
  sur le disque du runner en 600 ; `ssh -o BatchMode=yes livreur@… v1.0.1` ; puis **notre action**,
  sur la vraie adresse, avec le vrai certificat : `"version":"v1.0.1"` doit répondre.

**Je fais** [GitHub] :

1. **Settings → Environments → New environment** → `production` → **Configure environment**.
2. **Required reviewers** : coche, ajoute `donaldte`. Laisse **Prevent self-review** décoché (tu
   es seul à approuver).
3. **Deployment branches and tags** → **Selected branches and tags** → **Add deployment branch or
   tag rule** → **Ref type : Tag** → `v*` → **Add rule**. Puis **Save protection rules**.
4. **Environment secrets → Add environment secret** : nom `CLE_DEPLOIEMENT`. **Coupe le
   projecteur**, puis [centrale] `cat ~/cle-livreur`, copie **tout**, de `-----BEGIN OPENSSH
   PRIVATE KEY-----` à `-----END OPENSSH PRIVATE KEY-----` compris, colle, **Add secret**. Rallume.
5. **Environment variables → Add environment variable** : `SERVEUR` =
   `centrale.formationdevops.xyz` ; puis `HOTE_CONNU` = la ligne de l'étape 4, point 6.

**Je fais** [centrale] : le job **Production**, à la fin de `livraison.yml` :

```yaml
  production:
    name: Production
    needs: release
    runs-on: ubuntu-24.04
    timeout-minutes: 15
    environment:
      name: production                 # ton approbation d'abord ; ses secrets ne sortent qu'ici
      url: https://boutique.${{ vars.SERVEUR }}
    permissions: {}                    # aucun droit sur GitHub : ce job n'a que la clé du livreur
    steps:
      - name: La clé du livreur, et l'empreinte de la VM
        env:
          CLE: ${{ secrets.CLE_DEPLOIEMENT }}
          HOTE_CONNU: ${{ vars.HOTE_CONNU }}
          SERVEUR: ${{ vars.SERVEUR }}
        run: |
          if [ -z "$CLE" ] || [ -z "$HOTE_CONNU" ] || [ -z "$SERVEUR" ]; then
            echo "::error::Dans l'environnement production, il manque le secret CLE_DEPLOIEMENT, ou les variables SERVEUR et HOTE_CONNU."
            exit 1
          fi
          install -d -m 700 ~/.ssh
          printf '%s\n' "$CLE" | tr -d '\r' > ~/.ssh/livreur
          chmod 600 ~/.ssh/livreur
          printf '%s\n' "$HOTE_CONNU" > ~/.ssh/known_hosts

      - name: Livrer la version sur la VM
        env:
          SERVEUR: ${{ vars.SERVEUR }}
          VERSION: ${{ github.ref_name }}
        run: ssh -i ~/.ssh/livreur -o IdentitiesOnly=yes -o BatchMode=yes "livreur@$SERVEUR" "$VERSION"

      - name: La nouvelle version répond, sur Internet
        uses: $/.github/actions/attendre-reponse
        with:
          adresse: https://boutique.${{ vars.SERVEUR }}/api/
          contient: '"version":"${{ github.ref_name }}"'
```

```bash
git commit -am "ci: la livraison va jusqu'à la production"
git push
git tag -a v1.0.1 -m "Mboa Market v1.0.1 : la même boutique, livrée jusqu'à la VM"
git push origin v1.0.1
```

**Tu dis** : `v1.0.1` : un correctif. Pour le client, rien ne change ; c'est la livraison qui
change.

**[GitHub]** → **Actions** → **Livraison** `v1.0.1` : Tests → Images → Release, puis
**Production** en jaune : *Waiting for review*. **Review deployments** → coche `production` →
**Approve and deploy**. Le journal de **Livrer la version sur la VM** montre les quatre temps de
`mboa-deployer`, sur centrale, puis :

```text
✅ https://boutique.centrale.formationdevops.xyz/api/ répond : {"service":"mboa-api","version":"v1.0.1",…}
```

La page du run affiche le lien de la production ; **Code** → à droite, **Deployments** :
`production`, actif.

Quand tout est vert, la clé privée n'a plus rien à faire sur la VM :

```bash
shred -u ~/cle-livreur                    # elle n'existe plus que dans GitHub ; la publique reste
```

**Ils font** : l'environnement, le secret, les deux variables (leurs valeurs à eux), le job, le
tag `v1.0.1`, leur approbation.

**Attendu** : Production verte ; `curl -s https://boutique.<prénom>.formationdevops.xyz/api/`
dit `"version":"v1.0.1"`.

**Si ça coince**

| Ce qu'ils voient | La cause, le remède |
|---|---|
| Production ne s'arrête pas pour l'approbation | **Required reviewers** pas coché, ou pas enregistré (**Save protection rules**) |
| *Tag "v1.0.1" is not allowed to deploy to production* | la règle de tag `v*` manque (point 3) |
| *::error::Dans l'environnement production, il manque…* | un nom mal écrit (`CLE_DEPLOIEMENT`, `SERVEUR`, `HOTE_CONNU`, en majuscules), ou rangé ailleurs que dans l'environnement `production` |
| *Host key verification failed* | `HOTE_CONNU` : il faut `nom ssh-ed25519 AAAA…`, avec le même nom que `SERVEUR` |
| *Load key "…/livreur": invalid format* | la clé collée sans sa première ou sa dernière ligne : recolle-la en entier |
| *Permission denied (publickey)* | une autre clé que celle de l'étape 4 (par exemple `cle-livreur.pub`, la publique) |
| *Connection timed out* | le port 22 fermé depuis Internet (`sudo ufw status`), ou la VM éteinte |
| `Essai 30/30 : pas encore (… "version":"v1.0.0" …)` | la livraison n'a pas changé l'API : `MBOA_VERSION` dans l'`environment:` de `backend` (étape 3) |

**Ils retiennent** : la production a son environnement : mon accord, ses secrets, et rien que les
tags ; GitHub vérifie qui est la VM avant de lui parler.

# 3:25 · Étape 6 : la boucle complète, et le retour arrière (20 min) · diapos 15 et 16

**Le but** : une nouveauté qui fait tout le chemin : une branche, une PR, la CI, la fusion, un tag,
ton accord, en ligne. Puis on revient en arrière, en une relance.

**Tu dis**

- Diapo 15. Maintenant, `main` se protège (cours 7) : plus de push direct ; tout passe par une PR,
  et la PR ne se fusionne que si le check **Tests** est vert.
- Diapo 16, le **retour arrière** : la `v1.0.1` existe toujours (son tag, ses images). Revenir en
  arrière, c'est **relancer** son job Production : GitHub remet `v1.0.1`. Les données ne reculent
  pas (la base reste) : une version doit savoir lire les données de la suivante.

**Je fais** [GitHub] : **Settings → Rules → Rulesets → New ruleset → New branch ruleset** :
nom `main protégée`, **Enforcement status : Active**, **Target branches → Add target → Include
default branch**. Les règles : **Restrict deletions** et **Block force pushes** (déjà cochées),
**Require a pull request before merging** (Required approvals : 0, tu es seul), **Require status
checks to pass → Add checks** → `Tests`. **Create**.

**Je fais** [centrale] :

```bash
git switch -c slogan
nano frontend/site/index.html             # la ligne class="slogan" : « … en ligne · livré par GitHub Actions »
git commit -am "feat: un nouveau slogan, livré par la CD"
git push -u origin slogan
```

**[GitHub]** → **Compare & pull request** → **Create pull request** : le check **Tests** tourne
(3 minutes) ; **Merge** reste gris tant qu'il n'est pas vert. Vert → **Squash and merge** →
**Delete branch**.

```bash
git switch main
git pull                                  # le commit fusionné
git tag -a v1.1.0 -m "Mboa Market v1.1.0 : un nouveau slogan"
git push origin v1.1.0
```

**Tu dis** : `v1.1.0` : une nouveauté qui ne casse rien. Approuve, et sur les téléphones, le
nouveau slogan.

**Le retour arrière** [GitHub] : **Actions → Livraison** → le run `v1.0.1` → à gauche, dans la
liste des jobs, la flèche ronde ⟳ à côté de **Production** → **Re-run jobs** → approuve. Une minute
après : l'ancien slogan, et `/api/` dit `v1.0.1`. Puis relance de même la Production de `v1.1.0` :
on revient à la dernière.

**Ils font** : la règle, la branche, la PR, la fusion, `v1.1.0`, le retour à `v1.0.1`, et le retour
à `v1.1.0`.

**Attendu** : le slogan change trois fois, sans que personne ne touche la VM.

**Si ça coince**

| Ce qu'ils voient | La cause, le remède |
|---|---|
| `git push` refusé : *GH013: Repository rule violations* | c'est la règle qui marche : on passe par une branche et une PR |
| la PR attend *Expected — Waiting for status to be reported* | le check ajouté n'a pas exactement le nom du job : `Tests` |
| *At least 1 approving review is required* | Required approvals à 0 (tu ne peux pas approuver ta propre PR) |
| `v1.1.0` livre l'ancien slogan | le tag a été posé avant `git pull` : il pointe l'ancien `main`. Ne le déplace pas : `git pull`, puis `v1.1.1` |
| pas d'icône ⟳ sur un job | le run a plus de 30 jours (ici, impossible), ou tu n'es pas sur la page du run |

**Ils retiennent** : une nouveauté passe par une PR ; une version se livre, et se relivre ; revenir
en arrière, c'est relancer une ancienne livraison.

# 3:45 · Étape 7 : la sécurité, verrou par verrou ; Dependabot (10 min) · diapo 17

**Le but** : qu'ils sachent montrer, dans leurs propres fichiers, où est chaque verrou.

**Tu dis** (diapo 17, en pointant chaque ligne dans leurs fichiers) :

| Où | Le verrou | Contre quoi |
|---|---|---|
| tous les workflows | `permissions: {}`, puis le minimum par job | un job piraté ne peut que ce qu'il a reçu |
| `actions/checkout@3d3c42e…` | une seule action venue d'ailleurs, épinglée par SHA | une action dont on déplace le tag (tj-actions, trivy-action) |
| `persist-credentials: false` | le jeton ne reste pas sur le disque | un script qui le lirait plus tard |
| notre action | les entrées passent par `env:` | l'injection |
| la CI | des mots de passe de test, jetables ; aucun `.env` dans Git | un vrai secret dans un dépôt public |
| Images, Release | `github.token` : ce dépôt seul, mort à la fin du job | un jeton volé qui servirait longtemps |
| l'environnement `production` | ton accord ; les tags `v*` seulement ; le secret ne sort qu'ici | une livraison que personne n'a voulue |
| `HOTE_CONNU` | la VM est vérifiée avant qu'on lui donne la clé | une machine qui se fait passer pour la tienne |
| `authorized_keys` | `restrict,command=` | la clé qui ouvrirait un terminal ou un tunnel |
| `sudoers` | un script, un argument `vX.Y.Z` | le livreur qui deviendrait root |
| `mboa-deployer` | revérifie la version ; ne prend que des tags de GitHub | une commande glissée dans la version |
| la CI | `shellcheck`, `visudo -c` | une règle sudo cassée posée sur la VM |

**Je fais** [centrale], par une PR (puisque `main` est protégée) :

```bash
git switch -c dependabot
nano .github/dependabot.yml
```

```yaml
# Dependabot ouvre une pull request quand une de nos actions a une nouvelle version.
# Elle passe par la CI, comme les nôtres ; on la lit, puis on la fusionne.
version: 2
updates:
  - package-ecosystem: github-actions
    directory: /
    schedule:
      interval: weekly
    cooldown:
      default-days: 7                  # une version de moins d'une semaine attend : une version piégée est souvent repérée avant
    commit-message:
      prefix: ci
```

```bash
git add .github/dependabot.yml
git commit -m "ci: Dependabot surveille nos actions"
git push -u origin dependabot
```

PR, CI verte, fusion. **Tu dis** : Dependabot ouvrira une PR quand `actions/checkout` aura une
nouvelle version, avec le nouveau SHA ; elle passera par la CI, comme les nôtres. Le `cooldown` :
une version de moins de 7 jours attend (une version piégée est souvent repérée avant).

**Pour aller plus loin** (à dire, pas à faire) : **Settings → General → Releases → Enable release
immutability** : une release publiée ne peut plus changer, et son tag non plus.

**Ils retiennent** : chaque étape a son verrou ; le plus important est le plus simple : chacun n'a
que les droits dont il a besoin.

# 3:55 · À retenir, la suite (5 min) · diapo 18

**Tu dis**

- Un push → la CI. Un tag → la livraison. Ton accord → la production. Une relance → le retour
  arrière.
- Le même numéro partout : le tag, la release, les images, l'API.
- La clé de la production ne sait faire qu'une chose.

**Les exercices de la semaine** (diapo 18) :

1. Une faute dans la page : corrige-la par une PR, et livre `v1.1.1`.
2. Le pied de page affiche la version (`app.js` lit `api/`) : `v1.2.0`.
3. La CI essaie aussi d'ajouter un produit (le `POST`, avec le jeton du `.env` de test).
4. Une règle de tags (Rulesets → New tag ruleset) : toi seul peux créer un `v*`.

---

## Si tu n'as que 2 heures

| Heure | Durée | Ce qu'on fait |
|---|---|---|
| 0:00 | 5 min | Accueil (diapo 2 seulement) |
| 0:05 | 5 min | Étape 0 |
| 0:10 | 25 min | Étapes 1 et 2 d'un coup : `ci.yml` complet et l'action, un seul push |
| 0:35 | 25 min | Étape 3 |
| 1:00 | 30 min | Étape 4 (sans le point 5 : montre un seul refus) |
| 1:30 | 20 min | Étape 5 |
| 1:50 | 10 min | Le slogan poussé sur `main` (sans PR), `v1.1.0`, puis le retour à `v1.0.1` (relancer sa Production) ; à retenir |

Sautés : la règle de `main` et la PR (étape 6), Dependabot (étape 7, à dire). Ils les font en
exercice.

## Si ça casse

| Ce que tu vois | La cause | Le remède |
|---|---|---|
| **Invalid workflow file** sur `uses: $/…` | le runner ou le dépôt n'accepte pas encore `$/` | `uses: ./…` partout ; dans le job Production, une étape `actions/checkout` d'abord, et `contents: read` |
| la CI reste à *Waiting* pour la sauvegarde | normal jusqu'à une minute : elle attend sa première sauvegarde | au-delà de 4 minutes, le journal de `sauvegarde` (étape « Les journaux ») |
| *Error response from daemon: … unauthorized* (VM) | les paquets privés | Package settings → Change visibility → Public, pour les trois |
| Production : *Connection timed out* pour tout le monde | le port 22 des VM fermé depuis Internet | la répétition le vérifie pour centrale (« Les VM, vues de GitHub ») ; sur une VM : `sudo ufw allow 22/tcp` |
| Production : *Connection refused* ou *banned* après des essais ratés | fail2ban (projet 1) a banni une adresse de GitHub | relance le job : chaque job a une autre adresse |
| `mboa-deployer` : *would clobber existing tag* | un tag a été déplacé sur GitHub | c'est voulu : on ne livre pas un tag qui a bougé. Nouvelle version |
| la boutique de la VM redevient `:dev` | quelqu'un a lancé `sudo docker compose up -d --build` dans `~/mboa-market` | relance la dernière Production ; et désormais, on ne démarre plus la boutique à la main |
| un élève a perdu `~/cle-livreur` avant l'étape 5 | | il refait l'étape 4, point 3 (une nouvelle paire remplace l'ancienne dans `authorized_keys`) |

## Les questions qu'ils vont poser

- **« Pourquoi pas déployer à chaque push sur main ? »** C'est possible (le déploiement continu,
  cours 8). On a choisi la livraison continue : la machine prépare tout, l'humain choisit le
  numéro et le moment.
- **« Pourquoi pas une action toute faite pour SSH ? »** Elle tournerait avec notre clé de
  production. `ssh` est déjà sur le runner : une ligne, et aucun code d'inconnu.
- **« Pourquoi construire les images deux fois (Tests, puis Images) ? »** Pour la simplicité. Plus
  loin : construire une fois, tester ces images-là, et les pousser telles quelles.
- **« Et `latest` ? »** Jamais en production : on ne sait pas quelle version c'est, et on ne peut
  pas revenir en arrière.
- **« Et si GitHub est piraté ? »** La clé ne fait que livrer une version qui existe sur GitHub.
  C'est pour ça qu'on l'a bridée : on suppose qu'elle peut fuir.
- **« Le retour arrière remet-il la base comme avant ? »** Non : les données restent. Pour revenir
  aussi sur les données, c'est la restauration du projet 2 (`restaurer.sh`).

## Après l'atelier

- Ouvre l'onglet **Actions** de chacun (dépôts publics) : la Livraison `v1.1.0` verte, avec sa
  Production ; et `curl -s https://boutique.<prénom>.formationdevops.xyz/api/` pour chacun.
- Ceux qui n'ont pas fini : le support, étape par étape, et ton dépôt pour les fichiers.
