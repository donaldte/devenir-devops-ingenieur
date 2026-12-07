# mboa-jenkins

Un Jenkins par machine, en HTTPS, avec son compte admin, installé par GitHub Actions et jamais à la
main. Chaque Jenkins répond à `https://jenkins.<nom>.formationdevops.xyz:8443`.

| Dossier, fichier | Ce que c'est |
|---|---|
| `inventaires/preprod`, `inventaires/prod` | la préproduction (centrale) et la production (les machines des élèves) |
| `requirements.yml` | ce qu'on prend sur Galaxy : des collections, et le rôle `geerlingguy.java` |
| `autorite.yml`, `pki/` | l'autorité de certification de Mboa Market : son certificat (public), sa clé (chiffrée) |
| `group_vars/all/` | les variables du projet ; `vault.yml` est chiffré par ansible-vault |
| `site.yml` | Java (rôle téléchargé), puis Jenkins (notre rôle) |
| `roles/jenkins/` | notre rôle : le dépôt officiel, le certificat, le keystore, HTTPS, le compte admin, et son test Molecule |
| `.github/workflows/ci.yml` | à chaque pull request : ansible-lint, puis Molecule |
| `.github/workflows/deploiement.yml` | à la main : l'environnement, les machines (noms ou adresses IP), puis ansible-playbook |

## Déployer

GitHub → **Actions** → **Déploiement** → **Run workflow** : l'environnement (`preprod` d'abord,
puis `prod`), puis les machines : `all`, `nora`, `nora,diane` ou une adresse IP. En ligne de commande :

```bash
gh workflow run deploiement.yml -f environnement=preprod
gh workflow run deploiement.yml -f environnement=prod -f machines=nora,diane
```

Une machine qui n'est pas dans l'inventaire de l'environnement est refusée : on l'ajoute d'abord, par une pull
request.

## Les secrets du dépôt

| Secret | Ce qu'il contient |
|---|---|
| `ANSIBLE_SSH_KEY` | la clé privée d'Ansible (`~/.ssh/ansible_ed25519` sur centrale) |
| `SSH_KNOWN_HOSTS` | les empreintes des machines (`~/.ssh/known_hosts` sur centrale) |
| `VAULT_PASSWORD` | le mot de passe du coffre |

## Faire confiance aux Jenkins

Les certificats sont signés par l'autorité de Mboa Market. Importe `pki/mboa-ca.crt` une fois dans
ton navigateur (ou ton système), parmi les autorités de confiance : le cadenas apparaît.

## Sur sa machine

```bash
ansible-galaxy install -r requirements.yml
ansible-lint
ansible-playbook site.yml --ask-vault-pass                      # la préproduction
ansible-playbook -i inventaires/prod site.yml --ask-vault-pass   # la production
cd roles/jenkins && molecule test
```
