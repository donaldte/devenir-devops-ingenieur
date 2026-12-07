# Corrigé du TP 2 — Mboa Market, semaine 2

> **Essaie d'abord sans regarder.** Fais le TP, vérifie avec `sudo labo-verifier tp02`, et ne viens ici
> qu'après, ou quand tu bloques vraiment. Ce corrigé a été écrit pour le formateur de la formation :
> quand il parle de « centrale » (sa machine) ou des « élèves », lis « ta machine » et « toi ».

## OPS-201 ★ — Le serveur rame

```bash
uptime                                    # load average qui monte
top                                       # P pour trier par processeur : mboa-miniatures en tête
ps aux --sort=-%cpu | head -5
ps -o pid,user,etime,cmd -p <PID>         # mboa, depuis l'installation du TP
sudo kill <PID>                           # SIGTERM : il s'arrête
uptime                                    # la charge sur 1 minute redescend
```

Autre solution, plus fine : `systemctl status <PID>` montre que c'est l'unité temporaire `mboa-miniatures.service`. `sudo systemctl stop mboa-miniatures` l'arrête aussi.

**Erreurs fréquentes**
- `kill -9` d'emblée. Ça marche ici, mais c'est le mauvais réflexe : on demande d'abord.
- `kill` sans `sudo` : « Operation not permitted », car le processus appartient à `mboa`.
- `pkill -f mboa` : tue aussi l'API et l'indexeur. On vérifie toujours avec `pgrep -a` avant.

**Message à faire passer.** On identifie avant d'agir : quoi, à qui, depuis quand. Et on note le PID et l'utilisateur dans le journal.

## OPS-202 ★ — Les outils de l'équipe

```bash
sudo apt update
sudo apt install -y htop ncdu
dpkg -L ncdu | grep bin                   # /usr/bin/ncdu
```

**Erreurs fréquentes**
- Oublier `apt update` sur une machine neuve : « Unable to locate package ncdu ».
- Confondre `apt update` (la liste des paquets) et `apt upgrade` (installer les nouvelles versions).

## OPS-203 ★★ — L'API ne démarre plus

Les deux erreurs du fichier, dans l'ordre où le journal les montre :

1. `ExecStart=/usr/bin/python api.py`. Ubuntu 24.04 n'a que `python3` : `status=203/EXEC`.
2. Une fois la première corrigée : `WorkingDirectory=/srv/mboamarket/ap`, au lieu de `app`, donne `status=200/CHDIR`.

```bash
systemctl status mboa-api                 # status=203/EXEC, Process: …/usr/bin/python…
sudo journalctl -u mboa-api -n 30 --no-pager
ls /usr/bin/python*                       # python3 seulement
sudo nano /etc/systemd/system/mboa-api.service      # ExecStart=/usr/bin/python3 api.py
sudo systemctl daemon-reload
sudo systemctl reset-failed mboa-api      # le compteur de redémarrages (start-limit)
sudo systemctl restart mboa-api
systemctl status mboa-api                 # maintenant status=200/CHDIR
ls -d /srv/mboamarket/ap*                 # le dossier s'appelle app
sudo nano /etc/systemd/system/mboa-api.service      # WorkingDirectory=/srv/mboamarket/app
sudo systemctl daemon-reload && sudo systemctl restart mboa-api
sudo systemctl enable mboa-api
curl http://127.0.0.1:8080/sante          # OK Mboa Market API
ps -o user,cmd -C python3                 # mboa
```

Le service s'arrête de lui-même après trois échecs en une minute (`StartLimitBurst=3`) : c'est pour ça qu'il faut `reset-failed`, ou attendre une minute.

**Erreurs fréquentes**
- Corriger le fichier sans `daemon-reload` : systemd l'avertit (« changed on disk »), et relance l'ancienne version.
- Remplacer `User=mboa` par root « pour que ça marche » : le vérificateur le refuse.
- Le démarrer sans `enable` : il tourne, mais il ne revient pas au prochain redémarrage.

**Message à faire passer.** Le journal donne la cause : on ne devine pas. Et on corrige une seule chose à la fois.

## OPS-204 ★★ — La sauvegarde toutes les 5 minutes

`/usr/local/bin/mboa-sauvegarde` (`sudo chmod +x`) :

```bash
#!/bin/bash
set -euo pipefail
mkdir -p /var/backups/mboamarket
copie="/var/backups/mboamarket/commandes-$(date +%Y%m%d-%H%M).csv"
cp /srv/mboamarket/data/commandes.csv "$copie"
echo "Sauvegarde faite : $copie"
```

`/etc/systemd/system/mboa-sauvegarde.service` :

```ini
[Unit]
Description=Sauvegarde des commandes de Mboa Market

[Service]
Type=oneshot
ExecStart=/usr/local/bin/mboa-sauvegarde
```

`/etc/systemd/system/mboa-sauvegarde.timer` :

```ini
[Unit]
Description=Sauvegarde des commandes, toutes les 5 minutes

[Timer]
OnCalendar=*:0/5
Persistent=true

[Install]
WantedBy=timers.target
```

```bash
systemd-analyze calendar '*:0/5'          # Next elapse : dans moins de 5 minutes
sudo systemctl daemon-reload
sudo systemctl enable --now mboa-sauvegarde.timer
sudo systemctl start mboa-sauvegarde.service        # un premier passage tout de suite
systemctl list-timers mboa-sauvegarde*
sudo journalctl -u mboa-sauvegarde.service  # « Sauvegarde faite : … »
ls -l /var/backups/mboamarket/
```

Une autre solution acceptée : `OnBootSec=1min` et `OnUnitActiveSec=5min` à la place d'`OnCalendar`. Le vérificateur regarde que le prochain passage tombe dans les 5 minutes.

**Erreurs fréquentes**
- Activer le service au lieu du timer : `enable mboa-sauvegarde.service` ne planifie rien.
- Un script sans `#!/bin/bash` ou sans `chmod +x` : `status=203/EXEC`.
- `OnCalendar=*:5` : ce n'est pas toutes les 5 minutes, c'est à la 5e minute de chaque heure. `systemd-analyze calendar` le montre.
- Un nom de fichier avec des `:` (`date +%T`) : ça marche, mais c'est pénible à manipuler. On suit le format demandé.

**Message à faire passer.** Une sauvegarde qu'on n'a jamais vu tourner n'existe pas. On lit le journal et on vérifie la copie.

## OPS-205 ★★ — Incident : la transaction en échec

```bash
sudo journalctl -t mboa-paiement                    # une quarantaine de lignes
sudo journalctl -t mboa-paiement -p err             # une seule : « Transaction TX-… en échec »
echo "TX-48213" > ~/incident-paiement.txt           # (le numéro de sa machine)
```

Le piège : plusieurs lignes contiennent « refusée » (des paniers abandonnés, en info), et cinq sont des avertissements. `grep refus` ou `grep -i erreur` ne suffisent pas. C'est le filtre de priorité qui donne la réponse.

**Erreurs fréquentes**
- `journalctl` sans `sudo` : on ne voit que les messages de son propre compte, et journalctl le signale (« Hint: You are currently not seeing messages from other users and the system »).
- Écrire plusieurs numéros dans le fichier : le vérificateur demande la bonne transaction, et elle seule.
- Écrire le fichier avec `sudo` dans `/root` au lieu de son home.

**Message à faire passer.** Les priorités servent à ça : en incident, `-p err` d'abord. Et la date de la ligne donne l'heure exacte, pour le post-mortem.

## OPS-206 ★★★ — Défi : le disque se remplit

```bash
df -h /
sudo du -sh /srv/mboamarket/exports/* | sort -h      # 2026-03 pèse 300 Mo
sudo du -ah /srv/mboamarket/exports | sort -h | tail -3
# ou : sudo ncdu /srv/mboamarket/exports
sudo rm "/srv/mboamarket/exports/2026-03/.tmp/rapport annuel (copie).csv"
df -h /                                   # la place n'est PAS revenue
sudo lsof +L1                             # python3 (mboa-indexeur) le garde ouvert : (deleted)
systemctl status <PID>                    # c'est mboa-indexeur.service
sudo systemctl restart mboa-indexeur      # il relâche le fichier
df -h /                                   # les 300 Mo sont revenus
```

Une autre solution : vider le fichier avant de le supprimer, avec `sudo truncate -s 0 "…"`. La place revient tout de suite, sans redémarrer quoi que ce soit.

**Erreurs fréquentes**
- `ls` ne montre rien : le dossier `.tmp` est caché. Il faut `ls -la` ou `du -a`.
- `rm /srv/…/rapport annuel (copie).csv` sans guillemets : bash découpe le nom aux espaces, et refuse les parenthèses.
- `rm -rf exports/2026-03`, ou tout `exports/` : les exports des clients disparaissent. Le vérificateur compte les 1500 fichiers.
- `systemctl stop` ou `disable` de l'indexeur : la place revient, mais l'application perd un service. Le vérificateur demande qu'il tourne.

**Message à faire passer.** `df` compte les blocs réservés sur le disque, et `du` additionne les fichiers qu'il voit. Un fichier supprimé mais encore ouvert, `du` ne le voit plus, alors que ses blocs sont toujours réservés. C'est un incident classique en production, avec les journaux d'application. D'où le réflexe : `truncate`, pas `rm`, sur un journal ouvert.

## Recommencer de zéro

```bash
sudo labo-reinitialiser tp02      # ton travail est mis de côté, pas effacé
sudo labo-verifier tp02
```
