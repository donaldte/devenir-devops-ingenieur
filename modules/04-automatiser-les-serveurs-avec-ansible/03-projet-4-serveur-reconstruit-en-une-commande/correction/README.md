# Corrigé du projet 4 — mboa-jenkins

> **Essaie d'abord sans regarder.** Fais les étapes, vérifie avec `sudo labo-verifier projet4`, et ne viens
> ici qu'après, ou quand tu bloques vraiment.

[`mboa-jenkins/`](mboa-jenkins/) est le projet complet, tel qu'il a été écrit pendant le cours 12. Son
[README](mboa-jenkins/README.md) explique chaque fichier, le déploiement et les secrets.

Ce qui manque exprès, parce que c'est à toi :

| Quoi | Où | Comment |
|---|---|---|
| tes machines | `inventaires/preprod/hosts.ini`, `inventaires/prod/hosts.ini` | une ligne par machine : `nom ansible_host=IP ansible_user=compte` |
| ton domaine | `group_vars/all/main.yml` | remplace `formationdevops.xyz` dans `jenkins_domaine` |
| ton autorité de certification | `pki/` | `mkdir -p pki && ansible-playbook autorite.yml`, puis `ansible-vault encrypt pki/mboa-ca.key` |
| ton coffre | `group_vars/all/vault.yml` | `ansible-vault create group_vars/all/vault.yml` : `jenkins_admin_mot_de_passe`, `jenkins_keystore_mot_de_passe` |
| tes secrets GitHub | Settings → Secrets → Actions | `ANSIBLE_SSH_KEY`, `SSH_KNOWN_HOSTS`, `VAULT_PASSWORD` |

Le défi le plus fréquent : **le certificat n'est pas reconnu par le navigateur**. C'est normal : il est
signé par **ton** autorité, que ton navigateur ne connaît pas encore. Importe `pki/mboa-ca.crt` une fois
dans ton navigateur (ou ton système), parmi les autorités de confiance : le cadenas apparaît.
