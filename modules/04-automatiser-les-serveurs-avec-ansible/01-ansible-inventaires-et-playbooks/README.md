# Ansible : inventaires, playbooks et idempotence

<sub>[Sommaire](../../../README.md#programme) › [Module 4 · Automatiser les serveurs avec Ansible](../) › Séance 1 sur 3</sub>

Une commande pour régler dix machines comme une seule. Le TP installe sur ta machine trois petites machines à gérer (web1, web2 et db1, des conteneurs avec SSH) : tu écris l'inventaire, ton premier playbook, une page par serveur web, et tu prouves l'idempotence.

## Objectifs

À la fin de la séance, tu sais :

- à quoi sert Ansible et comment il marche : un nœud de contrôle, SSH et Python, pas d'agent ;
- écrire un inventaire : des machines, des groupes, des variables de connexion ;
- lancer des commandes ad hoc (`ping`, `command`, `setup`) ;
- écrire et lancer un playbook (plays, tâches, modules, `become`), et lire le `PLAY RECAP` ;
- utiliser des variables (`group_vars`, `inventory_hostname`) et un template ;
- vérifier l'idempotence : le deuxième passage dit `changed=0`.

## Cours

| Document | Description |
|---|---|
| [Diapositives](cours/diapos.pdf) | 15 pages, celles du replay |
| [Support de cours](cours/support.pdf) | 5 pages : l'essentiel de la séance |
| [Déroulé de la séance](cours/deroule.md) | chaque commande tapée en direct, expliquée, avec ce qu'elle affiche |

## Travaux pratiques

### TP 10 · Inventaires, playbooks et idempotence

Trois machines à gérer, joignables seulement depuis ta VM (127.0.0.1, ports 2201 à 2203), avec le compte `deploy` et ta clé `~/.ssh/tp10_ed25519`. Tout se passe dans `~/tp10`.

| Ticket | Difficulté | Objectif |
|---|---|---|
| `OPS-1001` | ★ | L'inventaire : trois machines, deux groupes |
| `OPS-1002` | ★ | Le premier playbook : `site.yml` |
| `OPS-1003` | ★★ | Une page par serveur web (un template) |
| `OPS-1004` | ★★ | Les variables de groupe |
| `OPS-1005` | ★★ | L'idempotence : un deuxième passage ne change rien |

```bash
sudo ./labo.sh installer tp10       # depuis le dossier du dépôt, sur ta machine de labo
sudo labo-verifier tp10              # ton score, ticket par ticket, autant de fois que tu veux
sudo labo-reinitialiser tp10         # tout recommencer (ton travail est mis de côté, pas effacé)
```

Les tickets complets : sur ta machine, `/srv/mboamarket/tickets/tp10.md` (ils s'affichent aussi à chaque connexion), et ici : [`tp10/fichiers/tp10.md`](tp10/fichiers/tp10.md).

## Bon à savoir

- Il faut Docker sur ta machine (installé au TP 7) : les trois machines à gérer sont des conteneurs.

## Correction

Essaie d'abord sans regarder : fais les tickets, vérifie avec `labo-verifier`, puis compare avec [la correction](correction/).

---

<sub>[← Module 3, séance 3 · Atelier — Projet 3 : chaque release se déploie toute seule](../../03-git-et-ci-cd/03-projet-3-chaque-release-se-deploie) · [Module 4](../) · [Sommaire](../../../README.md#programme) · [Séance 2 · Ansible avancé : rôles, Vault et tests →](../02-ansible-avance-roles-vault-et-tests)</sub>
