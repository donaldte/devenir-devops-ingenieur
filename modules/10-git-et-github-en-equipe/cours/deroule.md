# Cours 7 · Git en équipe : branches, rebase, pull requests et versions · le déroulé du formateur

> 🎬 **Le déroulé de la séance**, tel que le formateur l'a suivi pendant le cours enregistré : ce qu'il dit,
> ce qu'il tape, et ce qui s'affiche. Pendant la formation, `centrale` était la machine du formateur, et
> chaque élève avait `prénom.formationdevops.xyz` ; chez toi, c'est **ta** machine de labo et **ton** domaine.
> Les commandes `bash tp.sh …` du formateur deviennent `sudo ./labo.sh …` ([DEMARRER.md](../../../DEMARRER.md)).

**Mercredi 25 novembre 2026 · minuit à Douala (18 h à Montréal) · 2 heures sans pause · 31 diapos**

À la fin du cours, chaque élève :

1. sait ce que sont un commit, une branche, `HEAD` et `origin/main`, et lit `git log --graph` ;
2. fusionne, résout un conflit, rebase **sa** branche sur `main`, nettoie son historique avant une PR,
   et répare une erreur (`revert`, `reset`, `reflog`) ;
3. connaît les quatre stratégies de branches (GitHub Flow, Git Flow, trunk-based, branches de
   release ou d'environnement) et sait laquelle choisir ;
4. utilise SSH avec GitHub : clé personnelle ou clé de déploiement, agent, `~/.ssh/config` pour deux
   comptes, signature des commits ;
5. sait organiser une équipe sur GitHub : organisation, équipes, rôles (Read à Admin), protection
   de `main`, CODEOWNERS ; qui approuve une PR, qui la fusionne ;
6. a ouvert, fait relire et fusionné une vraie PR dans l'organisation de la classe, et sait poser
   une version (`v1.0.0`, tag annoté, release).

**Comment lire ce déroulé.** Chaque bloc a la même forme : **Le but**, **Tu dis** (avec tes mots),
**Tu montres** (les commandes ; après `#`, ce qui s'affiche ou ton commentaire), **Ils retiennent**.

**Où taper** : **[centrale]** = ton terminal sur centrale (`ssh labo-centrale`) ; **[Git Bash]** = ton
ordinateur ; **[GitHub]** = ton navigateur, sur github.com.

## Le plan

| Heure | Durée | Bloc | Diapos |
|---|---|---|---|
| 0:00 | 5 min | Le problème : cinq personnes, un dépôt | 1–3 |
| 0:05 | 10 min | Le modèle de Git, les branches au quotidien | 4–5 |
| 0:15 | 15 min | Fusionner, les conflits | 6–7 |
| 0:30 | 20 min | Rebase, nettoyer, réparer | 8–11 |
| 0:50 | 20 min | Les stratégies de branches, nommer et écrire | 12–18 |
| 1:10 | 15 min | SSH avec les dépôts | 19–21 |
| 1:25 | 25 min | GitHub en équipe : organisation, rôles, qui approuve, la PR (**l'atelier**) | 22–27, 29 |
| 1:50 | 5 min | Les versions | 28 |
| 1:55 | 5 min | Le TP 9, la nouvelle commande, à retenir | 30–31 |

## Avant le cours (30 minutes, la veille de préférence)

1. **L'organisation de la classe** [GitHub] (10 minutes) : ton avatar → **Your organizations** →
   **New organization** → **Free**. Un nom libre, par exemple `mboa-market-equipe` (ci-dessous :
   `<org>`). Puis :
   - **Teams → New team** : `developpeurs`, `relecteurs`, `mainteneurs` (visibles) ;
   - **People → Invite member** : chaque élève, par son compte GitHub (celui du projet 2), dans
     l'équipe `developpeurs` ; choisis **trois** relecteurs, mets-les aussi dans `relecteurs` ;
     toi dans `mainteneurs` ;
   - **Settings → Member privileges → Base permissions : Read**.
2. **Le dépôt de l'atelier** : **New repository** dans `<org>` : `equipe`, **Public**, avec un README.
   Puis, directement sur GitHub (**Add file → Create new file**) :
   - `EQUIPE.md` :
     ```text
     # L'équipe Mboa Market

     ## Les membres
     ```
   - `.github/CODEOWNERS` : une ligne, `* @<org>/relecteurs`.
3. **Les droits** : le dépôt → **Settings → Collaborators and teams → Add teams** :
   `developpeurs` en **Write**, `relecteurs` en **Write**, `mainteneurs` en **Maintain**.
   Puis **Settings → General → Pull Requests** : ne garde que **Allow squash merging**, et coche
   **Automatically delete head branches**.
4. **Protéger `main`** : **Settings → Branches → Add branch protection rule**, motif `main` :
   **Require a pull request before merging** (1 approbation), **Dismiss stale pull request
   approvals**, **Require review from Code Owners**, **Require conversation resolution before
   merging**. Laisse **Allow force pushes** et **Allow deletions** décochés. Save. (Tu montreras
   cette page en direct à la diapo 25 : garde-la ouverte.)
5. **Le kit** : dézippe `cours-07-kit.zip` à côté de `tp.sh`. Il ajoute `tp/tp09/`, la nouvelle
   commande `tp/labo-reinitialiser` et `corriges/cours07.md`, et remplace `tp.sh` et les
   installateurs des TP 7, 8 et du projet 2 (leur remise à zéro retire aussi ce que le TP a créé dans
   Docker). Puis, dans Git Bash :
   ```bash
   bash tp.sh installer tp09                 # « TP 9 installé : 7 tickets … »
   bash tp.sh notes tp09                     # tout le monde à 0/7
   for tp in tp04 tp05 tp06 tp07 tp08 projet1 projet2; do bash tp.sh installer "$tp"; done
   ```
   La boucle réinstalle les TP déjà faits **sans toucher au travail des élèves** : elle pose sur
   chaque VM la commande `labo-reinitialiser` et une copie de chaque TP, pour qu'ils puissent le
   remettre à zéro eux-mêmes. Fais de même pour `tp01` à `tp03` si leurs dossiers sont dans ton kit.
6. **Sur centrale**, un dépôt d'essai pour les démos :
   ```bash
   git config --global init.defaultBranch main
   mkdir ~/demo-git && cd ~/demo-git && git init
   printf 'Savon de Marseille;450\nRiz parfumé 5 kg;4500\nHuile de palme 1 L;1600\n' > catalogue.csv
   git add catalogue.csv && git commit -m "feat: le catalogue"
   ```
7. **Le message aux élèves, la veille** : accepter l'invitation à l'organisation (e-mail de GitHub,
   ou github.com/orgs/`<org>`/invitation) ; venir avec Git Bash qui marche, et leur compte GitHub.

> **En partage d'écran** : jamais une clé privée (`~/.ssh/id_ed25519` sans `.pub`), jamais un jeton
> GitHub. On ne montre que les `.pub`.

---

# 0:00 · Le problème : cinq personnes, un dépôt (5 min) · diapos 1 à 3

**Le but** : qu'ils sentent le besoin avant de voir les outils.

**Tu dis**

- Jusqu'ici, chacun avait **son** dépôt (projet 1, projet 2). En entreprise, on est cinq, dix,
  cinquante sur le même. Diapo 3 : les quatre douleurs. Demande qui a déjà perdu du travail à cause
  d'un autre.
- La règle de la soirée : **`main` est toujours livrable, et on n'y entre que par une pull request
  relue.** Tout le reste sert à ça.

**Ils retiennent** : `main` est toujours livrable.

# 0:05 · Le modèle de Git, les branches au quotidien (10 min) · diapos 4 et 5

**Le but** : le dessin qui servira toute la soirée : des ronds, des flèches, des étiquettes.

**Tu dis** (diapo 4) : un commit est un instantané de tout le projet, avec son parent. Une branche
est une **étiquette** posée sur un commit, qui avance à chaque commit : la créer ne copie rien.
`HEAD`, c'est là où tu es. `origin/main`, ce que GitHub avait au dernier `fetch` : il ne bouge pas
tout seul.

**Tu montres** [centrale] (diapo 5) :

```bash
cd ~/demo-git
git config --global alias.lg "log --oneline --graph --all"
git switch -c feature/promo-noel
sed -i 's/Riz parfumé 5 kg;4500/Riz parfumé 5 kg;3900/' catalogue.csv
git add -p                       # y : ce morceau part dans le commit
git commit -m "feat: promo de Noël sur le riz"
git lg                           # deux étiquettes : main et feature/promo-noel
git switch main
```

**Ils retiennent** : une branche = une étiquette ; `git switch -c` ; `git lg`.

# 0:15 · Fusionner, les conflits (15 min) · diapos 6 et 7

**Le but** : les deux sortes de fusion, et un conflit résolu calmement.

**Tu dis** (diapo 6) : si `main` n'a pas bougé, la fusion est une **avance rapide** : l'étiquette
avance. Si les deux ont avancé, Git fait un **commit de fusion** à deux parents.
`--ff-only` refuse le second cas.

**Tu montres** [centrale] : un conflit, exprès.

```bash
sed -i 's/Riz parfumé 5 kg;4500/Riz parfumé 5 kg;4200/' catalogue.csv    # sur main : un autre prix
git commit -am "fix: prix du riz"
git merge feature/promo-noel
# CONFLICT (content): Merge conflict in catalogue.csv
git status                       # both modified: catalogue.csv
cat catalogue.csv                # les trois marqueurs <<<<<<< ======= >>>>>>>
nano catalogue.csv               # garde 3900 (la promo), enlève les marqueurs
git diff --check                 # rien : plus aucun marqueur
git add catalogue.csv && git commit --no-edit
git lg                           # le commit de fusion, à deux parents
```

**Tu dis** (diapo 7) : un conflit n'est pas une erreur : Git ne sait pas qui a raison. Parfois la
bonne réponse garde les deux changements (deux lignes ajoutées au même endroit). On les **prévient**
avec des branches courtes et en récupérant `main` souvent. `git merge --abort` annule tout.

**Ils retiennent** : `status`, éditer, `add`, `commit` ; jamais de marqueurs dans un commit.

# 0:30 · Rebase, nettoyer, réparer (20 min) · diapos 8 à 11

**Le but** : rattraper `main` sans commit de fusion, et savoir revenir en arrière.

**Tu dis** (diapo 8) : le rebase **rejoue** tes commits par-dessus le `main` d'aujourd'hui. Les
commits rejoués sont **nouveaux** (D', E'), d'où `git push --force-with-lease` : pousser en force
seulement si personne n'a poussé sur ta branche entre-temps. Jamais `--force` tout court.

**Tu montres** [centrale] :

```bash
git switch -c feature/livraison main~1           # une branche partie d'un vieux main
echo "Livraison;0" >> catalogue.csv && git commit -am "feat: livraison gratuite"
git lg                                           # elle part d'avant la fusion
git rebase main                                  # rejouée par-dessus main
git lg                                           # une ligne droite
```

**Tu dis** (diapo 9) : merge raconte l'histoire vraie ; rebase raconte une histoire lisible. **La
règle d'or : on ne rebase jamais ce que d'autres ont déjà récupéré.** `main` ne se réécrit pas. Sur
sa branche, avant la PR, c'est permis et même conseillé. `git config --global pull.rebase true` :
`git pull` rebase au lieu de fusionner.

**Tu dis** (diapo 10) : `git rebase -i` range la branche avant la relecture : `squash`, `fixup`,
`reword`, `drop`. Dans Git Bash, l'éditeur est souvent vim : `git config --global core.editor nano`.

**Tu montres** (diapo 11), le reflog, l'effet garanti :

```bash
git switch main
git branch -D feature/livraison     # « supprimée », avec son commit
git reflog | head -n 5              # … commit: feat: livraison gratuite
git branch feature/livraison HEAD@{1}   # ou l'identifiant lu dans le reflog
git lg                              # revenue
```

Puis : sur `main` (partagé), on **annule** un commit avec `git revert <id>` (un nouveau commit qui
le défait) ; `reset` ne sert que pour ce qui n'est pas encore poussé.

**Ils retiennent** : rebase sur **sa** branche ; `--force-with-lease` ; partagé : `revert` ; perdu :
`reflog`.

# 0:50 · Les stratégies de branches, nommer et écrire (20 min) · diapos 12 à 18

**Le but** : connaître les quatre stratégies, et savoir choisir.

**Tu dis**, une diapo chacune, toujours avec « quand ? » :

- **GitHub Flow** (diapo 13) : `main` toujours livrable, une branche courte par sujet, une PR, on
  livre depuis `main`. Pour un site ou une API livrés souvent. **Notre choix pour les projets.**
- **Git Flow** (diapo 14) : `main` (ce qui est sorti), `develop` (ce qui sortira), `feature/`,
  `release/`, `hotfix/`. Pour des logiciels livrés par versions datées, plusieurs en parallèle
  (appli mobile, logiciel installé). Lourd pour le web.
- **Trunk-based** (diapo 15) : tout le monde sur `main`, des branches de quelques heures, le travail
  pas fini caché derrière un interrupteur (feature flag). Il faut de très bons tests et une CI.
- **Release et environnements** (diapo 16) : `release/1.x` ne reçoit que des correctifs
  (`git cherry-pick`), ou `main → staging → production`. Quand le métier l'exige, pas avant.

**Diapo 17** : pose la question à la salle. La boutique Mboa Market, une équipe de cinq ? GitHub
Flow. Une appli publiée chaque mois sur le Play Store ? Git Flow, ou des branches de release.

**Diapo 18** : des noms de branches lisibles (`feature/`, `fix/`, `hotfix/`, `release/`) et des
messages **Conventional Commits** : `feat:` (version mineure), `fix:` (correctif), `feat!:` ou
`BREAKING CHANGE` (version majeure). Le corps du message dit **pourquoi**.

**Ils retiennent** : dans le doute, GitHub Flow ; `feat:` / `fix:` / `feat!:`.

# 1:10 · SSH avec les dépôts (15 min) · diapos 19 à 21

**Le but** : la bonne clé au bon endroit, et SSH qui marche du premier coup pour l'atelier.

**Tu dis** (diapo 19) : trois sortes de clés. La **clé personnelle** (ton compte : tous tes dépôts,
ceux de tes organisations) reste sur **ton** ordinateur, avec une phrase de passe. La **clé de
déploiement** (un seul dépôt) va sur un serveur : c'est celle du projet 2. La CI utilise une
**GitHub App** ou un jeton court. HTTPS demande un jeton, jamais le mot de passe GitHub.

**Tu montres** [Git Bash], et ils le font en même temps (diapo 20) :

```bash
ls ~/.ssh/id_ed25519.pub || ssh-keygen -t ed25519 -C "prenom@mon-ordinateur"   # une phrase de passe
eval "$(ssh-agent -s)" && ssh-add ~/.ssh/id_ed25519
cat ~/.ssh/id_ed25519.pub        # → GitHub, Settings → SSH and GPG keys → New SSH key
ssh -T git@github.com            # compare l'empreinte (diapo 20), puis yes
# Hi <compte>! You've successfully authenticated, but GitHub does not provide shell access.
```

**Tu dis** : deux comptes GitHub (perso et travail) ? Un alias par compte dans `~/.ssh/config`, avec
`IdentitiesOnly yes`, et on clone avec l'alias. Diapo 21 : la même clé peut **signer** les commits
(« Verified » sur GitHub) ; on l'ajoute une deuxième fois, en « Signing Key ». Optionnel ce soir.

**Ils retiennent** : clé personnelle sur ton ordinateur, clé de déploiement sur un serveur ; on
compare l'empreinte.

# 1:25 · GitHub en équipe : l'organisation, les rôles, la PR · l'atelier (25 min) · diapos 22 à 27, et 29

**Le but** : ils voient une vraie organisation réglée, et y font une vraie PR, relue et fusionnée.

**Tu dis** (diapos 22 et 23) : les dépôts appartiennent à l'**organisation**, pas à un employé.
Deux propriétaires au moins. Des **équipes** ; on donne un rôle sur un dépôt à une équipe :
Read, Triage, Write, Maintain, Admin. Le moindre privilège : Read d'abord.

**Tu montres** [GitHub] : ton organisation, **Teams**, puis le dépôt `equipe` → **Settings →
Collaborators and teams** : `developpeurs` en Write, `relecteurs` en Write, `mainteneurs` en
Maintain.

**Tu dis** (diapo 24), le cœur de leur question :

- **Qui approuve ?** Personne n'approuve sa propre PR, et seules comptent les approbations de
  personnes qui ont Write ou plus. Avec **CODEOWNERS** et « Require review from Code Owners », il
  faut l'approbation de l'**équipe propriétaire** des fichiers : ici, `@<org>/relecteurs`.
- **Qui fusionne ?** Une fois les règles de `main` satisfaites, quiconque a Write : en général,
  l'**auteur**. Pour que seule une équipe fusionne : « Restrict who can push to matching branches »
  → `@<org>/mainteneurs` (fusionner une PR, c'est pousser sur `main`).

**Tu montres** (diapo 25) la page de protection de `main` que tu as préparée, ligne par ligne, et
`.github/CODEOWNERS`. Dis-le : sur une organisation gratuite, ces protections ne marchent que sur
les dépôts **publics** (privés : GitHub Team).

**L'atelier** (diapo 29), ils le font [Git Bash] :

```bash
git clone git@github.com:<org>/equipe.git && cd equipe
git switch -c ajout/<prénom>
echo "- <Prénom> · <ville> · <ce que tu veux faire en DevOps>" >> EQUIPE.md
git commit -am "docs: <prénom> rejoint l'équipe"
git push origin main               # refusé : main est protégé. C'est voulu.
git push -u origin ajout/<prénom>
```

Puis [GitHub] : **Compare & pull request**, une description, **Create pull request**. Les trois
relecteurs ouvrent **Files changed**, commentent une ligne, **Review changes → Approve**.

- Le premier fusionne (**Squash and merge**). Les suivants voient **This branch has conflicts** :
  tout le monde a ajouté sa ligne au même endroit. Montre-le sur l'écran d'un élève :
  ```bash
  git fetch && git rebase origin/main     # conflit dans EQUIPE.md : on garde les deux lignes
  git add EQUIPE.md && git rebase --continue
  git push --force-with-lease
  ```
  L'approbation saute (« Dismiss stale approvals ») : nouvelle relecture, puis fusion.
- Diapos 26 et 27, pendant que les PR avancent : la PR de bout en bout, et les trois boutons de
  fusion (on n'a gardé que **Squash** : un commit par PR dans `main`).

**Ils retiennent** : des équipes et des rôles ; `main` protégé ; CODEOWNERS dit qui approuve.

# 1:50 · Les versions (5 min) · diapo 28

**Tu dis** : SemVer, MAJEUR.MINEUR.CORRECTIF : `fix` → 1.4.3, `feat` → 1.5.0, `feat!` → 2.0.0. Un
tag annoté (`-a`) a un auteur, une date, un message ; les tags ne partent pas avec `git push`.

**Tu montres** [Git Bash], quand les PR sont fusionnées :

```bash
git switch main && git pull
git tag -a v1.0.0 -m "L'équipe Mboa Market 1.0.0"
git push origin v1.0.0
```

Puis [GitHub] : **Releases → Draft a new release** → tag `v1.0.0` → **Generate release notes** :
la liste des PR fusionnées, avec leurs auteurs. **Publish release.**

**Ils retiennent** : `v1.5.0` ; `git tag -a` ; `git push origin <tag>`.

# 1:55 · Le TP 9, la nouvelle commande, à retenir (5 min) · diapos 30 et 31

**Tu dis**

- Le TP 9 se fait sur la VM : `~/tp09` a un « GitHub » local (`origine.git`) et un collègue qui a
  déjà poussé. Sept tickets : réglages, branche, rebase avec conflit, rebase -i, fusion et version,
  revert, reflog. `sudo labo-verifier tp09` ; les étapes : `less /srv/mboamarket/tickets/tp09.md`.
- **La commande qu'ils ont demandée** : `sudo labo-reinitialiser` liste les TP qu'ils peuvent
  remettre à zéro ; `sudo labo-reinitialiser tp08` remet le TP 8 à zéro. Elle demande de taper le
  nom du TP pour confirmer. Leur dossier de travail est **mis de côté** (renommé), pas effacé ; ce
  que le TP avait posé sur la machine est retiré (comptes, services, conteneurs, volumes), et le
  score repart de zéro. Docker lui-même et les certificats restent : les autres TP en ont besoin.

**Ils retiennent** (diapo 31) : les trois colonnes, et `sudo labo-verifier tp09`.

---

## Si ça casse

| Ce qui arrive | Quoi faire |
|---|---|
| `Permission denied (publickey)` au clone | la clé n'est pas dans GitHub (Settings → SSH and GPG keys), ou l'agent ne l'a pas : `ssh-add ~/.ssh/id_ed25519` ; `ssh -vT git@github.com` dit quelle clé est essayée |
| `ERROR: Repository not found.` | l'invitation à l'organisation n'est pas acceptée (github.com/orgs/`<org>`/invitation), ou le nom de l'organisation est mal écrit |
| `remote: error: GH006: Protected branch update failed` | c'est le push sur `main`, refusé : voulu. Pousser sa branche, ouvrir une PR |
| `GH007: Your push would publish a private email address` | `git config --global user.email "<noreply>"`, puis `git commit --amend --reset-author --no-edit`, et repousser |
| Le bouton Merge reste gris : « Review required » | il manque l'approbation d'un relecteur (CODEOWNERS) ; l'auteur ne peut pas s'approuver |
| « Changes approved » mais toujours bloqué | une conversation non résolue (« Resolve conversation »), ou un nouveau commit a fait sauter l'approbation |
| `! [rejected] … (fetch first)` sur sa branche | quelqu'un a poussé sur la même branche : `git pull --rebase`, puis `git push` |
| `! [rejected] … (stale info)` avec `--force-with-lease` | la branche a bougé sur GitHub depuis ton dernier fetch : `git fetch`, regarde avec `git lg`, puis rebase |
| Le rebase s'ouvre dans vim | `:q!` pour sortir sans rien changer ; `git config --global core.editor nano` |
| `CONFLICT` et plus rien ne marche | `git rebase --abort` (ou `git merge --abort`) : retour à l'état d'avant |

## Si on te pose la question

- **« Merge ou rebase, lequel est le meilleur ? »** Aucun : ils racontent l'histoire différemment.
  Rebase pour garder **sa** branche à jour et lisible ; merge (ou squash) pour intégrer dans `main`.
  La seule faute : réécrire ce qui est partagé.
- **« Pourquoi pas pousser directement sur main, on est entre nous ? »** Parce que la relecture
  attrape les erreurs (et les secrets) avant la production, et que `main` reste toujours livrable.
  Même seul, une PR laisse une trace de chaque changement.
- **« Et GitLab, Bitbucket ? »** Les mêmes idées : groupes au lieu d'organisations, merge requests
  au lieu de pull requests, « protected branches » et « approval rules ». Ce qu'on a appris se
  transpose.
- **« Combien de relecteurs ? »** Un, c'est le minimum utile ; deux pour le code sensible
  (CODEOWNERS par dossier : `/db/` exige l'équipe ops). Plus, et les PR attendent des jours.
- **« Les tags, on peut les déplacer ? »** Techniquement oui, en pratique jamais : une version
  publiée ne change plus. On fait v1.0.1.

## Le plan de secours si tu es en retard

- **Les stratégies** : GitHub Flow et Git Flow en détail, trunk-based et release en une phrase
  chacune ; garde la diapo 17 (laquelle choisir).
- **SSH** : si des élèves n'ont pas leur clé, ils font l'atelier en HTTPS avec GitHub Desktop ou le
  navigateur (« Edit » sur GitHub crée la branche et la PR) : l'essentiel est la relecture.
- **L'atelier** : si le temps manque, les PR restent ouvertes ; les relecteurs approuvent dans la
  semaine, et tu poses v1.0.0 au cours suivant.
- Garde dans tous les cas **la diapo 24** (qui approuve, qui fusionne) : c'est leur question.
