# Atelier · Les corrections des TP 4 et 5, puis le projet 1 : le déroulé du formateur

> 🎬 **Le déroulé de la séance**, tel que le formateur l'a suivi pendant le cours enregistré : ce qu'il dit,
> ce qu'il tape, et ce qui s'affiche. Pendant la formation, `centrale` était la machine du formateur, et
> chaque élève avait `prénom.formationdevops.xyz` ; chez toi, c'est **ta** machine de labo et **ton** domaine.
> Les commandes `bash tp.sh …` du formateur deviennent `sudo ./labo.sh …` ([DEMARRER.md](../../../DEMARRER.md)).

**Dimanche 15 novembre 2026 · 4 heures, dont 1 heure de pause · 22 diapos**

À la fin de l'atelier, chaque élève :

1. sait expliquer la correction de chaque ticket des TP 4 et 5, et pourquoi elle marche ;
2. a son dépôt GitHub `serveur-durci`, cloné sur sa VM, avec une CI verte ;
3. a un pare-feu actif, posé par son dépôt, sans s'être enfermé dehors ;
4. a commencé fail2ban et les mises à jour automatiques, et sait ce qui reste pour la semaine.

**Comment lire ce déroulé.** Chaque bloc a la même forme :

- **Le but** : ce qu'ils doivent avoir compris à la fin du bloc.
- **Tu dis** : l'explication, à dire avec tes mots.
- **Tu montres** : les commandes à taper. Après `#`, ce qui s'affiche ou ton commentaire.
- **Ils retiennent** : à répéter à la fin du bloc.

**Où taper** : **[centrale]** = ton terminal sur centrale (`ssh labo-centrale`) ; **[Git Bash]** = ton
ordinateur ; **[GitHub]** = ton navigateur, sur github.com.

**Ce qui a été testé.** Les corrections sont celles des corrigés `tp04.md` et `tp05.md`, testées sur
Ubuntu 24.04. Le projet 1 a été joué de bout en bout sur une VM Ubuntu 24.04 neuve, avec le TP 5 fait,
le vrai `tp.sh` et le chemin d'un élève, de 0/10 à 10/10 ; les sorties notées après `#` sont réelles.
Trois choses ont été remplacées dans le bac à sable : GitHub (un dépôt et une API de test, aux mêmes
adresses), Let's Encrypt (une autorité de test) et IPv6. La CI a été rejouée commande par commande,
pas sur un vrai GitHub : tu la vérifies avant l'atelier (étape 2 ci-dessous).

## Le plan

| Heure | Durée | Bloc | Diapos |
|---|---|---|---|
| 0:00 | 10 min | Accueil, les notes, le plan | 1–3 |
| 0:10 | 35 min | **La correction du TP 4** : le compte de la CI, SSH, le script | 4–7 |
| 0:45 | 45 min | **La correction du TP 5** : DNS, ports, reverse proxy, TLS, capture | 8–11 |
| 1:30 | 60 min | **Pause** | 12 |
| 2:30 | 10 min | Le projet 1 : ce qu'on construit | 13–15 |
| 2:40 | 15 min | P1-01 et P1-02, ensemble : le dépôt, le clone, la CI | 16 |
| 2:55 | 30 min | **P1-03 en direct** : le pare-feu, le filet, la deuxième session | 17–19 |
| 3:25 | 25 min | P1-04 et P1-05 : à eux (fail2ban, mises à jour) | 20 |
| 3:50 | 10 min | La suite, à retenir | 21–22 |

## Avant l'atelier (30 minutes)

1. **Les notes**, pour savoir par où commencer les corrections. Dans Git Bash :
   ```bash
   bash tp.sh notes tp04
   bash tp.sh notes tp05
   ```
   Note les deux ou trois tickets les plus rouges de chaque TP : tu passes plus de temps sur eux.
2. **Le modèle sur GitHub** (le détail est dans `corriges/projet1.md`) :
   - [GitHub] **New repository** : `serveur-durci`, **Public**, sans README.
   - [Git Bash], dans le dossier dézippé de `serveur-durci-modele.zip` :
     ```bash
     cd serveur-durci
     git init -b main
     git add .
     git add --chmod=+x deployer.sh outils/serveur-durci-deployer tests/configurations.sh tests/secrets.sh
     git commit -m "Modèle du projet 1"
     git remote add origin https://github.com/donaldte/serveur-durci.git
     git push -u origin main
     ```
     (La ligne `--chmod=+x` garde le droit d'exécution des scripts, que Windows perd en route.)
   - [GitHub] **Settings → General → Template repository** : coche la case.
   - [GitHub] **L'onglet Actions** : la CI du push doit être **verte**. Si elle est rouge, ouvre l'étape et envoie-moi le message : il faut la réparer avant que dix élèves ne la copient.
3. **Le kit sur les VM.** Dézippe `projet1-kit.zip` à côté de `tp.sh` : il ajoute `tp/projet1/`, met à jour le relais de `tp/tp04/` et `tp/tp05/`, et remplace `tp.sh` (le tableau des notes est aligné ; rien d'autre ne change). Puis :
   ```bash
   bash tp.sh installer projet1      # quelques secondes par machine
   bash tp.sh notes projet1          # tout le monde à 0/10
   ```
   Le modèle n'est pas `donaldte/serveur-durci` ? Écris le bon dans `tp/projet1/fichiers/modele` avant.
4. **Sur centrale**, pour la démo du filet : `sudo ufw disable`. Le pare-feu du cours 4 se coupe ; ses règles restent, et ton module les remettra au propre devant eux.
5. **Le message aux élèves**, la veille : venir avec leur compte GitHub (et son mot de passe, ou la double authentification sur le téléphone), et avoir fini le TP 5 jusqu'à OPS-506 si possible.
6. **Trois fenêtres** : [GitHub], [Git Bash], et `ssh labo-centrale`. Garde `corriges/serveur-durci/` ouvert à côté : tu y copies les modules pendant la démo.

> **En partage d'écran** : ni clé privée, ni `machines.csv`, ni `config.env`. Au défi P1-10, la clé privée de GitHub Actions ne s'affiche jamais : on colle son contenu dans un secret, sans la montrer.

---

# Partie 1 · Les corrections (0:00 → 1:30)

# 0:00 · Accueil, les notes, le plan (10 min) · diapos 1 à 3

**Le but** : démarrer à l'heure et montrer où en est chacun.

**Tu dis**

- 4 heures, une heure de pause au milieu. Avant la pause, on corrige les TP 4 et 5. Après, on construit le projet 1 : leur serveur, en code, sur GitHub.
- Montre `bash tp.sh notes tp04` et `bash tp.sh notes tp05` à l'écran (diapo 3), sans commenter les prénoms. Les colonnes rouges, ce sont les tickets qu'on va regarder de près.
- Ceux qui sont en retard sur le TP 5 : ils le font **pendant** la correction, en même temps que toi. Le projet 1 en a besoin (P1-07 rejoue le site du TP 5).

**Ils retiennent** : une correction, ce n'est pas la commande, c'est la raison. On demande toujours « pourquoi ça marche ? ».

---

# 0:10 · La correction du TP 4 (35 min) · diapos 4 à 7

Rappel du scénario : la CI de Mboa Market entre sur une **passerelle** (un deuxième sshd, sur 127.0.0.1:2222), sous un compte à elle, avec une clé qui ne fait qu'une chose. Toutes les commandes sont sur **[centrale]**, où le TP 4 est installé.

## 0:10 · OPS-401 et OPS-402 : le compte deploy, et sa clé (7 min) · diapo 4

**Le but** : un compte de service, c'est un compte sans mot de passe, qu'on ouvre par une clé.

**Tu montres**

```bash
sudo useradd -m -s /bin/bash deploy
sudo passwd -S deploy                  # deploy L … : verrouillé, c'est ce qu'on veut
sudo install -d -m 700 -o deploy -g deploy /home/deploy/.ssh
sudo install -m 600 -o deploy -g deploy /opt/mboa/cles/ci.pub /home/deploy/.ssh/authorized_keys
sudo ssh -i /var/lib/labo-tp04/ci_ed25519 -p 2222 deploy@127.0.0.1 'hostname; whoami'
```

**Tu dis**

- `useradd` ne donne pas de mot de passe : le compte est verrouillé (`L`). Les erreurs vues : `adduser` (il en demande un), `useradd` sans `-m` (pas de dossier), et surtout `passwd -d` : un mot de passe **vide** (`NP`), n'importe qui entre.
- `install` crée et règle en une commande : le mode, le propriétaire. `.ssh` en 700, `authorized_keys` en 600, tout à deploy. Sinon sshd refuse la clé **sans rien dire au client** : seul le journal le dit.

```bash
sudo journalctl -u mboa-passerelle -n 20      # « Authentication refused: bad ownership or modes »
```

**Ils retiennent** : un compte de service n'a pas de mot de passe ; une clé refusée, c'est le journal du serveur qui dit pourquoi.

## 0:17 · OPS-403 et OPS-404 : durcir la passerelle (10 min) · diapo 5

**Le but** : la règle de sshd, la première valeur lue gagne, et la méthode pour la vérifier.

**Tu montres**

```bash
sudo tee /etc/mboa/passerelle/sshd_config.d/60-durcissement.conf <<'EOF'
PasswordAuthentication no
KbdInteractiveAuthentication no
PermitRootLogin no
MaxAuthTries 3
LoginGraceTime 30
X11Forwarding no
AllowUsers deploy
EOF
sudo sshd -t -f /etc/mboa/passerelle/sshd_config
sudo sshd -T -f /etc/mboa/passerelle/sshd_config | grep -Ei '^(passwordauth|kbdinter|permitroot|maxauth|logingrace|x11forw|allowusers)'
# passwordauthentication yes      ← le piège : tout le reste a changé, pas lui
```

**Tu dis**

- Pourquoi `yes` reste : `50-cloud-init.conf` est lu **avant** `60-durcissement.conf`, et pour sshd, **la première valeur gagne**. Trois bonnes corrections : `no` dans `50-cloud-init.conf`, le supprimer, ou appeler son fichier `10-durcissement.conf`. C'est le piège des vraies images cloud : ils le retrouveront dans le projet 1 (le fichier s'appelle `10-…`).
- `sshd -T` montre la configuration **réelle**, après lecture de tous les fichiers : c'est elle qu'on vérifie, pas le fichier qu'on a écrit.
- OPS-404 : `AllowUsers deploy`. Supprimer le compte stagiaire ou sa clé, ce n'est pas la correction : demain, une autre clé apparaît. `DenyUsers stagiaire` non plus : les autres entrent encore.

```bash
sudo mv /etc/mboa/passerelle/sshd_config.d/60-durcissement.conf /etc/mboa/passerelle/sshd_config.d/10-durcissement.conf
sudo sshd -t -f /etc/mboa/passerelle/sshd_config && sudo systemctl reload mboa-passerelle
ssh -p 2222 -o PubkeyAuthentication=no personne@127.0.0.1                         # Permission denied (publickey).
sudo ssh -i /var/lib/labo-tp04/stagiaire_ed25519 -p 2222 stagiaire@127.0.0.1      # Permission denied (publickey).
```

- `systemctl reload` d'une configuration cassée : le service fait `sshd -t` avant, refuse, et continue avec l'ancienne. Toujours `sshd -t` d'abord.

**Ils retiennent** : sshd, la première valeur lue gagne ; on vérifie avec `sshd -T`, jamais en relisant son fichier.

## 0:27 · OPS-405, 406 et 407 : un vrai script (12 min) · diapo 6

**Le but** : les trois réflexes d'un script Bash de production : `set -euo pipefail`, se relancer sans casser, s'arrêter net et dire pourquoi.

**Tu dis**

- OPS-405 : `#!/usr/bin/env bash`, puis `set -euo pipefail`. Juste ça… et le script casse sur la vraie liste : `useradd: invalid user name 'nadia\r'`. C'est voulu : `set -e` montre l'erreur que le script cachait. `cat -A /opt/mboa/equipe.txt` montre le `^M` (une ligne venue de Windows).
- Les trois bugs de l'ancien script, et leur correction (diapo 6) :

| L'ancien script | Le problème | La correction |
|---|---|---|
| `for login in $(grep -v '^#' $liste)` | coupe aux espaces ; un `grep` qui rate ne compte pas | `while IFS= read -r login \|\| [ -n "$login" ]; do … done < "$liste"` |
| `useradd "$login"` à chaque fois | le deuxième passage échoue : le compte existe | `id -u "$login"` d'abord : « déjà là » |
| rien sur la liste absente | la boucle tourne zéro fois, code 0 | `[ -r "$liste" ] \|\| erreur "liste introuvable : $liste"` |

**Tu montres** (le script réparé, de `tp04.md`, à l'écran, puis)

```bash
sudo mboa-comptes; echo $?               # créé : … puis 0
sudo mboa-comptes; echo $?               # déjà là : … puis 0
sudo mboa-comptes /nulle/part.txt; echo $?   # mboa-comptes : liste introuvable : /nulle/part.txt, puis 1
```

- Le mot du jour : **idempotent**. Lancé deux fois, le même résultat, et pas d'erreur la deuxième fois. C'est **exactement** ce que fera le projet 1, pour tout le serveur.
- `login="${login//[[:space:]]/}"` enlève les espaces **et** le `\r`. `|| [ -n "$login" ]` attrape la dernière ligne sans retour.

**Ils retiennent** : `set -euo pipefail`, `while read` (pas `for $(…)`), vérifier avant d'agir, une erreur sur la sortie d'erreur avec un code différent de 0.

## 0:39 · OPS-408 : une clé qui ne fait qu'une chose (6 min) · diapo 7

**Le but** : brider une clé SSH, le geste de base du déploiement automatique.

**Tu montres**, dans `/home/deploy/.ssh/authorized_keys`, devant la clé, **sur la même ligne** :

```text
restrict,command="/usr/local/bin/mboa-deployer" ssh-ed25519 AAAA… ci@mboa-market
```

```bash
sudo ssh -i /var/lib/labo-tp04/ci_ed25519 -p 2222 deploy@127.0.0.1 'cat /etc/shadow'
# mboa-deployer : la commande demandée (cat /etc/shadow) est ignorée
sudo ssh -i /var/lib/labo-tp04/ci_ed25519 -p 2222 -o ExitOnForwardFailure=yes -R 0:127.0.0.1:22 deploy@127.0.0.1 true
# Error: remote port forwarding failed for listen port 0
```

**Tu dis**

- `restrict` coupe tout : tunnels, agent, X11, terminal. `command=` remplace ce que le client demande, qui reste lisible dans `SSH_ORIGINAL_COMMAND`.
- Si on vole la clé de la CI, on peut… lancer un déploiement. C'est tout. Annonce-le : le défi du projet 1 (P1-10), c'est cette ligne, pour GitHub Actions, sur leur vrai serveur.

**Ils retiennent** : une clé de robot est toujours bridée : `restrict,command="…"`.

---

# 0:45 · La correction du TP 5 (45 min) · diapos 8 à 11

Ceux qui n'ont pas fini le font **maintenant**, en même temps que toi : la boucle, c'est « je montre → vous faites → `sudo labo-verifier tp05` ». Tu montres sur [centrale] ; eux sur leur VM.

## 0:45 · OPS-501 : la résolution, de la racine à l'IP (8 min) · diapo 8

**Le but** : savoir raconter une résolution DNS avec les vrais noms.

**Tu montres**

```bash
dig +trace +nodnssec diane.formationdevops.xyz
```

**Tu dis**, en lisant les quatre blocs de la sortie, un par un (la ligne `;; Received … from` dit qui a répondu) :

1. un serveur racine (`a.root-servers.net`…) ne connaît pas le nom, mais il sait qui gère `.xyz` : une **délégation** (des `NS`) ;
2. un serveur de `.xyz` (`x.nic.xyz`…) renvoie vers ceux de `formationdevops.xyz` : `dns1.registrar-servers.com` et `dns2…` (Namecheap) ;
3. `dns1.registrar-servers.com` connaît la zone : l'enregistrement `A`, avec son TTL (300 secondes) ;
4. le résolveur garde la réponse 300 secondes en cache.

Montre un `resolution.txt` qui passe (celui de `tp05.md`) : quatre lignes, un serveur de chaque niveau, l'IP. L'erreur fréquente : recopier la sortie de `dig` sans phrase ; le vérificateur demande « qui demande, qui répond, et ce qu'il répond ».

**Ils retiennent** : racine → TLD → serveur de la zone → l'IP, puis le cache pendant le TTL.

## 0:53 · OPS-502 et OPS-507 : écouter en local (7 min) · diapo 9

**Tu montres**

```bash
sudo ss -tlnp                       # 0.0.0.0:9000 … python3 : ouvert à tous
sudo sed -i 's/^MBOA_ADRESSE=.*/MBOA_ADRESSE=127.0.0.1/' /etc/mboa/admin.conf
sudo systemctl restart mboa-admin
sudo ss -tlnp 'sport = :9000'       # 127.0.0.1:9000
sudo ss -ulnp                       # 0.0.0.0:8125 : l'UDP, que ss -t ne montre pas
sudo sed -i 's/^MBOA_ADRESSE=.*/MBOA_ADRESSE=127.0.0.1/' /etc/mboa/metriques.conf
sudo systemctl restart mboa-metriques
echo ping | nc -u -w1 127.0.0.1 8125     # pong
```

**Tu dis**

- 0.0.0.0, c'est « toutes les cartes réseau », donc Internet. 127.0.0.1, c'est la machine seule.
- Arrêter le service ne compte pas : la console doit rester utilisable. Pour l'ouvrir depuis chez soi : un tunnel, `ssh -L 9000:127.0.0.1:9000 labo`, puis `http://localhost:9000` sur son ordinateur.
- Le piège d'OPS-507 : `ss -tlnp` ne montre que le TCP. Ceux qui l'ont raté cherchaient avec `-t`.
- Pourquoi pas un pare-feu à la place ? Il faut **les deux** : le service n'écoute que là où il doit, et le pare-feu en plus. Le pare-feu, c'est tout à l'heure, dans le projet.

**Ils retiennent** : `ss -tlnp` et `ss -ulnp` ; un service interne écoute sur 127.0.0.1.

## 1:00 · OPS-503 et OPS-504 : nginx devant la boutique (10 min) · diapo 10

**Tu montres** le fichier de `tp05.md` (`/etc/nginx/sites-available/mboa`), puis :

```bash
sudo ln -s /etc/nginx/sites-available/mboa /etc/nginx/sites-enabled/
sudo nginx -t && sudo systemctl reload nginx
sudo sed -i 's/^MBOA_ADRESSE=.*/MBOA_ADRESSE=127.0.0.1/' /etc/mboa/boutique.conf
sudo systemctl restart mboa-boutique
curl -s http://diane.formationdevops.xyz/whoami
```

**Tu dis**

- Les trois messages qu'ils ont eus : la page par défaut de nginx (pas de `server_name`, ou le lien oublié dans `sites-enabled`) ; **502 Bad Gateway** (nginx n'arrive pas à la boutique : elle est arrêtée, ou pas sur 8080) ; « la boutique écoute encore sur 0.0.0.0 » (on la joignait sans passer par nginx).
- OPS-504 : sans `proxy_set_header`, la boutique croit que tous ses clients sont 127.0.0.1, et qu'elle s'appelle `127.0.0.1:8080`. Les quatre lignes : `Host $host`, `X-Real-IP $remote_addr`, `X-Forwarded-For $proxy_add_x_forwarded_for`, `X-Forwarded-Proto $scheme`.
- `nginx -t` avant chaque `reload`, toujours.

**Ils retiennent** : nginx reçoit, l'appli écoute en local, et nginx lui dit qui demande (`X-Forwarded-*`).

## 1:10 · OPS-505 et OPS-506 : HTTPS (10 min) · diapo 10

**Tu montres**

```bash
sudo certbot --nginx -d diane.formationdevops.xyz --dry-run           # l'essai, hors des limites
sudo certbot --nginx -d diane.formationdevops.xyz --redirect -m <e-mail> --agree-tos
openssl s_client -connect diane.formationdevops.xyz:443 -servername diane.formationdevops.xyz < /dev/null 2> /dev/null | grep -E 'subject=|issuer=|Verify return code'
curl -sI http://diane.formationdevops.xyz/ | head -3      # 301 Moved Permanently, Location: https://…
```

**Tu dis**

- Let's Encrypt vérifie que le nom est à nous en venant chercher un fichier sur **le port 80** : c'est pour ça que le 80 restera ouvert dans le projet, même avec HTTPS partout.
- Les erreurs vues : un certificat de test (`--staging`), auto-signé, ou `cert.pem` au lieu de `fullchain.pem` (il manque l'intermédiaire : le navigateur de l'élève passe, celui d'un client non).
- OPS-506 : une 302 est refusée. Vers HTTPS, la redirection est **permanente** (301) : le navigateur et les moteurs de recherche la retiennent.
- Le certificat expire dans 90 jours ; certbot le renouvelle tout seul : `systemctl list-timers | grep certbot`.

**Ils retiennent** : `--dry-run` d'abord ; `fullchain.pem` ; une redirection vers HTTPS est une 301.

## 1:20 · OPS-508 : une requête de bout en bout (10 min) · diapo 11

**Tu montres** [centrale] puis [Git Bash] :

```bash
mkdir -p ~/tp05                                                        # [centrale]
sudo tcpdump -i any -nn -w ~/tp05/capture.pcap 'tcp port 443'        # [centrale], laisse tourner
curl -v https://centrale.formationdevops.xyz/                          # [Git Bash], pendant ce temps
tcpdump -nn -r ~/tp05/capture.pcap | head                              # [centrale], après Ctrl+C : SYN, SYN-ACK, ACK
tcpdump -nn -A -r ~/tp05/capture.pcap | grep -m1 formationdevops      # le SNI, en clair
```

**Tu dis**, en suivant la sortie de `curl -v` : la résolution, `Connected to … port 443`, la poignée de main TLS (le ClientHello porte le nom **en clair** : le SNI), le certificat vérifié, puis `GET /` avec `Host:`, et la réponse de la boutique à travers nginx.

- La question clé : l'adresse que la VM voit n'est **pas** celle que leur ordinateur affiche (192.168.x.x). C'est l'IP publique de leur box : le NAT.
- L'extension `.pcap` : le profil AppArmor d'Ubuntu ne laisse tcpdump écrire que ces fichiers-là.

**Ils retiennent** : DNS, TCP, TLS, HTTP, nginx, l'appli : une panne casse une de ces étapes, on les vérifie dans l'ordre.

À la fin du bloc : `bash tp.sh notes tp05` à l'écran. Ceux qui ne sont pas à 6/8 (OPS-501 à 507) finissent cette semaine.

---

# 1:30 · Pause (1 heure) · diapo 12

Pendant la pause, ceux qui veulent : vérifier qu'ils sont connectés à GitHub dans leur navigateur. C'est tout ce qu'il faut pour la suite.

---

# Partie 2 · Le projet 1 (2:30 → 4:00)

# 2:30 · Ce qu'on construit (10 min) · diapos 13 à 15

**Le but** : comprendre l'idée avant de taper : le dépôt **décrit** le serveur.

**Tu dis**

- Jusqu'ici, on a tout fait à la main : le site, le certificat, les comptes. Une VM réinstallée, et tout est à refaire. En entreprise, un serveur se décrit en **code**, dans un dépôt Git, et une commande le remet dans l'état décrit. C'est ce qu'on construit, sur leur VM, avec ce qu'ils connaissent déjà : Bash, systemd, SSH, nginx.
- Diapo 14, le schéma : leur ordinateur → `git push` → GitHub → la CI teste → le serveur récupère et déploie. Le serveur ne se modifie **que** par GitHub.
- Diapo 15, les trois idées du projet :
  1. **Idempotent** : `deployer.sh` vérifie avant d'agir. Deux fois de suite : le deuxième passage dit « Rien à changer ». C'est `mboa-comptes` du TP 4, pour tout le serveur.
  2. **Testé avant d'être posé** : `sshd -t`, `nginx -t`… Si le test échoue, l'ancien fichier revient. La CI fait les mêmes tests à chaque push.
  3. **Rien de secret sur GitHub** : `config.env` (leur e-mail) reste sur le serveur ; la CI cherche les clés privées.
- Le dépôt est **public** : c'est leur vitrine. Un recruteur ouvre le README, voit le badge vert, ouvre `https://diane.formationdevops.xyz`.
- Les 10 tickets (diapo 15) : aujourd'hui P1-01 à P1-05 ; le reste cette semaine.

**Tu montres** [GitHub] le modèle (`donaldte/serveur-durci`) : l'arbre des fichiers, puis `lib/commun.sh` en haut, la liste des outils. Dis-le : `faire`, c'est la seule fonction à retenir. Tout changement passe par elle : il est compté, écrit au journal, et seulement montré en mode `--essai`.

**Ils retiennent** : le dépôt décrit le serveur ; on modifie le dépôt, jamais le serveur.

# 2:40 · P1-01 et P1-02, ensemble (15 min) · diapo 16

**Le but** : chacun a son dépôt, cloné sur sa VM, déployé une fois, avec une CI verte.

**Tu montres** d'abord, chacun le fait ensuite, étape par étape :

1. [GitHub] Sur le modèle : **Use this template → Create a new repository**. Nom : `serveur-durci` (toi : `serveur-durci-centrale`). **Public**. Create.
2. [GitHub] L'onglet **Actions** de leur nouveau dépôt : la CI tourne déjà (Qualité du code, Configurations, Déploiement). Elle doit finir verte.
3. [centrale] (eux : `ssh labo`) :

```bash
sudo git clone https://github.com/donaldte/serveur-durci-centrale.git /opt/serveur-durci
cd /opt/serveur-durci
sudo cp config.env.exemple config.env
sudo nano config.env                  # EMAIL="…"
sudo ./deployer.sh
# Déploiement de centrale.formationdevops.xyz (commit …, par root)
# == Base
#    ~ /usr/local/sbin/serveur-durci-deployer
# == SSH
#    pas encore écrit (ticket P1-06)
# …
# ✓ Fait : 1 changement(s). Relance-le : le deuxième passage doit dire « Rien à changer ».
sudo ./deployer.sh
# ✓ Rien à changer : le serveur est déjà comme le dit le dépôt.
sudo labo-verifier projet1            # P1-01 ✓, P1-02 ✓ quand la CI est verte
```

**Tu dis**

- Le clone se fait en **HTTPS**, sans mot de passe : le dépôt est public, et le serveur n'a pas besoin d'écrire sur GitHub. Il ne fait que lire.
- `config.env` n'est pas dans Git : regarde `.gitignore`. `git status` ne le montre même pas.
- Les messages qu'ils peuvent avoir : « c'est le modèle du formateur » (ils ont cloné le tien) ; « pas de config.env » ; « GitHub ne donne pas la branche main » (dépôt privé).

**Ils retiennent** : le serveur lit GitHub ; `config.env` reste sur le serveur.

# 2:55 · P1-03 en direct : le pare-feu (30 min) · diapos 17 à 19

**Le but** : écrire leur premier module, et activer un pare-feu sur un vrai serveur sans s'enfermer dehors.

**Tu dis** (diapo 17) : c'est le module le plus dangereux, alors on le fait ensemble. Rappel du cours 4 : le 22 d'abord, un filet, une deuxième session. Le filet est déjà écrit dans `lib/commun.sh` (`activer_pare_feu`) : leur travail, ce sont les règles.

**Tu montres** [GitHub] : ouvre `modules/20-pare-feu.sh` dans ton dépôt, le crayon (« Edit »), et écris-le **bloc par bloc**, en lisant les commentaires « Ce module doit » (le module complet est dans `corriges/serveur-durci/modules/20-pare-feu.sh`) :

1. `paquets ufw` ;
2. le garde-fou : `22/tcp` doit être dans `PORTS`, sinon `erreur` ;
3. les politiques par défaut, lues dans `/etc/default/ufw` avant d'agir (diapo 18) ;
4. les règles : `ufw show added` donne la liste ; on **ouvre d'abord**, on **retire ensuite** ;
5. l'activation, seulement dans un terminal (`[ -t 0 ]`) : la CI, elle, ne doit jamais activer un pare-feu sans personne pour confirmer.

Efface la ligne « À FAIRE », **Commit changes** sur main. Regarde la CI passer au vert (ShellCheck relit le module). Puis :

```bash
sudo serveur-durci-deployer
# == Pare-feu (ufw)
#    ~ ufw : 22/tcp ouvert
#    ~ ufw : 80/tcp ouvert
#    ~ ufw : 443/tcp ouvert
#    ~ ufw : règle retirée (ufw allow OpenSSH)          ← sur centrale : les règles du cours 4
#    ~ ufw : règle retirée (ufw allow 80,443/tcp)
#    ~ filet armé : ufw se coupera tout seul dans 5 minutes, sauf si tu confirmes
#    ~ ufw activé
# …
# Le pare-feu est actif, et le filet est armé : il le coupera tout seul dans 5 minutes.
#   1. Garde cette session ouverte.
#   2. Ouvre un NOUVEAU terminal et connecte-toi : ssh labo
#   3. Ça marche ? Dans le nouveau terminal : sudo /opt/serveur-durci/deployer.sh --confirmer
```

Ouvre un **deuxième** terminal (`ssh labo-centrale`) : tu entres. Alors seulement :

```bash
sudo /opt/serveur-durci/deployer.sh --confirmer
# ✓ Filet désarmé : le pare-feu reste actif.
sudo ufw status verbose
# Status: active
# Default: deny (incoming), allow (outgoing), deny (routed)
# 22/tcp   ALLOW IN   Anywhere
# 80/tcp   ALLOW IN   Anywhere
# 443/tcp  ALLOW IN   Anywhere
```

Maintenant **à eux** (15 minutes) : le même module dans leur dépôt, commit, CI verte, `sudo serveur-durci-deployer`, deuxième session, `--confirmer`. Toi, `bash tp.sh notes projet1` toutes les 5 minutes, à l'écran.

**Puis montre la dérive** (diapo 19) : une règle ajoutée à la main, que le dépôt retire.

```bash
sudo ufw allow 9000/tcp
sudo /opt/serveur-durci/deployer.sh --essai
#    ~ (essai) ufw : règle retirée (ufw allow 9000/tcp)
# ~ 1 changement(s) à faire. Pour les appliquer : sudo ./deployer.sh
sudo serveur-durci-deployer           # la règle est retirée : le dépôt décrit le serveur
```

**Tu dis**

- `--essai` montre l'écart entre le serveur et le dépôt, sans rien changer. En entreprise, on le lance toutes les nuits : c'est la détection de dérive.
- Un élève enfermé dehors malgré tout : il attend 5 à 6 minutes, le filet rouvre. Sinon, toi, avec ta clé (`ssh labo-<prénom>`), puis `sudo ufw disable`.

**Ils retiennent** : le 22 d'abord, un filet, une deuxième session ; ce qui n'est pas dans le dépôt disparaît.

# 3:25 · P1-04 et P1-05 : à eux (25 min) · diapo 20

**Le but** : écrire deux modules seuls, avec la méthode qu'ils viennent de voir.

**Tu dis** : chaque module a deux morceaux : le fichier de configuration (dans `fichiers/`) et le module qui le pose. Ce qu'ils doivent contenir est écrit dans les commentaires « À FAIRE ». À chaque push, la CI teste leurs fichiers (l'étape **Configurations**) avec le programme qui les lira :

```text
  ✓ fichiers/fail2ban/serveur-durci.local
  · fichiers/apt/52serveur-durci : pas encore écrit
  ✗ fichiers/nginx/site.conf : nginx le refuse
      [emerg] unknown directive "proxy_pas" in …/sites-enabled/site:38
```

Rouge ? Ils lisent le message, corrigent, poussent. S'ils déploient quand même, `poser_teste` refuse le fichier et remet l'ancien : le serveur ne casse pas.

Toi, tu circules. Les erreurs que le vérificateur explique (testées) :

| Ce qu'ils ont écrit | Ce que dit `sudo labo-verifier projet1` |
|---|---|
| `bantime = 10m` | « un bannissement doit durer au moins 1 heure (bantime = 1h) : ici 600 secondes » |
| pas de ligne `Automatic-Reboot` | « écris ta décision pour le redémarrage automatique … et pourquoi dans docs/decisions.md » |
| un `;` oublié dans le fichier apt | le déploiement s'arrête : « refusé par « apt-config dump » : l'ancien est remis. … Extra junk after value » |
| la ligne « À FAIRE » encore là | « … dit encore « À FAIRE » » |

**Tu montres** à la fin, sur [centrale], le moment fort : de vrais robots, bannis.

```bash
sudo fail2ban-client status sshd
# |- Total failed:   …
# `- Banned IP list: …        ← au bout d'une heure, des adresses du monde entier
```

**Tu dis** : on n'entre que par clé, donc ces robots échouent tous. fail2ban les fait taire, et le journal reste lisible. **Personne n'essaie de se faire bannir pour voir** : fail2ban coupe toutes les sessions de l'adresse, pendant une heure.

**Ils retiennent** : apt, le dernier fichier lu gagne ; sshd, le premier ; on teste un fichier avant de le poser.

# 3:50 · La suite, à retenir (10 min) · diapos 21 et 22

**Tu dis**

- Cette semaine : P1-06 (SSH), P1-07 (leur site du TP 5, rejoué par le dépôt), P1-08 (deux déploiements), P1-09 (le README, la licence, leurs choix). Le défi, P1-10 : chaque push se déploie tout seul, avec la clé bridée du TP 4.
- La note : `sudo labo-verifier projet1`, et toi `bash tp.sh notes projet1`.
- Le README, c'est leur vitrine : l'adresse de leur serveur, le badge vert, leurs choix dans `docs/decisions.md`. C'est ce qu'ils montreront en entretien.
- Diapo 22, à retenir :
  1. Le serveur ne change que par le dépôt.
  2. Un déploiement se relance sans risque : le deuxième passage ne change rien.
  3. Une configuration se teste avant d'être posée.
  4. Le 22 d'abord, un filet, une deuxième session.
  5. Rien de secret sur GitHub.

---

## Si ça coince

| Ce qui arrive | Quoi faire |
|---|---|
| La CI du modèle est rouge avant l'atelier | ouvre l'étape rouge, copie le message ; en attendant, les élèves avancent sur leur VM (`sudo ./tests/configurations.sh` fait les mêmes tests) |
| « c'est le modèle du formateur » | ils ont cloné ton modèle : `sudo mv /opt/serveur-durci /tmp/`, puis le clone de **leur** dépôt |
| « GitHub ne donne pas la branche main » | le dépôt est privé : Settings → General → Danger Zone → Change visibility → Public |
| « le dépôt du serveur a été modifié à la main » | `sudo git -C /opt/serveur-durci checkout -- .`, puis refaire la modification dans le dépôt GitHub |
| « un autre déploiement tourne déjà » | un déploiement est en cours (ou la CI) : attendre une minute |
| Un élève enfermé dehors | le filet rouvre en 5 à 6 minutes ; sinon `ssh labo-<prénom>` avec ta clé, `sudo ufw disable` ; en dernier recours, la console de l'hébergeur |
| Un élève banni par fail2ban (`Connection refused`) | depuis une autre adresse (le partage de connexion du téléphone), ou toi : `sudo fail2ban-client set sshd unbanip <son IP>` |
| `impossible de lire la CI : GitHub limite les questions` | l'API de GitHub répond 60 fois par heure et par adresse sans compte : attendre quelques minutes (une CI verte est gardée en mémoire) |
| Un élève veut tout recommencer | `bash tp.sh reinitialiser projet1 <prénom>` : pare-feu coupé, fichiers du dépôt retirés et gardés dans `/root`, `/opt/serveur-durci` mis de côté |
| `labo-verifier` ne connaît pas `projet1` | `bash tp.sh installer projet1 <prénom>` |

## Si on te pose la question

- **« Pourquoi pas Ansible ? »** C'est la suite, et la même idée : décrire l'état voulu, appliquer seulement ce qui manque. Ansible le fait pour cent serveurs, avec des modules tout faits. Ici, on l'écrit en Bash pour voir ce qu'il y a dessous : chaque `faire` de `lib/commun.sh`, c'est un « changed » d'Ansible.
- **« Pourquoi ufw et pas nftables ? »** ufw écrit des règles nftables (`sudo nft list ruleset`). Il est plus lisible, et le format de `ufw show added` se compare facilement : c'est ce dont le module a besoin.
- **« Un dépôt public, ce n'est pas dangereux ? »** Pas si rien de secret n'y est : la configuration d'un serveur bien fait se montre. Ce qui doit rester secret (l'e-mail, l'adresse de la maison, les clés privées) est dans `config.env` et dans les secrets de GitHub. `tests/secrets.sh` le vérifie à chaque push.
- **« Et si quelqu'un pousse du code malveillant ? »** Avec le déploiement continu, qui pousse sur main devient root sur le serveur : on protège main (Settings → Branches) et son compte (double authentification). C'est écrit dans `docs/decisions.md`.
- **« Pourquoi pas de redémarrage automatique ? »** Un serveur seul qui redémarre, c'est le site coupé. Derrière un répartiteur de charge, avec plusieurs serveurs, on le fait la nuit (`Automatic-Reboot "true"`, `Automatic-Reboot-Time "04:00"`).

## Le plan de secours si tu es en retard

- **Corrections trop longues** : OPS-401/402 et OPS-506/507 en une phrase chacun ; garde 403 (la première valeur gagne), 406 (idempotent) et 503/504 (le reverse proxy), qui servent dans le projet.
- **P1-03 trop long** : tu fais la démo, ils copient le module complet depuis l'écran, et le comprennent ensuite en lisant les commentaires. Le filet et la deuxième session, eux, ne se sautent pas.
- **P1-04 et P1-05** passent à la semaine : ils ont les tickets et le vérificateur. Garde 5 minutes pour la diapo 22.
