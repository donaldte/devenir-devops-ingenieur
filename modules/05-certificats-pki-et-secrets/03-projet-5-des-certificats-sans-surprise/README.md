# Atelier — Projet 5 : des certificats sans surprise

<sub>[Sommaire](../../../README.md#programme) › [Module 5 · Certificats, PKI et secrets](../) › Séance 3 sur 3</sub>

Le projet qui referme le module 5. Ta machine a sa propre PKI, une racine et une intermédiaire limitées à tes noms ; Jenkins émet et révoque les certificats par deux pipelines ; ton poste fait confiance à ta racine, et ton Jenkins a son cadenas. Ansible, lui, ne fabrique plus le certificat de Jenkins : il insère celui que la PKI a livré.

## Objectifs

À la fin de la séance, tu sais :

- installer une PKI sur une machine, sous un compte dédié : une racine hors ligne (clé chiffrée) et une intermédiaire qui signe ;
- limiter ce qu'une autorité peut signer (nameConstraints), pour pouvoir installer sa racine sans risque ;
- écrire un pipeline Jenkins paramétré (CN, SAN, type, durée, renouvellement) qui ne lit jamais une clé d'autorité (`sudo -u pki`) et ne se laisse pas piéger par ses paramètres ;
- émettre huit types de certificats (serveur, client, serveur-client, données, signature, email, horodatage, OCSP) et dire à quoi sert chacun ;
- installer une racine dans le magasin de certificats de la machine (Windows, macOS, Linux) ;
- transformer un rôle Ansible qui fabriquait un certificat en un rôle qui contrôle et insère, avec la chaîne ;
- révoquer un certificat, publier la CRL, et traiter l'incident d'une clé compromise ;
- renouveler automatiquement aux deux tiers de la vie d'un certificat.

## Architecture

```mermaid
flowchart LR
    j["Jenkins<br/>pki-emettre · pki-revoquer"] -- "sudo -u pki<br/>quatre commandes" --> pki
    subgraph vm ["Ta machine"]
        pki["La PKI · compte pki<br/>racine (hors ligne) · intermédiaire"] -- "livre" --> emis[("/srv/pki/emis/CN/<br/>clé · certificat · chaîne")]
        ansible["Ansible<br/>mboa-jenkins"] -- "contrôle, puis insère" --> ks["Jenkins HTTPS :8443<br/>keystore avec la chaîne"]
        emis --> ansible
        timer["pki-renouveler.timer<br/>chaque nuit"] -. "aux 2/3 de la vie" .-> pki
    end
    poste(["Ton poste<br/>la racine dans le magasin de la machine"]) -- "HTTPS : le cadenas" --> ks
```

```text
mboa-pki/                         le nouveau dépôt (public : du code, aucune clé)
├── installer                     le compte pki, /srv/pki, les commandes, la règle sudo, le minuteur
├── bin/                          pki-init, pki-emettre, pki-revoquer, pki-exporter, pki-lister, pki-renouveler
├── profils/                      un fichier d'extensions par type de certificat
├── jenkins/                      emettre.Jenkinsfile, revoquer.Jenkinsfile
├── sudoers/ · systemd/           la règle de Jenkins ; le minuteur de renouvellement
└── .github/workflows/ci.yml      ShellCheck et visudo, à chaque pull request
```

## Support de cours

[Le support de l'atelier](cours/support.pdf) (8 pages) : les commandes de la PKI, les huit types, ses règles, puis les neuf étapes.

## Le projet

### Le projet, en 9 étapes

Le point de départ est posé dans `~/mboa-pki` (la PKI complète, ses profils et ses deux pipelines). À toi : l'installer et créer ton autorité, les pipelines dans Jenkins, la racine sur ton poste, le certificat de ton Jenkins, puis transformer ton rôle Ansible du projet 4.

| Ticket | Difficulté | Objectif |
|---|---|---|
| `P5-01` | ★ | La PKI sur ta machine |
| `P5-02` | ★★ | La racine et l'intermédiaire |
| `P5-03` | ★ | Jenkins sait faire des pipelines |
| `P5-04` | ★★ | Le pipeline d'émission, trois types |
| `P5-05` | ★★ | La racine sur ton poste, et le certificat de ton Jenkins |
| `P5-06` | ★★ | Ansible n'invente plus de certificat : il l'insère |
| `P5-07` | ★★ | Le pipeline de révocation |
| `P5-08` | ★★★ | L'incident : la clé de Jenkins a fuité |
| `P5-09` | ★ | Le renouvellement, sans y penser |

```bash
sudo ./labo.sh installer projet5       # depuis le dossier du dépôt, sur ta machine de labo
sudo labo-verifier projet5              # ton score, ticket par ticket, autant de fois que tu veux
sudo labo-reinitialiser projet5         # tout recommencer (~/mboa-pki et /srv/pki mis de côté, pas effacés)
```

Les étapes complètes : sur ta machine, `/srv/mboamarket/tickets/projet5.md` (elles s'affichent aussi à chaque connexion), et ici : [`projet5/fichiers/projet5.md`](projet5/fichiers/projet5.md).

## Bon à savoir

- Il te faut le [projet 4](../../04-automatiser-les-serveurs-avec-ansible/03-projet-4-serveur-reconstruit-en-une-commande) fait : ton Jenkins en HTTPS sur `jenkins.<prénom>.<ton domaine>:8443`, et `~/mboa-jenkins` sur GitHub.
- Le Jenkins du projet 4 n'a aucun plugin : la première chose à faire est d'installer **Pipeline** et **Git** (Manage Jenkins → Plugins). Ta machine doit joindre `updates.jenkins.io`.
- Ta PKI ne signe que `<prénom>.<ton domaine>`, `mboa.internal` et des IPv4 privées : c'est voulu, et c'est ce qui rend sûre l'installation de sa racine sur ton poste.
- La phrase de passe de la racine n'est demandée qu'une fois, par `pki-init` : note-la hors de la machine.
- Les navigateurs vérifient peu la révocation : ce sont tes clients (`curl --crlfile`, nginx avec `ssl_crl`) qui lisent la CRL, `/srv/pki/publics/crl.pem`.

## Correction

Essaie d'abord sans regarder : fais les étapes, vérifie avec `labo-verifier`, puis compare avec [la correction](correction/) : le projet Ansible après le projet 5, et un script qui rejoue tout.

---

<sub>[← Séance 2 · PKI interne, mTLS et gestion des secrets](../02-pki-interne-mtls-et-secrets) · [Module 5](../) · [Sommaire](../../../README.md#programme) · [Module 6, séance 1 · PostgreSQL en production : rôles, connexions, performances et réplication →](../../06-donnees-sauvegardes-et-montees-de-version/01-postgresql-en-production)</sub>
