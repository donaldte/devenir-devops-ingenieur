# mboa-ansible · le corrigé du cours 11

L'état final du projet écrit pendant le cours, sur centrale, dans `~/mboa-ansible`.
Il reste chez le formateur : il ne va jamais sur les machines des élèves.

Ce qui manque exprès :

- les adresses : remplace chaque `IP_DE_…` par les lignes de `~/machines.txt` (sur centrale) ;
- les deux coffres, chiffrés avec **ton** mot de passe :

  ```bash
  ansible-vault create inventaires/preprod/group_vars/all/vault.yml   # mboa_jeton: preprod-…
  ansible-vault create inventaires/prod/group_vars/all/vault.yml      # mboa_jeton: prod-…
  ```

Les commandes :

```bash
source ~/ansible-venv/bin/activate
ansible-galaxy collection install -r requirements.yml
ansible-playbook site.yml --ask-vault-pass                      # la préproduction
ansible-playbook -i inventaires/prod site.yml --ask-vault-pass  # la production
ansible-lint
cd roles/durcissement && molecule test
```
