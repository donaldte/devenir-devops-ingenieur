# mboa-jenkins

Un Jenkins par machine, en HTTPS, avec son compte admin, installé par GitHub Actions et jamais à la
main. Chaque Jenkins répond à `https://jenkins.<nom>.formationdevops.xyz:8443`.

Depuis le projet 5, **Ansible ne fabrique plus le certificat de Jenkins** : la PKI de la machine
l'émet (le pipeline `pki-emettre`, dépôt `mboa-pki`) et le livre dans
`/srv/pki/emis/jenkins.<nom>.formationdevops.xyz/`. Le rôle le contrôle (valide, à son nom, de type
serveur, avec sa clé), puis l'insère dans le keystore de Jenkins, avec l'intermédiaire.

| Dossier, fichier | Ce que c'est |
|---|---|
| `inventaires/preprod`, `inventaires/prod` | la préproduction et la production : ta machine |
| `requirements.yml` | ce qu'on prend sur Galaxy : des collections, et le rôle `geerlingguy.java` |
| `group_vars/all/` | les variables du projet ; `vault.yml` est chiffré par ansible-vault |
| `site.yml` | Java (rôle téléchargé), puis Jenkins (notre rôle) |
| `roles/jenkins/` | notre rôle : le dépôt officiel, l'insertion du certificat, le keystore, HTTPS, le compte admin, et son test Molecule |
| `.github/workflows/ci.yml` | à chaque pull request : le coffre chiffré, aucune clé en clair, ansible-lint, puis Molecule |
| `.github/workflows/deploiement.yml` | à la main : l'environnement, les machines (noms ou adresses IP), puis ansible-playbook |

## Le certificat de Jenkins

1. Le pipeline **pki-emettre** de Jenkins : CN `jenkins.<nom>.formationdevops.xyz`, type `serveur`,
   durée 90 jours, RENOUVELER coché. La PKI livre `cle.pem`, `certificat.pem` et `chaine.pem`.
2. Le déploiement (ci-dessous) : le rôle insère ce qui a été livré, et redémarre Jenkins si le
   keystore a changé.
3. Chaque nuit, la PKI renouvelle le certificat aux deux tiers de sa vie ; le déploiement suivant
   l'insère.

Sans certificat livré, le rôle s'arrête et dit quoi faire : il n'en invente pas.

## Déployer

GitHub → **Actions** → **Déploiement** → **Run workflow** : l'environnement (`preprod` d'abord,
puis `prod`), puis les machines : `all`, un nom, ou une adresse IP. En ligne de commande :

```bash
gh workflow run deploiement.yml -f environnement=preprod
gh workflow run deploiement.yml -f environnement=prod
```

## Les secrets du dépôt

| Secret | Ce qu'il contient |
|---|---|
| `ANSIBLE_SSH_KEY` | la clé privée d'Ansible (`~/.ssh/ansible_ed25519`) |
| `SSH_KNOWN_HOSTS` | les empreintes de ta machine (`~/.ssh/known_hosts`) |
| `VAULT_PASSWORD` | le mot de passe du coffre |

Plus de clé d'autorité dans le dépôt : elle vit dans la PKI, sur la machine, lisible par le seul
compte `pki`.

## Faire confiance aux Jenkins

Installe une fois la racine de ta PKI (`/srv/pki/publics/racine.crt`, ou l'artefact `racine.crt` d'un
build de `pki-emettre`) dans le magasin de certificats **de ta machine**, parmi les autorités de
certification racines de confiance : le cadenas apparaît dans tous tes navigateurs.

## Sur sa machine

```bash
ansible-galaxy install -r requirements.yml
ansible-lint
ansible-playbook site.yml --ask-vault-pass                      # la préproduction
ansible-playbook -i inventaires/prod site.yml --ask-vault-pass   # la production
cd roles/jenkins && molecule test
```
