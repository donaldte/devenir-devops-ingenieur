# GitHub Actions : intégration et livraison continues

<sub>[Sommaire](../../../README.md#programme) › [Module 3 · Git et CI/CD](../) › Séance 2 sur 3</sub>

L'intégration, la livraison et le déploiement continus, sur un vrai dépôt de démonstration : une boutique en FCFA, ses tests et sept workflows. Huit démos, du premier workflow à une livraison qui calcule sa version, publie son image et attend ton approbation pour la production.

## Objectifs

À la fin de la séance, tu sais :

- la différence entre intégration, livraison et déploiement continus ;
- lire et écrire un workflow : événements, jobs, steps, runners, contextes, sorties, secrets ;
- choisir et épingler des actions (SHA, Dependabot) ;
- organiser des jobs en série, en parallèle, en matrice, et passer une valeur d'un job à l'autre ;
- placer les tests (statiques, unitaires, intégration, bout en bout) et protéger `main` ;
- écrire une action composite, un workflow réutilisable, une tâche programmée ;
- SemVer, et une livraison avec approbation ; la sécurité d'une CI (permissions, injection, zizmor, CodeQL).

## Cours

| Document | Description |
|---|---|
| [Diapositives](cours/diapos.pdf) | 33 pages, celles du replay |
| [Support de cours](cours/support.pdf) | 26 pages : l'essentiel de la séance |
| [Déroulé de la séance](cours/deroule.md) | chaque commande tapée en direct, expliquée, avec ce qu'elle affiche |

## Pratique : les démonstrations, sur ton GitHub

Le dépôt de démonstration est dans [`demo/`](demo/). `preparer.sh` crée `~/mboa-ci-demo` (une boutique en FCFA,
ses tests, sept workflows, une histoire de six commits et quatre branches) et le pousse sur **ton** GitHub :

```bash
# 1. Sur GitHub : un dépôt neuf, public, vide (sans README) : mboa-ci-demo
# 2. Sur ta machine, avec ta clé SSH sur GitHub (module 3, séance 1) :
bash modules/03-git-et-ci-cd/02-github-actions/demo/preparer.sh git@github.com:<ton compte>/mboa-ci-demo.git
```

Puis règle le dépôt comme le dit [`demo/LISEZMOI.md`](demo/LISEZMOI.md) (fusion, environnement `production`,
Dependabot, CodeQL), et rejoue les démos **D1 à D8** avec le [déroulé](cours/deroule.md) : chaque démo dit quoi
cliquer, quoi pousser, et ce qui doit s'afficher dans l'onglet **Actions**.

| Démo | Titre | Ce que tu vois |
|---|---|---|
| D1 | Bonjour | le modèle : événement, workflow, job, step ; les contextes, les déclencheurs |
| D2 | La PR s'ouvre | les actions toutes faites, et leurs versions |
| D3 | Le graphe rouge | en série, en parallèle, en matrice ; sorties, artefacts, cache, concurrence |
| D4 | La règle, le correctif | les tests, et le check obligatoire qui protège `main` |
| D5 | Le titre de PR | tes propres actions |
| D6 | Le ménage | une tâche programmée : le ménage des branches à minuit |
| D7 | La v1.1.0 | SemVer, la livraison, l'image, la production avec approbation |
| D8 | L'injection | la sécurité : permissions, secrets, injection, épinglage, zizmor, CodeQL |

> Le dépôt est public exprès : tout ce que montre le cours (minutes d'Actions, approbation d'un environnement,
> règles de branche, CodeQL) y est gratuit.

---

<sub>[← Séance 1 · Git en équipe : branches, rebase, pull requests et versions](../01-git-en-equipe) · [Module 3](../) · [Sommaire](../../../README.md#programme) · [Séance 3 · Atelier — Projet 3 : chaque release se déploie toute seule →](../03-projet-3-chaque-release-se-deploie)</sub>
