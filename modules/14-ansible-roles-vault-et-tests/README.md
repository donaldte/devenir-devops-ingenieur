# Module 14 · Ansible : rôles, Vault et tests

<sub>④ L'automatisation · [⬅️ 13 · Ansible : l'introduction](../13-ansible-introduction) · [🏠 Sommaire](../../README.md#-les-15-modules) · [15 · Projet 4 · Jenkins par Ansible et GitHub Actions ➡️](../15-projet-4-jenkins-ansible-ci-cd)</sub>

De l'installation d'Ansible aux rôles testés. Un playbook rangé en deux rôles (durcissement et Docker), les collections de Galaxy, un inventaire pour la préproduction et un pour la production, un secret chiffré avec Vault, ansible-lint et un rôle testé avec Molecule.

## 🎯 À la fin du module, tu sais

- installer Ansible proprement (un environnement Python), et lire un `PLAY RECAP` ;
- pourquoi un module vaut mieux que `shell`, et ce qu'est l'idempotence ;
- ranger un playbook en rôles, avec leurs variables par défaut ;
- à quoi servent Galaxy et les collections ;
- séparer la préproduction et la production avec deux inventaires ;
- chiffrer un secret avec `ansible-vault` ; faire relire le code par ansible-lint et tester un rôle avec Molecule.

## 📺 Le cours

| | |
|---|---|
| 🎞️ [**Les diapos**](cours/diapos.pdf) | 26 pages, celles du replay |
| 📄 [**Le support**](cours/support.pdf) | 8 pages : l'essentiel du module, à garder |
| 🎬 [**Le déroulé de la séance**](cours/deroule.md) | chaque commande tapée en direct, expliquée, avec ce qu'elle affiche |

## 🏋️ La pratique : l'exercice ③ et le défi

Pendant le cours, tout s'écrit en direct dans `~/mboa-ansible` : refais-le avec le [déroulé](cours/deroule.md).

- **L'exercice ③ (★★)** : le playbook rangé en deux rôles, `durcissement` et `docker`, avec leurs variables.
- **Le défi** : un secret chiffré avec `ansible-vault` (le jeton de l'API), et le rôle `durcissement` testé avec
  Molecule.

**Chez toi, les machines gérées.** Pendant le cours, la machine du formateur pilotait celles des élèves. Seul, ta
machine pilote… ta machine : dans `inventaires/preprod/hosts.ini`, mets

```ini
[formateur]
localhost ansible_connection=local
```

Si tu as une deuxième machine (une autre VM Multipass, par exemple), mets-la dans `inventaires/prod/hosts.ini` : tu
auras une vraie préproduction et une vraie production. Les rôles ne touchent ni à SSH ni au pare-feu.

```bash
python3 -m venv ~/ansible-venv && source ~/ansible-venv/bin/activate
pip install ansible-core ansible-lint molecule "molecule-plugins[docker]"
ansible-galaxy collection install -r requirements.yml
ansible-playbook site.yml --ask-vault-pass       # la préproduction
ansible-lint
cd roles/durcissement && molecule test
```

## ✅ La correction

**Essaie d'abord sans regarder** : fais les tickets, vérifie avec `labo-verifier`, puis compare. → [**La correction**](correction/)

---

<sub>[⬅️ 13 · Ansible : l'introduction](../13-ansible-introduction) · [🏠 Sommaire](../../README.md#-les-15-modules) · [15 · Projet 4 · Jenkins par Ansible et GitHub Actions ➡️](../15-projet-4-jenkins-ansible-ci-cd)</sub>
