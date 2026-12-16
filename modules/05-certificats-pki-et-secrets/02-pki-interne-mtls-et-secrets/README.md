# PKI interne, mTLS et gestion des secrets

<sub>[Sommaire](../../../README.md#programme) › [Module 5 · Certificats, PKI et secrets](../) › Séance 2 sur 3</sub>

Tu deviens l'autorité de certification de Mboa Market. D'abord les mots justes : hachage, chiffrement, signature, échange de clés, certificat, et la différence entre un mécanisme et un algorithme. Puis ta propre PKI, dans des conteneurs : une racine, une intermédiaire limitée à `mboa.internal`, HTTPS sur des noms internes, le cadenas dans ton navigateur, et le mTLS, où le serveur exige aussi un certificat du client.

## Objectifs

À la fin de la séance, tu sais :

- définir le hachage, le chiffrement, la signature, l'échange de clés et le certificat, et les distinguer ;
- distinguer un mécanisme (ce qu'on fait) d'un algorithme (la recette qui le fait) ;
- expliquer une PKI : racine, intermédiaire (subordonnée), certificats finaux, CSR, chaîne, révocation ;
- comparer une autorité interne et une autorité externe, et choisir l'une ou l'autre ;
- construire ta PKI avec `openssl`, avec une intermédiaire limitée par `nameConstraints` ;
- servir `https://web.mboa.internal` depuis un conteneur nginx, et faire confiance à ta racine (poste client, navigateur) ;
- mettre en place le mTLS : `api.mboa.internal` n'ouvre qu'avec un certificat client ;
- protéger les clés d'une PKI.

## Support de cours

[Le support de la séance](cours/support.pdf) (5 pages) : l'essentiel du cours, à garder à côté du replay.

## Travaux pratiques

### TP 12 · La PKI de Mboa Market : HTTPS et mTLS

Mboa Market a des services internes, `web.mboa.internal` et `api.mboa.internal`, que nulle autorité publique ne signera. Tu crées la racine et l'intermédiaire de l'entreprise, les certificats des serveurs, puis celui d'alice pour le mTLS. Les serveurs sont des conteneurs nginx (`docker compose`), qui n'écoutent que sur ta machine : `127.0.0.1:8443` et `127.0.0.1:8444`. Tout se passe dans `~/tp12`.

| Ticket | Difficulté | Objectif |
|---|---|---|
| `OPS-1201` | ★ | La racine de Mboa Market |
| `OPS-1202` | ★★ | L'autorité intermédiaire, limitée à mboa.internal |
| `OPS-1203` | ★ | Le certificat de web.mboa.internal |
| `OPS-1204` | ★★ | web.mboa.internal en HTTPS, dans un conteneur |
| `OPS-1205` | ★★★ | mTLS : api.mboa.internal exige un certificat client |

```bash
sudo ./labo.sh installer tp12       # depuis le dossier du dépôt, sur ta machine de labo
sudo labo-verifier tp12              # ton score, ticket par ticket, autant de fois que tu veux
sudo labo-reinitialiser tp12         # tout recommencer (ton travail est mis de côté, pas effacé)
```

Les tickets complets : sur ta machine, `/srv/mboamarket/tickets/tp12.md` (ils s'affichent aussi à chaque connexion), et ici : [`tp12/fichiers/tp12.md`](tp12/fichiers/tp12.md).

## Bon à savoir

- Il te faut Docker sur ta machine (installé au TP 7) : les serveurs du labo sont des conteneurs.
- Rien n'est ouvert sur Internet : pour voir le cadenas dans ton navigateur, passe par un tunnel SSH (le support explique comment).
- Après l'essai dans ton navigateur, retire la racine de ton ordinateur : sa clé est sur ta machine de labo.

## Correction

Essaie d'abord sans regarder : fais les tickets, vérifie avec `labo-verifier`, puis compare avec [la correction](correction/).

---

<sub>[← Séance 1 · Certificats TLS : chaîne de confiance, ACME et Let's Encrypt](../01-certificats-tls) · [Module 5](../) · [Sommaire](../../../README.md#programme) · [Séance 3 · Atelier — Projet 5 : des certificats sans surprise →](../03-projet-5-des-certificats-sans-surprise)</sub>
