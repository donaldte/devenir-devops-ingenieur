# Module 15 · Projet 4 · Jenkins par Ansible et GitHub Actions

<sub>④ L'automatisation · [⬅️ 14 · Ansible : rôles, Vault et tests](../14-ansible-roles-vault-et-tests) · [🏠 Sommaire](../../README.md#-les-15-modules)</sub>

Le mini-projet d'entreprise qui reprend tout Ansible. Sur chaque machine choisie, un Jenkins LTS en HTTPS seulement, avec un keystore signé par **ta** autorité de certification et un compte admin déjà créé ; le tout livré par GitHub Actions, en préproduction puis en production.

## 🎯 À la fin du module, tu sais

- créer une autorité de certification, et garder sa clé chiffrée dans le dépôt (Vault) ;
- écrire un rôle complet : installation officielle, certificat, keystore PKCS#12, templates, handlers ;
- utiliser un rôle téléchargé (`geerlingguy.java`) et des collections (`community.crypto`, `community.general`) ;
- séparer la préproduction et la production, et choisir les machines au déploiement ;
- une CI qui relit (ansible-lint) et teste (Molecule : un vrai Jenkins, jeté après) ;
- un déploiement lancé à la main, avec des secrets que personne ne voit.

## 🏗️ L'architecture

```mermaid
flowchart LR
    dev([Toi]) -- "pull request" --> ci["CI<br/>ansible-lint, puis Molecule<br/>un vrai Jenkins, testé puis jeté"]
    dev -- "Run workflow<br/>environnement + machines" --> cd["Déploiement<br/>GitHub Actions"]
    cd -- "ansible-playbook<br/>SSH + Vault" --> j1 & j2
    subgraph preprod ["préproduction"]
        j1["Java 25 + Jenkins LTS<br/>HTTPS :8443, compte admin"]
    end
    subgraph production ["production"]
        j2["Java 25 + Jenkins LTS<br/>HTTPS :8443, compte admin"]
    end
    ca["Autorité de certification<br/>clé chiffrée par Vault"] -. "signe le keystore" .-> j1 & j2
```

```text
mboa-jenkins/
├── .github/workflows/
│   ├── ci.yml                pull request : ansible-lint, puis Molecule
│   └── deploiement.yml       à la main : l'environnement, les machines, puis ansible-playbook
├── ansible.cfg · .gitignore · .ansible-lint
├── inventaires/              preprod, prod (avec env.yml)
├── requirements.yml          Galaxy : 4 collections, le rôle geerlingguy.java
├── autorite.yml · pki/       l'autorité : mboa-ca.crt (public), mboa-ca.key (chiffrée)
├── group_vars/all/           main.yml ; vault.yml (chiffré)
├── site.yml                  geerlingguy.java, puis jenkins
└── roles/jenkins/            defaults, tasks (+ certificat.yml), templates, handlers, molecule
```

## 📺 Le cours

| | |
|---|---|
| 🎬 [**Le déroulé de la séance**](cours/deroule.md) | chaque commande tapée en direct, expliquée, avec ce qu'elle affiche |

## 🧪 La pratique : le projet

### Le projet, en 7 étapes

Le point de départ est posé dans `~/mboa-jenkins` (la configuration, les inventaires remplis avec ton nom et ton adresse, le test Molecule et les deux workflows). À toi : l'autorité, le coffre, le rôle `jenkins`, `site.yml`, puis ton dépôt et ta CI/CD.

| Ticket | | Ce qu'on te demande |
|---|---|---|
| `P4-01` | ★ | Ansible, et Galaxy |
| `P4-02` | ★ | La clé d'Ansible, et ta machine qui répond |
| `P4-03` | ★★ | L'autorité de certification, sa clé chiffrée |
| `P4-04` | ★ | Les variables, et le coffre |
| `P4-05` | ★★ | Le rôle jenkins, et `site.yml` |
| `P4-06` | ★★ | Ton Jenkins en HTTPS, avec ton compte admin |
| `P4-07` | ★★ | Sur GitHub : la CI, puis le déploiement |

```bash
sudo ./labo.sh installer projet4       # depuis le dossier du dépôt, sur ta machine de labo
sudo labo-verifier projet4              # ton score, ticket par ticket, autant de fois que tu veux
sudo labo-reinitialiser projet4         # tout recommencer (ton travail est mis de côté, pas effacé)
```

Les tickets complets : sur ta machine, `/srv/mboamarket/tickets/projet4.md` (ils s'affichent aussi à chaque connexion), et ici : [`projet4/fichiers/projet4.md`](projet4/fichiers/projet4.md).

## ⚠️ Bon à savoir

- Il te faut un serveur joignable depuis Internet (GitHub Actions s'y connecte en SSH), 4 Go de mémoire, et le CNAME `jenkins.<prénom>` vers `<prénom>.<ton domaine>`. Dans `group_vars/all/main.yml`, remplace `formationdevops.xyz` par ton domaine.
- Le projet complet : [`correction/mboa-jenkins/`](correction/mboa-jenkins/).

## ✅ La correction

**Essaie d'abord sans regarder** : fais les tickets, vérifie avec `labo-verifier`, puis compare. → [**La correction**](correction/)

---

<sub>[⬅️ 14 · Ansible : rôles, Vault et tests](../14-ansible-roles-vault-et-tests) · [🏠 Sommaire](../../README.md#-les-15-modules)</sub>
