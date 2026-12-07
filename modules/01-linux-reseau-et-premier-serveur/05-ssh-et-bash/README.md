# SSH et Bash : se connecter et automatiser proprement

<sub>[Sommaire](../../../README.md#programme) › [Module 1 · Linux, réseau et ton premier serveur](../) › Séance 5 sur 7</sub>

Mboa Market automatise ses déploiements : la CI, le robot qui teste et publie le code, entrera sur une passerelle avec sa propre clé. Tu apprends SSH en profondeur (clés, durcissement, clés bridées), puis Bash, pour écrire des scripts qui s'arrêtent au premier problème et se relancent sans dégât.

## Objectifs

À la fin de la séance, tu sais :

- entrer sur ta machine avec une clé ed25519, et savoir quel algorithme choisir ;
- ce qu'est un certificat SSH, et ce que vérifient `known_hosts` et `authorized_keys` ;
- durcir un serveur SSH sans t'enfermer dehors (la méthode : regarder, changer, vérifier, recharger, tester) ;
- les bases de Bash : variables, arguments, `read`, fonctions, codes de retour ;
- écrire un script strict (`set -euo pipefail`) et idempotent ;
- brider une clé pour qu'elle ne puisse lancer qu'une commande.

## Cours

| Document | Description |
|---|---|
| [Diapositives](cours/diapos.pdf) | 22 pages, celles du replay |
| [Support de cours](cours/support.pdf) | 8 pages : l'essentiel de la séance |
| [Déroulé de la séance](cours/deroule.md) | chaque commande tapée en direct, expliquée, avec ce qu'elle affiche |

## Travaux pratiques

### TP 4 · La passerelle de déploiement et le script des comptes

La passerelle est un **deuxième** serveur SSH sur ta machine (127.0.0.1, port 2222) : tu peux la casser sans risque, ton propre accès (port 22) n'est jamais touché.

| Ticket | Difficulté | Objectif |
|---|---|---|
| `OPS-401` | ★ | Le compte deploy, sans mot de passe |
| `OPS-402` | ★ | La clé de la CI ouvre le compte deploy |
| `OPS-403` | ★★ | Durcir le SSH de la passerelle |
| `OPS-404` | ★★ | Seul deploy entre sur la passerelle |
| `OPS-405` | ★ | `mboa-comptes` commence comme un vrai script |
| `OPS-406` | ★★ | `mboa-comptes` se relance sans rien casser |
| `OPS-407` | ★★ | `mboa-comptes` s'arrête net si la liste manque |
| `OPS-408` | ★★★ | La clé de la CI ne fait qu'une chose |

```bash
sudo ./labo.sh installer tp04       # depuis le dossier du dépôt, sur ta machine de labo
sudo labo-verifier tp04              # ton score, ticket par ticket, autant de fois que tu veux
sudo labo-reinitialiser tp04         # tout recommencer (ton travail est mis de côté, pas effacé)
```

Les tickets complets : sur ta machine, `/opt/mboa/TICKETS-TP4` (ils s'affichent aussi à chaque connexion), et ici : [`tp04/fichiers/TICKETS-TP4`](tp04/fichiers/TICKETS-TP4).

## Correction

Essaie d'abord sans regarder : fais les tickets, vérifie avec `labo-verifier`, puis compare avec [la correction](correction/).

---

<sub>[← Séance 4 · Atelier : administrer un serveur Linux](../04-atelier-administrer-un-serveur-linux) · [Module 1](../) · [Sommaire](../../../README.md#programme) · [Séance 6 · Réseau pour DevOps : IP, ports, DNS, HTTP et TLS →](../06-reseau-pour-devops)</sub>
