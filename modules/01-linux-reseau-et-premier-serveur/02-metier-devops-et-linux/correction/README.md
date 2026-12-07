# Corrigé du TP 1 — Mboa Market, semaine 1

> **Essaie d'abord sans regarder.** Fais le TP, vérifie avec `sudo labo-verifier tp01`, et ne viens ici
> qu'après, ou quand tu bloques vraiment. Ce corrigé a été écrit pour le formateur de la formation :
> quand il parle de « centrale » (sa machine) ou des « élèves », lis « ta machine » et « toi ».

## OPS-101 ★ — Le journal de bord

```bash
# Une clé pour que la VM pousse vers GitHub (à ajouter dans GitHub : Settings → SSH and GPG keys)
ssh-keygen -t ed25519 -C "nora@vm-labo"
cat ~/.ssh/id_ed25519.pub
ssh -T git@github.com                     # « Hi nora! You've successfully authenticated »

git config --global user.name "Nora"
git config --global user.email "nora@example.com"
cd ~ && git clone git@github.com:nora/devops-journal.git
cd devops-journal
nano journal.md                           # les commandes du jour, une phrase chacune
git add journal.md && git commit -m "Jour 1 : utilisateurs, groupes et droits"
git push -u origin main
```

**Erreurs fréquentes**
- Cloner en HTTPS, puis ne pas pouvoir pousser (GitHub refuse le mot de passe).
- Oublier `git push`. Le vérificateur le voit : « ce qui n'est pas poussé n'existe pas ».

**Message à faire passer.** Un journal, c'est ce qui permet à un collègue de reprendre ton travail, et ce qui sert pour un post-mortem.

## OPS-102 ★ — Onboarding

```bash
sudo groupadd equipe
sudo useradd -m -s /bin/bash -G equipe amina
sudo useradd -m -s /bin/bash -G equipe koffi
id amina && id koffi                      # equipe apparaît dans les groupes
getent group equipe                       # equipe:x:1003:amina,koffi
```

**Erreurs fréquentes**
- Oublier `-m` : pas de dossier personnel.
- Oublier `-s /bin/bash` : le shell devient `/bin/sh`.
- Écrire `usermod -G equipe koffi` sans `-a` : koffi perd tous ses autres groupes.

**Message à faire passer.** Un compte par personne, jamais de compte partagé. En vrai, on n'a pas de mot de passe : on se connecte avec la clé SSH de la personne.

## OPS-103 ★★ — Le dossier d'équipe

```bash
sudo mkdir -p /srv/mboamarket/partage
sudo chown root:equipe /srv/mboamarket/partage
sudo chmod 2770 /srv/mboamarket/partage
ls -ld /srv/mboamarket/partage            # drwxrws--- 2 root equipe …   (le « s » : setgid)

# Les preuves, à noter dans le journal
sudo -u amina touch /srv/mboamarket/partage/note-amina.txt
ls -l /srv/mboamarket/partage             # … amina equipe … note-amina.txt  (le groupe est equipe : c'est le setgid)
sudo -u jules touch /srv/mboamarket/partage/essai   # Permission denied
sudo -u jules ls /srv/mboamarket/partage            # Permission denied
```

Pour aller plus loin : pour que koffi puisse aussi **modifier** les fichiers d'amina, chacun travaille avec `umask 002`, ou on pose des ACL par défaut (`setfacl -d -m g:equipe:rwx`). C'est une bonne question pour l'atelier.

Lecture de `2770` :
- `2` : setgid. Tout fichier créé dans le dossier prend le groupe du dossier (`equipe`), et non le groupe principal de son auteur.
- `7` : le propriétaire (root) a tous les droits.
- `7` : le groupe `equipe` a tous les droits.
- `0` : les autres n'ont rien.

**Erreurs fréquentes**
- `chmod 775` : jules peut lire.
- Oublier le setgid : les fichiers d'amina sont au groupe `amina`, et koffi ne peut pas les modifier.
- Ajouter jules au groupe pour « que ça marche ».

## OPS-104 ★★ — Le secret de l'application

```bash
ls -l /srv/mboamarket/config/.env         # -rw-rw-rw- 1 root root …   (666 : tout le monde lit ET écrit)
sudo chown root:mboa /srv/mboamarket/config/.env
sudo chmod 640 /srv/mboamarket/config/.env
ls -l /srv/mboamarket/config/.env         # -rw-r----- 1 root mboa …

sudo -u mboa cat /srv/mboamarket/config/.env    # l'application lit toujours
sudo -u jules cat /srv/mboamarket/config/.env   # Permission denied
```

**Le point pro.** Un secret qui a été lisible par tous est considéré comme compromis. En entreprise, après cette correction, on change le mot de passe de la base et la clé de paiement : c'est la rotation des secrets. On en reparle au cours sur les secrets.

**Erreurs fréquentes**
- `chmod 600` en laissant le fichier à root : l'application (mboa) ne peut plus le lire, et le site tombe.
- `chown mboa` : l'application peut alors modifier sa propre configuration.

## OPS-105 ★★ — L'incident des photos

```bash
tail -n 20 /var/log/mboamarket/app.log
grep -c ERROR /var/log/mboamarket/app.log           # 8
grep "Permission denied" /var/log/mboamarket/app.log
# PermissionError: [Errno 13] Permission denied: '/srv/mboamarket/uploads/commande-1042-photo.jpg'

ls -ld /srv/mboamarket/uploads            # drwxr-xr-x 2 root root …  → le dossier est à root
id mboa                                   # l'application tourne sous mboa : elle ne peut pas y écrire

sudo chown mboa:mboa /srv/mboamarket/uploads
sudo chmod 750 /srv/mboamarket/uploads
sudo -u mboa touch /srv/mboamarket/uploads/essai && sudo rm /srv/mboamarket/uploads/essai
```

**La mauvaise correction.** `chmod 777`. N'importe quel compte peut alors déposer un fichier que le site servira, y compris un script malveillant.

**Le post-mortem à faire écrire dans le journal :**
- **Impact :** quatre commandes (1042 à 1045) sans photo, entre 09 h 09 et 09 h 40 ; une erreur 500 pour chaque client concerné.
- **Cause racine :** le dossier `uploads` appartient à root, alors que l'application tourne sous mboa.
- **Correction :** le dossier appartient à mboa, en 750.
- **Pour que ça ne revienne pas :**
  - le déploiement crée le dossier avec le bon propriétaire ;
  - une alerte se déclenche sur les erreurs 500 (on le verra avec la supervision).

## OPS-106 ★★★ — Déployer sans être administrateur

```bash
sudo visudo -f /etc/sudoers.d/mboa-deploy
#   koffi ALL=(root) NOPASSWD: /usr/local/bin/mboa-deploy
sudo visudo -c                            # /etc/sudoers.d/mboa-deploy: parsed OK
ls -l /etc/sudoers.d/mboa-deploy          # -r--r----- (440) : visudo le crée ainsi

sudo -u koffi sudo -n /usr/local/bin/mboa-deploy    # ✓ Mboa Market … déployée par koffi
sudo -u koffi sudo -n id                            # refusé : a password is required
sudo -l -U koffi                                    # ce que koffi a le droit de faire
tail -n 3 /var/log/mboamarket/deploy.log            # … par=koffi : la traçabilité
grep 'sudo:' /var/log/auth.log | tail -n 5          # chaque sudo est journalisé
```

**La version pro : une règle par groupe, pas par personne.**

```
sudo groupadd deployeurs && sudo usermod -aG deployeurs koffi
%deployeurs ALL=(root) NOPASSWD: /usr/local/bin/mboa-deploy
```

Quand quelqu'un arrive ou part, on change le groupe ; la règle, elle, ne bouge pas.

**Les pièges à montrer :**
- Modifier `/etc/sudoers` sans visudo : une faute de frappe, et plus personne n'a sudo.
- Autoriser un éditeur (`vim`, `less`) ou un shell : on peut en sortir en root.
- Autoriser un script que koffi peut modifier : il y écrit ce qu'il veut et le lance en root. Vérifie `ls -l /usr/local/bin/mboa-deploy` : il appartient à root, en 755.
- Mettre koffi dans le groupe `sudo` « pour aller vite » : c'est le contraire du moindre privilège.

## Recommencer de zéro

```bash
sudo labo-reinitialiser tp01      # ton travail est mis de côté, pas effacé
sudo labo-verifier tp01
```
