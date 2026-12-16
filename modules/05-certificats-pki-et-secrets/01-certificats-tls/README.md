# Certificats TLS : chaîne de confiance, ACME et Let's Encrypt

<sub>[Sommaire](../../../README.md#programme) › [Module 5 · Certificats, PKI et secrets](../) › Séance 1 sur 3</sub>

Le cadenas du navigateur, expliqué. Pourquoi on chiffre (symétrique et asymétrique, et leurs limites), comment le certificat X.509 et sa chaîne de confiance disent à qui tu parles, et comment Let's Encrypt signe tes certificats par ACME, sans humain. Puis CAA, Certificate Transparency, et pourquoi un certificat ne vivra plus que 47 jours en 2029.

## Objectifs

À la fin de la séance, tu sais :

- distinguer le chiffrement symétrique (AES) et asymétrique (RSA, ECDSA), leurs inconvénients, et pourquoi TLS utilise les deux ;
- lire un certificat X.509 avec `openssl s_client` et `openssl x509` : sujet, émetteur, dates, SAN ;
- expliquer la chaîne de confiance : racine, intermédiaire, certificat, et ce que le serveur envoie ;
- savoir ce que couvrent un SAN et un wildcard ;
- expliquer ACME et ses défis HTTP-01 et DNS-01 ;
- connaître les limites de Let's Encrypt, et le rôle de CAA et de Certificate Transparency ;
- savoir pourquoi la durée maximale tombe à 47 jours en 2029 : automatiser, et surveiller.

## Support de cours

[Le support de la séance](cours/support.pdf) (6 pages) : l'essentiel du cours, à garder à côté du replay.

## Travaux pratiques

### TP 11 · Certificats TLS : lire, surveiller, prévenir

Le site d'un concurrent est tombé tout un week-end : son certificat avait expiré. Tu lis le certificat de ta boutique (le projet 2), puis tu écris un script qui prévient quand un certificat expire dans moins de 20 jours, déployé par Ansible. Deux serveurs HTTPS de test, `court.tp11.test:8441` et `long.tp11.test:8442`, sont posés sur ta machine pour l'essayer. Tout se passe dans `~/tp11`.

| Ticket | Difficulté | Objectif |
|---|---|---|
| `OPS-1101` | ★ | Le certificat de ton application, lu avec openssl |
| `OPS-1102` | ★★ | Le script d'alerte, déployé par ton Ansible |

```bash
sudo ./labo.sh installer tp11       # depuis le dossier du dépôt, sur ta machine de labo
sudo labo-verifier tp11              # ton score, ticket par ticket, autant de fois que tu veux
sudo labo-reinitialiser tp11         # tout recommencer (ton travail est mis de côté, pas effacé)
```

Les tickets complets : sur ta machine, `/srv/mboamarket/tickets/tp11.md` (ils s'affichent aussi à chaque connexion), et ici : [`tp11/fichiers/tp11.md`](tp11/fichiers/tp11.md).

## Bon à savoir

- Il te faut ta boutique du projet 2 en ligne, en HTTPS, sur ton domaine (`boutique.<toi>.<ton-domaine>`) : le ticket OPS-1101 lit son certificat.
- Ansible est installé par le TP s'il manque : le paquet `ansible-core` d'Ubuntu.
- Les démonstrations du cours (chiffrer avec AES, une paire de clés RSA, signer, lire un certificat et sa chaîne) sont dans le support, à refaire dans ton terminal.

## Correction

Essaie d'abord sans regarder : fais les tickets, vérifie avec `labo-verifier`, puis compare avec [la correction](correction/).

---

<sub>[← Module 4, séance 3 · Atelier — Projet 4 : ton serveur reconstruit en une commande](../../04-automatiser-les-serveurs-avec-ansible/03-projet-4-serveur-reconstruit-en-une-commande) · [Module 5](../) · [Sommaire](../../../README.md#programme) · [Séance 2 · PKI interne, mTLS et gestion des secrets →](../02-pki-interne-mtls-et-secrets)</sub>
