# Atelier — Projet 3 : chaque release se déploie toute seule

<sub>[Sommaire](../../../README.md#programme) › [Module 3 · Git et CI/CD](../) › Séance 3 sur 3</sub>

La boutique du projet 2 reçoit sa chaîne complète, de `git push` à la production. Une CI qui démarre la boutique sur une machine neuve, ta propre action, une livraison qui part d'un tag SemVer, les images sur `ghcr.io`, et une production qui se met à jour seule, **après ton approbation**, avec un retour arrière en une relance.

## Objectifs

À la fin de la séance, tu sais :

- une CI qui démarre toute la boutique à partir du dépôt seul, et vérifie qu'elle répond ;
- écrire ta propre action (`attendre-reponse`), et l'utiliser partout ;
- livrer à partir d'un tag SemVer : trois images sur `ghcr.io`, une release avec ses notes ;
- sur ta machine, un compte `livreur` dont la clé ne sait faire qu'une chose ;
- une production qui se met à jour après ton approbation, et se vérifie depuis Internet ;
- revenir à la version d'avant en une relance, et montrer où est la sécurité à chaque étape.

## Architecture

```mermaid
flowchart LR
    dev([Toi]) -- "push · pull request" --> ci["CI<br/>la boutique démarre sur un runner neuf<br/>+ ton action attendre-reponse"]
    dev -- "tag v1.0.0" --> tests
    subgraph livraison ["Livraison"]
        direction LR
        tests["Tests<br/>la même CI"] --> images["Images<br/>3 images sur ghcr.io"] --> release["Release<br/>notes de version"] --> prod["Production<br/>environnement protégé"]
    end
    toi2([Toi]) -. "approuve" .-> prod
    prod -- "SSH, compte livreur<br/>une seule commande : mboa-deployer" --> vm["Ta VM<br/>docker compose pull + up"]
    vm -. "vérifiée depuis Internet" .-> prod
```

## Cours

| Document | Description |
|---|---|
| [Diapositives](cours/diapos.pdf) | 18 pages, celles du replay |
| [Support de cours](cours/support.pdf) | 18 pages : l'essentiel de la séance |
| [Déroulé de la séance](cours/deroule.md) | chaque commande tapée en direct, expliquée, avec ce qu'elle affiche |

## Le projet : 7 étapes, sur ton dépôt du projet 2

Pas d'installateur ici : tu travailles sur **ton** dépôt `mboa-market` (le projet 2) et **ta** machine. Le
[déroulé](cours/deroule.md) donne chaque étape, commande par commande. Si une étape coince, le fichier tel qu'il est
à la fin de l'étape est dans [`etapes/`](etapes/) :

| Fichier d'`etapes/` | Va dans ton dépôt |
|---|---|
| `etape1-ci.yml`, `etape2-ci.yml`, `etape3-ci.yml`, `etape4-ci.yml` | `.github/workflows/ci.yml` |
| `etape2-action.yml` | `.github/actions/attendre-reponse/action.yml` |
| `etape3-compose.yaml` | `compose.yaml` (remplace `donaldte` par ton compte GitHub, en minuscules) |
| `etape3-livraison.yml`, `etape5-livraison.yml` | `.github/workflows/livraison.yml` |
| `etape4-mboa-deployer` | `deploiement/mboa-deployer` (exécutable : `chmod +x`) |
| `etape4-sudoers` | `deploiement/sudoers` |
| `etape7-dependabot.yml` | `.github/dependabot.yml` |

| Étape | Ce que tu as à la fin | Version |
|---|---|---|
| 0 | le point de départ : ton dépôt `mboa-market` du projet 2 | |
| 1 | la première CI | |
| 2 | la boutique démarre en CI, et ta propre action `attendre-reponse` | |
| 3 | les trois images sur `ghcr.io`, la release, la première version | `v1.0.0` |
| 4 | ta machine prête à recevoir : le compte `livreur` et sa clé bridée | `v1.0.0` à la main |
| 5 | la production, par GitHub, après ton approbation | `v1.0.1` |
| 6 | la boucle complète, et le retour arrière | `v1.1.0` |
| 7 | la sécurité, verrou par verrou ; Dependabot | |

Il te faut le projet 2 fini, un serveur joignable depuis Internet (GitHub Actions s'y connecte en SSH) et ton
nom de domaine. [`essai/`](essai/) contient la répétition utilisée avant l'atelier : un dépôt d'essai, et un workflow
qui vérifie qu'une machine est joignable depuis GitHub.

## Correction

Essaie d'abord sans regarder : fais les tickets, vérifie avec `labo-verifier`, puis compare avec [la correction](correction/).

---

<sub>[← Séance 2 · GitHub Actions : intégration et livraison continues](../02-github-actions) · [Module 3](../) · [Sommaire](../../../README.md#programme) · [Module 4, séance 1 · Ansible : inventaires, playbooks et idempotence →](../../04-automatiser-les-serveurs-avec-ansible/01-ansible-inventaires-et-playbooks)</sub>
