# Déroulé de la séance · SSH et Bash : se connecter et automatiser proprement

> **Le déroulé de la séance**, tel que le formateur l'a suivi pendant le cours enregistré : ce qu'il dit,
> ce qu'il tape, et ce qui s'affiche. Pendant la formation, `centrale` était la machine du formateur, et
> chaque élève avait `prénom.formationdevops.xyz` ; chez toi, c'est **ta** machine de labo et **ton** domaine.
> Les commandes `bash tp.sh …` du formateur deviennent `sudo ./labo.sh …` ([DEMARRER.md](../../../../DEMARRER.md)).

**Mercredi 11 novembre 2026 · minuit à Douala (18 h à Montréal) · 2 heures sans pause · 22 diapos**

À la fin de la soirée, chaque élève :

1. entre sur sa VM avec `ssh labo` et une clé ed25519 ;
2. sait quel algorithme de clé choisir, et ce qu'est un certificat SSH ;
3. sait durcir un serveur SSH sans s'enfermer dehors (sur la passerelle du TP 4) ;
4. connaît les bases de Bash : variables, arguments, `read`, fonctions ;
5. écrit un script qui s'arrête au premier problème et se relance sans dégât, et a commencé le TP 4.

**Comment lire ce déroulé.** Chaque bloc a la même forme :

- **Le but** : ce qu'ils doivent avoir compris à la fin du bloc.
- **Tu dis** : l'explication, à dire avec tes mots.
- **Tu montres** : les commandes à taper. Après `#`, ce qui s'affiche ou ton commentaire (tu peux le taper : Bash l'ignore).
- **Ils retiennent** : à répéter à la fin du bloc.

**Où taper** : **[centrale]** = ton terminal sur centrale (`ssh labo-centrale`) ; **[ton ordi]** = ton terminal à toi (Git Bash, macOS ou Linux).

Toutes les commandes ont été lancées sur une VM Ubuntu 24.04 avec le TP 4 installé : ce qui est écrit après `#` est ce qui s'affiche vraiment (seules les empreintes et les dates changent).

## Le plan

| Heure | À Douala | Durée | Bloc | Diapos |
|---|---|---|---|---|
| 0:00 | minuit | 5 min | Accueil, programme | 1–2 |
| 0:05 | 00 h 05 | 30 min | **Partie 1 · SSH** : générer une clé, les algorithmes, les certificats, `ssh labo` | 3–8 |
| 0:35 | 00 h 35 | 20 min | **Partie 2 · La passerelle** : durcir un serveur SSH sans s'enfermer dehors | 9–12 |
| 0:55 | 00 h 55 | 5 min | Ta VM, ton sous-domaine | 13 |
| 1:00 | 01 h 00 | 15 min | **Partie 3 · Bash, les bases** (au terminal) | 14 |
| 1:15 | 01 h 15 | 25 min | **Bash fiable** : `set -euo pipefail`, codes de retour, idempotence | 15–19 |
| 1:40 | 01 h 40 | 15 min | **TP 4** : OPS-401 et OPS-402 ensemble | 20 |
| 1:55 | 01 h 55 | 5 min | À retenir, la suite | 21–22 |

## Avant le cours (10 minutes)

1. **Le TP 4 sur toutes les machines.** Dézippe le nouveau `tp04-kit.zip` à côté de `tp.sh`, puis :
   ```bash
   bash tp.sh installer tp04
   bash tp.sh notes tp04        # tout le monde à 0/8 : le TP est en place
   ```
2. **Sur centrale** : `sudo labo-verifier` doit afficher les TP 1 à 3, puis le TP 4. Installe shellcheck maintenant, pas pendant le cours : `sudo apt install -y shellcheck`.
3. **Deux terminaux ouverts** : [ton ordi] et [centrale].
4. **Les sous-domaines** : un enregistrement A par élève chez ton registraire. Pas le temps ? Annonce-les pour samedi.

> **En partage d'écran** : jamais une clé privée à l'écran, ni la tienne ni celle de la CI. Les `.pub` et les empreintes, oui. N'affiche pas tout `~/.ssh/labo_config` (il contient toutes les adresses) : `ssh -G labo-centrale | grep -E '^(hostname|user|identityfile) '` suffit.

## 0:00 · Accueil (5 min) · diapos 1 et 2

- On démarre à l'heure : 2 heures sans pause. Annonce le fil (diapo 2) : d'abord SSH côté client (tes clés), puis côté serveur (la passerelle), puis Bash, puis le TP 4.
- Le TP 3 : une seule remarque, l'erreur la plus fréquente dans `bash tp.sh notes tp03`. Ceux qui n'ont pas fini ont jusqu'à samedi.

---

# Partie 1 · SSH (0:05 → 0:35)

## 0:05 · Ce qu'est SSH : deux vérifications (4 min) · diapos 3 et 4

**Le but** : comprendre qui prouve quoi, et pourquoi rien de secret ne voyage.

**Tu dis**

- SSH (Secure Shell) ouvre un terminal sur une autre machine, dans un tunnel chiffré. Il a remplacé telnet, qui envoyait tout en clair, mot de passe compris. Le port est le 22. Le client `ssh` est sur ton ordinateur, le serveur `sshd` est sur la machine.
- À chaque connexion, deux vérifications (dessine-les au tableau) :
  1. **Le serveur prouve qui il est**, avec sa clé d'hôte. Ton ordinateur la note dans `~/.ssh/known_hosts` à la première connexion (la question « yes/no »), puis la compare à chaque fois.
  2. **Tu prouves qui tu es**, avec ta paire de clés : la clé privée sur ton ordinateur, la clé publique dans `~/.ssh/authorized_keys` sur le serveur.
- L'image à donner : ta clé publique, c'est le **spécimen de ta signature** déposé à la banque ; ta clé privée, c'est **ta main**. À chaque connexion, le serveur te fait signer un papier neuf (un défi) et compare avec le spécimen. Tout le monde peut voir le spécimen : il ne permet pas de signer à ta place.
- Donc la clé publique se donne à qui on veut, et la clé privée ne quitte jamais ton ordinateur : ni sur un serveur, ni dans WhatsApp, ni par e-mail.

**Ils retiennent** : deux paires de clés, deux questions. Est-ce le bon serveur ? Est-ce bien toi ?

## 0:09 · Générer une paire de clés (6 min) · diapo 5

**Le but** : savoir créer une clé et reconnaître les deux fichiers.

**Tu montres** [centrale] (les élèves feront pareil sur leur ordinateur) :

```bash
mkdir -p ~/demo-cles && cd ~/demo-cles
ssh-keygen -t ed25519 -C "demo@cours3" -f demo_ed25519
# Enter passphrase : tape une phrase de passe, deux fois. C'est ce qu'on veut qu'ils fassent.
ls -l
# -rw------- 1 … 399 … demo_ed25519       ← la clé privée : droits 600, à toi seul
# -rw-r--r-- 1 …  93 … demo_ed25519.pub   ← la clé publique : celle qu'on donne
cat demo_ed25519.pub
# ssh-ed25519 AAAAC3NzaC1lZDI1NTE5… demo@cours3      ← une ligne : le type, la clé, le commentaire
ssh-keygen -l -f demo_ed25519.pub
# 256 SHA256:Zst2xv1btlSJ… demo@cours3 (ED25519)     ← l'empreinte
```

**Tu dis**, option par option :

- `-t ed25519` : l'algorithme (le bloc suivant dit pourquoi celui-là).
- `-C "prénom@machine"` : un commentaire, pour reconnaître la clé dans un `authorized_keys` plein de lignes.
- `-f` : le nom du fichier. Sans `-f`, c'est `~/.ssh/id_ed25519` : c'est ce que font les élèves.
- **La phrase de passe** chiffre la clé privée sur le disque : si l'ordinateur est volé, la clé est inutilisable. L'agent (diapo 6) évite de la retaper.
- **L'empreinte** (`SHA256:…`) est le résumé court d'une clé : c'est elle qu'on compare, pas la clé entière.
- Sous Git Bash (Windows), `ls -l` affiche des droits approximatifs : c'est normal.

**Tu montres** la même chose en RSA, pour comparer :

```bash
ssh-keygen -q -t rsa -b 4096 -N '' -C "demo@cours3" -f demo_rsa    # -N '' : sans phrase, pour la démo seulement
wc -c demo_ed25519.pub demo_rsa.pub
#  93 demo_ed25519.pub
# 737 demo_rsa.pub        ← 8 fois plus longue, et pas plus sûre en pratique
```

Puis les clés d'hôte de centrale (elles sont publiques, on peut les montrer) :

```bash
for f in /etc/ssh/ssh_host_*_key.pub; do ssh-keygen -l -f "$f"; done
# 256 SHA256:… root@… (ECDSA)
# 256 SHA256:… root@… (ED25519)
# 3072 SHA256:… root@… (RSA)
```

**Tu dis** : Ubuntu crée trois clés d'hôte, une par algorithme, pour parler à tous les clients, des plus récents aux plus vieux. Le client prend la meilleure qu'il connaît.

**Ils retiennent** : `ssh-keygen -t ed25519 -C "prénom@machine"`, avec une phrase de passe. Deux fichiers : la clé privée (600, à toi seul) et la `.pub` (à donner).

## 0:15 · Quel algorithme choisir ? (5 min) · pas de diapo, au tableau

**Le but** : savoir pourquoi Ed25519, quand RSA, et ce qu'il ne faut jamais utiliser.

**Tu dis** : l'algorithme, c'est la méthode mathématique derrière la paire de clés. SSH en connaît quatre familles ; une seule est à retenir.

| Algorithme | Avantages | Inconvénients | Verdict |
|---|---|---|---|
| **Ed25519** · `-t ed25519` | courte (une ligne d'environ 80 caractères), rapide, aussi sûre qu'un RSA 3072 ; rien à régler, donc rien à rater ; pas besoin de hasard pour signer | refusée par les systèmes d'avant 2014 (OpenSSH < 6.5) et par quelques vieux équipements | **Le choix par défaut.** Celui d'OpenSSH depuis 2023 (version 9.5), et celui que recommandent GitHub et GitLab |
| **RSA** · `-t rsa -b 4096` | la plus ancienne (1977), acceptée partout, même par les vieux routeurs | longue, lente à signer ; moins de 2048 bits : à jeter. La vieille signature `ssh-rsa` (SHA-1) est coupée depuis 2021 (OpenSSH 8.8) : les clés RSA marchent encore, mais signées autrement | Seulement si un vieux système l'exige, et alors en 4096 bits |
| **ECDSA** · `-t ecdsa` | courte, rapide, acceptée par les normes FIPS (administrations, banques) | il lui faut un bon hasard à chaque signature : avec un mauvais générateur, la clé privée fuit (c'est arrivé à la PlayStation 3 en 2010) | Rarement utile |
| **DSA** | aucun | 1024 bits imposés : trop faible | **Jamais.** Désactivée depuis 2015, retirée d'OpenSSH 10 (2025) |
| **Ed25519-SK** · `-t ed25519-sk` | la clé privée vit dans une clé USB FIDO2 (YubiKey…) : impossible à copier, et il faut toucher la clé à chaque connexion | il faut acheter la clé | La plus sûre, pour les comptes d'administration |

**Tu dis** aussi :

- Les plus utilisés aujourd'hui : Ed25519 pour les personnes ; RSA encore partout dans les vieilles installations ; sur les serveurs, les trois (RSA, ECDSA, Ed25519), comme on vient de le voir.
- Une clé par ordinateur : si un portable est volé, on retire sa clé, et rien d'autre.
- La clé (qui tu es) n'est pas le chiffrement de la session : celui-là est négocié à chaque connexion (ChaCha20 ou AES). Et depuis OpenSSH 9.0 (2022), l'échange de clés est déjà protégé contre les futurs ordinateurs quantiques.

**Ils retiennent** : Ed25519 par défaut ; RSA 4096 si on y est obligé ; jamais DSA.

## 0:20 · Les certificats SSH (5 min) · pas de diapo, au tableau puis démo

**Le but** : comprendre le problème qu'un certificat règle, et voir qu'un certificat n'est qu'une clé publique signée.

**Tu dis**

- **Le problème** : 50 serveurs et 20 personnes, ce sont des centaines de lignes `authorized_keys` à tenir à jour. Quand quelqu'un quitte l'entreprise, il faut retirer sa clé partout, et on en oublie toujours une.
- **La solution** : une **autorité de certification** (CA, pour *Certificate Authority*). C'est simplement une paire de clés de plus, gardée au coffre. Elle **signe** la clé publique d'Awa. Le résultat, `awa-cert.pub`, dit : « cette clé est celle d'Awa ; elle peut entrer comme `stagiaire` ; jusqu'à 1 h du matin ».
- Chaque serveur fait confiance à la CA **une seule fois** (`TrustedUserCAKeys`) : plus aucune clé de personne à y copier.
- **Avantages** : rien à installer par personne ; le certificat **expire tout seul** (souvent au bout de 8 heures, une journée de travail) ; le journal du serveur dit qui est entré. **Inconvénients** : celui qui vole la CA entre partout, donc elle doit être très protégée ; il faut un outil pour signer chaque jour (Vault, Teleport, step-ca… ou `ssh-keygen` à la main).
- Ça marche aussi dans l'autre sens : la CA signe les clés d'hôte des serveurs, et le client ne pose plus jamais la question « yes/no » (une ligne `@cert-authority` dans `known_hosts`).
- **Ce ne sont pas les certificats de HTTPS** (X.509, Let's Encrypt) : ceux-là servent aux sites web, on les verra au prochain cours. Un certificat SSH est plus simple : pas de chaîne, pas d'autorité mondiale, juste ta CA.

**Tu montres** [centrale] :

```bash
mkdir -p ~/demo-ca && cd ~/demo-ca
ssh-keygen -q -t ed25519 -N '' -C "ca-demo-mboa" -f ca        # l'autorité : une paire de clés comme les autres
ssh-keygen -q -t ed25519 -N '' -C "awa@portable" -f awa       # la clé d'Awa (sans phrase : démo seulement)
ssh-keygen -s ca -I "awa-cours3" -n stagiaire -V +1h awa.pub  # la CA signe la clé PUBLIQUE d'Awa
# Signed user key awa-cert.pub: id "awa-cours3" serial 0 for stagiaire valid from … to …
ls
# awa  awa-cert.pub  awa.pub  ca  ca.pub
ssh-keygen -L -f awa-cert.pub
#         Type: ssh-ed25519-cert-v01@openssh.com user certificate
#         Signing CA: ED25519 SHA256:… (using ssh-ed25519)
#         Key ID: "awa-cours3"
#         Valid: from … to …
#         Principals:
#                 stagiaire
#         Extensions:
#                 permit-port-forwarding
#                 permit-pty …
```

**Tu dis** : `-s` = la clé qui signe (la CA) ; `-I` = l'identité, qu'on retrouvera dans le journal du serveur ; `-n` = les comptes autorisés (les *principals*) ; `-V +1h` = valable une heure. Les *Extensions* sont des droits, et on peut en retirer (par exemple `-O no-port-forwarding`). On se sert de ce certificat dans 20 minutes, sur la passerelle.

**Ils retiennent** : un certificat, c'est une clé publique, plus qui, quels comptes et jusqu'à quand, le tout signé par la CA. Le serveur fait confiance à la CA, pas à chaque clé.

## 0:25 · L'agent et `~/.ssh/config` (3 min) · diapos 6 et 7

**Tu dis**

- **L'agent** garde ta clé déverrouillée en mémoire le temps de ta session : tu tapes la phrase de passe une fois, puis `ssh`, `git push` et `scp` ne la demandent plus. Pas de `ForwardAgent` : un serveur piraté pourrait se servir de ton agent pour aller ailleurs.
- **`~/.ssh/config`** donne un nom court à chaque serveur : `ssh labo` au lieu de `ssh -i ~/.ssh/id_ed25519 nora@203.0.113.10`. Le même nom marche pour `scp`, `rsync`, `git` et VS Code. `IdentitiesOnly yes` évite « Too many authentication failures » quand l'agent a plusieurs clés.

**Tu montres** [ton ordi] :

```bash
eval "$(ssh-agent -s)"            # Git Bash : à chaque nouveau terminal (ou dans ~/.bashrc)
ssh-add ~/.ssh/id_ed25519         # la phrase de passe, une seule fois
ssh-add -l                        # les empreintes des clés chargées (jamais les clés)
ssh -G labo-centrale | grep -E '^(hostname|user|identityfile) '   # ce que ssh comprend de ton config
```

Sous PowerShell : les trois lignes de la diapo 6 (en administrateur, une seule fois).

## 0:28 · À toi : `ssh labo` (7 min) · diapo 8

Chacun écrit son bloc `Host labo` avec SON prénom et SON adresse (dans `acces-eleves.txt`), fait `chmod 600 ~/.ssh/config`, charge sa clé dans l'agent, puis lance `ssh labo`. Passe de poste en poste.

| Ce qu'ils voient | La cause |
|---|---|
| `Permission denied (publickey)` | `User` oublié (ssh prend alors le nom de l'ordinateur), ou mauvaise clé : `ssh -v labo` montre laquelle est essayée |
| `Bad owner or permissions on ~/.ssh/config` | `chmod 600 ~/.ssh/config` |
| `Could not resolve hostname labo` | le fichier s'appelle `config.txt` (Bloc-notes l'a renommé) |
| La question sur l'empreinte | normale la première fois : `yes`. Si elle revient un autre jour, on s'arrête et on demande |

**Plan B** : ceux qui bloquent encore continuent pendant la partie 2 ; tu les débloques au TP.

**Ils retiennent (partie 1)** : une clé ed25519 avec une phrase de passe, chargée dans l'agent ; la clé privée ne voyage jamais ; un certificat, c'est une clé signée par une autorité, qui expire toute seule.

---

# Partie 2 · La passerelle : durcir un serveur SSH (0:35 → 0:55)

## C'est quoi, concrètement ?

C'est un **deuxième serveur SSH**, installé par le TP 4 sur chaque VM et sur centrale :

- c'est le même programme `sshd` que celui du port 22, mais avec **sa propre configuration** (`/etc/mboa/passerelle/sshd_config`), **sa propre clé d'hôte** et **son propre service** (`mboa-passerelle`) ;
- il n'écoute que sur **127.0.0.1, port 2222** : on ne peut l'atteindre que depuis la VM elle-même, jamais depuis Internet ;
- dans l'histoire du TP, c'est la **passerelle de déploiement de Mboa Market** (une boutique en ligne inventée) : le robot qui publie le code (la CI) y entrera avec sa clé, sous le compte `deploy`.

```text
ton ordinateur ── ssh labo (port 22) ──▶ ta VM
                                          ├─ sshd, port 22 ........................ TON accès : on n'y touche JAMAIS
                                          └─ mboa-passerelle, 127.0.0.1:2222 ...... le terrain d'entraînement
                                                 ▲
                   « la CI » :  sudo ssh -i /var/lib/labo-tp04/ci_ed25519 -p 2222 deploy@127.0.0.1
```

## Pourquoi on fait ça ?

1. **S'entraîner sans risque.** Durcir un serveur SSH, c'est risquer de s'enfermer dehors : un `AllowUsers` oublié, une faute de frappe, et plus personne n'entre. Sur la passerelle, si un élève casse tout, le port 22 marche toujours : lui, toi et `tp.sh` entrez encore.
2. **C'est le vrai métier.** En entreprise, une CI (GitHub Actions, GitLab CI) déploie par SSH, avec une clé, sur un compte dédié et limité. C'est exactement ce que construit le TP 4.
3. **Ça se vérifie tout seul.** `labo-verifier` se connecte à la passerelle avec les vraies clés et regarde ce qu'elle propose : pas besoin de croire l'élève sur parole.

## 0:35 · Comment elle marche (4 min) · diapo 9

**Tu montres** [centrale] :

```bash
systemctl status mboa-passerelle --no-pager | head -3     # Active: active (running)
sudo ss -tlnp | grep -E ':(22|2222)\b'
# 127.0.0.1:2222 … sshd        ← la passerelle : seulement depuis la VM
# 0.0.0.0:22     … sshd        ← le serveur SSH de la VM, ouvert sur Internet
ls -l /etc/mboa/passerelle/                               # sa config, son dossier sshd_config.d, sa clé d'hôte
systemctl cat mboa-passerelle | grep ^Exec
# ExecStart=/usr/sbin/sshd -D -f /etc/mboa/passerelle/sshd_config
# ExecReload=/usr/sbin/sshd -t -f /etc/mboa/passerelle/sshd_config   ← vérifie AVANT de recharger
```

**Tu dis** : `-f` donne un autre fichier de configuration, c'est tout. Le service vérifie la configuration avant chaque rechargement : une configuration cassée est refusée, et l'ancienne continue de tourner. Ce soir, toutes les commandes prennent `-f /etc/mboa/passerelle/sshd_config` ; sur un vrai serveur, on ne le met pas.

## 0:39 · Exemple 1 : entrer avec une clé, comme stagiaire (3 min)

**Le but** : voir en vrai les deux vérifications de la diapo 4.

**Tu montres** [centrale] :

```bash
sudo ssh-keygen -l -f /etc/mboa/passerelle/ssh_host_ed25519_key.pub
# 256 SHA256:SwQnG9jJ… passerelle-mboa@centrale (ED25519)   ← l'empreinte, notée AVANT de se connecter
sudo ssh -i /var/lib/labo-tp04/stagiaire_ed25519 -p 2222 stagiaire@127.0.0.1
# The authenticity of host '[127.0.0.1]:2222' can't be established.
# ED25519 key fingerprint is SHA256:SwQnG9jJ…                ← la même ? alors « yes »
whoami
# stagiaire
exit
sudo cat /home/stagiaire/.ssh/authorized_keys                # la clé publique qui lui a ouvert la porte
```

**Tu dis** : la question « yes/no », c'est la vérification 1 (le serveur, `known_hosts`). L'entrée sans mot de passe, c'est la vérification 2 (toi, `authorized_keys`). Retenez ce compte : au ticket OPS-404, la passerelle devra le refuser.

## 0:42 · Exemple 2 : entrer avec un certificat (3 min)

**Le but** : voir qu'un serveur qui fait confiance à la CA laisse entrer une clé qu'il n'a jamais vue.

**Tu montres** [centrale] (le certificat d'Awa, signé à 0:20) :

```bash
sudo install -m 644 ~/demo-ca/ca.pub /etc/mboa/passerelle/ca-demo.pub
echo 'TrustedUserCAKeys /etc/mboa/passerelle/ca-demo.pub' | sudo tee /etc/mboa/passerelle/sshd_config.d/20-ca-demo.conf
sudo systemctl reload mboa-passerelle
sudo ssh -o IdentitiesOnly=yes -i ~/demo-ca/awa -p 2222 stagiaire@127.0.0.1 whoami
# stagiaire                      ← ssh a trouvé tout seul awa-cert.pub, à côté de awa
sudo grep -c . /home/stagiaire/.ssh/authorized_keys
# 1                              ← la clé d'Awa n'y est pas : c'est le certificat qui a ouvert
sudo journalctl -u mboa-passerelle -n 20 --no-pager | grep Accepted | tail -1
# Accepted publickey for stagiaire … ED25519-CERT … ID awa-cours3 (serial 0) CA ED25519 …   ← on sait QUI est entré
```

Le ménage, tout de suite (sinon la CA de démo reste en place) :

```bash
sudo rm /etc/mboa/passerelle/sshd_config.d/20-ca-demo.conf /etc/mboa/passerelle/ca-demo.pub
sudo systemctl reload mboa-passerelle
```

**Tu dis** : dans une heure, le certificat expire. Il n'y aura rien à nettoyer chez stagiaire : c'est tout l'intérêt.

## 0:45 · Ce que tu corriges devant eux, et comment tu testes (7 min) · diapos 10 à 12

**Le but** : la méthode sûre, appliquée en vrai : regarder, changer un réglage, vérifier, recharger, tester. Tu ne corriges **qu'un seul** réglage : le reste, c'est le ticket OPS-403.

**1. Regarder ce que la passerelle applique vraiment** (la diapo 11 dit ce que veut dire chaque ligne) :

```bash
sudo sshd -T -f /etc/mboa/passerelle/sshd_config | grep -Ei '^(passwordauthentication|kbdinteractiveauthentication|permitrootlogin|maxauthtries|logingracetime|x11forwarding) '
# logingracetime 120
# maxauthtries 6
# permitrootlogin yes
# passwordauthentication yes
# kbdinteractiveauthentication yes
# x11forwarding yes
```

**Tu dis** : elle a été réglée « pour que ça marche », un vendredi soir : tout est ouvert. `sshd -T` affiche ce que le serveur appliquera vraiment, une fois tous ses fichiers lus.

**2. Corriger un réglage, `X11Forwarding`, avec la méthode de la diapo 12** :

```bash
echo 'X11Forwarding no' | sudo tee /etc/mboa/passerelle/sshd_config.d/60-durcissement.conf
sudo sshd -t -f /etc/mboa/passerelle/sshd_config      # rien ne s'affiche : la syntaxe est bonne
sudo sshd -T -f /etc/mboa/passerelle/sshd_config | grep -i '^x11forwarding'
# x11forwarding no
sudo systemctl reload mboa-passerelle
systemctl is-active mboa-passerelle
# active
```

**3. Le piège (diapo 10)** : on essaie de fermer les mots de passe de la même façon.

```bash
echo 'PasswordAuthentication no' | sudo tee -a /etc/mboa/passerelle/sshd_config.d/60-durcissement.conf
sudo sshd -T -f /etc/mboa/passerelle/sshd_config | grep -i '^passwordauthentication'
# passwordauthentication yes       ← toujours yes !
ls /etc/mboa/passerelle/sshd_config.d/
# 50-cloud-init.conf  60-durcissement.conf
```

**Tu dis** : pour chaque réglage, **la première valeur lue gagne**. Les fichiers de `sshd_config.d/` sont lus dans l'ordre alphabétique, et `50-…` passe avant `60-…`. Sur les vrais serveurs Ubuntu, `50-cloud-init.conf` fait le même coup. Comment s'en sortir ? C'est le ticket OPS-403 : à vous. **Ne corrige pas.**

**4. Tester de l'extérieur : quelles portes sont ouvertes ?**

```bash
sudo ssh -p 2222 -o BatchMode=yes -o PubkeyAuthentication=no personne@127.0.0.1
# personne@127.0.0.1: Permission denied (publickey,password,keyboard-interactive).
```

**Tu dis** : entre parenthèses, les méthodes que la passerelle propose. Après OPS-403, il ne doit rester que `(publickey)`. `BatchMode` : ssh ne pose aucune question, il échoue tout de suite.

**Les tests, toujours dans cet ordre, avec une session de secours ouverte** :

| # | Le test | Ce qu'il prouve |
|---|---|---|
| 1 | `sudo sshd -t -f …` | la syntaxe est bonne (rien ne s'affiche) |
| 2 | `sudo sshd -T -f …`, puis `grep` le réglage | la valeur qui sera vraiment appliquée |
| 3 | `sudo systemctl reload …`, puis `systemctl is-active …` | le serveur a accepté la configuration et tourne |
| 4 | une vraie connexion, dans un autre terminal, et la sonde ci-dessus | on entre toujours, et seules les bonnes portes sont ouvertes |

## 0:52 · Casser exprès (3 min) · diapo 12

**Tu montres** [centrale] :

```bash
echo 'PasswordAuthentification no' | sudo tee /etc/mboa/passerelle/sshd_config.d/99-faute.conf   # une faute de frappe
sudo sshd -t -f /etc/mboa/passerelle/sshd_config
# /etc/mboa/passerelle/sshd_config.d/99-faute.conf: line 1: Bad configuration option: PasswordAuthentification
sudo systemctl reload mboa-passerelle
# Job for mboa-passerelle.service failed.        ← refusé
systemctl is-active mboa-passerelle
# active                                         ← elle tourne toujours, avec l'ancienne configuration
sudo rm /etc/mboa/passerelle/sshd_config.d/99-faute.conf
```

**Tu dis** : sans vérification, une faute de frappe peut empêcher le serveur de redémarrer, et plus personne n'entre. D'où la règle des deux sessions : une session reste ouverte, on teste dans une autre, et seulement alors on ferme la première. Sur un vrai Ubuntu 24.04, c'est la même méthode, sans `-f` : `sudo sshd -t`, `sudo sshd -T`, `sudo systemctl reload ssh`. Pour changer de port : `daemon-reload` puis `restart ssh.socket`, et on ouvre le pare-feu avant.

Laisse `60-durcissement.conf` sur centrale : il ne gêne pas.

**Ils retiennent (partie 2)** :

- Sur la VM du labo, on ne touche jamais `/etc/ssh` : on s'entraîne sur la passerelle.
- Pour chaque réglage, la première valeur lue gagne : `sshd -T` dit la vérité.
- `sshd -t`, `sshd -T`, `reload`, un test dans un autre terminal, et une session de secours ouverte.

## 0:55 · Ta VM, ton sous-domaine (5 min) · diapo 13

- Chacun a sa VM pour tout le cursus : ses projets y tourneront, en production. Il peut la casser : elle se réinstalle.
- Annonce les sous-domaines (`prénom.<domaine du labo>`). Au prochain cours, on les vérifie avec `dig` et on y met du HTTPS. C'est l'adresse qu'ils montreront à un recruteur.
- Les questions sur les accès : maintenant.

---

# Partie 3 · Bash (1:00 → 1:40)

## 1:00 · Bash, les bases (15 min) · diapo 14, puis tout au terminal

**Le but** : savoir ce qu'est Bash, lancer un script, et se servir des variables, des arguments, de `read` et des fonctions.

### C'est quoi ? (2 min)

**Tu dis**

- Un **shell**, c'est le programme qui lit ce que tu tapes et lance les commandes. Le terminal n'est que la fenêtre ; le shell tourne dedans.
- **Bash** (« Bourne Again SHell », projet GNU, 1989) a succédé au shell Bourne, `sh` (1979). C'est le shell de Linux, de Git Bash, de WSL et des serveurs : un DevOps en écrit tous les jours.
- Les autres shells : `sh` (la norme POSIX ; sur Ubuntu, c'est `dash`, plus petit, sans les ajouts de Bash), `zsh` (le shell par défaut des Mac depuis 2019), `fish`, et PowerShell sous Windows.
- **Les versions** : la 3.2 (2006), restée sur les Mac pour une question de licence ; la 4 (2009), qui a ajouté les tableaux associatifs ; la 5 (depuis 2019) : Ubuntu 24.04 a la 5.2. Un script qui marche sur Ubuntu peut donc casser sur le Bash 3.2 d'un Mac.

**Tu montres** [centrale] :

```bash
echo "$SHELL"                          # /bin/bash : ton shell
bash --version | head -1               # GNU bash, version 5.2.21(1)-release (x86_64-pc-linux-gnu)
ls -l /bin/sh                          # /bin/sh -> dash : sh n'est PAS bash sur Ubuntu
sh -c '[[ 1 -eq 1 ]] && echo oui'      # sh: 1: [[: not found
bash -c '[[ 1 -eq 1 ]] && echo oui'    # oui
help read | head -2                    # l'aide d'une commande de Bash (man bash : tout le reste)
```

**Tu dis** : `sh script.sh` fait lire ton script par dash, et les `[[ ]]` cassent. Donc on met un shebang en première ligne, et on lance le script lui-même.

### Un script, son extension, comment le lancer (4 min)

**Tu montres** [centrale] : crée `bonjour.sh` (le script complet est en annexe A : `nano`, colle, enregistre).

```bash
mkdir -p ~/demo-bash && cd ~/demo-bash
nano bonjour.sh
bash bonjour.sh Awa
# Bonjour Awa, bienvenue à Douala !
# Script : bonjour.sh · arguments : 1 · le 12/11 · 6 x 7 = 42
./bonjour.sh Awa                        # Permission denied : il n'est pas encore exécutable
chmod +x bonjour.sh
./bonjour.sh Awa Koffi "Marie Claire"   # trois saluts : les guillemets gardent « Marie Claire » ensemble
./bonjour.sh                            # aucun argument : le script pose la question (read)
VILLE=Yaoundé ./bonjour.sh Awa          # une valeur passée par l'environnement : « bienvenue à Yaoundé »
```

**Tu dis**

- Deux façons de lancer un script : `bash script.sh` (pas besoin du droit x), ou `chmod +x` puis `./script.sh`. Dans ce cas, c'est **la première ligne**, le shebang `#!/usr/bin/env bash`, qui dit quel programme lit le script.
- **L'extension `.sh` ne compte pas pour Linux** : c'est une convention pour les humains et pour l'éditeur. Linux ne regarde que le droit x et le shebang. Les commandes installées n'ont pas d'extension : `mboa-comptes`, `labo-verifier`.
- `./` veut dire « dans le dossier où je suis » : Linux ne cherche pas les commandes là tout seul.

### Les variables et les guillemets (3 min)

**Tu montres** [centrale] :

```bash
prenom = Awa                 # … command not found : PAS d'espace autour du =
prenom=Awa
echo "Bonjour $prenom"       # Bonjour Awa : les guillemets doubles remplacent les variables
echo 'Bonjour $prenom'       # Bonjour $prenom : les apostrophes ne remplacent rien
fichier=rapport
echo "$fichier_2026.txt"     # .txt : Bash cherche une variable « fichier_2026 », qui est vide
echo "${fichier}_2026.txt"   # rapport_2026.txt : les accolades disent où le nom s'arrête
aujourdhui=$(date +%F)       # $( ) : le résultat d'une commande, dans une variable
echo $((6 * 7))              # $(( )) : un calcul. Affiche 42
ville=Bafoussam
bash -c 'echo "ville = ${ville:-(vide)}"'    # ville = (vide) : un programme lancé ne la voit pas
export ville
bash -c 'echo "ville = ${ville:-(vide)}"'    # ville = Bafoussam : exportée, il la voit
```

### Passer des valeurs à un script (3 min)

**Tu dis**, avec ce tableau :

| Pour donner une valeur… | On écrit | Le script la lit avec |
|---|---|---|
| en argument | `./bonjour.sh Awa Koffi` | `$1`, `$2`… ; `$#` = combien ; `"$@"` = tous ; `$0` = le nom du script |
| au clavier | rien : le script pose la question | `read -r -p "Ton prénom : " prenom` |
| par l'environnement | `VILLE=Yaoundé ./bonjour.sh`, ou `export VILLE=Yaoundé` avant | `$VILLE`, avec une valeur par défaut : `"${VILLE:-Douala}"` |
| dans un fichier, ligne par ligne | `./script liste.txt` | `while IFS= read -r ligne; do …; done < "$1"` |
| à une fonction | `saluer "Awa"` | `$1` dans la fonction, gardé avec `local` |

- `read -r` garde les `\` tels quels ; `IFS=` garde les espaces du début et de la fin ; `-p` affiche la question ; `-s` cache ce qu'on tape (pour un mot de passe).
- Une variable créée dans un script ne remonte jamais dans le terminal qui l'a lancé : le script reçoit une copie, pas l'original.

### Les fonctions (2 min)

**Tu montres** [centrale] :

```bash
saluer() {                   # définir : un nom, (), des accolades, AVANT de l'appeler
    local qui="$1"           # ses arguments : $1, $2… ; local : la variable reste dans la fonction
    echo "Bonjour $qui"
}
saluer Awa                   # appeler : sans parenthèses ni virgules. Affiche « Bonjour Awa »
message=$(saluer Koffi)      # récupérer ce qu'elle affiche
est_pair() { [ $(( $1 % 2 )) -eq 0 ]; }     # son code de retour : celui de sa dernière commande
if est_pair 4; then echo "4 est pair"; fi
```

**Tu dis** : une fonction a deux sorties. **Ce qu'elle affiche**, qu'on récupère avec `$( )`. **Son code de retour** : 0 veut dire vrai, ou succès, et on le teste avec `if`. `return 1` donne un code, pas une valeur.

### `if` et `for`, en une minute (ils sont déjà dans `bonjour.sh`)

```bash
if [ -f "$f" ]; then …; elif [ -d "$f" ]; then …; else …; fi
# -f fichier · -d dossier · -z vide · -n pas vide · = et != pour du texte · -eq -ne -lt -gt pour des nombres
for f in *.log; do echo "$f"; done
```

**Ils retiennent** : un script = un shebang + `chmod +x` (le `.sh` est facultatif) ; pas d'espace autour du `=` ; toujours `"$variable"` entre guillemets ; `$1` et `"$@"` pour les arguments, `read` pour le clavier, `export` pour l'environnement ; une fonction affiche quelque chose et renvoie un code.

**En retard ?** Saute `export` et le tableau : ils sont dans le support.

## 1:15 · Bash fiable (25 min) · diapos 15 à 19

**Le but** : un script qui s'arrête au premier problème, dit pourquoi, et se relance sans dégât.

**Diapo 15, le squelette (3 min).** Lis-le ligne à ligne : tout ce qu'ils viennent de voir y est (le shebang, `set`, une variable avec une valeur par défaut `${1:-…}`, des fonctions, `while read`, `main "$@"`). Deux nouveautés : `${login%%#*}` enlève tout à partir du premier `#` (le commentaire), et `${login//[[:space:]]/}` enlève toutes les espaces, y compris le `\r` des fichiers Windows.

**Diapo 16, les trois filets (5 min).**

```bash
false | true; echo $?                     # 0 : le tube cache l'échec
set -o pipefail; false | true; echo $?    # 1
bash -c 'set -u; echo "fin : $DOSSIER"'   # bash: line 1: DOSSIER: unbound variable
```

**Tu dis** : `-e` arrête le script au premier échec ; `-u` refuse une variable jamais définie (un script d'installation a effacé des dossiers personnels entiers avec `rm -rf "$DOSSIER/"*` et une variable vide) ; `pipefail` fait échouer un tube dès qu'une de ses commandes échoue.

**Diapo 17, codes de retour, fonctions, guillemets (4 min).**

```bash
grep -q root /etc/passwd; echo $?          # 0 : trouvé
grep -q personne /etc/passwd; echo $?      # 1 : pas trouvé
f="mon rapport.txt"; touch "$f"; ls $f     # « mon » et « rapport.txt » introuvables : deux mots au lieu d'un
ls "$f"; rm "$f"
```

**Diapo 18, l'idempotence (8 min).** Sur centrale, le script de l'annexe B dans `/tmp/creer-comptes` :

```bash
printf 'demo-a\n# un commentaire\n\ndemo-b\n' > /tmp/equipe-demo.txt
sudo bash /tmp/creer-comptes /tmp/equipe-demo.txt; echo $?   # créé : demo-a, créé : demo-b, puis 0
sudo bash /tmp/creer-comptes /tmp/equipe-demo.txt; echo $?   # déjà là : demo-a, déjà là : demo-b, puis 0
# enlève le « if id -u … » et relance : useradd échoue, set -e arrête tout (code 9)
sudo userdel -r demo-a; sudo userdel -r demo-b               # le ménage
```

**Tu dis** : idempotent, ça veut dire qu'on peut le relancer dix fois et que le résultat est le même qu'une fois. On vérifie avant d'agir. Ansible (module 4) ne fait que ça, à grande échelle.

**Diapo 19, trap et shellcheck (5 min).** La démo qui fait rire : shellcheck sur le script de départ du TP 4.

```bash
shellcheck /usr/local/bin/mboa-comptes
# SC2148 : pas de shebang · SC2013 : un for sur la sortie d'une commande · SC2086 : des guillemets oubliés
```

Ne corrige pas : c'est le TP.

**Ils retiennent** : `set -euo pipefail` en tête de chaque script ; des guillemets autour de chaque variable ; vérifier avant d'agir ; shellcheck avant chaque commit.

---

# 1:40 · TP 4 : les tickets de Mboa Market (15 min) · diapo 20

Chacun se connecte (`ssh labo`) : les tickets s'affichent à la connexion. Le détail : `less /opt/mboa/TICKETS-TP4`. Le point de départ : `sudo labo-verifier tp04`, à 0/8.

**OPS-401 et OPS-402 ensemble, au tableau** :

```bash
sudo useradd -m -s /bin/bash deploy
sudo passwd -S deploy                        # deploy L … : verrouillé, sans mot de passe
sudo install -d -m 700 -o deploy -g deploy /home/deploy/.ssh
sudo install -m 600 -o deploy -g deploy /opt/mboa/cles/ci.pub /home/deploy/.ssh/authorized_keys
sudo ssh -i /var/lib/labo-tp04/ci_ed25519 -p 2222 deploy@127.0.0.1 'hostname; whoami'
sudo labo-verifier tp04                      # 2/8
```

Puis chacun avance seul. Pendant ce temps, `bash tp.sh notes tp04` te montre qui bloque. Ce que chaque ticket demande, pour répondre aux questions (le corrigé complet est dans `corriges/tp04.md`, qui ne va jamais sur les machines) :

| Ticket | Ce qu'ils font | Comment ils testent eux-mêmes |
|---|---|---|
| OPS-401 ★ | créer `deploy` : son dossier, `/bin/bash`, sans mot de passe, sans sudo | `sudo passwd -S deploy` affiche `L` |
| OPS-402 ★ | mettre `ci.pub` dans `/home/deploy/.ssh/authorized_keys` (700, 600, tout à deploy) | la clé de la CI entre : `sudo ssh -i /var/lib/labo-tp04/ci_ed25519 -p 2222 deploy@127.0.0.1 whoami` |
| OPS-403 ★★ | les six réglages dans `sshd_config.d/`, en déjouant `50-cloud-init.conf` | `sudo sshd -T -f /etc/mboa/passerelle/sshd_config`, puis la sonde : `(publickey)` seul |
| OPS-404 ★★ | `AllowUsers deploy` | la clé de stagiaire : `Permission denied` ; celle de la CI entre toujours |
| OPS-405 ★ | un shebang et `set -euo pipefail` en tête de `mboa-comptes` | `head -3 /usr/local/bin/mboa-comptes` et `bash -n` |
| OPS-406 ★★ | lire la liste avec `while read`, sauter les `#`, les lignes vides, les espaces et les `\r` ; ne pas recréer un compte qui existe | `sudo mboa-comptes; echo $?` deux fois de suite : 0 et 0 |
| OPS-407 ★★ | vérifier au début que la liste est lisible, sinon un message sur stderr et `exit 1` | `sudo mboa-comptes /nulle/part.txt; echo $?` : pas 0, avec un message |
| OPS-408 ★★★ | `restrict,command="/usr/local/bin/mboa-deployer"` devant la clé de la CI | quelle que soit la commande demandée, c'est `mboa-deployer` qui répond ; un tunnel `-R` est refusé |

Les pièges à leur laisser trouver : le `50-cloud-init.conf` de la passerelle (OPS-403), la ligne Windows de `equipe.txt` (OPS-406 : `cat -A` montre `^M`), et `set -e` qui ne voit pas l'échec dans `$( )` (OPS-407).

# 1:55 · Ce qu'il faut retenir, et la suite (5 min) · diapos 21 et 22

- Les six lignes de la diapo 21, lues à voix haute.
- D'ici samedi : finir le TP 4 (`sudo labo-verifier tp04` tout vert), le ★★★ en plus (le groupe `mboa`), lire `man sshd_config`.
- Prochain cours : le réseau pour DevOps (IP, ports, DNS, HTTP, TLS), avec leur sous-domaine.
- Après le cours : envoie `cours-03-support.pdf` dans le groupe, et fais le ménage des démos [centrale] :
  ```bash
  rm -r ~/demo-cles ~/demo-ca ~/demo-bash /tmp/creer-comptes /tmp/equipe-demo.txt
  ```

---

## Si ça coince

| Problème | Que faire |
|---|---|
| Un élève n'entre plus sur sa VM | `ssh labo-prénom` depuis ton ordinateur (ta clé), puis `sudo -iu prénom`. S'il a touché `/etc/ssh` : `sudo sshd -T`, et on trouve le fichier fautif. En dernier recours : la console de l'hébergeur |
| `Connection refused` sur le port 2222, juste après un `reload` | la passerelle redémarre : réessaie 2 secondes plus tard. Si ça dure : `sudo journalctl -u mboa-passerelle -n 20` |
| La passerelle d'un élève est arrêtée | sa configuration est refusée : `sudo sshd -t -f /etc/mboa/passerelle/sshd_config` dit la ligne fautive |
| La sonde dit `Host key verification failed` | ce compte n'est jamais entré sur la passerelle : fais d'abord l'exemple 1 (la question « yes ») |
| Le certificat est refusé | `ssh-keygen -L -f ~/demo-ca/awa-cert.pub` : le compte est-il dans *Principals* ? L'heure dans *Valid* ? Puis `sudo sshd -T -f /etc/mboa/passerelle/sshd_config`, et `grep -i` trustedusercakeys : la ligne est-elle lue ? As-tu fait le `reload` ? |
| `labo-verifier tp04` ne connaît pas le TP 4 | `bash tp.sh installer tp04 <prénom>` (le travail de l'élève est gardé) |
| Les tickets ne s'affichent plus à la connexion | `preparer.sh` a été relancé : `bash tp.sh installer tp04 <prénom>` |
| Un élève veut tout recommencer | `bash tp.sh reinitialiser tp04 <prénom>` |

## Si on te pose la question

- **« RSA 4096, ce n'est pas plus sûr qu'Ed25519 ? »** En théorie un peu, en pratique non : Ed25519 vaut un RSA 3072, ce qui est largement assez. Et elle est plus courte, plus rapide, sans réglage à rater.
- **« Une seule clé pour tous mes ordinateurs ? »** Non : une clé par ordinateur. Un portable volé, et on retire une seule clé.
- **« J'ai perdu ma clé, ou oublié ma phrase de passe ? »** On ne peut rien récupérer : on crée une nouvelle clé et on remplace la `.pub` sur les serveurs. Changer de phrase de passe (en connaissant l'ancienne) : `ssh-keygen -p -f ~/.ssh/id_ed25519`.
- **« La clé de la CI n'a pas de phrase de passe ? »** Un robot ne peut pas la taper. On la limite donc au maximum (OPS-408 : une seule commande possible) et on la range dans un coffre (les secrets de GitHub Actions, par exemple).
- **« Et les ordinateurs quantiques ? »** Ils casseraient RSA, ECDSA et Ed25519. Depuis 2022, OpenSSH protège déjà l'échange de clés (ce qui chiffre la session) ; des clés de signature post-quantiques arrivent.
- **« Mon Mac dit zsh, pas bash ? »** Apple est passé à zsh en 2019 et garde un vieux Bash 3.2. Nos scripts commencent par `#!/usr/bin/env bash` : ils tournent dans Bash quand même. Pour un Bash récent : `brew install bash`.
- **« `[ ]` ou `[[ ]]` ? »** `[ ]` marche partout, même dans `sh`. `[[ ]]` n'existe que dans Bash, mais il est plus tolérant (variables vides, `&&`, motifs). Dans un script Bash, les deux vont.

---

## Annexe A · `bonjour.sh`, pour les bases de Bash

```bash
#!/usr/bin/env bash
# bonjour.sh : les bases de Bash
set -euo pipefail

ville="${VILLE:-Douala}"        # une variable d'environnement, sinon Douala

saluer() {                      # une fonction : définie avant d'être appelée
    local qui="$1"              # $1 : le 1er argument donné à la fonction
    echo "Bonjour $qui, bienvenue à $ville !"
}

if [ "$#" -eq 0 ]; then         # $# : le nombre d'arguments du script
    read -r -p "Ton prénom : " prenom
    saluer "$prenom"
else
    for prenom in "$@"; do      # "$@" : tous les arguments, un par un
        saluer "$prenom"
    done
fi

echo "Script : $0 · arguments : $# · le $(date +%d/%m) · 6 x 7 = $((6 * 7))"
```

## Annexe B · `/tmp/creer-comptes`, pour la démo de la diapo 18

Le squelette de la diapo 15 avec la fonction de la diapo 18 (`nano /tmp/creer-comptes`, puis colle) :

```bash
#!/usr/bin/env bash
# creer-comptes : les comptes d'une liste, sans risque
set -euo pipefail

fichier="${1:-/opt/mboa/equipe.txt}"

erreur() { printf 'erreur : %s\n' "$*" >&2; exit 1; }

creer_compte() {
    local login="$1"
    if id -u "$login" > /dev/null 2>&1; then
        echo "déjà là : $login"
        return 0
    fi
    useradd -m -s /bin/bash "$login"
    echo "créé : $login"
}

main() {
    [ -r "$fichier" ] || erreur "liste introuvable : $fichier"
    while IFS= read -r login || [ -n "$login" ]; do
        login="${login%%#*}"              # sans commentaire
        login="${login//[[:space:]]/}"    # sans espace (ni \r)
        [ -n "$login" ] || continue
        creer_compte "$login"
    done < "$fichier"
}

main "$@"
```
