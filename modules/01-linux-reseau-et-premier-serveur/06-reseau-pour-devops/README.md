# Réseau pour DevOps : IP, ports, DNS, HTTP et TLS

<sub>[Sommaire](../../../README.md#programme) › [Module 1 · Linux, réseau et ton premier serveur](../) › Séance 6 sur 7</sub>

La boutique passe en ligne, pour de vrai. Tu suis une requête de bout en bout : le nom, l'adresse, le port, TLS, HTTP, l'application. Puis tu mets la boutique derrière Nginx, en HTTPS avec un vrai certificat, et tu fermes tout ce qui n'a rien à faire sur Internet.

## Objectifs

À la fin de la séance, tu sais :

- suivre une requête de bout en bout : DNS, IP, port, TLS, HTTP, application ;
- lire un CIDR, comprendre le NAT de ta box et les adresses privées ;
- savoir qui écoute sur ta machine (`ss`), et fermer ou ouvrir un port sans t'enfermer dehors ;
- les enregistrements A, CNAME, TXT, CAA, et la résolution de ton nom, de la racine à l'IP ;
- mettre Nginx en reverse proxy, obtenir un certificat Let's Encrypt, rediriger HTTP vers HTTPS ;
- diagnostiquer avec `dig`, `curl`, `ss`, `openssl` et `tcpdump`.

## Cours

| Document | Description |
|---|---|
| [Diapositives](cours/diapos.pdf) | 38 pages, celles du replay |
| [Support de cours](cours/support.pdf) | 9 pages : l'essentiel de la séance |
| [Déroulé de la séance](cours/deroule.md) | chaque commande tapée en direct, expliquée, avec ce qu'elle affiche |

## Travaux pratiques

### TP 5 · Mboa Market en ligne

Trois services ont été réglés « pour que ça marche », tous ouverts à Internet : la boutique (8080), la console d'administration (9000) et les métriques (UDP 8125). À toi de les ranger derrière une seule porte, en HTTPS.

| Ticket | Difficulté | Objectif |
|---|---|---|
| `OPS-501` | ★ | La résolution de ton sous-domaine, de la racine à l'IP |
| `OPS-502` | ★ | La console d'administration n'est plus sur Internet |
| `OPS-503` | ★★ | Nginx en reverse proxy devant la boutique |
| `OPS-504` | ★★ | La boutique sait qui la demande, et par quel nom |
| `OPS-505` | ★★ | HTTPS avec un vrai certificat |
| `OPS-506` | ★ | Le HTTP renvoie vers le HTTPS |
| `OPS-507` | ★ | Le port UDP des métriques n'est plus ouvert au monde |
| `OPS-508` | ★★★ | Une requête suivie de bout en bout |

```bash
sudo ./labo.sh installer tp05       # depuis le dossier du dépôt, sur ta machine de labo
sudo labo-verifier tp05              # ton score, ticket par ticket, autant de fois que tu veux
sudo labo-reinitialiser tp05         # tout recommencer (ton travail est mis de côté, pas effacé)
```

Les tickets complets : sur ta machine, `/opt/mboa/TICKETS-TP5` (ils s'affichent aussi à chaque connexion), et ici : [`tp05/fichiers/TICKETS-TP5`](tp05/fichiers/TICKETS-TP5).

## Bon à savoir

- **Il te faut un serveur joignable depuis Internet et un nom de domaine** : ta machine sera `<prénom>.<ton domaine>`. Le guide : [docs/nom-de-domaine.md](../../../docs/nom-de-domaine.md), puis `sudo ./labo.sh preparer <prénom> --domaine <ton domaine>`.
- Le petit mémo DNS du cours est dans le support. Partout où tu lis `formationdevops.xyz`, mets ton domaine.

## Correction

Essaie d'abord sans regarder : fais les tickets, vérifie avec `labo-verifier`, puis compare avec [la correction](correction/).

---

<sub>[← Séance 5 · SSH et Bash : se connecter et automatiser proprement](../05-ssh-et-bash) · [Module 1](../) · [Sommaire](../../../README.md#programme) · [Séance 7 · Atelier — Projet 1 : ton serveur durci et automatisé →](../07-projet-1-serveur-durci)</sub>
