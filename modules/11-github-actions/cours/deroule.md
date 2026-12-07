# Cours 8 · GitHub Actions : intégration et livraison continues · le déroulé du formateur

> 🎬 **Le déroulé de la séance**, tel que le formateur l'a suivi pendant le cours enregistré : ce qu'il dit,
> ce qu'il tape, et ce qui s'affiche. Pendant la formation, `centrale` était la machine du formateur, et
> chaque élève avait `prénom.formationdevops.xyz` ; chez toi, c'est **ta** machine de labo et **ton** domaine.
> Les commandes `bash tp.sh …` du formateur deviennent `sudo ./labo.sh …` ([DEMARRER.md](../../../DEMARRER.md)).

**Samedi 28 novembre 2026 · 2 heures sans pause · 33 diapos · 8 démos sur le dépôt mboa-ci-demo**

À la fin du cours, chaque élève :

1. sait ce que sont l'intégration continue, la livraison continue et le déploiement continu, et
   les différences entre les trois ;
2. lit et écrit un workflow : événement, jobs, steps, runner, contextes, sorties, secrets ;
3. utilise des actions toutes faites et sait les choisir et les épingler (SHA, Dependabot) ;
4. organise des jobs en série, en parallèle, en matrice, et fait passer une valeur ou un fichier
   d'un job à l'autre ;
5. connaît les types de tests (statique, unitaire, intégration, bout en bout) et où les lancer, et
   protège `main` par un check obligatoire ;
6. écrit une action composite et un workflow réutilisable ;
7. programme une tâche (le ménage des branches à minuit) ;
8. comprend SemVer, et une livraison qui calcule la version, pose le tag, publie la release et
   l'image, et attend une approbation pour la production ;
9. connaît les bonnes pratiques de sécurité : permissions, secrets, injection, `pull_request_target`,
   épinglage, Dependabot, zizmor, CodeQL.

**Comment lire ce déroulé.** Chaque bloc a la même forme : **Le but**, **Tu dis** (avec tes mots),
**Tu montres** (les clics et les commandes), **Ils retiennent**. Les démos s'appellent D1 à D8.

**Où taper** : **[GitHub]** = ton navigateur, sur ton dépôt `github.com/<toi>/mboa-ci-demo` ;
**[terminal]** = ta machine ou centrale.

## Le plan

| Heure | Durée | Bloc | Diapos | Démo |
|---|---|---|---|---|
| 0:00 | 10 min | Le problème, le vocabulaire | 1–4 | |
| 0:10 | 15 min | Le modèle : événement, workflow, job, step ; contextes ; déclencheurs | 5–8 | D1 Bonjour |
| 0:25 | 10 min | Les actions toutes faites, leurs versions | 9–10 | D2 la PR s'ouvre |
| 0:35 | 15 min | En série, en parallèle, matrice, sorties, artefacts, cache, concurrence | 11–14 | D3 le graphe rouge |
| 0:50 | 15 min | Les tests ; les checks obligatoires | 15–18 | D4 la règle, le correctif |
| 1:05 | 10 min | Nos propres actions | 19–21 | D5 le titre de PR |
| 1:15 | 10 min | Les tâches programmées, le ménage de minuit | 22–23 | D6 le ménage |
| 1:25 | 20 min | SemVer, la livraison, l'image, la production | 24–28 | D7 la v1.1.0 |
| 1:45 | 10 min | La sécurité | 29–31 | D8 l'injection |
| 1:55 | 5 min | À retenir, demain | 32–33 | |

**Le rythme des démos.** Un run prend de 30 secondes (Bonjour) à 5 minutes (la livraison complète).
Lance la démo **au début** de son bloc, puis présente les diapos pendant que ça tourne, et reviens au
run quand il a fini. Garde deux onglets ouverts : les diapos, et le dépôt sur GitHub.

## Avant le cours (40 minutes, à faire aujourd'hui)

Le zip `cours-08-demo.zip` contient le dépôt, le script qui le prépare, et un `LISEZMOI.md` qui
répète ces étapes.

1. **[GitHub]** **New repository** → `mboa-ci-demo`, **Public**, sans README, sans .gitignore, sans
   licence. Public : les minutes d'Actions, l'approbation d'un environnement, les règles de branche
   et CodeQL y sont gratuits.

2. **[terminal]** avec ta clé SSH sur GitHub (cours 7) :

   ```bash
   unzip cours-08-demo.zip
   bash cours-08-demo/preparer.sh git@github.com:<toi>/mboa-ci-demo.git
   ```

   Il crée `~/mboa-ci-demo`, une histoire de six commits datés, quatre branches pour les démos, et
   pousse le tout. Il refuse un dossier qui existe ou un dépôt GitHub qui n'est pas vide.

   | Branche | Pour quelle démo |
   |---|---|
   | `demo/livraison-gratuite` | D2 à D7 : la fonctionnalité du cours, avec un bug (`>` au lieu de `>=`) |
   | `demo/deja-dans-main` | D6 : déjà dans `main`, le ménage la supprime |
   | `demo/vieille-idee` | D6 : jamais fusionnée, rien depuis le 10 octobre : le ménage la signale |
   | `demo/faille` | D8 : un check du titre « simplifié »… et vulnérable à l'injection |

3. **[GitHub]** **Actions** : **Livraison** et **Sécurité** démarrent. Compte 5 minutes. Attendu :

   - **Livraison** vert : CI (Qualité, Unitaires × 3, Intégration, Bout en bout, CI ok), Version,
     Image, Production. Le job Version affiche `version=v1.0.0` et `nouvelle=true`.
   - **Releases** : `v1.0.0`. **Packages** (page d'accueil du dépôt, à droite) : `mboa-ci-demo`.
   - **Settings → Environments** : `production` existe (la première livraison l'a créé).
   - **Sécurité** vert : CodeQL (python), CodeQL (actions), Nos workflows (zizmor).

   Un run affiche **Invalid workflow file** sur une ligne `uses: $/…` ? Lance
   `bash cours-08-demo/secours.sh` : il repasse à la forme `uses: ./…` et pousse (voir « Si ça casse »).

4. **[GitHub]** Les réglages :

   | Où (Settings) | Quoi |
   |---|---|
   | General → Pull Requests | **Allow squash merging** seulement, **Default commit message : Pull request title**. Décoche *Allow merge commits* et *Allow rebase merging*. Laisse **Automatically delete head branches** décoché (sinon D6 n'a rien à montrer). |
   | Environments → production | **Required reviewers** : toi. Laisse **Prevent self-review** décoché (tu es seul). **Deployment branches and tags** : *Selected branches and tags* → `main`. **Environment secrets** → **Add environment secret** : `JETON_DEPLOIEMENT`, valeur `essai-du-cours-8`. |
   | Advanced Security (ou Code security) | **Dependabot alerts**, **Dependabot security updates**, **Secret Protection**, **Push protection** : activés. **Code scanning → CodeQL** : surtout **pas** « Default setup » (notre workflow Sécurité est la configuration avancée ; les deux ensemble font échouer CodeQL). |
   | Actions → General | **Workflow permissions** : laisse le défaut, *Read repository contents and packages permissions*. |

   **Ne crée pas encore la règle qui protège `main`** : c'est la démo D4, en direct.

5. **[GitHub]** La répétition (5 minutes) :

   - **Actions → Bonjour → Run workflow** : vert, résumé « Bonjour la promo 👋 ».
   - **Actions → Nettoyage des branches → Run workflow**, simulation cochée : le résumé propose de
     supprimer `demo/deja-dans-main` et signale `demo/vieille-idee`. **Ne lance pas la version
     réelle** : c'est D6.
   - **Actions → Livraison** → le run de l'étape 3 → **Re-run all jobs** : Version (`nouvelle=false` :
     pas de nouveau tag), Image, puis **Production attend** : **Review deployments** → coche
     *production* → **Approve and deploy**. Le résumé affiche « Le secret JETON_DEPLOIEMENT est bien
     là ». Tu viens de vérifier l'approbation et le secret.

6. **Avant d'entrer en classe**, ouvre dans le navigateur : l'onglet **Actions**, l'onglet
   **Pull requests**, et `ci.yml` dans le code (pour le montrer en grand). Zoom du navigateur à 125 % :
   les journaux des runs sont petits.

7. **Le message aux élèves**, à envoyer avant le cours :

   > Ce soir : GitHub Actions. Ouvrez github.com/<toi>/mboa-ci-demo dans votre navigateur : on
   > s'en sert pendant tout le cours. Demain, on fait le CI/CD de votre mboa-market : vérifiez
   > que votre dépôt du projet 2 est sur GitHub et que `ssh -T git@github.com` répond.

---

## 0:00 · Le problème, le vocabulaire (diapos 1 à 4, 10 min)

**Le but.** Qu'ils sentent le besoin avant de voir l'outil, et qu'ils distinguent les trois « continu ».

**Tu dis.** Au cours 7, on a appris à travailler à plusieurs. Mais qui vérifie que la PR d'Awa ne
casse pas celle de Paul ? Aujourd'hui, une machine : à chaque push, une machine neuve installe,
teste, et dit oui ou non, en quelques minutes. Et quand tout est vert, la même machine prépare la
version, et attend qu'un humain dise « go ».

**Tu montres.** Diapo 4 : les trois accolades. La CI s'arrête aux tests ; la livraison continue va
jusqu'au paquet prêt ; le déploiement continu n'a plus d'humain.

**Ils retiennent.** CI = « main marche-t-il encore ? » à chaque push. Livraison continue = « on
peut livrer à tout moment, en un clic ». Ce soir : la livraison continue, avec approbation.

## 0:10 · Le modèle (diapos 5 à 8, 15 min) · D1

**Le but.** Le vocabulaire (workflow, job, step, runner, action) et la règle « un job = une machine ».

**Tu montres. D1 : Bonjour.**

1. **[GitHub]** **Actions → Bonjour → Run workflow** → prénom : `la promo` → **Run workflow**.
2. Pendant qu'il tourne (30 s), diapo 6 : lis `bonjour.yml` avec eux.
3. Ouvre le run :
   - deux jobs, **Saluer** puis **Ensuite** (le second attend le premier : `needs`) ;
   - dans Saluer, « Où suis-je ? » : Ubuntu, 4 processeurs, 16 Go ; `ls -A` **vide** : pas de code
     sans `actions/checkout` ; après le checkout, `ls -A` montre le dépôt ;
   - dans Ensuite : l'heure écrite par Saluer, lue par `needs.saluer.outputs.heure`, et `ls -A` à
     nouveau **vide** : une autre machine ;
   - en bas de la page du run, le **résumé** « Bonjour la promo 👋 ».

**Tu dis (diapo 7).** `${{ … }}` est remplacé par GitHub **avant** que bash lise le script. Retenez
la règle jaune, on y revient à la sécurité : une valeur tapée par un inconnu passe par `env`.

**Ils retiennent.** Un job = une machine neuve. Les steps d'un job partagent la machine ; deux jobs
ne partagent rien.

## 0:25 · Les actions toutes faites (diapos 9 et 10, 10 min) · D2

**Le but.** `uses:` et `with:`, choisir une action, et l'épingler.

**Tu montres. D2 : la PR s'ouvre.**

1. **[GitHub]** **Pull requests → New pull request** → base `main` ← compare
   `demo/livraison-gratuite` → **Create pull request**.
2. **Change le titre** proposé en `Livraison gratuite` (sans type, exprès : c'est pour D5) →
   **Create pull request**.
3. Les checks démarrent : **CI** (7 jobs), **Titre de PR** (rouge tout de suite), **Sécurité**
   (CodeQL, zizmor, Dépendances de la PR).
4. Ouvre un job **Unitaires** pendant qu'il tourne : l'étape « Installer Python » vient de
   `actions/setup-python`, appelée par notre action `preparer-python`. Cherche « cache » dans le
   journal : la première fois « Cache restored » ou « not found » selon les runs déjà faits.
5. Diapo 10 : ouvre `ci.yml` et montre une ligne `uses: actions/checkout@3d3c42e…  # v7.0.1`.

**Tu dis.** Une action, c'est le code d'un inconnu qui tourne avec ton jeton. On la choisit
(éditeur, entretien), on la lit, on la fige par son SHA. Dependabot proposera les mises à jour,
SHA et commentaire.

**Ils retiennent.** `@main` jamais, `@v7` pratique mais mobile, `@<SHA> # v7.0.1` en production.

## 0:35 · En série, en parallèle (diapos 11 à 14, 15 min) · D3

**Le but.** Le graphe d'un workflow : parallèle par défaut, `needs`, matrice, fail-fast, et faire
passer des choses d'un job à l'autre.

**Tu montres. D3 : le graphe rouge.** Sur la PR → **Checks** (ou **Actions** → le run CI de la PR).

- Qualité et Intégration sont **verts**. Les trois **Unitaires** : au moins un **rouge** (le test du
  20 000 FCFA), les autres rouges aussi ou **annulés** (fail-fast).
- **Bout en bout** est **sauté** (skipped) : un de ses `needs` a échoué. On n'a pas construit
  l'image pour rien.
- **CI ok** est **rouge** : il a tourné quand même (`if: ${{ !cancelled() }}`) pour le dire.
- Et pourtant : **le bouton Merge de la PR est encore cliquable**. Note-le, on règle ça en D4.

Diapo 13 : dans le **Summary** d'un run vert (celui de la v1.0.0, dans Livraison), en bas,
l'artefact **couverture**.

**Ils retiennent.** En parallèle ce qui est indépendant ; `needs` pour ce qui coûte cher ; une
sortie pour une valeur, un artefact pour un fichier, le cache pour aller vite.

## 0:50 · Les tests, les checks obligatoires (diapos 15 à 18, 15 min) · D4

**Le but.** Les quatre types de tests, le petit test qui vise la limite, et `main` protégé par un
check obligatoire.

**Tu montres. D4 : la règle, puis le correctif.**

1. Diapo 16 : sur la PR, ouvre le job Unitaires rouge, la ligne
   `FAILED tests/unit/test_prix.py::test_les_frais_de_livraison[20000-0]` et `assert 1500 == 0`.
2. Diapo 18, **la règle**. **[GitHub]** **Settings → Rules → Rulesets → New ruleset → New branch
   ruleset** :
   - Ruleset name : `main protégé` ; Enforcement status : **Active** ; Bypass list : vide ;
   - Target branches : **Add target → Include default branch** ;
   - coche **Restrict deletions**, **Require a pull request before merging** (Required approvals :
     **0** ici, tu es seul ; « en équipe : 1, comme au cours 7 »),
     **Require status checks to pass** → **Add checks** → tape `CI ok`, puis `Titre de PR`,
     **Block force pushes** → **Create**.
3. Retourne sur la PR : le bouton de fusion est **bloqué** (« Required statuses must pass »).
4. **Le correctif, en direct** : **Files changed** → sur `boutique/prix.py`, **⋯ → Edit file** →
   ligne `return 0 if total > GRATUITE_DES else LIVRAISON`, remplace `>` par `>=` → **Commit
   changes** → *Commit directly to the demo/livraison-gratuite branch* → message
   `fix: gratuite dès 20 000 pile` → **Commit changes**.
5. La CI repart. Pendant ce temps : diapo 17 (services et Compose). Après 2 à 3 minutes : tout
   **vert**, sauf **Titre de PR**, toujours rouge. C'est D5.

**Tu dis.** Un test rouge ne sert à rien si on peut fusionner quand même. Et pourquoi exiger
« CI ok » plutôt que les six jobs ? Parce que les noms des jobs d'une matrice changent avec la
matrice : un seul nom stable, qui vérifie tous les autres.

**Ils retiennent.** Statique, unitaire, intégration, bout en bout : du plus rapide au plus lent.
Un check obligatoire sur `main`. Un test sauté n'est pas un test vert.

## 1:05 · Nos propres actions (diapos 19 à 21, 10 min) · D5

**Le but.** L'action composite, le workflow réutilisable, `$/`.

**Tu montres.**

- Diapo 19 : `.github/actions/preparer-python/action.yml` dans le code, et ses quatre appels
  (`uses: $/.github/actions/preparer-python`) dans `ci.yml` (deux autres dans `nuit.yml` et `securite.yml`).
- Diapo 20 : `livraison.yml`, son premier job : `uses: $/.github/workflows/ci.yml`. Dans le run de
  la v1.0.0, les jobs de la CI apparaissent sous « CI / … ».
- **D5 : le titre.** Sur la PR, **Edit** (à côté du titre) → `feat: livraison gratuite dès 20 000 FCFA`
  → **Save**. Le check **Titre de PR** repart tout seul (`types: [… edited …]`) et passe au **vert**.
  La PR est entièrement verte, le bouton **Squash and merge** est disponible. **Ne fusionne pas
  encore** : c'est D7.

**Tu dis.** La squash merge fait un seul commit sur `main`, avec le titre de la PR comme message.
La livraison lit ce message pour calculer la version. Un titre faux, une version fausse : on le
refuse avant.

**Ils retiennent.** Composite = des steps réutilisés ; workflow réutilisable = des jobs réutilisés.
`$/` : ce dépôt, au commit qui tourne, sans checkout.

## 1:15 · Les tâches programmées (diapos 22 et 23, 10 min) · D6

**Le but.** `schedule` (cron, UTC, fuseau, retards), `workflow_dispatch`, et une tâche qui supprime
sans danger.

**Tu montres. D6 : le ménage.**

1. **[GitHub]** **Actions → Nettoyage des branches → Run workflow**, simulation **cochée** → **Run**.
   30 secondes. Le résumé :

   | Branche | Décision | Pourquoi |
   |---|---|---|
   | `demo/deja-dans-main` | à supprimer | rien qui manque à main |
   | `demo/faille` | gardée | du travail en cours |
   | `demo/livraison-gratuite` | gardée | une PR ouverte |
   | `demo/vieille-idee` | gardée ⚠️ | pas fusionnée, rien depuis le 2026-10-10 : à regarder |

2. **Run workflow** encore, simulation **décochée** : `demo/deja-dans-main` est supprimée. Montre
   **Branches** : elle n'y est plus.
3. Diapo 22 : la ligne `timezone: Africa/Lagos` dans `nettoyage.yml`.

**Tu dis.** Une tâche automatique qui supprime doit savoir se taire : simulation d'abord, et elle ne
supprime que ce qui est sûr. Le réglage « Automatically delete head branches » supprime déjà la
branche de chaque PR fusionnée ; le ménage de nuit attrape le reste.

**Ils retiennent.** Le cron est en UTC sauf `timezone:`. Jamais à l'heure pile. Un bouton
`workflow_dispatch` pour tester une tâche de nuit en plein jour.

## 1:25 · La livraison (diapos 24 à 28, 20 min) · D7

**Le but.** SemVer, des commits à la version, le tag et la release, l'image versionnée, la
production approuvée.

**Tu montres. D7 : la v1.1.0.**

1. **Au début du bloc** : sur la PR verte, **Squash and merge** → le message proposé est le titre,
   `feat: livraison gratuite dès 20 000 FCFA (#1)` → **Confirm squash and merge**.
2. **Actions → Livraison** démarre (la CI d'abord : 3 minutes). Pendant ce temps : diapos 24 et 25
   (SemVer, des commits à la version).
3. Job **Version** : le journal de « Calculer la version » affiche `version=v1.1.0` et
   `nouvelle=true` (un `feat:` depuis la v1.0.0 : version mineure). Puis « Poser le tag annoté »,
   « Publier la release ».
4. **Releases** : `v1.1.0`, ses notes générées (« feat: livraison gratuite… by @toi in #1 »).
5. Job **Image** : 1 à 2 minutes. Puis **Production** attend : **Review deployments** → coche
   *production* → **Approve and deploy**. Le résumé : « 🚀 v1.1.0 en production ».
6. **Packages → mboa-ci-demo** : les étiquettes `1.1.0`, `1.1`, `1`, `latest`, `sha-…`.
7. La page d'accueil du dépôt, à droite : **Deployments → production**.
8. Si le temps le permet : **Actions → Nettoyage → Run workflow** (simulation) :
   `demo/livraison-gratuite` est maintenant « à supprimer (PR #1 fusionnée) ».

**Tu dis.** Personne n'a choisi « 1.1.0 » : la version découle de ce qui a été fusionné. Un `fix:`
aurait donné 1.0.1, un `feat!:` 2.0.0, un `docs:` rien du tout. Et demain, le job Production fait
le vrai travail : SSH vers votre VM, `docker compose pull`, `up -d`.

**Ils retiennent.** MAJEURE.MINEURE.CORRECTIF. Un tag annoté, une release et une image au même
numéro. On déploie un numéro exact, jamais `latest`, et un humain approuve.

## 1:45 · La sécurité (diapos 29 à 31, 10 min) · D8

**Le but.** Le jeton au minimum, les secrets, l'injection, `pull_request_target`, la chaîne
d'approvisionnement.

**Tu montres. D8 : l'injection, en vrai.**

1. **[GitHub]** **Pull requests → New pull request** → base `main` ← compare `demo/faille` →
   **Create pull request**, avec ce titre exact :

   ```text
   feat: essai"; id; echo "
   ```

2. Le job **Titre de PR** (la version « simplifiée » de la branche) est rouge. Ouvre-le : dans
   « Vérifier le titre », la sortie de `id` (`uid=1001(runner) …`). **La commande du titre s'est
   exécutée.** Ici sans risque : `permissions: {}`, aucun secret. Avec un jeton en écriture et des
   secrets, c'est la clé de la maison.
3. **Sécurité → Nos workflows (zizmor)** est rouge : **Files changed** montre l'annotation
   `template-injection` sur les deux lignes fautives. CodeQL (actions) peut ajouter son alerte.
4. **Ferme la PR sans la fusionner** (**Close pull request**). La règle de D4 l'aurait de toute façon
   bloquée : « Titre de PR » est rouge.

**En plus, si tu as le temps** ([terminal]) : `exemples/dangereux.yml`, le catalogue des failles :

```bash
cd ~/mboa-ci-demo
python3 -m venv /tmp/zizmor && /tmp/zizmor/bin/pip install -q zizmor==1.33.1
/tmp/zizmor/bin/zizmor --persona=auditor exemples/dangereux.yml   # 9 problèmes, un par ligne marquée ⚠️
```

**Tu dis (diapo 31).** tj-actions en 2025, trivy-action en 2026 : le même mécanisme, un tag qu'on
déplace. Un SHA ne se déplace pas. Et le 2 décembre, dans quatre jours, GitHub bloque
`pull_request_target` par défaut sur les dépôts publics.

**Ils retiennent.** `permissions: {}` en haut ; une valeur d'un inconnu passe par `env` ; jamais
le code d'une PR avec les secrets ; chaque action épinglée par SHA.

## 1:55 · À retenir, demain (diapos 32 et 33, 5 min)

**Tu montres.** Le dépôt : la release v1.1.0, l'image, le déploiement approuvé, la branche supprimée.

**Tu dis.** Demain, la même chaîne sur leur mboa-market : la CI avec Compose (six services), les
images sur ghcr.io, la version, et le déploiement sur **leur** VM par SSH, avec approbation, puis la
vérification de `/sante` et le retour arrière. Pour demain : le dépôt du projet 2 sur GitHub, la clé
SSH qui marche, la VM allumée.

---

## Si ça casse

| Ce que tu vois | Pourquoi | Que faire |
|---|---|---|
| `preparer.sh` : « GitHub refuse » | ta clé SSH n'est pas sur ton compte, ou le dépôt n'existe pas | `ssh -T git@github.com` doit dire « Hi <toi>! » (cours 7) ; vérifie le nom du dépôt |
| `preparer.sh` : « n'est pas vide » | le dépôt a été créé avec un README | supprime-le (Settings → Danger Zone) et recrée-le vide |
| **Invalid workflow file** sur une ligne `uses: $/…` | la syntaxe `$/` (juillet 2026) n'est pas acceptée | avant la règle de D4 : `bash cours-08-demo/secours.sh` (repasse à `./`, pousse sur `main`) |
| Image : `denied: permission_denied` sur ghcr.io | un ancien paquet `mboa-ci-demo` existe, lié à un autre dépôt | profil → **Packages** → mboa-ci-demo → **Package settings** → **Manage Actions access** → ajoute le dépôt en *Write* (ou supprime l'ancien paquet) |
| Production ne demande pas d'approbation | l'environnement n'a pas de *Required reviewers* | Settings → Environments → production → coche *Required reviewers*, ajoute-toi, relance |
| Production : « Le secret … » absent (avertissement jaune) | `JETON_DEPLOIEMENT` n'est pas dans l'environnement | Environments → production → *Add environment secret* ; ce n'est qu'un avertissement |
| CodeQL rouge : *default setup is enabled* | « Default setup » de CodeQL activé dans les réglages | Advanced Security → Code scanning → CodeQL → *Disable* le default setup, relance |
| D4 : `CI ok` introuvable dans **Add checks** | un check doit avoir tourné une fois sur une PR | attends que la CI de la PR ait fini (D2), puis cherche à nouveau |
| D5 : Titre de PR ne repart pas | rare, l'événement *edited* tarde | **Re-run jobs** sur le check, ou un commit vide sur la branche |
| Bout en bout rouge : *compose wait* expiré | Docker Hub lent, ou image qui ne démarre pas | la step « Les journaux de la boutique » montre pourquoi ; **Re-run failed jobs** |
| Un run reste en *Queued* | file d'attente chargée chez GitHub | continue la diapo ; githubstatus.com si ça dure |
| Version : `nouvelle=false` après la fusion | normal si tu as relancé une livraison déjà taguée | rien à faire : le commit a déjà sa version |
| Des PR de Dependabot apparaissent | une dépendance ou une action a une nouvelle version | normal : montre leur titre `ci(deps): …` ou `build(deps): …`, la CI les teste ; on les fusionne après le cours |
| Le ménage de minuit n'a pas tourné à 00:07 | GitHub retarde (ou saute) les tâches aux heures chargées | **Run workflow** à la main ; c'est la leçon de la diapo 22 |

## Si on te pose la question

- **« Et GitLab CI, Jenkins ? »** Les mêmes idées : un pipeline, des jobs, des runners, des
  variables secrètes. GitLab écrit `.gitlab-ci.yml` (des *stages* au lieu de `needs`), Jenkins un
  `Jenkinsfile`. Ce qu'on a appris ce soir se transpose.
- **« Combien ça coûte ? »** Dépôt public : gratuit et illimité sur les runners standard. Privé :
  12 $ de calcul par mois inclus avec GitHub Free (≈ 2 000 minutes Linux), puis environ 0,006 $ la
  minute Linux. Une matrice multiplie la facture.
- **« Peut-on tester un workflow sans pousser ? »** `act` (nektos/act) rejoue un workflow dans
  Docker, avec des limites (pas d'approbation d'environnement, des actions qui ne marchent qu'avec GitHub). `actionlint` vérifie la
  syntaxe et les expressions ; `zizmor` la sécurité. Et `workflow_dispatch` pour lancer à la main.
- **« Pourquoi pas un runner chez nous, sur la VM ? »** Possible (*self-hosted*), mais sur un dépôt
  public, n'importe qui peut ouvrir une PR qui exécute du code sur ta machine. Demain, on garde les
  runners de GitHub et on déploie par SSH.
- **« Secrets ou variables ? »** Variables (`vars.`) : en clair, pour la configuration. Secrets :
  masqués, pour les mots de passe et les clés. Les secrets d'un environnement ne sortent qu'après son
  approbation.
- **« Pourquoi Africa/Lagos et pas Africa/Douala ? »** Dans la base des fuseaux, Africa/Douala est
  un alias d'Africa/Lagos : même heure (UTC+1), pas d'heure d'été. On prend le nom officiel.
- **« Les lockfiles, on les met ? »** Tout neufs (fin octobre 2026). À essayer sur un dépôt sans
  enjeu ; le SHA + Dependabot marche partout aujourd'hui.
- **« release-please, semantic-release ? »** Les versions toutes faites de notre script : elles
  gèrent aussi le CHANGELOG. release-please ouvre une PR de release qu'on fusionne quand on veut
  publier.
- **« Pourquoi la squash merge ? »** Un commit par PR sur `main`, avec un titre relu et vérifié :
  l'histoire reste lisible, et la version se calcule sur des titres fiables.
- **« Et le déploiement continu ? »** Il suffit d'enlever *Required reviewers*. On le fait quand
  les tests inspirent assez confiance pour se passer d'un humain : rarement au début.

## Le plan de secours si tu es en retard

- **10 minutes de retard** : D6 en simulation seulement ; D8 sans le zizmor local.
- **20 minutes de retard** : diapos 12 à 14 en accéléré (une phrase chacune) ; D3 et D4 fusionnés
  (la règle créée pendant que la CI tourne).
- **GitHub Actions en panne** (githubstatus.com) : montre les runs faits avant le cours (la
  livraison de la v1.0.0, Bonjour, le ménage en simulation), et sur ton terminal :

  ```bash
  cd ~/mboa-ci-demo && python3 -m venv .venv && . .venv/bin/activate
  pip install -r requirements-dev.txt && python -m pytest tests/unit -v
  python3 scripts/prochaine_version.py          # version= … : ce que ferait la livraison
  ```

## Après le cours

- La PR de `demo/faille` doit être **fermée**, pas fusionnée.
- Laisse le dépôt tel quel : il sert de référence aux élèves, et le ménage et les contrôles de nuit
  continuent de tourner.
- Les PR de Dependabot : elles passent la CI ; fusionne-les (squash), elles ne créent pas de version.
- Si tu veux que les élèves puissent tirer l'image : **Packages → mboa-ci-demo → Package settings →
  Change visibility → Public**.
