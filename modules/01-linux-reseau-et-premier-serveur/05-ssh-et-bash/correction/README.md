# Corrigé du TP 4 — la passerelle de déploiement (SSH) et le script des comptes (Bash)

> **Essaie d'abord sans regarder.** Fais le TP, vérifie avec `sudo labo-verifier tp04`, et ne viens ici
> qu'après, ou quand tu bloques vraiment.

Les fichiers corrigés sont à côté : [`10-durcissement.conf`](10-durcissement.conf) (la passerelle) et
[`mboa-comptes`](mboa-comptes) (le script). Rappel : la passerelle est un **deuxième** serveur SSH
(127.0.0.1, port 2222, service `mboa-passerelle`). Le SSH de ta machine (port 22) n'est jamais touché.

## OPS-401 ★ — Le compte deploy, sans mot de passe

```bash
sudo useradd -m -s /bin/bash deploy        # pas de mot de passe : useradd n'en donne pas
sudo passwd -S deploy                      # deploy L …   (L : verrouillé, aucun mot de passe ne marche)
sudo -l -U deploy                          # « not allowed to run sudo » : pas de sudo
```

## OPS-402 ★ — La clé de la CI ouvre le compte deploy

```bash
sudo install -d -m 700 -o deploy -g deploy /home/deploy/.ssh
sudo install -m 600 -o deploy -g deploy /opt/mboa/cles/ci.pub /home/deploy/.ssh/authorized_keys
sudo ssh -i /var/lib/labo-tp04/ci_ed25519 -p 2222 deploy@127.0.0.1 whoami      # deploy
```

L'erreur qu'on voit le plus : le dossier `.ssh` ou le fichier appartiennent à root (créés avec `sudo
mkdir`). sshd refuse alors la clé sans rien dire au client ; le journal, lui, le dit :
`sudo journalctl -u mboa-passerelle -n 20` (« bad ownership or modes »).

## OPS-403 ★★ — Durcir le SSH de la passerelle

La méthode sûre : regarder, changer, vérifier, recharger, tester.

```bash
sudo sshd -T -f /etc/mboa/passerelle/sshd_config | grep -E 'passwordauth|kbdinteractive|permitroot|maxauthtries|logingrace|x11forwarding'
ls /etc/mboa/passerelle/sshd_config.d/                       # 50-cloud-init.conf : PasswordAuthentication yes
sudo cp 10-durcissement.conf /etc/mboa/passerelle/sshd_config.d/
sudo sshd -t -f /etc/mboa/passerelle/sshd_config             # rien : la syntaxe est bonne
sudo systemctl reload mboa-passerelle
sudo sshd -T -f /etc/mboa/passerelle/sshd_config | grep -E 'passwordauth|kbdinteractive|permitroot|maxauthtries|logingrace|x11forwarding'
ssh -o BatchMode=yes -o PreferredAuthentications=none -p 2222 personne@127.0.0.1   # Permission denied (publickey).
```

Le piège : `Include` est **en tête** de `sshd_config`, et pour chaque réglage, **la première valeur lue
gagne**. Les fichiers de `sshd_config.d/` sont lus dans l'ordre alphabétique : `50-cloud-init.conf`
impose `PasswordAuthentication yes`, et modifier la fin de `sshd_config` ne sert à rien. Un fichier
`10-…` est lu avant lui : il gagne. Sur les vrais serveurs Ubuntu de l'hébergeur, `50-cloud-init.conf`
fait exactement le même coup.

## OPS-404 ★★ — Seul deploy entre sur la passerelle

La ligne `AllowUsers deploy` de [`10-durcissement.conf`](10-durcissement.conf), puis `reload`. On ne
touche ni au compte `stagiaire` ni à sa clé : c'est la passerelle qui refuse.

```bash
sudo ssh -i /var/lib/labo-tp04/stagiaire_ed25519 -p 2222 stagiaire@127.0.0.1 true   # Permission denied
sudo ssh -i /var/lib/labo-tp04/ci_ed25519 -p 2222 deploy@127.0.0.1 true             # entre toujours
```

## OPS-405 ★ — mboa-comptes commence comme un vrai script

La première ligne dit qui lance le script, la première commande le rend strict :

```bash
#!/usr/bin/env bash
# … les commentaires …
set -euo pipefail
```

```bash
head -5 /usr/local/bin/mboa-comptes
bash -n /usr/local/bin/mboa-comptes && echo "syntaxe ok"
```

## OPS-406 ★★ — mboa-comptes se relance sans rien casser

Le script d'origine tombait dans tous les pièges de `equipe.txt` (vois-les avec `cat -A
/opt/mboa/equipe.txt`) :

| Le piège | Ce que faisait `for login in $(grep -v '^#' $liste)` | La correction |
|---|---|---|
| un compte qui existe déjà | `useradd` échoue : avec `set -e`, le script s'arrête | `id -u "$login"` d'abord |
| `nadia^M` (ligne Windows) | crée le compte `nadia\r`, ou échoue | `tr -d '[:space:]'` retire le `\r` |
| `  koffi` (espaces) | marche par hasard (le `for` découpe aux espaces)… | les espaces sont retirés |
| `bertrand` sans retour à la ligne | `while read` seul l'oublierait | `\|\| [ -n "$ligne" ]` |
| les commentaires | `grep -v '^#'` ne voit pas `  # …` | `case "$login" in \#*)` après le nettoyage |

```bash
sudo install -m 755 mboa-comptes /usr/local/bin/mboa-comptes
sudo mboa-comptes; echo $?        # compte créé : awa … terminé   0
sudo mboa-comptes; echo $?        # déjà là : awa …     terminé   0
```

## OPS-407 ★★ — mboa-comptes s'arrête net si la liste manque

Le test au début du script : sans liste lisible, un message sur la **sortie d'erreur** (`>&2`) et
`exit 1`.

```bash
sudo mboa-comptes /nulle/part.txt; echo $?    # mboa-comptes : la liste « /nulle/part.txt » est introuvable…   1
```

Pourquoi `set -e` ne suffisait pas : dans `for login in $(grep … $liste)`, l'échec de `grep` est
**dans** `$( )` : la boucle reçoit une liste vide, ne fait rien, et le script finit sur `echo terminé`,
avec le code 0.

## OPS-408 ★★★ — La clé de la CI ne fait qu'une chose

Dans `/home/deploy/.ssh/authorized_keys`, des options **en tête** de la ligne de la clé :

```text
restrict,command="/usr/local/bin/mboa-deployer" ssh-ed25519 AAAA… ci@mboa-market
```

```bash
sudo sed -i 's|^ssh-ed25519|restrict,command="/usr/local/bin/mboa-deployer" ssh-ed25519|' /home/deploy/.ssh/authorized_keys
sudo ssh -i /var/lib/labo-tp04/ci_ed25519 -p 2222 deploy@127.0.0.1 'cat /etc/passwd'
# mboa-deployer : déploiement de Mboa Market sur …
# mboa-deployer : la commande demandée (cat /etc/passwd) est ignorée
sudo ssh -i /var/lib/labo-tp04/ci_ed25519 -p 2222 -o ExitOnForwardFailure=yes -R 127.0.0.1:0:127.0.0.1:9 deploy@127.0.0.1 true
# Error: remote port forwarding failed …
```

- `command="…"` : quelle que soit la commande demandée, c'est celle-ci qui se lance (la demande reste
  lisible dans `$SSH_ORIGINAL_COMMAND`).
- `restrict` : ni tunnel, ni redirection de port, ni agent, ni X11, ni terminal.

Une clé de robot n'a pas de phrase de passe (personne ne peut la taper) : on la limite donc au maximum,
et on la range dans un coffre (les secrets de GitHub Actions, au module 12).

## Recommencer de zéro

```bash
sudo labo-reinitialiser tp04      # ton travail est mis de côté, pas effacé
sudo labo-verifier tp04
```
