# Corrigé du cours 11 — mboa-ansible : l'exercice ③ et le défi

> **Essaie d'abord sans regarder.** Écris le projet avec le déroulé, et ne viens ici qu'après, ou quand tu
> bloques vraiment.

[`mboa-ansible/`](mboa-ansible/) est l'état final du projet écrit pendant le cours :

```text
mboa-ansible/
├── ansible.cfg                 l'inventaire par défaut : la préproduction
├── inventaires/
│   ├── preprod/                hosts.ini + group_vars/all/ (env.yml, vault.yml chiffré)
│   └── prod/                   hosts.ini + group_vars/all/ (env.yml, vault.yml chiffré)
├── requirements.yml            les collections de Galaxy
├── site.yml                    les rôles, puis le message d'accueil et le jeton de l'API
└── roles/
    ├── durcissement/           mises à jour automatiques, pas de telnet, mots de passe qui expirent…
    │   └── molecule/default/   le test du rôle : converge, idempotence, verify
    └── docker/                 Docker Engine, depuis le dépôt officiel
```

Ce qui manque exprès, et ce que tu mets à la place :

- **Les machines.** Pendant le cours, la machine du formateur (`centrale`) pilotait celles des élèves. Chez
  toi, dans `inventaires/preprod/hosts.ini` : `localhost ansible_connection=local` (ta machine se pilote
  elle-même) ; dans `inventaires/prod/hosts.ini`, une deuxième machine si tu en as une.
- **Les deux coffres**, chiffrés avec **ton** mot de passe :

  ```bash
  ansible-vault create inventaires/preprod/group_vars/all/vault.yml   # mboa_jeton: preprod-…
  ansible-vault create inventaires/prod/group_vars/all/vault.yml      # mboa_jeton: prod-…
  ```

Les commandes :

```bash
source ~/ansible-venv/bin/activate
ansible-galaxy collection install -r requirements.yml
ansible-playbook site.yml --ask-vault-pass                      # la préproduction
ansible-playbook site.yml --ask-vault-pass                      # encore : changed=0
ansible-playbook -i inventaires/prod site.yml --ask-vault-pass  # la production
ansible-lint
cd roles/durcissement && molecule test
```
