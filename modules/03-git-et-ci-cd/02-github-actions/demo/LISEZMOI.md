# Le dépôt de démo du cours 8 : à préparer avant le cours (20 minutes)

`preparer.sh` crée `~/mboa-ci-demo` (une boutique en FCFA, ses tests, sept workflows) et le pousse sur ton GitHub,
avec une histoire de six commits et quatre branches pour les démos. Le déroulé du cours dit quoi montrer, et quand.

## 1. Le dépôt, sur GitHub

**New repository** → nom `mboa-ci-demo`, **Public**, sans README, sans .gitignore, sans licence.

Public, parce que tout ce qu'on montre y est gratuit : les minutes d'Actions, l'approbation d'un environnement,
les règles de branche, CodeQL.

## 2. Pousser la démo

Sur ta machine (ou centrale), avec ta clé SSH sur GitHub (cours 7) :

```bash
unzip cours-08-demo.zip && bash cours-08-demo/preparer.sh git@github.com:<ton-compte>/mboa-ci-demo.git
```

Dans l'onglet **Actions**, deux workflows démarrent : **Livraison** (CI → Version → Image → Production) et
**Sécurité**. Compte 5 minutes. À la fin, tout est vert, et le dépôt a une release **v1.0.0** et une image
dans **Packages**. Si un job est rouge, le déroulé a une section « Si ça casse ».

Les workflows appellent nos actions avec la syntaxe `uses: $/…` (recommandée par GitHub depuis juillet 2026).
Si un run affiche **Invalid workflow file** sur une de ces lignes : `bash cours-08-demo/secours.sh`, qui repasse
à l'ancienne forme `uses: ./…` et pousse le correctif (avant le cours, tant que `main` n'est pas protégé).

## 3. Les réglages (Settings)

| Où | Quoi |
|---|---|
| General → Pull Requests | coche **Allow squash merging** seulement, avec **Default commit message : Pull request title** ; décoche *Allow merge commits* et *Allow rebase merging* ; laisse **Automatically delete head branches décoché** (sinon le ménage de minuit n'a rien à montrer) |
| Environments → **production** (créé par la première livraison) | **Required reviewers** : toi (laisse *Prevent self-review* décoché : tu es seul) ; **Deployment branches and tags** : *Selected branches*, `main` ; **Environment secrets** → `JETON_DEPLOIEMENT`, n'importe quelle valeur (ex. `essai-du-cours-8`) |
| Advanced Security (selon l'interface : *Code security*) | **Dependabot alerts** et **Dependabot security updates** : activés ; **Secret Protection** et **Push protection** : activés. **Code scanning → CodeQL : ne choisis pas « Default setup »** (notre workflow Sécurité fait la configuration avancée, les deux se gênent) |
| Actions → General | **Workflow permissions** : laisse *Read repository contents and packages permissions* (le défaut) |

On ne crée **pas** encore la règle qui protège `main` : on la crée en direct pendant le cours, quand la première PR
a fait apparaître ses checks.

## 4. Une répétition (5 minutes)

- **Actions → Bonjour → Run workflow** : deux jobs verts, un résumé « Bonjour la promo 👋 ».
- **Actions → Nettoyage des branches → Run workflow** (simulation cochée) : le résumé propose de supprimer
  `demo/deja-dans-main` et signale `demo/vieille-idee`.
- **Actions → Livraison → le dernier run → Re-run all jobs** : la version (v1.0.0 existe déjà : pas de nouveau tag),
  l'image, puis **Production attend ton approbation** : *Review deployments* → *Approve and deploy*.

Ne fusionne rien, n'ouvre aucune PR : c'est le cours qui le fait.
