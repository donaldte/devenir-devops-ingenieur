# Projet 1 · Ton serveur durci et automatisé : le corrigé

> **Essaie d'abord sans regarder.** Fais le TP, vérifie avec `sudo labo-verifier projet1`, et ne viens ici
> qu'après, ou quand tu bloques vraiment. Ce corrigé a été écrit pour le formateur de la formation :
> quand il parle de « centrale » (sa machine) ou des « élèves », lis « ta machine » et « toi ».

Le projet complet est à côté : [`serveur-durci/`](serveur-durci/).


## Ce que fait le kit sur les machines

| Quoi | Où |
|---|---|
| les tickets | `/opt/mboa/TICKETS-PROJET1`, et à la connexion (`/etc/update-motd.d/99-labo-projet1`) |
| le vérificateur | `/usr/local/lib/labo-projet1/verifier`, appelé par `sudo labo-verifier projet1` |
| le nom du modèle | `/var/lib/labo-projet1/modele` |

Le kit ne touche ni au pare-feu, ni à SSH, ni à nginx : c'est le dépôt de l'élève qui le fait.

- **Une mise à jour** (`tp.sh installer projet1` relancé) ne change rien au serveur de l'élève.
- **La remise à zéro** (`sudo ./labo.sh reinitialiser projet1`) coupe ufw et le filet, retire
  les fichiers posés par le dépôt (SSH, sudo, fail2ban, apt ; chacun est gardé dans `/root/…avant-<date>`),
  met `/opt/serveur-durci` et le journal de côté. nginx, les certificats et les paquets restent.

## Le dépôt, en une page

| Fichier | Rôle | Complet dans le modèle ? |
|---|---|---|
| `deployer.sh` | lance les modules dans l'ordre ; `--essai`, `--confirmer` | oui |
| `lib/commun.sh` | les outils : `faire`, `paquets`, `poser`, `poser_teste`, `rendre`, `service_actif`, `recharger`, `activer_pare_feu` | oui |
| `outils/serveur-durci-deployer` | `git fetch`, refuse un dépôt modifié à la main, puis `deployer.sh` ; prend un commit | oui |
| `modules/00-base.sh`, `50-site.sh` | les outils ; le site (certificat, test, ancien site désactivé) | oui |
| `modules/10`, `20`, `30`, `40`, `90` | SSH, pare-feu, fail2ban, mises à jour, déploiement continu | **à écrire** |
| `fichiers/ssh`, `fail2ban`, `apt`, `nginx/site.conf`, `deploiement/sudoers` | les configurations | **à écrire** |
| `tests/configurations.sh`, `tests/secrets.sh`, `.github/workflows/ci.yml` | la CI | oui |
| `README.md`, `LICENSE`, `docs/decisions.md` | la vitrine | **à compléter** |

Le principe à leur répéter : **tout changement passe par `faire`**. C'est ce qui rend le
déploiement idempotent (le deuxième passage dit « Rien à changer ») et `--essai` possible.

## P1-01 ★ et P1-02 ★ : le dépôt et la CI

```bash
sudo git clone https://github.com/diane/serveur-durci.git /opt/serveur-durci
cd /opt/serveur-durci
sudo cp config.env.exemple config.env
sudo nano config.env                 # EMAIL="…"
sudo ./deployer.sh                   # « ~ /usr/local/sbin/serveur-durci-deployer », 1 changement
sudo ./deployer.sh                   # « Rien à changer »
```

Les messages qu'ils verront (tous testés) : pas de dépôt ; l'adresse n'est pas `https://github.com/…`
(un clone en SSH) ; « c'est le modèle du formateur » ; pas de `config.env` ; `config.env` dans Git ;
dépôt privé (GitHub ne donne pas main) ; « le serveur n'a pas la dernière version de main ».
Pour la CI : en cours, rouge (avec le lien), aucune (Actions désactivées), et la limite de l'API
(60 questions par heure et par adresse ; une CI verte est gardée en mémoire, elle ne compte plus).

## P1-03 ★★ Le pare-feu

```bash
# shellcheck shell=bash
etape "Pare-feu (ufw)"
paquets ufw
if ! command -v ufw > /dev/null; then          # en --essai, ufw peut ne pas être encore là
	info "(essai) ufw n'est pas encore installé : la suite se verra au vrai déploiement"
	return 0
fi
PORTS=(22/tcp 80/tcp 443/tcp)
case " ${PORTS[*]} " in
*" 22/tcp "*) ;;
*) erreur "22/tcp n'est pas dans PORTS : tu t'enfermerais dehors" ;;
esac
if ! grep -q '^DEFAULT_INPUT_POLICY="DROP"' /etc/default/ufw; then
	faire "ufw : ce qui entre est refusé par défaut" ufw default deny incoming
fi
if ! grep -q '^DEFAULT_OUTPUT_POLICY="ACCEPT"' /etc/default/ufw; then
	faire "ufw : ce qui sort est permis par défaut" ufw default allow outgoing
fi
mapfile -t regles < <(ufw show added | sed -n 's/^ufw //p')
voulues=()
for port in "${PORTS[@]}"; do
	voulues+=("allow $port")
	if ! printf '%s\n' "${regles[@]}" | grep -qxF "allow $port"; then
		faire "ufw : $port ouvert" ufw allow "$port"
	fi
done
for regle in "${regles[@]}"; do
	printf '%s\n' "${voulues[@]}" | grep -qxF "$regle" && continue
	read -ra mots <<< "$regle"
	faire "ufw : règle retirée (ufw $regle)" ufw delete "${mots[@]}"
done
if ! ufw status | grep -q '^Status: active'; then
	if [ ! -t 0 ]; then
		attention "le pare-feu n'est pas actif : la première fois, active-le toi-même, dans ta session SSH (sudo $DEPOT/deployer.sh)"
	else
		activer_pare_feu
	fi
elif filet_arme; then
	demander_confirmation
fi
```

Ce qui s'affiche au premier déploiement, puis dans la deuxième session :

```text
== Pare-feu (ufw)
   ~ ufw : 22/tcp ouvert
   ~ ufw : 80/tcp ouvert
   ~ ufw : 443/tcp ouvert
   ~ filet armé : ufw se coupera tout seul dans 5 minutes, sauf si tu confirmes
   ~ ufw activé
…
Le pare-feu est actif, et le filet est armé : il le coupera tout seul dans 5 minutes.
  1. Garde cette session ouverte.
  2. Ouvre un NOUVEAU terminal et connecte-toi : ssh labo
  3. Ça marche ? Dans le nouveau terminal : sudo /opt/serveur-durci/deployer.sh --confirmer

$ sudo /opt/serveur-durci/deployer.sh --confirmer
✓ Filet désarmé : le pare-feu reste actif.
```

Les pièges : `faire "…" ufw "$regle"` (un seul argument pour ufw : il refuse) ; retirer avant
d'ajouter ; oublier `[ -t 0 ]` (la CI activerait le pare-feu sans personne pour confirmer, et le
filet le couperait 5 minutes après). Une règle ajoutée à la main (`ufw allow 9000/tcp`) : le
vérificateur la signale, le déploiement suivant la retire (montre-le : c'est la dérive corrigée).

## P1-04 ★★ fail2ban

```bash
etape "fail2ban"
paquets fail2ban
poser_teste "$(rendre fichiers/fail2ban/serveur-durci.local)" /etc/fail2ban/jail.d/serveur-durci.local 644 fail2ban-client -t
service_actif fail2ban
if module_a_change; then
	recharger fail2ban
fi
```

```ini
[DEFAULT]
ignoreip = 127.0.0.1/8 ::1 @JAMAIS_BANNIES@
maxretry = 5
findtime = 10m
bantime = 1h
bantime.increment = true
bantime.factor = 2
bantime.maxtime = 1w

[sshd]
enabled = true
```

Testé : 6 connexions ratées depuis la même adresse, elle est bannie ; ssh répond alors
`Connection refused` (fail2ban rejette), et **toutes** les sessions de cette adresse coupent.
Débannir : `sudo fail2ban-client set sshd unbanip <IP>`. `fail2ban-client -t` vérifie la syntaxe,
pas les valeurs : `bantime = une heure` passe le test, c'est le vérificateur qui le voit.

## P1-05 ★ Les mises à jour

```bash
etape "Mises à jour automatiques"
paquets unattended-upgrades
poser_teste fichiers/apt/52serveur-durci /etc/apt/apt.conf.d/52serveur-durci 644 apt-config dump
service_actif apt-daily.timer
service_actif apt-daily-upgrade.timer
if [ -f /var/run/reboot-required ]; then
	attention "une mise à jour attend un redémarrage : choisis ton moment, puis sudo reboot (docs/runbook.md)"
fi
```

```text
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Unattended-Upgrade "1";
Unattended-Upgrade::Remove-Unused-Dependencies "true";
APT::Periodic::AutocleanInterval "7";
Unattended-Upgrade::Automatic-Reboot "false";
```

Le point à faire remarquer : pour apt, **le dernier fichier lu gagne** (52 passe après
20auto-upgrades) ; pour sshd, c'est **le premier**. Un point-virgule oublié : `apt-config dump`
refuse (« Extra junk after value »), l'ancien fichier revient.

## P1-06 ★★ SSH

```bash
etape "SSH"
[ -d /run/sshd ] || install -d -m 755 /run/sshd
poser_teste fichiers/ssh/10-serveur-durci.conf /etc/ssh/sshd_config.d/10-serveur-durci.conf 644 sshd -t
if module_a_change; then
	recharger ssh
fi
```

```text
PasswordAuthentication no
KbdInteractiveAuthentication no
PermitEmptyPasswords no
PermitRootLogin prohibit-password
LoginGraceTime 30
X11Forwarding no
```

`PermitRootLogin no` fermerait centrale, nora et omar (Contabo : l'administration passe par root,
avec ta clé) : `prohibit-password`. Ne fais pas baisser `MaxAuthTries` : un client qui propose
plusieurs clés s'épuise avant la bonne. Testé : une faute de frappe (`PasswordAuthentification`)
est refusée par `sshd -t`, l'ancien fichier revient, le service n'est pas touché.

## P1-07 ★★ Le site

`fichiers/nginx/site.conf` (le module est complet) : le bloc 80 sert `/.well-known/acme-challenge/`
depuis `/var/www/letsencrypt` et renvoie le reste en 301 (`return 301` dans un `location /`, pas au
niveau du serveur : certbot doit pouvoir renouveler) ; le bloc 443 avec
`/etc/letsencrypt/live/@FQDN@/fullchain.pem`, les quatre `proxy_set_header` du TP 5,
`server_tokens off;` dans les deux blocs, et les en-têtes (`X-Content-Type-Options nosniff`,
`Strict-Transport-Security`, `X-Frame-Options`, `Referrer-Policy`). Le fichier complet :
`serveur-durci/fichiers/nginx/site.conf`.

Le module désactive l'ancien site du TP 5 (le lien de `sites-enabled` ; le fichier reste dans
`sites-available`) : le TP 5 reste vert. Sans certificat (TP 5 pas fait), il pose d'abord
`defi-http.conf`, demande le certificat (`certbot certonly --webroot`, avec `EMAIL` de `config.env`),
puis le vrai site.

## P1-08 ★ et P1-09 ★

`sudo serveur-durci-deployer` deux fois ; le deuxième dit « Rien à changer ». Le README : la ligne
`À COMPLÉTER`, `TON-PRENOM`, `TON-COMPTE` ; la licence ; deux sections de `docs/decisions.md`.

## P1-10 ★★★ Le défi : le déploiement continu

Le module (complet dans `serveur-durci/modules/90-deploiement-continu.sh`) crée `deploy` s'il
manque, pose le sudoers (testé par `visudo -c`), et met la clé dans `authorized_keys`, bridée :

```text
restrict,command="sudo -n /usr/local/sbin/serveur-durci-deployer \"$SSH_ORIGINAL_COMMAND\"" ssh-ed25519 AAAA… github-actions@serveur-durci
```

```text
deploy ALL=(root) NOPASSWD: /usr/local/sbin/serveur-durci-deployer ^[0-9a-f]{40}$
```

Sur GitHub : secrets `CLE_DEPLOIEMENT` (la clé privée) et `HOTE_CONNU`
(`ssh-keyscan -t ed25519 <prénom>.formationdevops.xyz`), variable `SERVEUR`. Testé avec les
commandes mêmes de l'étape Déploiement : le commit testé se déploie (`par deploy`) ; une autre
commande (`cat /etc/shadow`) est refusée par sudo ; un commit absent de main est refusé ; pas de
terminal, pas de tunnel.

## Le résultat attendu

- **Avant tout travail** : 0/10, chaque ticket avec sa raison.
- **Après ce corrigé** : 10/10, le TP 5 inchangé (6/8 sur la machine de test : 501 et 508 demandent
  le vrai DNS et une capture).

Testé sur une Ubuntu 24.04 (systemd, OpenSSH 9.6, nginx 1.24, fail2ban 1.0.2, sudo 1.9.15) avec ce
kit, le vrai `tp.sh` et le chemin complet d'un élève, du modèle à 10/10, plus la mise à jour et la
remise à zéro. Trois choses remplacées dans le bac à sable : GitHub (un dépôt Git et une API des
Actions de test, aux mêmes adresses), Let's Encrypt (une autorité de test) et IPv6 (absent de la
machine de test : les lignes `listen [::]` ont été retirées pour ces essais seulement). La CI a été
rejouée commande par commande (ShellCheck 0.9.0, un Ubuntu 24.04 neuf, le schéma officiel des
workflows), mais pas sur un vrai GitHub : d'où l'étape 4 plus haut.

## Recommencer de zéro

```bash
sudo labo-reinitialiser projet1      # ton travail est mis de côté, pas effacé
sudo labo-verifier projet1
```
