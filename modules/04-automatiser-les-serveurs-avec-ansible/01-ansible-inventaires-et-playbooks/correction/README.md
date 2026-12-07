# Corrigé du TP 10 — Ansible : inventaires, playbooks et idempotence

> **Essaie d'abord sans regarder.** Fais le TP, vérifie avec `sudo labo-verifier tp10`, et ne viens ici
> qu'après, ou quand tu bloques vraiment.

Les fichiers corrigés sont dans [`tp10/`](tp10/), tels qu'ils sont dans `~/tp10` à la fin du TP. Tout se
lance **depuis `~/tp10`** : c'est là qu'Ansible lit `ansible.cfg` (l'inventaire, la clé du TP).

## OPS-1001 ★ — L'inventaire : trois machines, deux groupes

[`inventaire.ini`](tp10/inventaire.ini) : les trois machines sont des conteneurs joignables sur ta VM,
chacune sur son port ; le compte `deploy` vaut pour toutes (`[all:vars]`).

```bash
ansible-inventory --graph          # @all → @web (web1, web2), @db (db1)
ansible all -m ping                # trois « pong »
```

## OPS-1002 ★ — Le premier playbook : site.yml

[`site.yml`](tp10/site.yml), le premier play : `htop`, `/opt/mboa`, `/etc/mboa`, sur toutes les machines,
avec `become: true` (le compte `deploy` a `sudo`).

```bash
ansible-playbook site.yml          # PLAY RECAP : ok=… changed=… failed=0
```

## OPS-1003 ★★ — Une page par serveur web

Le deuxième play de [`site.yml`](tp10/site.yml), sur le groupe `web` seulement, avec le template
[`templates/index.html.j2`](tp10/templates/index.html.j2) : `{{ inventory_hostname }}` donne une page
différente sur chaque serveur.

```bash
ansible web -m command -a "cat /var/www/mboa/index.html"     # « Servi par web1 », « Servi par web2 »
```

## OPS-1004 ★★ — Les variables de groupe

[`group_vars/web.yml`](tp10/group_vars/web.yml) et [`group_vars/db.yml`](tp10/group_vars/db.yml) : le
même `port_app`, une valeur par groupe. Ansible les lit tout seul, parce qu'ils sont à côté de
l'inventaire, dans `group_vars/`, au nom du groupe.

```bash
ansible all -m command -a "cat /etc/mboa/app.conf"           # port=8080 sur web1 et web2, port=5432 sur db1
```

## OPS-1005 ★★ — L'idempotence : un deuxième passage ne change rien

Le `motd.yml` de départ **ajoutait** une ligne à chaque passage : il n'était pas idempotent. La
correction, [`motd.yml`](tp10/motd.yml), décrit le fichier **entier** avec `copy` : le premier passage
l'écrit, le deuxième ne change rien.

```bash
ansible-playbook motd.yml          # changed=3
ansible-playbook motd.yml          # changed=0 : c'est la preuve
ansible-playbook site.yml          # changed=0 aussi
```

La règle : un module décrit un **état** (« ce fichier contient ceci »), pas une **action** (« ajoute
cette ligne »). C'est pour ça qu'un module vaut mieux que `shell` ou `command`.

## Recommencer de zéro

```bash
sudo labo-reinitialiser tp10      # ~/tp10 est mis de côté, et les trois machines repartent à neuf
sudo labo-verifier tp10
```
