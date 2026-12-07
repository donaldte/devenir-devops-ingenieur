# Déroulé de la séance · Atelier : administrer un serveur Linux

> **Le déroulé de la séance**, tel que le formateur l'a suivi pendant le cours enregistré : ce qu'il dit,
> ce qu'il tape, et ce qui s'affiche. Pendant la formation, `centrale` était la machine du formateur, et
> chaque élève avait `prénom.formationdevops.xyz` ; chez toi, c'est **ta** machine de labo et **ton** domaine.
> Les commandes `bash tp.sh …` du formateur deviennent `sudo ./labo.sh …` ([DEMARRER.md](../../../../DEMARRER.md)).

**Administrer un serveur Linux.** 4 heures avec 1 heure de pause : de 8 h à midi à Montréal, de 14 h à 18 h à Douala.

**Le fil rouge.** La boutique en ligne de Mboa Market arrive sur la pré-production. On crée le compte de Nadia et le dossier du site, on installe Nginx, Nadia livre la boutique, on la met en ligne. Puis on fait de l'API du stock un vrai service systemd, derrière Nginx. Enfin Koffi publie la version de novembre, la boutique casse, et on la répare en lisant les journaux, comme en entreprise.

C'est le **TP 3** : 14 tickets courts sur chaque VM, ta `centrale` comprise. On les fait tous ensemble, un par un.

---

## La boucle : comment se passe chaque ticket

Les 14 tickets suivent tous la même boucle, sans exception :

| Étape | Qui | Ce qui se passe |
|---|---|---|
| **1. Pourquoi** | toi | Le contexte d'entreprise en une ou deux phrases (le **Dis** de chaque ticket). |
| **2. Je fais** | toi, sur `centrale`, écran partagé | Tu tapes chaque commande en expliquant chacun de ses morceaux, puis tu lis la sortie avec eux. Tu finis par `sudo labo-verifier tp03` : ton ticket passe au vert. |
| **3. Vous faites** | eux, sur leur VM | Ils tapent les mêmes commandes. Tu laisses ton terminal à l'écran : c'est leur modèle. |
| **4. Check** | tout le monde | Ils lancent `sudo labo-verifier tp03`. Toi, sur ton ordinateur, `bash tp.sh notes tp03` : la colonne du ticket doit être verte partout. |
| **5. Suivant** | toi | Une phrase qui relie au ticket suivant. |

**Au check, si quelqu'un est rouge :**
1. Demande-lui de lire à voix haute la ligne `→` sous son ticket : c'est l'indice du vérificateur, il dit ce qui manque.
2. Chaque ticket de cette fiche a un encadré **Si c'est rouge** avec les indices les plus fréquents et la commande qui répare.
3. Deux minutes au plus. Si ça ne suffit pas, passe au ticket suivant et aide-le pendant le prochain **Vous faites** : les autres ne doivent pas attendre.

**Le tableau de la classe.** `bash tp.sh notes tp03` interroge les 7 VM des élèves (pas `centrale`), en 15 à 20 secondes :

```text
tp03 — scores au 08/11 14:52

Élève     301  302  303  304  305  306  307  308  309  310  311  312  313  314  Score
nora      ✓    ✓    ✗    ✗    ✗    ✗    ✗    ✗    ✗    ✗    ✗    ✗    ✗    ✗    2/14
omar      ✓    ✓    ✗    ✗    ✗    ✗    ✗    ✗    ✗    ✗    ✗    ✗    ✗    ✗    2/14
diane     ✓    ✗    ✗    ✗    ✗    ✗    ✗    ✗    ✗    ✗    ✗    ✗    ✗    ✗    1/14
…
```

Ici, au check d'OPS-302 : nora et omar ont fini, diane est rouge sur 302. Tu lui demandes de lire son indice.

**Comment lire cette fiche.**
- **Dis :** la phrase à dire, presque mot pour mot.
- Chaque commande est seule dans son bloc, puis expliquée **morceau par morceau**. Lis l'explication à voix haute, puis tape la commande.
- **Tu vois :** la sortie, puis ce qu'il faut leur faire remarquer. Les sorties viennent d'une vraie VM du labo (l'élève s'appelle Awa) : chez eux, les numéros (PID, UID, heures) changent.
- Chaque fichier de configuration est expliqué **ligne par ligne**.

**Sur `centrale`, tu es root.** Ton invite est `root@centrale:~#`, la leur `awa@awa:~$`. Tape quand même `sudo` devant chaque commande : ce sont les commandes qu'ils taperont. Deux différences à connaître :
- ton `umask` affiche `0022`, le leur `0002` (OPS-302) ;
- `centrale` n'a pas de compte élève : ton projet de démonstration est `/root/mboa-market-serveur` (OPS-314).

**Ton écran.** Trois fenêtres, et cette fiche à côté (téléphone, tablette ou second écran) :
1. un terminal sur `centrale`, en gros caractères (`Ctrl` et `+`) : c'est lui que tu partages ;
2. un terminal sur ton ordinateur, dans ton dossier `labo-preparation` : pour `bash tp.sh notes tp03` ;
3. un navigateur ouvert sur `http://<IP de centrale>/`.

---

## L'horaire

| Temps | Montréal | Douala | Quoi | Durée |
|---|---|---|---|---|
| 0:00 | 8 h 00 | 14 h 00 | Accueil, connexion, la boucle | 5 min |
| 0:05 | 8 h 05 | 14 h 05 | Vos difficultés : le TP 1 et le TP 2 | 25 min |
| 0:30 | 8 h 30 | 14 h 30 | OPS-301 Le compte de Nadia | 10 min |
| 0:40 | 8 h 40 | 14 h 40 | OPS-302 Le dossier du site | 12 min |
| 0:52 | 8 h 52 | 14 h 52 | OPS-303 Nginx sur le serveur | 14 min |
| 1:06 | 9 h 06 | 15 h 06 | OPS-304 Nadia livre la boutique | 6 min |
| 1:12 | 9 h 12 | 15 h 12 | OPS-305 La boutique en ligne, avec ses journaux | 23 min |
| 1:35 | 9 h 35 | 15 h 35 | OPS-306 Le compte de l'API du stock | 7 min |
| 1:42 | 9 h 42 | 15 h 42 | Le point avant la pause | 3 min |
| **1:45** | **9 h 45** | **15 h 45** | **Pause** | **1 h** |
| 2:45 | 10 h 45 | 16 h 45 | OPS-307 L'API du stock devient un service | 16 min |
| 3:01 | 11 h 01 | 17 h 01 | OPS-308 La preuve : systemd relance l'API | 6 min |
| 3:07 | 11 h 07 | 17 h 07 | OPS-309 Nginx devant l'API | 9 min |
| 3:16 | 11 h 16 | 17 h 16 | OPS-310 Publier la version de novembre | 5 min |
| 3:21 | 11 h 21 | 17 h 21 | OPS-311 Incident : les promotions en 403 | 9 min |
| 3:30 | 11 h 30 | 17 h 30 | OPS-312 Incident : le stock en 502 | 12 min |
| 3:42 | 11 h 42 | 17 h 42 | OPS-313 Défi : corriger l'outil de publication | 8 min |
| 3:50 | 11 h 50 | 17 h 50 | OPS-314 Le projet sur GitHub | 5 min |
| 3:55 | 11 h 55 | 17 h 55 | Fin : le tableau, et d'ici mercredi | 5 min |

C'est serré après la pause. Si tu prends du retard, le **plan de secours** est à la fin de cette fiche.

---

## 0. Avant l'atelier

### La veille ou le matin, sur ton ordinateur

Dézippe `labo-tp03.zip` dans ton dossier `labo-preparation`. Il remplace `tp.sh`, `tp/` et `corriges/`, sans toucher à `machines.csv` ni à ta clé. Puis, depuis ce dossier :

```bash
bash tp.sh installer tp03
```

- `bash tp.sh` : ton script d'administration du labo. Il lit `machines.csv` et se connecte à chaque VM avec ta clé.
- `installer` : envoie le TP sur les machines et l'installe. Si une version précédente du TP 3 est déjà là, il la met à jour sans toucher au travail des élèves.
- `tp03` : le TP 3. Sans prénom après, c'est pour les 8 machines, la tienne comprise.

**Tu vois :** pour chaque machine, `== prénom (IP)` puis `TP 3 installé sur prénom`, et à la fin `Fait.` Nginx n'est pas installé : c'est leur premier geste de la partie 1.

```bash
bash tp.sh notes tp01
```

- `notes` : lance le vérificateur sur chaque VM d'élève et affiche le tableau.
- `tp01` : le TP 1, rendu ce matin.

**Garde une copie de ce tableau** (une capture d'écran) : c'est la note du TP 1 telle qu'il a été rendu. Pendant l'atelier, ceux qui ont raté un ticket le répareront sur leur VM, et le tableau changera.

Poste le message de la dernière partie de cette fiche dans le groupe.

### 30 minutes avant, sur `centrale`

```bash
ssh labo-centrale
```

- `ssh` : ouvre un terminal sur une autre machine.
- `labo-centrale` : le raccourci que `preparer.sh` a écrit pour ta machine (son IP, ton compte, ta clé).

```bash
sudo labo-verifier tp03
```

**Tu vois :** `Score : 0/14`, quatorze lignes rouges. C'est normal : tu vas tout faire en direct.

Trois choses à préparer sur `centrale`, une seule fois :

1. **Nginx doit être absent** pour que tu l'installes en direct (OPS-303). Si `OPS-303` est déjà vert, remets d'abord le TP 3 de `centrale` à zéro depuis ton ordinateur (`bash tp.sh reinitialiser tp03 centrale`), puis, sur `centrale` :
   ```bash
   sudo apt purge -y nginx nginx-common
   ```
   - `apt purge` : désinstalle le paquet **et** ses fichiers de configuration ;
   - `-y` : répond oui à la question de confirmation ;
   - `nginx nginx-common` : le programme, et sa configuration.
2. **Ton projet de démonstration** (OPS-314) : `centrale` n'a pas de compte élève, ton projet sera celui de root, `/root/mboa-market-serveur`. Tu le crées en direct ; ici, tu prépares seulement Git et GitHub.
   ```bash
   git config --global user.name "Ton prénom Ton nom"
   git config --global user.email "ton-compte@users.noreply.github.com"
   ```
   - `git config --global` : le nom et l'adresse qui signeront tes commits sur cette machine ;
   - l'adresse `noreply` de GitHub (*Settings → Emails*) : chaque commit d'un dépôt public montre son adresse, celle-ci protège la tienne.

   Pour pousser en direct, `centrale` a besoin d'une clé. Pas ta clé personnelle : une **clé de déploiement**, qui ne peut pousser que vers un seul dépôt. Sur GitHub, crée le dépôt **vide** `mboa-market-serveur` (ne coche rien), puis sur `centrale` :
   ```bash
   ssh-keygen -t ed25519 -f ~/.ssh/github-atelier -N "" -C "centrale, atelier du 8 novembre"
   ```
   - `-t ed25519` : le type de clé ; `-f ~/.ssh/github-atelier` : le fichier, à part de tes autres clés ; `-N ""` : sans phrase de passe ; `-C` : un commentaire, pour la reconnaître sur GitHub.
   ```bash
   cat ~/.ssh/github-atelier.pub
   ```
   - la partie publique, à coller dans le dépôt : *Settings → Deploy keys → Add deploy key*, en cochant *Allow write access*.
   ```bash
   printf 'Host github.com\n    IdentityFile ~/.ssh/github-atelier\n    IdentitiesOnly yes\n' >> ~/.ssh/config
   ```
   - pour `github.com`, SSH utilisera cette clé-là, et seulement elle.
   ```bash
   ssh -T git@github.com
   ```
   **Tu vois :** `Hi ton-compte/mboa-market-serveur! You've successfully authenticated, but GitHub does not provide shell access.` Après l'atelier, retire la clé du dépôt. Pas le temps ? Tu feras tout jusqu'au commit sur `centrale`, et le push sur l'écran d'un élève.
3. **Le TP 1, si tu veux refaire ses tickets en direct à l'ouverture.** S'il est déjà fait sur `centrale`, remets-le à zéro depuis ton ordinateur : `bash tp.sh reinitialiser tp01 centrale` (il te demande de taper `centrale` pour confirmer).

Ouvre un **deuxième terminal** sur `centrale` (`ssh labo-centrale`) : il servira à suivre les journaux en direct, à OPS-305. Ouvre le PDF du support : tu le posteras dans le groupe en ouvrant l'atelier.

Ces deux commandes se font sur `centrale`, en root, **une seule fois**, avant l'atelier ou pendant la pause. Elles permettent à `centrale` de pousser vers ton dépôt `mboa-market-serveur`, et vers aucun autre.

Pour comprendre, rappel : la commande `ssh-keygen` du point précédent a créé deux fichiers.
- `~/.ssh/github-atelier` est la clé **privée**. Elle reste sur `centrale` : ne l'affiche pas et ne la copie nulle part.
- `~/.ssh/github-atelier.pub` est la clé **publique**. C'est celle que tu donnes à GitHub.

**1. Donner la clé publique à GitHub**

```bash
cat ~/.ssh/github-atelier.pub
```

Tu vois une seule ligne, de ce genre :

```
ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAA…(longue suite)… centrale, atelier du 8 novembre
```

Copie-la **en entier**, de `ssh-ed25519` jusqu'à la fin. Puis, dans ton navigateur :
1. Ouvre ton dépôt vide `https://github.com/<ton-compte>/mboa-market-serveur`.
2. Clique sur **Settings**, celui du dépôt : le dernier onglet, après *Insights*. Pas celui de ton profil.
3. Dans le menu de gauche, choisis **Deploy keys**, puis **Add deploy key**.
4. Remplis les champs :
   - *Title* : `centrale` ;
   - *Key* : colle la ligne ;
   - coche **Allow write access** : sans cette case, la clé peut lire le dépôt mais pas pousser.

   Clique ensuite sur **Add key**. GitHub peut te redemander ton mot de passe.

Pourquoi une deploy key plutôt que ta clé de compte ? Une clé ajoutée dans les réglages de ton profil peut pousser vers **tous** tes dépôts. La deploy key ne peut pousser que vers ce dépôt de démonstration. C'est plus prudent sur une machine de labo où tu es root.

**2. Dire à SSH d'utiliser cette clé pour GitHub**

```bash
printf 'Host github.com\n    IdentityFile ~/.ssh/github-atelier\n    IdentitiesOnly yes\n' >> ~/.ssh/config
```

Cette commande ajoute trois lignes à la fin de `~/.ssh/config`, le fichier de réglages de SSH :

```
Host github.com
    IdentityFile ~/.ssh/github-atelier
    IdentitiesOnly yes
```

- `Host github.com` : les deux lignes suivantes ne valent que pour les connexions vers GitHub.
- `IdentityFile ~/.ssh/github-atelier` : SSH utilise cette clé. Sans cette ligne, il ne cherche que les noms par défaut (`id_ed25519`, `id_rsa`…). Il ne trouverait pas ta clé, et GitHub répondrait `Permission denied (publickey)`.
- `IdentitiesOnly yes` : il essaie **seulement** cette clé, et pas les autres clés que root pourrait avoir.
- Dans la commande elle-même :
  - `printf` écrit le texte, et chaque `\n` est un retour à la ligne ;
  - `>>` ajoute à la fin du fichier sans effacer ce qui s'y trouve. Un seul `>` l'écraserait.
  
  Lance-la une seule fois.

Tu peux aussi le faire à la main : `nano ~/.ssh/config`, tape les trois lignes, puis `Ctrl+O`, Entrée, `Ctrl+X`.

**3. Tester**

```bash
ssh -T git@github.com
```

La première fois, SSH demande `Are you sure you want to continue connecting (yes/no/[fingerprint])?`. L'empreinte affichée doit être celle de GitHub, `SHA256:+DiY3wvvV6TuJJhbpZisF/zLDA0zPMSvHdkr4UvCOqU`. Si c'est bien elle, tape `yes`. Tu dois ensuite voir :

```
Hi <ton-compte>/mboa-market-serveur! You've successfully authenticated, but GitHub does not provide shell access.
```

Le message affiche le nom du dépôt, pas seulement ton compte : la connexion utilise donc bien la deploy key. Après ça, `git push` marche depuis `centrale`, vers ce dépôt seulement.

**Si ça bloque ou que le temps manque**, laisse tomber cette étape. Fais OPS-314 sur `centrale` jusqu'au commit, et montre le push sur l'écran d'un élève. Après l'atelier, retire la clé de GitHub, sur la même page : *Deploy keys*, puis *Delete*.

---

## 1. Accueil (0:00 → 0:05 · 8 h 00 Montréal · 14 h 00 Douala)

Poste le PDF du support dans le groupe.

**Dis :** « Aujourd'hui, c'est de la pratique. La boutique en ligne de Mboa Market arrive sur notre serveur. On va créer le compte de Nadia, installer Nginx, mettre la boutique en ligne, écrire notre propre service. Puis Koffi va publier une nouvelle version… et la boutique va casser. On la réparera en lisant les journaux. Quatorze tickets, comme en entreprise. »

**Dis :** « Pour chaque ticket : je le fais sur ma machine, en expliquant chaque commande. Vous le faites sur la vôtre. Puis on vérifie tous ensemble avec labo-verifier. Quand tout le monde est au vert, on passe au suivant. »

Ils se connectent à leur VM :

```bash
ssh prénom@IP
```

**Ils voient :** le message de connexion du labo, avec `Ton score : sudo labo-verifier tp03`.

```bash
sudo labo-verifier tp03
```

- `sudo` : le vérificateur a besoin de root pour tout regarder (les comptes, les journaux, Nginx).
- `labo-verifier` : le vérificateur du labo. Il ne corrige rien : il dit ce qui manque.
- `tp03` : le numéro du TP. Sans numéro, il liste les TP de la machine.

**Ils voient :** `Score : 0/14`. Sous chaque ticket rouge, une ligne `→` : l'indice.

Toi, sur ton ordinateur :

```bash
bash tp.sh notes tp03
```

**Tu vois :** une ligne par élève, tout en `✗`, score `0/14`. Une ligne `pas de réponse` veut dire que sa VM ne répond pas : règle-le maintenant, pas au premier ticket.

---

## 2. Vos difficultés de la semaine (0:05 → 0:30 · 8 h 05 · 14 h 05)

Le plan l'annonce : 25 minutes où chacun présente ses difficultés. On les traite avec la même boucle : l'élève dit ce qui a bloqué, tu répares sur `centrale`, ceux qui l'avaient raté réparent sur leur VM, puis `sudo labo-verifier tp01`.

```bash
bash tp.sh notes tp01
```

Partage le tableau. Prends les **deux ou trois colonnes les plus rouges**, pas plus. Pour chacune :
1. demande à un élève qui l'a ratée ce qu'il a tapé, et ce qu'il a vu ;
2. **Je fais** : le bloc du ticket ci-dessous, sur `centrale` ;
3. **Vous faites** : ceux qui l'ont raté réparent leur VM (3 minutes) ;
4. **Check** : `sudo labo-verifier tp01`, et la ligne passe au vert.

Le corrigé complet est dans `corriges/tp01.md`, et les diapos 5 à 7 montrent les pièges.

### OPS-101 — Le journal de bord

**Le piège.** Le dépôt est cloné en HTTPS : GitHub refuse alors le mot de passe au moment de pousser. Ou le dernier commit n'est pas poussé.

Ce ticket-là ne se montre pas sur `centrale` : elle n'a pas de compte élève, et son journal n'est pas relié à GitHub. Fais-le sur ton propre devops-journal, sur ton ordinateur, ou demande à un élève de partager son écran.

```bash
cd ~/devops-journal
```

- `cd` : entrer dans un dossier.
- `~/devops-journal` : le dossier `devops-journal` de ton dossier personnel (`~`).

```bash
git remote -v
```

- `git remote` : les dépôts distants que connaît ce dépôt local.
- `-v` : affiche aussi leur adresse.

**Ils voient :** `origin git@github.com:prénom/devops-journal.git (fetch)` et `(push)`. Si l'adresse commence par `https://`, c'est le piège :

```bash
git remote set-url origin git@github.com:<compte>/devops-journal.git
```

- `set-url origin` : change l'adresse du distant qui s'appelle `origin`.
- `git@github.com:…` : l'adresse SSH. Git s'authentifie avec la clé SSH de la VM, ajoutée dans GitHub (Settings → SSH and GPG keys).

```bash
git status
```

**Ils voient :** `Your branch is ahead of 'origin/main' by 1 commit` : un commit n'est pas sur GitHub.

```bash
git push
```

- `push` : envoie les commits locaux sur GitHub.

**Dis :** « Ce qui n'est pas poussé n'existe pas. Le vérificateur regarde GitHub, pas votre VM. »

### OPS-102 — Onboarding d'amina et koffi

**Le piège.** `useradd` sans `-m` (pas de dossier personnel), ou sans `-s /bin/bash` (le shell devient `/bin/sh`), ou `usermod -G` sans `-a` (koffi perd ses autres groupes).

```bash
sudo groupadd equipe
```

- `groupadd equipe` : crée le groupe `equipe`.

```bash
sudo useradd -m -s /bin/bash -G equipe amina
```

- `useradd` : crée un compte.
- `-m` : avec son dossier personnel, `/home/amina`.
- `-s /bin/bash` : avec bash comme shell.
- `-G equipe` : membre du groupe `equipe`, en plus de son groupe à elle.
- `amina` : le nom du compte.

Même commande pour `koffi`. Si un compte existe déjà mal créé (sans dossier ou sans bash) et qu'il n'y a rien dedans, le plus simple est de le refaire :

```bash
sudo userdel -r amina
```

- `userdel` : supprime le compte ; `-r` : avec son dossier personnel s'il en a un.

Et s'il manque seulement le groupe :

```bash
sudo usermod -aG equipe koffi
```

- `usermod` : modifie un compte existant.
- `-a` : **ajoute** (append). Sans `-a`, `-G` **remplace** tous ses groupes par `equipe`.
- `-G equipe` : le groupe à ajouter.

```bash
id amina
```

**Ils voient :** `groups=…(amina),…(equipe)`.

### OPS-103 — Le dossier d'équipe

**Le piège.** `chmod 775` (jules, qui n'est pas de l'équipe, peut lire), ou l'oubli du setgid (les fichiers d'amina sont au groupe `amina`, et koffi ne peut pas les modifier).

```bash
sudo mkdir -p /srv/mboamarket/partage
```

- `mkdir` : crée un dossier ; `-p` : sans erreur s'il existe déjà, et avec les dossiers parents si besoin.

```bash
sudo chown root:equipe /srv/mboamarket/partage
```

- `chown` : change le propriétaire ; `root:equipe` : propriétaire root, groupe `equipe`.

```bash
sudo chmod 2770 /srv/mboamarket/partage
```

- `chmod` : change les droits.
- `2` : le setgid. Tout fichier créé dedans prend le groupe du dossier, `equipe`.
- `7` : root a tous les droits (lire, écrire, traverser).
- `7` : le groupe `equipe` a tous les droits.
- `0` : les autres n'ont rien. jules ne peut même pas lister le dossier.

```bash
sudo -u jules ls /srv/mboamarket/partage
```

- `sudo -u jules` : lance la commande **en tant que** jules, pour tester ses droits.

**Ils voient :** `Permission denied`. C'est la preuve.

### OPS-104 — Le secret de l'application

**Le piège.** `chmod 600` en laissant le fichier à root : l'application (`mboa`) ne peut plus lire sa configuration, et le site tombe. Ou `chown mboa` : l'application peut alors modifier son propre secret.

```bash
sudo chown root:mboa /srv/mboamarket/config/.env
sudo chmod 640 /srv/mboamarket/config/.env
```

- `root:mboa` : root possède le fichier ; le groupe `mboa`, celui de l'application, peut le lire.
- `640` : root lit et écrit (6), le groupe lit (4), les autres rien (0).

```bash
sudo -u mboa cat /srv/mboamarket/config/.env
sudo -u jules cat /srv/mboamarket/config/.env
```

**Ils voient :** le contenu pour `mboa`, `Permission denied` pour jules.

**Dis :** « Un secret qui a été lisible par tous est compromis : en entreprise, on change le mot de passe et la clé. C'est la rotation des secrets. »

### OPS-105 — L'incident des photos

**Le piège.** `chmod 777` : n'importe quel compte peut alors déposer un fichier que le site servira.

```bash
grep "Permission denied" /var/log/mboamarket/app.log
```

- `grep "texte" fichier` : affiche les lignes du fichier qui contiennent ce texte.

**Ils voient :** `PermissionError: [Errno 13] Permission denied: '/srv/mboamarket/uploads/…'`.

```bash
ls -ld /srv/mboamarket/uploads
```

- `ls -l` : les détails (droits, propriétaire, groupe) ; `-d` : du dossier lui-même, pas de son contenu.

**Ils voient :** `drwxr-xr-x … root root` : le dossier est à root, et l'application tourne sous `mboa`.

```bash
sudo chown mboa:mboa /srv/mboamarket/uploads
sudo chmod 750 /srv/mboamarket/uploads
```

- `mboa:mboa` : le dossier appartient à l'application.
- `750` : mboa a tout (7), son groupe lit et traverse (5), les autres rien (0).

```bash
sudo -u mboa touch /srv/mboamarket/uploads/essai
sudo rm /srv/mboamarket/uploads/essai
```

- `touch` : crée un fichier vide. Si `mboa` y arrive, l'application aussi.

### OPS-106 — Déployer sans être administrateur

**Le piège.** Modifier `/etc/sudoers` sans `visudo` (une faute de frappe, et plus personne n'a sudo), ou mettre koffi dans le groupe `sudo` « pour aller vite ».

```bash
sudo visudo -f /etc/sudoers.d/mboa-deploy
```

- `visudo` : l'éditeur de règles sudo. Il vérifie la syntaxe avant d'enregistrer.
- `-f /etc/sudoers.d/mboa-deploy` : la règle va dans son propre fichier, pas dans `/etc/sudoers`.

Écris cette ligne, puis enregistre :

```text
koffi ALL=(root) NOPASSWD: /usr/local/bin/mboa-deploy
```

- `koffi` : à qui s'applique la règle.
- `ALL=` : sur toutes les machines (une règle peut viser une machine précise).
- `(root)` : il peut lancer la commande en tant que root.
- `NOPASSWD:` : sans redemander de mot de passe.
- `/usr/local/bin/mboa-deploy` : la **seule** commande autorisée, avec son chemin complet.

```bash
sudo visudo -c
```

- `-c` : vérifie toutes les règles. **Ils voient :** `parsed OK` pour chaque fichier.

```bash
sudo -u koffi sudo -n /usr/local/bin/mboa-deploy
sudo -u koffi sudo -n id
```

- `-n` : sudo ne pose pas de question ; s'il lui faudrait un mot de passe, il refuse.

**Ils voient :** le déploiement passe, `id` est refusé (`a password is required`). C'est le moindre privilège.

### Le TP 2 : on répond par la méthode

Le TP 2 se rend mercredi. Pour chaque question, **ne donne jamais la commande qui répare** : donne l'endroit où regarder, et fais-leur lire ce qu'ils y voient.

| Ticket | La question qu'ils posent | Ta réponse : où regarder |
|---|---|---|
| OPS-201 | « Je ne trouve pas le programme » | `top`, puis `P` pour trier par processeur. Lis la colonne USER et la colonne TIME+. |
| OPS-202 | « apt ne trouve pas le paquet » | `sudo apt update` d'abord : la liste des paquets de la VM est peut-être vieille. |
| OPS-203 | « Le service ne démarre pas » | `systemctl status mboa-api` pour le code de sortie, puis `sudo journalctl -u mboa-api`. Une erreur à la fois, `daemon-reload` après chaque modification. |
| OPS-204 | « Mon timer ne se déclenche pas » | `systemctl list-timers`, puis `systemd-analyze calendar` sur ta ligne `OnCalendar=`. |
| OPS-205 | « Je ne trouve pas l'erreur » | `sudo journalctl -t mboa-paiement`, puis l'option qui filtre par priorité (`man journalctl`, cherche `--priority`). |
| OPS-206 | « J'ai supprimé, mais df ne bouge pas » | `sudo lsof +L1` : qui garde encore le fichier ouvert ? |

**Suivant.** **Dis :** « On attaque le TP 3. Gardez votre terminal ouvert, on ne le quittera plus. »

---

## 3. Partie 1 — Les comptes, Nginx et la boutique (0:30 → 1:45)

Diapos 9 et 10 : les tickets de la journée. **Dis :** « Quatorze tickets, comme les tickets d'une équipe : chacun a son contexte, ce qu'il faut faire, et un critère d'acceptation. Le critère, c'est ce que vérifie labo-verifier. »

### OPS-301 ★ — Le compte de Nadia (0:30 → 0:40 · 8 h 30 · 14 h 30)

Je fais : 3 min · Vous faites : 4 min · Check : 3 min.

**Dis :** « Nadia, webdesigneuse, arrive demain. C'est elle qui mettra à jour les pages du site. Elle a besoin d'un compte à elle et d'être dans l'équipe web. Elle n'a pas besoin d'être administratrice du serveur. »

#### Je fais

```bash
sudo groupadd web
```

- `sudo` : créer un groupe modifie `/etc/group`, un fichier du système. Il faut être root le temps de cette commande.
- `groupadd` : crée un groupe.
- `web` : son nom. C'est le groupe de l'équipe qui fabrique le site.

**Tu vois :** rien. Sous Linux, une commande qui réussit se tait.

```bash
sudo useradd -m -s /bin/bash -G web nadia
```

- `useradd` : crée un compte.
- `-m` : crée aussi son dossier personnel, `/home/nadia`.
- `-s /bin/bash` : son shell, le programme qui l'accueille quand elle se connecte.
- `-G web` : membre du groupe `web`, en plus de son propre groupe `nadia`, que `useradd` crée tout seul.
- `nadia` : le nom du compte, en minuscules et sans accent.

**Tu vois :** rien.

**Dis :** « Pas de groupe sudo : elle n'en a pas besoin pour modifier des pages. Et pas de mot de passe : en vrai, elle se connecterait avec sa clé SSH. »

```bash
id nadia
```

- `id` : l'identité d'un compte, ses numéros et ses groupes.

**Tu vois :**

```text
uid=1002(nadia) gid=1003(nadia) groups=1003(nadia),1002(web)
```

- `uid=1002(nadia)` : son numéro d'utilisateur. 1000 ou plus : un humain. Le système ne connaît que ce numéro ; le nom, c'est pour nous.
- `gid=1003(nadia)` : son groupe principal, à son nom : chaque compte a le sien.
- `groups=…,1002(web)` : tous ses groupes. `web` y est.

```bash
getent passwd nadia
```

- `getent` : lit une des bases du système.
- `passwd` : celle des comptes, `/etc/passwd`.
- `nadia` : la ligne de ce compte.

**Tu vois :**

```text
nadia:x:1002:1003::/home/nadia:/bin/bash
```

Sept champs séparés par `:` :
1. `nadia` : le nom ;
2. `x` : le mot de passe n'est pas ici, il est chiffré dans `/etc/shadow` ;
3. `1002` : l'UID ;
4. `1003` : le GID de son groupe principal ;
5. *(vide)* : un commentaire, son nom complet par exemple ;
6. `/home/nadia` : son dossier personnel ;
7. `/bin/bash` : son shell.

```bash
sudo labo-verifier tp03
```

**Tu vois :** `✓ OPS-301 ★ Le compte de Nadia`, les treize autres en rouge.

#### Vous faites

**Dis :** « À vous : les quatre commandes, sur votre VM. Notez-les dans votre devops-journal. »

#### Check

Tout le monde : `sudo labo-verifier tp03`. Toi : `bash tp.sh notes tp03`, colonne `301`.

**Si c'est rouge :**

| L'indice (la ligne `→`) | Ce qui s'est passé | Ce qui répare |
|---|---|---|
| `Le groupe web n'existe pas` | `groupadd` oublié, ou mal tapé (`Web`) | `sudo groupadd web` |
| `useradd: group 'web' does not exist` (au moment de `useradd`) | `useradd` avant `groupadd` | `sudo groupadd web`, puis refaire le `useradd` |
| `nadia n'a pas de dossier personnel : il fallait -m` | `-m` oublié | `sudo userdel nadia`, puis le `useradd` complet |
| `Le shell de nadia n'est pas /bin/bash` | `-s` oublié : le shell est `/bin/sh` | `sudo usermod -s /bin/bash nadia` |
| `nadia n'est pas dans le groupe web` | `-G web` oublié | `sudo usermod -aG web nadia` |

#### Suivant

**Dis :** « Nadia a son compte. Maintenant, l'endroit où elle va travailler : le dossier du site. »

### OPS-302 ★ — Le dossier du site (0:40 → 0:52 · 8 h 40 · 14 h 40)

Je fais : 5 min · Vous faites : 5 min · Check : 2 min.

**Dis :** « Avant d'installer quoi que ce soit, on se demande qui a besoin de quoi. L'équipe web écrit dans le dossier du site. Nginx, le serveur web, doit seulement le lire. Personne d'autre n'y écrit. » (diapo 11)

#### Je fais

```bash
sudo mkdir /srv/mboamarket/site
```

- `mkdir` : crée un dossier.
- `/srv/mboamarket/site` : `/srv` (*serve*), c'est là que Linux range les données des services que rend le serveur. Tout Mboa Market est dans `/srv/mboamarket`.

```bash
ls -ld /srv/mboamarket/site
```

- `ls -l` : la liste détaillée.
- `-d` : le dossier lui-même, pas ce qu'il contient.

**Tu vois :**

```text
drwxr-xr-x 2 root root 4096 Nov  8 13:41 /srv/mboamarket/site
```

- `d` : c'est un dossier.
- `rwx` : le propriétaire, root, lit (`r`), écrit (`w`) et traverse (`x`).
- `r-x` : le groupe lit et traverse, sans écrire.
- `r-x` : les autres, pareil.
- `root root` : le propriétaire, puis le groupe.

**Dis :** « Pour l'instant, seul root peut écrire dedans. Nadia ne pourrait rien y déposer. »

```bash
sudo chown root:web /srv/mboamarket/site
```

- `chown` (*change owner*) : change le propriétaire et le groupe.
- `root:web` : avant les deux-points, le propriétaire ; après, le groupe.

**Dis :** « Le dossier reste à root : personne de l'équipe ne peut le supprimer ni changer ses droits. Mais son groupe devient web. »

```bash
sudo chmod 2775 /srv/mboamarket/site
```

- `chmod` (*change mode*) : change les droits.
- `2775` : quatre chiffres, lus de gauche à droite :
  - `2` : le **setgid**. Tout fichier créé dans le dossier prend le groupe du dossier, `web`, au lieu du groupe de celui qui le crée ;
  - `7` = 4 + 2 + 1 = `r` + `w` + `x` : root a tout ;
  - `7` : le groupe `web` a tout : l'équipe crée, modifie et supprime ;
  - `5` = 4 + 1 = `r` + `x` : les autres lisent et traversent. Pour ce dossier, Nginx est un « autre » : il n'est pas dans le groupe `web`.

```bash
ls -ld /srv/mboamarket/site
```

**Tu vois :**

```text
drwxrwsr-x 2 root web 4096 Nov  8 13:42 /srv/mboamarket/site
```

- `rws` pour le groupe : le `s` à la place du `x`, c'est le setgid. Un `s` minuscule veut dire que le `x` est là aussi, dessous.
- `root web` : à root, au groupe `web`.

La preuve que le setgid marche :

```bash
sudo -u nadia touch /srv/mboamarket/site/essai
```

- `sudo -u nadia` : lance la commande **en tant que** nadia. C'est comme ça qu'un admin teste les droits de quelqu'un, sans connaître son mot de passe.
- `touch` : crée un fichier vide.

**Tu vois :** rien : nadia a pu écrire.

```bash
ls -l /srv/mboamarket/site
```

**Tu vois :**

```text
total 0
-rw-rw-r-- 1 nadia web 0 Nov  8 13:43 essai
```

- `nadia` : elle l'a créé, il est à elle.
- `web` : son groupe est `web`, pas `nadia` : c'est le setgid.
- `-rw-rw-r--` (664) : retiens ce nombre, on en parle tout de suite.

```bash
sudo rm /srv/mboamarket/site/essai
```

- `rm` : supprime le fichier d'essai. On ne laisse pas de déchets sur un serveur.

Puis l'umask (diapo 13) :

```bash
umask
```

- `umask` : affiche le masque, c'est-à-dire les droits qu'on **retire** à tout fichier qui naît.

**Ils voient :** `0002`. Toi, sur `centrale`, tu es root : `0022`.

```bash
sudo bash -c umask
```

- `sudo bash` : un shell en root ;
- `-c umask` : qui lance une seule commande, `umask`.

**Ils voient :** `0022`.

Explique avec le tableau de la diapo 13 :
- un fichier naît en `666` (`rw-rw-rw-`), un dossier en `777` ; l'umask en retire des droits ;
- `002` retire le `w` des autres : `664` pour un fichier, `775` pour un dossier. C'est l'umask des comptes humains sur Ubuntu : le vôtre, celui de Nadia. C'est pour ça que `essai` est né en 664 ;
- `022` retire aussi le `w` du groupe : `644` et `755`. C'est celui de root.

**Dis :** « Notez ces deux valeurs dans votre journal : elles vont servir. » **Ne fais pas encore le lien avec l'incident** : ils le découvriront à OPS-313.

```bash
sudo labo-verifier tp03
```

**Tu vois :** `✓ OPS-302`.

#### Vous faites

**Dis :** « À vous : le dossier, son propriétaire, ses droits, la preuve avec Nadia, puis vos deux umask. »

#### Check

Colonne `302`.

| L'indice | Ce qui s'est passé | Ce qui répare |
|---|---|---|
| `Le bit setgid manque … (chmod 2775)` | `chmod 775` | `sudo chmod 2775 /srv/mboamarket/site` |
| `… appartient à nadia : il doit appartenir à root` | `chown nadia:web` | `sudo chown root:web /srv/mboamarket/site` |
| `Tout le monde peut écrire dans …` | `chmod 2777` ou `777` | `sudo chmod 2775 /srv/mboamarket/site` |
| `Le dossier … n'existe pas` | faute dans le chemin (`Site`, `mboa-market`…) | `ls /srv/mboamarket` pour voir ce qu'il a créé |
| `chown: invalid group: 'root:web'` (en tapant) | OPS-301 pas fait | revenir à OPS-301 |

#### Suivant

**Dis :** « Le dossier est prêt. Il manque le programme qui va le servir aux visiteurs : Nginx. »

### OPS-303 ★ — Nginx sur le serveur (0:52 → 1:06 · 8 h 52 · 14 h 52)

Je fais : 6 min · Vous faites : 6 min · Check : 2 min.

**Dis :** « Un serveur web répond aux requêtes HTTP, sur le port 80. Nginx fait deux choses : il sert des fichiers, et il passe des requêtes à d'autres programmes. La boutique a besoin des deux. Gardez ce schéma : c'est la carte de la panne de cet après-midi. » (diapo 14)

#### Je fais

```bash
sudo apt update
```

- `apt` : le gestionnaire de paquets d'Ubuntu.
- `update` : télécharge la liste à jour des paquets disponibles. Ça n'installe rien.

**Tu vois :** des lignes `Hit:` et `Get:`, puis `Reading package lists... Done`.

```bash
sudo apt install -y nginx
```

- `install nginx` : télécharge et installe le paquet `nginx`, et ce dont il a besoin (`nginx-common`).
- `-y` : répond oui à la question « Do you want to continue? ».

**Tu vois** (la fin) :

```text
The following NEW packages will be installed:
  nginx nginx-common
…
Setting up nginx-common (1.24.0-2ubuntu7…) ...
Created symlink /etc/systemd/system/multi-user.target.wants/nginx.service → /usr/lib/systemd/system/nginx.service.
Setting up nginx (1.24.0-2ubuntu7…) ...
```

**Dis :** « Created symlink : le paquet a activé le service, Nginx redémarrera avec la machine. Et il l'a déjà démarré. »

```bash
systemctl status nginx
```

- `systemctl` : la commande qui parle à systemd, le chef d'orchestre des services de la machine.
- `status nginx` : l'état du service `nginx`.

**Tu vois :**

```text
● nginx.service - A high performance web server and a reverse proxy server
     Loaded: loaded (/usr/lib/systemd/system/nginx.service; enabled; preset: enabled)
     Active: active (running) since Sun 2026-11-08 13:54:08 UTC; 6s ago
       Docs: man:nginx(8)
   Main PID: 1132 (nginx)
      Tasks: 3 (limit: 9604)
     Memory: 2.3M
     CGroup: /system.slice/nginx.service
             ├─1132 "nginx: master process /usr/sbin/nginx -g daemon on; master_process on;"
             ├─1134 "nginx: worker process"
             └─1135 "nginx: worker process"
```

- `●` vert : le service tourne.
- `Loaded: … enabled` : il est activé, il démarrera avec la machine.
- `Active: active (running) since …` : il tourne, depuis telle heure (l'heure du serveur, souvent en UTC).
- `Main PID: 1132` : le numéro de son processus principal.
- `CGroup` : tous ses processus. Un maître, et des workers : un par processeur de la VM.

Si la sortie s'arrête sur `lines 1-20`, `q` pour quitter.

```bash
sudo ss -tlnp | grep ':80 '
```

- `ss` : les ports ouverts et les connexions.
- `-t` : TCP. `-l` : seulement ceux qui écoutent. `-n` : les ports en chiffres (`80`, pas `http`). `-p` : le programme qui écoute ; il faut `sudo` pour le voir.
- `|` : le tube. Il passe la sortie de `ss` à la commande suivante.
- `grep ':80 '` : ne garde que les lignes du port 80.

**Tu vois :**

```text
LISTEN 0      511          0.0.0.0:80        0.0.0.0:*    users:(("nginx",pid=1135,fd=5),("nginx",pid=1134,fd=5),("nginx",pid=1132,fd=5))
LISTEN 0      511             [::]:80           [::]:*    users:(("nginx",pid=1135,fd=6),("nginx",pid=1134,fd=6),("nginx",pid=1132,fd=6))
```

- `LISTEN` : à l'écoute.
- `0.0.0.0:80` : sur toutes les adresses IPv4 de la machine, port 80. `[::]:80`, c'est la même chose en IPv6.
- `users:(("nginx",pid=…` : qui écoute : nginx, ses trois processus.

```bash
curl -I http://localhost
```

- `curl` : un navigateur en ligne de commande.
- `-I` : seulement l'en-tête de la réponse, pas la page.
- `http://localhost` : la machine elle-même.

**Tu vois :**

```text
HTTP/1.1 200 OK
Server: nginx/1.24.0 (Ubuntu)
Date: Sun, 08 Nov 2026 13:54:15 GMT
Content-Type: text/html
Content-Length: 615
…
```

- `200 OK` : le code de la réponse. 200 : tout va bien.
- `Server: nginx/1.24.0 (Ubuntu)` : qui a répondu.
- `Content-Length: 615` : la taille de la page en octets : la page « Welcome to nginx ».

```bash
ps -o user,pid,ppid,cmd -C nginx
```

- `ps` : les processus.
- `-C nginx` : seulement ceux qui s'appellent `nginx`.
- `-o user,pid,ppid,cmd` : les colonnes à afficher : le compte, le numéro, le numéro du parent, la commande.

**Tu vois :**

```text
USER         PID    PPID CMD
root        1132       1 nginx: master process /usr/sbin/nginx -g daemon on; master_process on;
www-data    1134    1132 nginx: worker process
www-data    1135    1132 nginx: worker process
```

**Dis :** « Le maître tourne en root : il en a besoin pour ouvrir le port 80, réservé à root comme tous les ports sous 1024. Les workers, ceux qui parlent aux visiteurs, tournent sous www-data, un compte qui n'a aucun droit. Si on pirate un worker, on n'est pas root. Leur PPID, c'est le PID du maître : c'est lui qui les a lancés. »

Ouvre `http://<IP de centrale>/` dans ton navigateur : « Welcome to nginx! ».

```bash
sudo labo-verifier tp03
```

**Tu vois :** `✓ OPS-303`.

#### Vous faites

**Dis :** « À vous : l'installation, les quatre vérifications, puis votre IP dans votre navigateur. Notez sous quel compte tournent le maître et les workers. »

#### Check

Colonne `303`.

| Ce qu'ils voient | Ce qui se passe | Ce qui répare |
|---|---|---|
| `Could not get lock /var/lib/dpkg/lock-frontend` | les mises à jour automatiques d'Ubuntu tournent | attendre 2 à 3 minutes, relancer `apt install` |
| `Unable to locate package nginx` | `apt update` oublié | `sudo apt update`, puis relancer |
| `Nginx est installé, mais ne tourne pas` | rare : le port 80 est déjà pris | `sudo ss -tlnp | grep ':80 '`, puis `sudo journalctl -u nginx -n 20` |
| La page ne s'ouvre pas dans le navigateur, `curl` répond sur la VM | le réseau de leur école ou de leur entreprise filtre le port 80 | essayer depuis leur téléphone, sans le Wi-Fi ; sinon continuer avec `curl` |

#### Suivant

**Dis :** « Nginx tourne, mais il sert sa page de démonstration. Nadia vient de livrer la vraie boutique. »

### OPS-304 ★ — Nadia livre la boutique (1:06 → 1:12 · 9 h 06 · 15 h 06)

Je fais : 2 min · Vous faites : 3 min · Check : 1 min.

**Dis :** « Nadia a livré la première version du site dans le dossier des livraisons. C'est elle qui la dépose dans le dossier du site : les fichiers seront à elle. »

#### Je fais

```bash
ls -l /srv/mboamarket/livraisons/site-v1
```

**Tu vois :**

```text
drwxr-xr-x 2 root root 4096 Nov  8 07:30 images
-rw-r--r-- 1 root root 1848 Nov  8 07:30 index.html
-rw-r--r-- 1 root root 1412 Nov  8 07:30 stock.js
-rw-r--r-- 1 root root 2137 Nov  8 07:30 style.css
```

- `index.html` : la page d'accueil.
- `style.css` : sa mise en forme.
- `stock.js` : le petit programme de la page qui demande le stock à l'API.
- `images/` : le logo.

```bash
sudo -u nadia cp -r /srv/mboamarket/livraisons/site-v1/. /srv/mboamarket/site/
```

- `sudo -u nadia` : c'est Nadia qui copie : les nouveaux fichiers seront à elle.
- `cp` : copie. `-r` (récursif) : avec les sous-dossiers.
- `/srv/mboamarket/livraisons/site-v1/.` : la source. Le `/.` final veut dire « le **contenu** de site-v1 ». Sans lui, on copierait le dossier lui-même, et la boutique serait dans `site/site-v1/`.
- `/srv/mboamarket/site/` : la destination.

```bash
ls -l /srv/mboamarket/site /srv/mboamarket/site/images
```

**Tu vois :**

```text
/srv/mboamarket/site:
total 16
drwxr-sr-x 2 nadia web 4096 Nov  8 14:07 images
-rw-r--r-- 1 nadia web 1848 Nov  8 14:07 index.html
-rw-r--r-- 1 nadia web 1412 Nov  8 14:07 stock.js
-rw-r--r-- 1 nadia web 2137 Nov  8 14:07 style.css

/srv/mboamarket/site/images:
total 4
-rw-r--r-- 1 nadia web 270 Nov  8 14:07 logo.svg
```

- `nadia` : elle les a copiés, ils sont à elle : elle peut les modifier.
- `web` : leur groupe, grâce au setgid du dossier.
- `-rw-r--r--` (644) : tout le monde lit, Nginx compris. Pourquoi pas 664 comme l'essai ? `cp` reprend les droits de la source (644), moins ce que l'umask retire. `touch`, lui, part de 666.
- `drwxr-sr-x` pour `images` : le sous-dossier a hérité du setgid, le `s`.

```bash
sudo labo-verifier tp03
```

**Tu vois :** `✓ OPS-304`.

#### Vous faites

**Dis :** « À vous : la copie en tant que Nadia, puis le ls. »

#### Check

Colonne `304`.

| L'indice | Ce qui s'est passé | Ce qui répare |
|---|---|---|
| `La livraison est dans /srv/mboamarket/site/site-v1/` | le `/.` oublié | `sudo -u nadia mv /srv/mboamarket/site/site-v1/* /srv/mboamarket/site/`, puis `sudo rmdir /srv/mboamarket/site/site-v1` |
| `Nadia ne peut pas modifier index.html (-rw-r--r-- root:web)` | copié avec `sudo cp`, sans `-u nadia` : les fichiers sont à root | `sudo chown -R nadia:web /srv/mboamarket/site/*` |
| `cp: cannot create regular file … Permission denied` (en tapant) | OPS-301 ou OPS-302 incomplet | `id nadia`, `ls -ld /srv/mboamarket/site` |

#### Suivant

**Dis :** « Les fichiers sont là. Il reste à dire à Nginx de servir ce dossier-là, et plus sa page de démonstration. »

### OPS-305 ★★ — La boutique en ligne, avec ses journaux (1:12 → 1:35 · 9 h 12 · 15 h 12)

Je fais : 10 min · Vous faites : 10 min · Check : 3 min.

**Dis :** « Nginx lit sa configuration dans /etc/nginx. Avant d'écrire notre site, regardons comment il range ses affaires. » (diapo 16)

#### Je fais

```bash
grep -nE '^\s*(user|include)' /etc/nginx/nginx.conf
```

- `grep` : cherche du texte dans un fichier. `-n` : avec le numéro de ligne. `-E` : le motif est une expression régulière étendue.
- `'^\s*(user|include)'` : les lignes qui commencent, après d'éventuels espaces, par `user` ou par `include`.
- `/etc/nginx/nginx.conf` : la configuration générale de Nginx.

**Tu vois :**

```text
1:user www-data;
5:include /etc/nginx/modules-enabled/*.conf;
26:	include /etc/nginx/mime.types;
59:	include /etc/nginx/conf.d/*.conf;
60:	include /etc/nginx/sites-enabled/*;
```

- ligne 1 : les workers tournent sous `www-data`, comme on l'a vu.
- ligne 60 : Nginx lit tous les fichiers de `sites-enabled` : un fichier par site.

```bash
ls -l /etc/nginx/sites-enabled/
```

**Tu vois :** `default -> /etc/nginx/sites-available/default`.

**Dis :** « sites-available : tous les sites écrits. sites-enabled : ceux qui sont actifs, par des liens. Activer un site, c'est faire un lien ; le désactiver, c'est supprimer le lien. Le fichier, lui, reste. »

```bash
sudo nano /etc/nginx/sites-available/mboamarket
```

- `nano` : un éditeur de texte simple, dans le terminal.
- Le fichier n'existe pas encore : nano le crée quand on enregistre.

Tape-le ligne par ligne, en expliquant chacune (diapo 17) :

```nginx
server {
    listen 80 default_server;
    server_name _;

    root /srv/mboamarket/site;
    index index.html;

    access_log /var/log/nginx/mboamarket.access.log;
    error_log  /var/log/nginx/mboamarket.error.log;

    location / {
        try_files $uri $uri/ =404;
    }
}
```

| La ligne | Ce qu'elle dit |
|---|---|
| `server {` … `}` | Un site. Tout ce qui le concerne est entre les accolades. |
| `listen 80 default_server;` | Il écoute sur le port 80. `default_server` : c'est lui qui répond aux requêtes qui ne visent aucun autre site, par exemple quand on tape l'IP. |
| `server_name _;` | Le nom de domaine du site. On n'en a pas encore : `_` veut dire « n'importe lequel ». Le vrai nom viendra avec le HTTPS. |
| `root /srv/mboamarket/site;` | Le dossier des fichiers. La requête `/style.css` devient le fichier `/srv/mboamarket/site/style.css`. |
| `index index.html;` | La page à servir quand on demande un dossier, comme `/`. |
| `access_log …;` | Chaque visite est écrite dans ce fichier. |
| `error_log …;` | Chaque erreur de Nginx est écrite dans celui-là. |
| `location / { … }` | Les règles pour les adresses qui commencent par `/`, donc toutes. |
| `try_files $uri $uri/ =404;` | Cherche le fichier demandé (`$uri`), sinon un dossier de ce nom (`$uri/`), sinon répond 404. |

**Dis :** « Chaque ligne finit par un point-virgule. Une ligne sans point-virgule, c'est l'erreur numéro un de la journée. »

Enregistre : `Ctrl+O`, Entrée. Quitte : `Ctrl+X`.

**Fais l'erreur classique exprès** : active le site sans retirer `default`.

```bash
sudo ln -s /etc/nginx/sites-available/mboamarket /etc/nginx/sites-enabled/
```

- `ln -s` : crée un lien symbolique, un raccourci.
- premier chemin : la cible, le vrai fichier ;
- second chemin : où poser le lien, dans `sites-enabled`.

```bash
ls -l /etc/nginx/sites-enabled/
```

**Tu vois :**

```text
total 0
lrwxrwxrwx 1 root root 34 Nov  8 14:15 default -> /etc/nginx/sites-available/default
lrwxrwxrwx 1 root root 37 Nov  8 14:16 mboamarket -> /etc/nginx/sites-available/mboamarket
```

- le `l` en tête de ligne : un lien ; la flèche `->` : vers quoi il pointe.

```bash
sudo nginx -t
```

- `nginx -t` : teste la configuration, sans rien changer à ce qui tourne.

**Tu vois :**

```text
2026/11/08 14:16:40 [emerg] 1408#1408: a duplicate default server for 0.0.0.0:80 in /etc/nginx/sites-enabled/mboamarket:2
nginx: configuration file /etc/nginx/nginx.conf test failed
```

**Dis :** « nginx -t nous dit quoi, dans quel fichier, à quelle ligne : deux sites veulent être le serveur par défaut du port 80. L'autre, c'est default, la page de démonstration. On retire son lien. »

```bash
sudo rm /etc/nginx/sites-enabled/default
```

- `rm` sur un lien : supprime le lien, pas le fichier vers lequel il pointe. `/etc/nginx/sites-available/default` reste là.

```bash
sudo nginx -t
```

**Tu vois :**

```text
nginx: the configuration file /etc/nginx/nginx.conf syntax is ok
nginx: configuration file /etc/nginx/nginx.conf test is successful
```

Avant de recharger, montre que rien n'a encore changé :

```bash
curl -s http://localhost/ | grep '<title>'
```

- `curl -s` : silencieux, sans barre de progression ; affiche la page entière.
- `| grep '<title>'` : ne garde que la ligne du titre.

**Tu vois :** `<title>Welcome to nginx!</title>`.

**Dis :** « La configuration est bonne, mais Nginx tourne toujours avec l'ancienne. Il ne relit ses fichiers que quand on le lui demande. »

```bash
sudo systemctl reload nginx
```

- `reload` : Nginx relit sa configuration sans s'arrêter : les visiteurs ne voient aucune coupure. `restart`, lui, arrêterait puis relancerait.

**Dis :** « Toujours nginx -t avant. Un reload avec une configuration fausse est refusé ; un restart, lui, arrête Nginx, qui ne repart pas. »

```bash
curl -s http://localhost/ | grep '<title>'
```

**Tu vois :** `<title>Mboa Market — la boutique</title>`. Juste après un reload, un `curl` peut encore tomber sur un ancien worker : relance-le une seconde après.

Recharge la boutique dans ton navigateur. Sous chaque produit, « Stock indisponible », et en bas « Stock : l'API ne répond pas (erreur 404) ». **Dis :** « Normal : l'API du stock, c'est après la pause. »

Dans ton **deuxième terminal**, les journaux (diapo 20) :

```bash
sudo tail -f /var/log/nginx/mboamarket.access.log
```

- `tail` : la fin d'un fichier.
- `-f` (*follow*) : reste ouvert et affiche chaque nouvelle ligne, en direct. `Ctrl+C` pour arrêter.

Recharge la page dans le navigateur. **Tu vois** une ligne par requête : une page, c'est plusieurs requêtes.

```text
198.51.100.23 - - [08/Nov/2026:14:20:31 +0000] "GET / HTTP/1.1" 200 1848 "-" "Mozilla/5.0 (Windows NT 10.0; Win64; x64) …"
198.51.100.23 - - [08/Nov/2026:14:20:31 +0000] "GET /style.css HTTP/1.1" 200 2137 "http://203.0.113.10/" "Mozilla/5.0 …"
198.51.100.23 - - [08/Nov/2026:14:20:31 +0000] "GET /images/logo.svg HTTP/1.1" 200 270 "http://203.0.113.10/" "Mozilla/5.0 …"
198.51.100.23 - - [08/Nov/2026:14:20:31 +0000] "GET /stock.js HTTP/1.1" 200 1412 "http://203.0.113.10/" "Mozilla/5.0 …"
198.51.100.23 - - [08/Nov/2026:14:20:32 +0000] "GET /api/stock HTTP/1.1" 404 162 "http://203.0.113.10/" "Mozilla/5.0 …"
```

Lis la première ligne avec eux, champ par champ :
- `198.51.100.23` : l'adresse IP du visiteur, ton ordinateur ;
- `- -` : deux champs vides : l'identité du visiteur, et son nom si le site demandait un mot de passe ;
- `[08/Nov/2026:14:20:31 +0000]` : la date, l'heure et le fuseau horaire du serveur ;
- `"GET / HTTP/1.1"` : la requête : la méthode (`GET`, lire), le chemin (`/`) et la version du protocole ;
- `200` : le code de la réponse ;
- `1848` : la taille envoyée en octets : c'est `index.html` ;
- `"-"` : la page d'où vient le visiteur (le *referer*). Ici rien : tu as tapé l'adresse. Pour `style.css`, c'est la page d'accueil ;
- `"Mozilla/5.0 …"` : le navigateur du visiteur.

**Dis :** « La dernière ligne, /api/stock en 404 : c'est le « l'API ne répond pas » du bas de la page. Le journal le savait avant nous. »

`Ctrl+C`, puis :

```bash
sudo tail -n 5 /var/log/nginx/mboamarket.error.log
```

- `-n 5` : les 5 dernières lignes.

**Tu vois :** rien. **Dis :** « Le journal d'erreurs ne parle que quand Nginx n'arrive pas à faire quelque chose. Cet après-midi, il va parler. »

```bash
sudo labo-verifier tp03
```

**Tu vois :** `✓ OPS-305`.

#### Vous faites

**Dis :** « À vous : le fichier, tapé et pas copié, le lien, nginx -t, le retrait de default, le reload, curl, votre navigateur, puis tail -f pendant que vous rechargez la page. Dix minutes. »

#### Check

Colonne `305`.

| Ce qu'ils voient | Ce qui s'est passé | Ce qui répare |
|---|---|---|
| `a duplicate default server for 0.0.0.0:80` | `default` encore activé | `sudo rm /etc/nginx/sites-enabled/default` |
| `invalid number of arguments in "root" directive in …:6` | `;` oublié en fin de ligne `root` | ajouter le `;` à la ligne donnée |
| `unexpected "}" in …` | `;` oublié sur la ligne juste au-dessus de l'accolade | lire la ligne au-dessus de celle donnée |
| `unexpected end of file, expecting "}"` | une accolade fermante oubliée | compter les `{` et les `}` |
| `unknown directive "try_file"` | faute de frappe | corriger le mot à la ligne donnée |
| `Les visites ne vont pas dans …/mboamarket.access.log` | ligne `access_log` mal écrite, **ou** `;` oublié après `index index.html` : Nginx prend alors la ligne suivante pour une liste de pages d'index, sans aucune erreur | relire les lignes `index` et `access_log`, `nginx -t`, reload |
| `Nginx répond, mais pas avec la boutique` | reload oublié, ou `root` mal tapé | `sudo systemctl reload nginx` ; relire la ligne `root` |
| `Le site n'est pas activé` | le lien oublié | `sudo ln -s /etc/nginx/sites-available/mboamarket /etc/nginx/sites-enabled/` |
| L'accueil répond 403, `directory index of "/srv/mboamarket/site/" is forbidden` | pas d'`index.html` dans le dossier | revoir OPS-304 |

#### Suivant

**Dis :** « La boutique est en ligne. Il lui manque le stock. L'API du stock existe, mais elle ne tourne nulle part. Avant d'en faire un service, il lui faut son compte. »

### OPS-306 ★ — Le compte de l'API du stock (1:35 → 1:42 · 9 h 35 · 15 h 35)

Je fais : 3 min · Vous faites : 3 min · Check : 1 min.

**Dis :** « L'équipe a écrit une petite API, /srv/mboamarket/stock/stock.py, qui répond sur le port 8090. Jusqu'ici, quelqu'un la lançait dans son terminal, sous son propre compte. En entreprise, un service a son propre compte : si l'API est piratée, l'attaquant n'a que les droits de ce compte. » (diapo 21)

#### Je fais

```bash
sudo useradd --system --no-create-home --shell /usr/sbin/nologin stock
```

- `--system` : un compte système, avec un UID sous 1000, réservé aux programmes.
- `--no-create-home` : pas de dossier personnel : un programme n'en a pas besoin.
- `--shell /usr/sbin/nologin` : son « shell » refuse toute connexion.
- `stock` : le nom du compte, celui du service.

```bash
getent passwd stock nadia
```

**Tu vois :**

```text
stock:x:996:996::/home/stock:/usr/sbin/nologin
nadia:x:1002:1003::/home/nadia:/bin/bash
```

Compare les deux lignes avec eux :
- UID `996` contre `1002` : moins de 1000, un programme ; 1000 ou plus, une personne ;
- `/home/stock` est noté, mais n'existe pas ;
- `/usr/sbin/nologin` contre `/bin/bash`.

```bash
sudo -iu stock
```

- `-i` : ouvre une session complète, comme une connexion.
- `-u stock` : en tant que `stock`.

**Tu vois :**

```text
sudo: unable to change directory to /home/stock: No such file or directory
This account is currently not available.
```

**Dis :** « La première ligne : il n'a pas de dossier. La deuxième, c'est nologin : personne n'entre par ce compte, même root avec sudo. C'est voulu. »

```bash
ls -l /srv/mboamarket/stock
```

**Tu vois :**

```text
total 8
-rw-r--r-- 1 root root  158 Nov  8 07:30 stock.csv
-rw-r--r-- 1 root root 1846 Nov  8 07:30 stock.py
```

**Dis :** « Le programme et ses données sont à root, lisibles par tous. Le compte stock pourra les lire, pas les modifier : même piratée, l'API ne peut pas réécrire son propre code. »

```bash
sudo labo-verifier tp03
```

**Tu vois :** `✓ OPS-306`.

#### Vous faites

**Dis :** « À vous : le compte, la comparaison, l'essai de connexion. »

#### Check

Colonne `306`.

| L'indice | Ce qui s'est passé | Ce qui répare |
|---|---|---|
| `stock est un compte humain (UID 1000 ou plus)` | `--system` oublié | `sudo userdel -r stock`, puis la commande complète |
| `Le compte stock a un vrai shell (/bin/sh)` | `--shell` oublié | `sudo usermod -s /usr/sbin/nologin stock` |
| `useradd: user 'stock' already exists` (en tapant) | commande tapée deux fois | rien : `getent passwd stock` |

### Le point avant la pause (1:42 → 1:45)

```bash
bash tp.sh notes tp03
```

**Tu vois :** les colonnes `301` à `306` au vert. Note qui a du rouge.

**Dis :** « Pause d'une heure. On reprend à 10 h 45 à Montréal, 16 h 45 à Douala. Gardez votre terminal ouvert. Ceux qui ont du rouge, restez deux minutes : on règle ça maintenant. »

---

## Pause (1:45 → 2:45 · 9 h 45 → 10 h 45 · 15 h 45 → 16 h 45)

Diapo 22. Pendant la pause, ceux qui le veulent finissent leurs tickets en rouge.

---

## 4. Partie 2 — Ton service systemd, derrière Nginx (2:45 → 3:16)

### OPS-307 ★★ — L'API du stock devient un service (2:45 → 3:01 · 10 h 45 · 16 h 45)

Je fais : 6 min · Vous faites : 8 min · Check : 2 min.

**Dis :** « L'API du stock tournait dans le terminal de quelqu'un. Elle s'arrêtait quand il se déconnectait, et personne ne la relançait quand elle plantait. On en fait un vrai service : systemd la lance au démarrage de la machine, la relance si elle plante, et la fait tourner sous son compte, stock. » (diapos 23 et 24)

#### Je fais

```bash
sudo nano /etc/systemd/system/mboa-stock.service
```

- `/etc/systemd/system/` : le dossier des unités écrites par l'administrateur. Celles des paquets sont dans `/usr/lib/systemd/system` : `nginx.service` y est.
- `mboa-stock.service` : le nom de l'unité, c'est-à-dire le nom du service suivi de `.service`.

Tape-la ligne par ligne, en expliquant chacune (diapo 25) :

```ini
[Unit]
Description=API du stock de Mboa Market
After=network.target

[Service]
User=stock
Group=stock
ExecStart=/usr/bin/python3 /srv/mboamarket/stock/stock.py
Restart=on-failure

[Install]
WantedBy=multi-user.target
```

| La ligne | Ce qu'elle dit |
|---|---|
| `[Unit]` | La section qui décrit l'unité. |
| `Description=API du stock de Mboa Market` | La phrase qu'affiche `systemctl status`. |
| `After=network.target` | La démarrer après le réseau : une API en a besoin. |
| `[Service]` | La section qui dit comment faire tourner le programme. |
| `User=stock` | Sous quel compte. Sans cette ligne : root. |
| `Group=stock` | Sous quel groupe. |
| `ExecStart=/usr/bin/python3 /srv/mboamarket/stock/stock.py` | La commande à lancer, avec le chemin complet du programme : systemd n'utilise pas le `PATH` de ton shell. |
| `Restart=on-failure` | S'il s'arrête en erreur ou s'il est tué, systemd le relance. Pas après un `systemctl stop`. |
| `[Install]` | La section qui dit ce que fait `enable`. |
| `WantedBy=multi-user.target` | Le démarrer avec la machine, avec les autres services. |

**Dis :** « Remarquez ce qui n'y est pas : pas de cd, pas de &, pas de nohup. systemd s'occupe de tout. »

Enregistre et quitte : `Ctrl+O`, Entrée, `Ctrl+X`.

```bash
sudo systemctl daemon-reload
```

- `daemon-reload` : systemd relit ses fichiers d'unités. À faire après chaque création ou modification d'un `.service`.

```bash
sudo systemctl enable --now mboa-stock
```

- `enable` : l'active au démarrage de la machine.
- `--now` : et le démarre tout de suite. Sans `--now`, `enable` ne démarre rien.
- `mboa-stock` : le nom de l'unité ; `systemctl` ajoute `.service` tout seul.

**Tu vois :**

```text
Created symlink /etc/systemd/system/multi-user.target.wants/mboa-stock.service → /etc/systemd/system/mboa-stock.service.
```

**Dis :** « Activer, c'est ce lien : la ligne WantedBy devient un lien dans multi-user.target.wants. Au démarrage, systemd lance tout ce qui est dans ce dossier. »

```bash
sudo systemctl status mboa-stock
```

- avec `sudo` : on voit aussi, en bas, les dernières lignes du journal du service.

**Tu vois :**

```text
● mboa-stock.service - API du stock de Mboa Market
     Loaded: loaded (/etc/systemd/system/mboa-stock.service; enabled; preset: enabled)
     Active: active (running) since Sun 2026-11-08 15:50:05 UTC; 1s ago
   Main PID: 2065 (python3)
      Tasks: 1 (limit: 9604)
     Memory: 9.8M
     CGroup: /system.slice/mboa-stock.service
             └─2065 /usr/bin/python3 /srv/mboamarket/stock/stock.py

Nov 08 15:50:05 awa systemd[1]: Started mboa-stock.service - API du stock de Mboa Market.
Nov 08 15:50:05 awa python3[2065]: API du stock Mboa Market (v1) : à l'écoute sur 127.0.0.1:8090
```

- `Loaded: … mboa-stock.service; enabled` : c'est notre fichier, et il est activé.
- `Active: active (running)` : il tourne.
- `Main PID: 2065 (python3)` : retiens ce numéro, il sert au ticket suivant.
- les deux dernières lignes, le journal : systemd l'a démarré, puis l'API a écrit son premier message.

```bash
curl http://127.0.0.1:8090/stock
```

- `127.0.0.1` : l'adresse de la machine elle-même (localhost).
- `:8090` : le port de l'API.
- `/stock` : le chemin qui donne le stock.

**Tu vois :**

```text
{"version": "v1", "produits": [{"id": "poivre-penja", "nom": "Poivre de Penja", "stock": 42}, {"id": "cafe-ouest", "nom": "Café de l'Ouest", "stock": 18}, …]}
```

- `"version": "v1"` : la version de l'API.
- `"produits": [ … ]` : chaque produit, son identifiant, son nom et son stock. C'est ce que la page demandera.

```bash
sudo ss -tlnp | grep 8090
```

**Tu vois :**

```text
LISTEN 0      5          127.0.0.1:8090       0.0.0.0:*    users:(("python3",pid=2065,fd=3))
```

**Dis :** « 127.0.0.1:8090, et pas 0.0.0.0 : l'API n'écoute que sur la machine. Depuis Internet, personne ne peut la joindre. Seul Nginx, sur la même machine, le pourra. »

```bash
ps -o user,pid,cmd -C python3
```

**Tu vois :**

```text
USER         PID CMD
mboa         328 python3 /usr/local/bin/mboa-indexeur
stock       2065 /usr/bin/python3 /srv/mboamarket/stock/stock.py
```

**Dis :** « L'API tourne sous stock : pas sous root, pas sous vous. La première ligne, c'est le TP 2. »

```bash
sudo labo-verifier tp03
```

**Tu vois :** `✓ OPS-307`.

#### Vous faites

**Dis :** « À vous : l'unité tapée ligne par ligne, daemon-reload, enable --now, status, curl. Huit minutes. »

#### Check

Colonne `307`.

| Ce qu'ils voient | Ce qui s'est passé | Ce qui répare |
|---|---|---|
| `Le service mboa-stock n'existe pas` ou `Unit mboa-stock.service not found` | fichier au mauvais endroit, mal nommé (`mboa-stock.serivce`), ou `daemon-reload` oublié | `ls /etc/systemd/system/`, renommer si besoin, `sudo systemctl daemon-reload` |
| `status=217/USER` dans `status` | le compte n'existe pas, ou faute dans `User=` (`Stock`) | corriger la ligne, `daemon-reload`, `restart` |
| `status=203/EXEC` | le programme d'`ExecStart=` n'existe pas (`/usr/bin/python` au lieu de `python3`) | corriger, `daemon-reload`, `restart` |
| `status=2/INVALIDARGUMENT`, et `can't open file` dans le journal | faute dans le chemin de `stock.py` | corriger, `daemon-reload`, `restart` |
| `mboa-stock tourne, mais ne redémarrera pas avec la machine` | `start` au lieu de `enable --now` | `sudo systemctl enable mboa-stock` |
| `L'API tourne sous « root »` | `User=` oublié | ajouter `User=stock` et `Group=stock`, `daemon-reload`, `restart` |
| `Warning: The unit file … changed on disk. Run 'systemctl daemon-reload'` | unité modifiée sans `daemon-reload` | `sudo systemctl daemon-reload`, puis `restart` |

#### Suivant

**Dis :** « systemd dit qu'il la relancera si elle plante. On ne le croit pas sur parole : on le prouve. »

### OPS-308 ★ — La preuve : systemd relance l'API (3:01 → 3:07 · 11 h 01 · 17 h 01)

Je fais : 2 min · Vous faites : 3 min · Check : 1 min.

**Dis :** « En entreprise, on ne croit pas une configuration : on la teste. On va tuer l'API comme le ferait un plantage, et regarder systemd la relancer. »

#### Je fais

```bash
systemctl status mboa-stock
```

Lis la ligne `Main PID: 2065 (python3)`. Chez eux, le numéro sera différent.

```bash
sudo kill -9 2065
```

- `kill` : envoie un signal à un processus.
- `-9` : le signal SIGKILL. Le processus est tué sur-le-champ, sans pouvoir rien faire : c'est ce qui ressemble le plus à un plantage.
- `2065` : le Main PID que tu viens de lire.

```bash
systemctl status mboa-stock
```

**Tu vois :**

```text
     Active: active (running) since Sun 2026-11-08 16:03:16 UTC; 3s ago
   Main PID: 2440 (python3)
```

**Dis :** « Un nouveau PID, et il tourne depuis trois secondes. systemd l'a relancé en un dixième de seconde. »

```bash
sudo journalctl -u mboa-stock -n 10
```

- `journalctl` : lit le journal du système.
- `-u mboa-stock` : seulement les messages de cette unité.
- `-n 10` : les 10 derniers.

**Tu vois** (la fin) :

```text
Nov 08 16:03:16 awa systemd[1]: mboa-stock.service: Main process exited, code=killed, status=9/KILL
Nov 08 16:03:16 awa systemd[1]: mboa-stock.service: Failed with result 'signal'.
Nov 08 16:03:16 awa systemd[1]: mboa-stock.service: Scheduled restart job, restart counter is at 1.
Nov 08 16:03:16 awa systemd[1]: Started mboa-stock.service - API du stock de Mboa Market.
Nov 08 16:03:16 awa python3[2440]: API du stock Mboa Market (v1) : à l'écoute sur 127.0.0.1:8090
```

Lis chaque ligne :
1. `Main process exited, code=killed, status=9/KILL` : le processus est mort, tué par le signal 9 ;
2. `Failed with result 'signal'` : pour systemd, c'est un échec ;
3. `Scheduled restart job, restart counter is at 1` : `Restart=on-failure` joue : une relance est programmée, la première ;
4. `Started …` : l'API est relancée ;
5. `python3[2440]: …` : le nouveau processus, avec son nouveau PID, écrit son premier message.

Au-dessus, des lignes `127.0.0.1 "GET /stock HTTP/1.0" 200 -` : l'API écrit une ligne par requête (tes `curl`, et le vérificateur).

**Dis :** « La ligne Scheduled restart job, c'est la preuve. Copiez-la dans votre journal. »

```bash
sudo labo-verifier tp03
```

**Tu vois :** `✓ OPS-308`.

#### Vous faites

**Dis :** « À vous : votre Main PID, kill -9, status, journalctl. »

#### Check

Colonne `308`.

| Ce qu'ils voient | Ce qui s'est passé | Ce qui répare |
|---|---|---|
| `La preuve n'est pas encore faite` | pas encore tué, ou un autre processus | `systemctl status mboa-stock`, **leur** Main PID, `sudo kill -9` |
| `kill: (2065) - No such process` | ils ont tapé le PID de ton écran | lire leur propre Main PID |
| OPS-307 repasse au rouge : `mboa-stock ne tourne pas (inactive)` | `kill` sans `-9` : SIGTERM, un arrêt propre, et `on-failure` ne relance pas un arrêt propre | `sudo systemctl start mboa-stock`, puis refaire avec `-9` |
| `Si l'API plante, systemd ne la relancera pas` | `Restart=` oublié | l'ajouter, `daemon-reload`, `restart`, refaire la preuve |

Si l'un d'eux a fait `kill` sans `-9`, profites-en. **Dis :** « Pourquoi systemd ne l'a pas relancée ? Parce que SIGTERM veut dire « arrête-toi proprement ». on-failure ne relance que les échecs. »

#### Suivant

**Dis :** « L'API tourne, et elle survit à un plantage. Mais les visiteurs ne peuvent pas la joindre : elle n'écoute que sur 127.0.0.1. C'est Nginx qui va faire le pont. »

### OPS-309 ★★ — Nginx devant l'API (3:07 → 3:16 · 11 h 07 · 17 h 07)

Je fais : 4 min · Vous faites : 4 min · Check : 1 min.

**Dis :** « Nginx devant un service, c'est un reverse proxy : il reçoit la requête du visiteur sur le port 80, la passe à l'API, et renvoie sa réponse. Presque toutes les applications web tournent comme ça. » (diapo 27)

#### Je fais

```bash
sudo nano /etc/nginx/sites-available/mboamarket
```

Ajoute ce bloc **au-dessus** de `location /` :

```nginx
    location /api/ {
        proxy_pass http://127.0.0.1:8090/;
    }
```

| La ligne | Ce qu'elle dit |
|---|---|
| `location /api/ { … }` | Les règles pour les adresses qui commencent par `/api/`. Nginx choisit la `location` la plus précise : `/api/stock` vient ici, tout le reste va dans `location /`. |
| `proxy_pass http://127.0.0.1:8090/;` | Passe la requête à l'API. Le `/` final remplace `/api/` par `/` : `/api/stock` arrive à l'API comme `/stock`, le chemin qu'elle connaît. |

Le fichier complet :

```nginx
server {
    listen 80 default_server;
    server_name _;

    root /srv/mboamarket/site;
    index index.html;

    access_log /var/log/nginx/mboamarket.access.log;
    error_log  /var/log/nginx/mboamarket.error.log;

    location /api/ {
        proxy_pass http://127.0.0.1:8090/;
    }

    location / {
        try_files $uri $uri/ =404;
    }
}
```

```bash
sudo nginx -t && sudo systemctl reload nginx
```

- `&&` : la seconde commande ne se lance que si la première a réussi. Si `nginx -t` trouve une erreur, pas de reload.

**Tu vois :** les deux lignes `syntax is ok` et `test is successful`, puis rien : le reload s'est fait.

```bash
curl http://localhost/api/stock
```

**Tu vois :** le même JSON qu'au ticket OPS-307, mais à travers Nginx, sur le port 80.

```bash
sudo journalctl -u mboa-stock -n 3
```

**Tu vois :**

```text
Nov 08 16:10:31 awa python3[2440]: 127.0.0.1 "GET /stock HTTP/1.0" 200 -
```

**Dis :** « L'API a reçu /stock, pas /api/stock : c'est le / de proxy_pass. Et la requête vient de 127.0.0.1 : c'est Nginx qui l'appelle, pas le visiteur. »

Recharge la boutique dans ton navigateur : « 42 en stock », « Épuisé » pour le sirop d'érable, et en bas « Stock : API v1 ». Essaie `http://<IP de centrale>:8090/stock` : rien ne répond. **Dis :** « C'est voulu. Tout passe par Nginx. »

```bash
sudo labo-verifier tp03
```

**Tu vois :** `✓ OPS-309`.

#### Vous faites

**Dis :** « À vous : le bloc location, nginx -t, reload, curl, votre navigateur. »

#### Check

Colonne `309`.

| L'indice | Ce qui s'est passé | Ce qui répare |
|---|---|---|
| `La requête arrive à l'API avec le chemin /api/stock : termine proxy_pass par un /` | `proxy_pass http://127.0.0.1:8090;` sans le `/` final | ajouter le `/`, `nginx -t`, reload |
| `Nginx ne sait pas où envoyer /api/ (404)` | bloc ajouté hors du `server { }`, ou reload oublié | `sudo nginx -T | grep -n proxy_pass`, puis reload |
| `Nginx n'arrive pas à joindre l'API (502)` | mauvais port dans `proxy_pass`, ou l'API arrêtée | corriger le port (8090) ; `systemctl status mboa-stock` |
| `unexpected "}"` (au `nginx -t`) | `;` oublié après `proxy_pass` | l'ajouter |

#### Suivant

**Dis :** « La boutique est complète : les pages, le stock, et un service qui survit aux plantages. Koffi a préparé la version de novembre. »

---

## 5. Partie 3 — L'incident de la version de novembre (3:16 → 3:55)

### OPS-310 ★ — Publier la version de novembre (3:16 → 3:21 · 11 h 16 · 17 h 16)

Je fais : 2 min · Vous faites : 2 min · Check : 1 min.

**Dis :** « Koffi a préparé la version de novembre : une page des promotions, et une nouvelle version de l'API du stock. Il vous demande de la publier avec l'outil de l'équipe. » (diapo 29)

#### Je fais

```bash
sudo mboa-publier
```

- `mboa-publier` : l'outil de publication de l'équipe, écrit par Koffi, dans `/usr/local/bin`. Il copie le site et l'API de la livraison de novembre, puis redémarre l'API.
- `sudo` : il écrit dans le dossier du site et redémarre un service.

**Tu vois :**

```text
Publication de la version novembre de Mboa Market…
  ✓ site : 6 fichiers copiés dans /srv/mboamarket/site
  ✓ API du stock : nouvelle version copiée dans /srv/mboamarket/stock
  ✓ mboa-stock redémarré
Version novembre publiée.
```

**Dis :** « Tout est vert, il dit « publiée ». Un outil qui dit que tout va bien, ça ne prouve rien : on vérifie. »

```bash
curl -I http://localhost/
```

**Tu vois :** `HTTP/1.1 200 OK`.

```bash
curl -I http://localhost/promo.html
```

**Tu vois :** `HTTP/1.1 403 Forbidden`.

```bash
curl -I http://localhost/api/stock
```

**Tu vois :** `HTTP/1.1 502 Bad Gateway`.

Recharge la boutique dans ton navigateur : le bandeau des promotions est là, mais un clic dessus donne « 403 Forbidden », et le stock a disparu (« l'API ne répond pas (erreur 502) »).

**Dis :** « L'accueil marche. La nouveauté, non. Et le stock a disparu. Deux symptômes, deux codes différents : peut-être deux causes. On ne touche à rien avant d'avoir lu. »

```bash
sudo labo-verifier tp03
```

**Tu vois :** `✓ OPS-310`… et OPS-307 et OPS-309 **repassés au rouge**.

**Dis :** « Regardez OPS-307 et OPS-309. Le vérificateur fait ce que fait la supervision en entreprise : il a vu le service tomber. Lisez leurs indices : ils disent déjà où regarder. »

#### Vous faites

**Dis :** « À vous : publiez, puis les trois curl, puis votre navigateur. »

#### Check

Colonne `310` au vert pour tous ; `307` et `309` au rouge pour tous : c'est attendu.

| Ce qu'ils voient | Ce qui manque |
|---|---|
| `mboa-publier : la boutique n'est pas encore en ligne` | OPS-304 et OPS-305 |
| `mboa-publier : le service mboa-stock n'existe pas encore` | OPS-307 |
| `mboa-publier : Nginx ne passe pas encore /api/ à l'API du stock` | OPS-309 |

#### Suivant

**Dis :** « Le service client appelle. On prend les symptômes un par un, et on commence par le 403. »

### OPS-311 ★★ — Incident : les promotions en 403 (3:21 → 3:30 · 11 h 21 · 17 h 21)

Je fais : 5 min · Vous faites : 3 min · Check : 1 min.

Mets la diapo 30 à l'écran. **Dis :** « La méthode, en cinq étapes : constater, situer, lire, corriger, prouver. On la suit à voix haute. »

#### Je fais

**1. Constater.**

```bash
curl -I http://localhost/promo.html
```

**Tu vois :** `HTTP/1.1 403 Forbidden`. **Dis :** « 403, c'est Nginx qui refuse : il a trouvé le fichier, mais il n'a pas le droit de le lire. » (diapo 31)

**2. Situer.** **Dis :** « 403 : l'étage de Nginx et des fichiers. Le journal de cet étage, c'est le journal d'erreurs de notre site. »

**3. Lire.**

```bash
sudo tail -n 5 /var/log/nginx/mboamarket.error.log
```

**Tu vois** (des lignes longues) :

```text
2026/11/08 16:16:26 [error] 2842#2842: *63 connect() failed (111: Connection refused) while connecting to upstream, client: 127.0.0.1, server: _, request: "GET /api/stock HTTP/1.1", upstream: "http://127.0.0.1:8090/stock", host: "localhost"
2026/11/08 16:16:27 [error] 2842#2842: *68 open() "/srv/mboamarket/site/promo.html" failed (13: Permission denied), client: 127.0.0.1, server: _, request: "GET /promo.html HTTP/1.1", host: "localhost"
2026/11/08 16:16:36 [error] 2842#2842: *69 open() "/srv/mboamarket/site/images/novembre.svg" failed (13: Permission denied), client: 198.51.100.23, server: _, request: "GET /images/novembre.svg HTTP/1.1", host: "203.0.113.10"
```

Lis la ligne de `promo.html`, morceau par morceau (diapo 32) :
- `2026/11/08 16:16:27` : quand ;
- `[error]` : le niveau du message ;
- `2842#2842` : le PID du worker qui a eu l'erreur ;
- `*68` : le numéro de la connexion ;
- `open() "/srv/mboamarket/site/promo.html" failed` : Nginx a essayé d'ouvrir ce fichier, et n'a pas pu ;
- `(13: Permission denied)` : pourquoi : erreur 13, permission refusée ;
- `client: …, request: "GET /promo.html HTTP/1.1"` : qui demandait quoi.

**Dis :** « Deux fichiers que Nginx n'a pas le droit de lire : la page et son affiche. La ligne connect() failed, c'est le 502 : on la garde pour le ticket suivant. »

```bash
ls -l /srv/mboamarket/site /srv/mboamarket/site/images
```

**Tu vois :**

```text
/srv/mboamarket/site:
total 20
drwxr-sr-x 2 nadia web 4096 Nov  8 16:16 images
-rw-r--r-- 1 nadia web 1974 Nov  8 16:16 index.html
-rw------- 1 root  web 1310 Nov  8 16:16 promo.html
-rw-r--r-- 1 nadia web 1412 Nov  8 16:16 stock.js
-rw-r--r-- 1 nadia web 2137 Nov  8 16:16 style.css

/srv/mboamarket/site/images:
total 8
-rw-r--r-- 1 nadia web 270 Nov  8 16:16 logo.svg
-rw------- 1 root  web 880 Nov  8 16:16 novembre.svg
```

**Dis :** « Comparez. Les fichiers qui existaient déjà ont gardé leur propriétaire et leurs droits : à Nadia, en 644. Les deux nouveaux sont à root, en 600 : rw-------, seul root lit. Nginx, c'est www-data, un « autre » : refusé. »

La même preuve, à la place de Nginx :

```bash
sudo -u www-data cat /srv/mboamarket/site/promo.html
```

- `sudo -u www-data` : en tant que `www-data`, le compte des workers de Nginx.
- `cat` : affiche le fichier.

**Tu vois :** `cat: /srv/mboamarket/site/promo.html: Permission denied`.

**4. Corriger, avec le moins de droits possible.** **Dis :** « De quoi a-t-on besoin ? Nginx doit lire : r pour les autres. L'équipe web doit pouvoir modifier : rw pour le groupe. Rien de plus. Ça fait 664. » (diapo 34)

```bash
sudo chmod 664 /srv/mboamarket/site/promo.html /srv/mboamarket/site/images/novembre.svg
```

- `664` : root lit et écrit (6), le groupe `web` lit et écrit (6), les autres lisent (4).
- les deux fichiers d'un coup : `chmod` accepte plusieurs chemins.

**5. Prouver.**

```bash
curl -I http://localhost/promo.html
```

**Tu vois :** `HTTP/1.1 200 OK`. Recharge la page des promotions dans ton navigateur : la page et son affiche.

```bash
sudo labo-verifier tp03
```

**Tu vois :** `✓ OPS-311`.

S'ils proposent d'autres corrections, montre ce qu'en dit le vérificateur :

| La correction proposée | Ce que dit le vérificateur |
|---|---|
| `chmod 644` | `Nginx lit promo.html, mais Nadia, de l'équipe web, ne peut pas le modifier (-rw-r--r--) : il manque un droit au groupe.` |
| `chmod 777` | `Tout le monde peut modifier images/novembre.svg (-rwxrwxrwx) : c'est trop. Nginx a seulement besoin de lire.` |
| `chmod 775` | `promo.html est exécutable (-rwxrwxr-x) : une page ou une image n'a besoin que de r et de w.` |

**Ne dis pas encore pourquoi ces fichiers sont nés en 600** : c'est OPS-313.

#### Vous faites

**Dis :** « À vous : constater, lire le journal, ls, chmod 664, prouver. »

#### Check

Colonne `311`.

| L'indice | Ce qui s'est passé | Ce qui répare |
|---|---|---|
| `L'affiche des promotions (/images/novembre.svg) répond 403` | seul `promo.html` corrigé | `sudo chmod 664 /srv/mboamarket/site/images/novembre.svg` |
| les trois indices du tableau au-dessus | 644, 777, 775 | `sudo chmod 664` sur les deux fichiers |

#### Suivant

**Dis :** « La page des promotions est réparée. Il reste le stock : le 502. Même méthode. »

### OPS-312 ★★ — Incident : le stock en 502 (3:30 → 3:42 · 11 h 30 · 17 h 30)

Je fais : 6 min · Vous faites : 5 min · Check : 1 min.

#### Je fais

**1. Constater.**

```bash
curl -I http://localhost/api/stock
```

**Tu vois :** `HTTP/1.1 502 Bad Gateway`.

**2. Situer.** Reprends la ligne `connect() failed` du journal d'erreurs, morceau par morceau :
- `connect() failed` : Nginx a essayé de se connecter ;
- `(111: Connection refused)` : refusé : personne n'écoute à cette adresse ;
- `while connecting to upstream` : en se connectant au service derrière lui, « l'amont » ;
- `upstream: "http://127.0.0.1:8090/stock"` : l'adresse exacte qu'il a essayée.

**Dis :** « 502 Bad Gateway : Nginx n'arrive pas à joindre l'API. Personne n'écoute sur le port 8090. L'étage à regarder, c'est le service. »

**3. Lire.**

```bash
systemctl status mboa-stock
```

**Tu vois :**

```text
× mboa-stock.service - API du stock de Mboa Market
     Loaded: loaded (/etc/systemd/system/mboa-stock.service; enabled; preset: enabled)
     Active: failed (Result: exit-code) since Sun 2026-11-08 16:16:25 UTC; 13min ago
   Duration: 66ms
    Process: 3315 ExecStart=/usr/bin/python3 /srv/mboamarket/stock/stock.py (code=exited, status=1/FAILURE)
   Main PID: 3315 (code=exited, status=1/FAILURE)
```

- `×` rouge, `failed` : le service est tombé, et systemd a abandonné.
- `Duration: 66ms` : il a tourné 66 millisecondes : il plante dès le démarrage.
- `status=1/FAILURE` : le programme s'est arrêté tout seul, en erreur. Ce n'est pas systemd, c'est le programme : sa raison est dans son journal.

```bash
sudo journalctl -u mboa-stock -n 30 --no-pager
```

- `-n 30` : les 30 dernières lignes.
- `--no-pager` : tout d'un coup, sans `less`.

**Tu vois** (la fin) :

```text
Nov 08 16:16:25 awa python3[3315]: Traceback (most recent call last):
Nov 08 16:16:25 awa python3[3315]:   File "/srv/mboamarket/stock/stock.py", line 21, in <module>
Nov 08 16:16:25 awa python3[3315]:     FICHIER = pathlib.Path(os.environ["STOCK_FICHIER"])
Nov 08 16:16:25 awa python3[3315]:                            ~~~~~~~~~~^^^^^^^^^^^^^^^^^
Nov 08 16:16:25 awa python3[3315]:   File "<frozen os>", line 685, in __getitem__
Nov 08 16:16:25 awa python3[3315]: KeyError: 'STOCK_FICHIER'
Nov 08 16:16:25 awa systemd[1]: mboa-stock.service: Main process exited, code=exited, status=1/FAILURE
Nov 08 16:16:25 awa systemd[1]: mboa-stock.service: Failed with result 'exit-code'.
Nov 08 16:16:25 awa systemd[1]: mboa-stock.service: Scheduled restart job, restart counter is at 6.
Nov 08 16:16:25 awa systemd[1]: mboa-stock.service: Start request repeated too quickly.
Nov 08 16:16:25 awa systemd[1]: mboa-stock.service: Failed with result 'exit-code'.
Nov 08 16:16:25 awa systemd[1]: Failed to start mboa-stock.service - API du stock de Mboa Market.
```

Lis la trace **par la fin** (diapo 33) :
- `KeyError: 'STOCK_FICHIER'` : la dernière ligne de la trace : le type d'erreur et le message. Une clé manque : `STOCK_FICHIER` ;
- remonte : `os.environ["STOCK_FICHIER"]` : le programme la cherche dans `os.environ`, ses variables d'environnement ;
- `File "/srv/mboamarket/stock/stock.py", line 21` : où : le fichier et la ligne ;
- puis les lignes de systemd : `Scheduled restart job … 6`, puis `Start request repeated too quickly` : il l'a relancé en boucle (`Restart=on-failure`), puis il a abandonné. Au-delà de 5 démarrages en 10 secondes, il arrête d'essayer.

**Dis :** « Le programme attend une variable d'environnement que personne ne lui donne. Où aurait-on dû l'apprendre ? »

```bash
cat /srv/mboamarket/livraisons/novembre/NOTES-VERSION.md
```

**Tu vois**, au milieu : « L'API du stock. Elle lit maintenant le chemin de son fichier dans la variable d'environnement `STOCK_FICHIER` […] Sur la pré-production, le fichier est `/srv/mboamarket/stock/stock.csv`. »

**Dis :** « Koffi l'avait écrit. On n'a pas lu les notes avant de publier : ça ira dans le post-mortem. Et on ne touche pas au code de l'API : un réglage qui manque se donne dans son service. »

**4. Corriger.**

```bash
sudo nano /etc/systemd/system/mboa-stock.service
```

Dans `[Service]`, au-dessus d'`ExecStart=`, ajoute :

```ini
Environment=STOCK_FICHIER=/srv/mboamarket/stock/stock.csv
```

- `Environment=` : une variable d'environnement donnée au programme quand systemd le lance.
- `STOCK_FICHIER` : son nom, celui que le programme cherche.
- `/srv/mboamarket/stock/stock.csv` : sa valeur, celle des notes de version.

L'unité complète :

```ini
[Unit]
Description=API du stock de Mboa Market
After=network.target

[Service]
User=stock
Group=stock
Environment=STOCK_FICHIER=/srv/mboamarket/stock/stock.csv
ExecStart=/usr/bin/python3 /srv/mboamarket/stock/stock.py
Restart=on-failure

[Install]
WantedBy=multi-user.target
```

```bash
sudo systemctl daemon-reload
```

- systemd relit l'unité modifiée. Sans ça, il relancerait l'ancienne version, sans la variable, et afficherait : `Warning: The unit file, source configuration file or drop-ins of mboa-stock.service changed on disk. Run 'systemctl daemon-reload' to reload units.`

```bash
sudo systemctl reset-failed mboa-stock
```

- `reset-failed` : efface l'état `failed` et le compteur de démarrages. systemd avait abandonné : s'il a abandonné il y a moins de 10 secondes, il refuserait de le relancer.

```bash
sudo systemctl restart mboa-stock
```

- `restart` : arrête le service s'il tournait, puis le démarre.

**5. Prouver.**

```bash
sudo systemctl status mboa-stock
```

**Tu vois :** `active (running)`, et en bas : `API du stock Mboa Market (novembre) : lit /srv/mboamarket/stock/stock.csv, à l'écoute sur 127.0.0.1:8090`.

```bash
curl http://localhost/api/stock
```

**Tu vois :** `{"version": "novembre", "produits": […]}`.

Recharge la boutique : le stock, « Stock : API novembre » en bas, le bandeau et la page des promotions.

```bash
sudo labo-verifier tp03
```

**Tu vois :** `✓ OPS-312`, et OPS-307 et OPS-309 **revenus au vert**. **Dis :** « La supervision est revenue au vert. »

#### Vous faites

**Dis :** « À vous : status, journalctl, la trace par la fin, les notes de version, Environment=, daemon-reload, reset-failed, restart, curl. »

#### Check

Colonnes `307`, `309` et `312`.

| Ce qu'ils voient | Ce qui s'est passé | Ce qui répare |
|---|---|---|
| `stock.py n'est plus celui de la version de novembre` | quelqu'un a modifié le code de l'API | `sudo cp /srv/mboamarket/livraisons/novembre/stock.py /srv/mboamarket/stock/`, puis configurer le service |
| toujours 502 après la correction | `daemon-reload` oublié (le `Warning`), ou faute dans le nom de la variable ou dans le chemin | `systemctl cat mboa-stock`, `sudo journalctl -u mboa-stock -n 5` |
| `Job for mboa-stock.service failed`, `Start request repeated too quickly` | systemd avait abandonné | `sudo systemctl reset-failed mboa-stock`, puis `restart` |
| `L'API répond, mais pas par son service` | l'API lancée à la main dans un terminal | `Ctrl+C` dans ce terminal, puis `restart` du service |

#### Suivant

**Dis :** « Tout est réparé. Mais si Koffi publie une nouvelle page en décembre, va-t-elle casser de la même façon ? »

### OPS-313 ★★★ — Défi : corriger l'outil de publication (3:42 → 3:50 · 11 h 42 · 17 h 42)

Je fais : 4 min · Vous faites : 3 min · Check : 1 min.

Diapo 35. **Dis :** « Pourquoi ces deux fichiers sont-ils nés en 600 ? Rappelez-vous l'umask de ce matin. Qui les a créés ? » Laisse-les chercher une minute. La réponse : `mboa-publier`, lancé avec sudo, donc en root. L'umask de root, c'est 022 : les fichiers auraient dû naître en 644. Donc quelque chose, dans l'outil, a changé l'umask.

#### Je fais

```bash
sudo mboa-publier --essai
```

- `--essai` : publie dans un dossier temporaire et affiche les droits obtenus. Le vrai site n'est pas touché.

**Tu vois :**

```text
Essai : la version novembre publiée dans /tmp/tmp.SVXX5T61QW, avec ces droits :
  drwx------  images
  -rw-------  images/logo.svg
  -rw-------  images/novembre.svg
  -rw-------  index.html
  -rw-------  promo.html
  -rw-------  stock.js
  -rw-------  style.css
```

**Dis :** « Tout naît en 600. Sur le vrai site, seuls les fichiers nouveaux ont souffert : les autres existaient déjà, et ils ont gardé leurs droits. »

```bash
grep -n umask /usr/local/bin/mboa-publier
```

- `grep -n umask` : les lignes qui contiennent `umask`, avec leur numéro.

**Tu vois :** `13:umask 077`.

```bash
sed -n 11,24p /usr/local/bin/mboa-publier
```

- `sed -n 11,24p` : affiche seulement les lignes 11 à 24 du fichier.

**Tu vois :**

```bash
set -euo pipefail
# Les fichiers de la livraison restent privés pendant la copie.
umask 077

VERSION=novembre
LIVRAISON=/srv/mboamarket/livraisons/$VERSION
SITE=/srv/mboamarket/site
STOCK=/srv/mboamarket/stock
JOURNAL=/var/log/mboamarket/publications.log

publier_site() { # publier_site <dossier> : copie le site de la livraison dans le dossier
	cp -r --no-preserve=mode,ownership "$LIVRAISON/site/." "$1/"
}
```

Lis avec eux :
- `umask 077` : retire tout au groupe et aux autres. Un fichier naît en 666 − 077 = 600, un dossier en 777 − 077 = 700. Le commentaire dit pourquoi : Koffi voulait que les fichiers restent privés **pendant** la copie. Mais l'umask vaut pour tout le script, et les fichiers restent comme ils sont nés.
- `cp -r --no-preserve=mode,ownership` : la copie ne reprend pas les droits de la source. Les nouveaux fichiers prennent les droits par défaut : 666 moins l'umask, donc 600.

**Dis :** « Ce n'est pas la faute de Koffi : c'est un outil qui décide des droits sans qu'on le voie. Quel umask faut-il ? Nginx lit, l'équipe web modifie : 664 pour un fichier, 775 pour un dossier. Le tableau de ce matin le dit : 002. »

```bash
sudo nano /usr/local/bin/mboa-publier
```

Remplace les lignes 12 et 13 par :

```bash
# Les fichiers publiés : lisibles par Nginx, modifiables par l'équipe web.
umask 002
```

- `002` : retire seulement le `w` des autres : 664 et 775.
- Change aussi le commentaire : un commentaire faux est pire que pas de commentaire.

```bash
sudo mboa-publier --essai
```

**Tu vois :**

```text
  drwxrwxr-x  images
  -rw-rw-r--  images/logo.svg
  -rw-rw-r--  images/novembre.svg
  -rw-rw-r--  index.html
  -rw-rw-r--  promo.html
  -rw-rw-r--  stock.js
  -rw-rw-r--  style.css
```

```bash
sudo labo-verifier tp03
```

**Tu vois :** `✓ OPS-313`.

#### Vous faites

**Dis :** « À vous : l'essai, la ligne umask, la correction, l'essai à nouveau. »

#### Check

Colonne `313`.

| L'indice | Ce qui s'est passé | Ce qui répare |
|---|---|---|
| `Une publication donne encore des fichiers en -rw-------` | l'outil n'est pas encore modifié, ou un autre fichier l'a été | `grep -n umask /usr/local/bin/mboa-publier` |
| `… l'équipe web ne pourra pas modifier les fichiers publiés (-rw-r--r--) : il manque w au groupe` | `umask 022`, ou la ligne supprimée (le script prend alors l'umask de sudo, 022) | `umask 002` |
| `… modifiables par tout le monde (-rw-rw-rw-) : c'est trop` | `umask 000` | `umask 002` |
| `sudo mboa-publier --essai ne marche plus` | faute de frappe dans le script | `bash -n /usr/local/bin/mboa-publier` donne la ligne |
| `Commence par OPS-311` | le 403 n'est pas réparé | revenir à OPS-311 |

#### Suivant

**Dis :** « On a réparé, et on a empêché que ça revienne. Il reste ce que les équipes oublient le plus souvent : l'écrire. »

### OPS-314 ★★ — Le projet sur GitHub (3:50 → 3:55 · 11 h 50 · 17 h 50)

Je fais : 5 min, avec ton README et ton post-mortem préparés pendant la pause · Vous faites : ils créent leur projet maintenant, l'écrivent et le poussent d'ici mercredi.

**Pendant la pause.** Recopie dans un éditeur de ton ordinateur les deux textes de démonstration (plus bas, après le Check), avec tes vraies heures et ton compte GitHub à la place de `<ton-compte>`.

**Dis :** « Chaque dimanche, l'atelier se termine par un vrai projet sur votre GitHub. Celui d'aujourd'hui, c'est `mboa-market-serveur` : la configuration de votre serveur, documentée, avec le post-mortem de l'incident. Un recruteur ne verra pas vos quatorze tickets : il verra ce dépôt, et d'abord son README. Une panne réparée n'est pas finie tant qu'elle n'est pas écrite : le post-mortem en fait partie. Il ne cherche pas de coupable : pas « Koffi s'est trompé », mais ce qui a laissé passer l'erreur. » (diapos 36 et 37)

#### Je fais

```bash
mkdir ~/mboa-market-serveur
```

- `mkdir` : crée le dossier du projet, dans ton home (`~`). Sur `centrale`, c'est `/root/mboa-market-serveur` ; chez eux, `/home/prénom/mboa-market-serveur`.

```bash
cd ~/mboa-market-serveur
```

- `cd` : on entre dans le projet ; toutes les commandes suivantes s'y passent.

```bash
mkdir nginx systemd docs
```

- trois dossiers d'un coup : un par sorte de fichier. Un dépôt bien rangé se comprend sans explication.

```bash
git init -b main
```

- `git init` : fait du dossier un dépôt Git (il crée le dossier caché `.git`) ;
- `-b main` : la branche s'appelle `main`, comme sur GitHub. Sans `-b`, Git l'appellerait `master`, et `git push -u origin main` échouerait.

**Tu vois :** `Initialized empty Git repository in /root/mboa-market-serveur/.git/`

```bash
cp /etc/nginx/sites-available/mboamarket nginx/
```

- le site Nginx, tel qu'il tourne sur ce serveur, copié dans `nginx/`. Pas de `sudo` : le fichier est lisible par tous, et la copie t'appartient.

```bash
cp /etc/systemd/system/mboa-stock.service systemd/
```

- l'unité du service, avec la ligne `Environment=` de l'incident. **Dis :** « Le vérificateur compare ces deux copies avec les fichiers du serveur. Si vous changez la configuration, recopiez-la et poussez : le dépôt doit dire la vérité sur le serveur. »

```bash
cp /srv/mboamarket/modeles/README.md README.md
```

- le modèle du README, posé par le TP 3 : la structure est donnée, le contenu sera le vôtre.

```bash
cp /srv/mboamarket/modeles/post-mortem.md docs/post-mortem-2026-11-08.md
```

- le modèle du post-mortem, dans `docs/` ; le nom commence par la date : les post-mortems se rangent tout seuls dans l'ordre.

```bash
nano README.md
```

Fais défiler, et montre les parties : le titre et la phrase qui dit ce que fait le projet ; le contexte ; le tableau « Ce que j'ai mis en place » ; l'architecture et son schéma (le bloc `mermaid`, que GitHub dessine) ; la sécurité ; la structure du dépôt ; comment l'installer ; comment vérifier ; l'incident ; ce que j'ai appris ; l'auteur. **Dis :** « Chaque `<à compléter …>` est un trou à remplir avec vos mots, et `<ton-compte>`, c'est votre compte GitHub. Le vérificateur refuse un README qui garde un trou. »

Puis remplace tout le modèle par ton README préparé :
- `Alt+\` : au début du fichier ; `Alt+A` : commence une sélection ; `Alt+/` : à la fin du fichier ; `Ctrl+K` : coupe la sélection ;
- colle ton texte (`Ctrl+Maj+V` dans le terminal) ; `Ctrl+O`, Entrée, `Ctrl+X`.

```bash
nano docs/post-mortem-2026-11-08.md
```

- même chose : montre les cinq parties du modèle (le tableau plus bas les explique), puis remplace-le par ton post-mortem préparé, et lis à voix haute les titres et une ligne de chaque partie.

```bash
git add .
```

- `git add` : prépare des fichiers pour le prochain commit ; `.` : tout le dossier : les deux configurations, le README et le post-mortem.

```bash
git commit -m "Configuration du serveur Mboa Market et post-mortem du 8 novembre"
```

- `git commit` : enregistre ces fichiers dans l'historique du dépôt ; `-m "…"` : avec ce message, qui dit ce que contient le commit.

**Sur GitHub** (partage le navigateur) : ton dépôt `mboa-market-serveur`, créé vide avant l'atelier. Montre comment on le crée : *New repository*, le nom, *Public*, et **ne rien cocher** : ni README, ni .gitignore, ni licence. **Dis :** « Un README créé sur GitHub ferait deux histoires différentes, la sienne et la vôtre : votre push serait refusé. » Puis l'engrenage de *About* : une description (« Mise en production d'une boutique en ligne sur Ubuntu : Nginx, systemd, reverse proxy, post-mortem ») et des topics (`linux`, `nginx`, `systemd`, `devops`) : c'est ce qu'on voit dans une recherche, avant même le README.

```bash
ssh -T git@github.com
```

- `ssh git@github.com` : se présente à GitHub avec la clé de la machine ; `-T` : sans terminal : GitHub ne donne pas de shell, il dit seulement qui tu es.

**Tu vois :** `Hi ton-compte/mboa-market-serveur! You've successfully authenticated, but GitHub does not provide shell access.` Sur `centrale`, la clé de déploiement donne le nom du dépôt ; chez eux, `Hi prénom!` : leur clé du TP 1 (OPS-101) vaut pour tous leurs dépôts.

```bash
git remote add origin git@github.com:<ton-compte>/mboa-market-serveur.git
```

- `git remote add` : enregistre l'adresse d'un dépôt distant ; `origin` : son nom, par convention celui d'où vient le projet ;
- `git@github.com:…` : l'adresse **SSH** : on pousse avec la clé, sans mot de passe. Une adresse `https://` demanderait un jeton à chaque push ; le vérificateur la refuse.

```bash
git push -u origin main
```

- `git push` : envoie les commits sur GitHub ; `origin main` : la branche `main`, vers `origin` ;
- `-u` : la première fois, relie la branche `main` d'ici à celle de GitHub ; ensuite, `git push` tout court suffit.

**Tu vois :**

```text
Enumerating objects: 9, done.
Counting objects: 100% (9/9), done.
Delta compression using up to 2 threads
Compressing objects: 100% (6/6), done.
Writing objects: 100% (9/9), 4.21 KiB | 4.21 MiB/s, done.
Total 9 (delta 0), reused 0 (delta 0), pack-reused 0
To github.com:ton-compte/mboa-market-serveur.git
 * [new branch]      main -> main
branch 'main' set up to track 'origin/main'.
```

- `* [new branch] main -> main` : la branche existe maintenant sur GitHub ;
- `set up to track 'origin/main'` : c'est le `-u`.

Recharge la page du dépôt : le README s'affiche sous la liste des fichiers, avec le schéma de l'architecture dessiné. **Dis :** « Voilà votre projet de la semaine. Dimanche prochain, il y en aura un deuxième à côté. »

```bash
sudo labo-verifier tp03
```

**Tu vois :** `✓ OPS-314`, et `Score : 14/14. Tous les tickets sont fermés : bravo.`

#### Vous faites

**Dis :** « À vous : créez le projet maintenant, avec les deux copies et les deux modèles, puis faites votre premier commit. Le README et le post-mortem, vous les écrivez d'ici mercredi, avec vos heures et vos mots, et vous poussez. Puis postez le lien de votre dépôt dans le groupe. Et rien de secret dans un dépôt public : ni l'adresse IP de votre serveur, ni mot de passe, ni clé. »

#### Check

Colonne `314` : rouge pour presque tous à la fin de l'atelier, c'est normal. L'indice dit à chacun où il en est.

| L'indice, ou ce qu'ils voient | Ce qui manque |
|---|---|
| `Ton projet n'existe pas encore` | `mkdir`, puis `git init -b main` dans le dossier |
| `nginx/mboamarket manque … ou ce n'est plus le site qui tourne` | la copie du site, à refaire après chaque changement de la configuration (même chose pour l'unité) |
| `Pas encore de post-mortem dans docs/` | le modèle copié dans `docs/`, avec les mots 403 et 502 |
| `garde un trou du modèle ligne 12` | un `<à compléter …>` oublié : `nano +12 README.md` ouvre le fichier à cette ligne |
| `n'a pas de partie « … »` | un titre `##` supprimé ou renommé |
| `aucun commit` ou `pas enregistrés` | `git add .`, puis `git commit -m "…"` |
| `relié à GitHub en HTTPS` | la commande `git remote set-url origin git@github.com:…` que donne l'indice |
| `pas encore sur GitHub` | `git push -u origin main` |
| `Permission denied (publickey)` au push | la clé de la VM n'est pas dans leur GitHub : OPS-101 du TP 1 (`cat ~/.ssh/id_ed25519.pub`, puis *Settings → SSH and GPG keys*) |
| `! [rejected] main -> main (fetch first)` | le dépôt GitHub a été créé avec un README : le supprimer (*Settings → Delete this repository*) et le recréer vide |
| `error: src refspec main does not match any` | pas encore de commit, ou la branche s'appelle `master` : `git branch -M main` |
| `error: remote origin already exists.` | `git remote set-url origin git@github.com:<compte>/mboa-market-serveur.git` |

#### Les deux textes de démonstration

Ton README. Le même modèle, avec tes réponses dans ses trous ; remplace `<ton-compte>` par ton compte GitHub :

````markdown
# Mboa Market — mise en production d'une boutique en ligne sur un serveur Linux

> La boutique en ligne de Mboa Market et son API du stock, en production sur Ubuntu : Nginx sert le site et protège l'API, systemd garde l'API en vie, et chaque compte n'a que les droits dont il a besoin. Avec le post-mortem d'un vrai incident de mise en production.

![Ubuntu 24.04](https://img.shields.io/badge/Ubuntu-24.04_LTS-E95420?logo=ubuntu&logoColor=white)
![Nginx 1.24](https://img.shields.io/badge/Nginx-1.24-009639?logo=nginx&logoColor=white)
![systemd](https://img.shields.io/badge/systemd-service-30D475)
![Python 3](https://img.shields.io/badge/Python-3-3776AB?logo=python&logoColor=white)

## Le contexte

Mboa Market est une boutique en ligne de Douala et de Montréal (une entreprise fictive). L'équipe de développement livre deux choses : le site de la boutique, et une petite API en Python qui donne le stock de chaque produit. Mon rôle, comme ingénieur DevOps : les mettre en production sur un serveur Linux, de façon sûre, et les garder en ligne.

Ce dépôt contient la configuration de ce serveur : avec lui, on reconstruit le serveur de zéro, et on voit ce qui a changé, quand, et pourquoi.

## Ce que j'ai mis en place

| Le besoin | Ce que j'ai fait | Dans ce dépôt |
|---|---|---|
| Une intégratrice met le site à jour sans être administratrice | le groupe `web`, son compte, et le dossier du site en `2775` (setgid) | — |
| Servir la boutique | Nginx, avec un site `mboamarket` et ses propres journaux | [`nginx/mboamarket`](nginx/mboamarket) |
| Garder l'API du stock en marche | un service systemd, sous un compte sans shell, relancé s'il tombe | [`systemd/mboa-stock.service`](systemd/mboa-stock.service) |
| Une seule adresse pour le site et l'API | Nginx en reverse proxy : `/api/` vers `127.0.0.1:8090` | [`nginx/mboamarket`](nginx/mboamarket) |
| Réparer une mise en production ratée | un 403 et un 502 : diagnostic, correction, post-mortem | [`docs/post-mortem-2026-11-08.md`](docs/post-mortem-2026-11-08.md) |

## Architecture

```mermaid
flowchart LR
    client["Navigateur d'un client"] -->|"HTTP, port 80"| nginx["Nginx"]
    nginx -->|"/ : les fichiers du site"| site["/srv/mboamarket/site"]
    nginx -->|"/api/ : reverse proxy"| api["API du stock<br/>127.0.0.1:8090"]
    systemd["systemd"] -.->|"la démarre et la relance<br/>sous le compte stock"| api
```

- Seul Nginx écoute sur le réseau (port 80). L'API n'écoute que sur `127.0.0.1` : on ne la joint qu'à travers Nginx.
- systemd démarre l'API avec la machine, et la relance si elle plante (`Restart=on-failure`).
- Nginx en reverse proxy devant l'API : les clients n'ont qu'une adresse, et l'API n'est jamais exposée directement. Si demain l'API part sur un autre serveur, seule la ligne `proxy_pass` change.

## La sécurité

- L'API tourne sous le compte système `stock`, sans shell ni sudo : si elle est piratée, l'attaquant n'a presque aucun droit.
- Les intégrateurs du groupe `web` modifient le site sans être administrateurs, et personne d'autre ne peut y écrire.
- Nginx lit le site sans pouvoir le modifier.
- Ce dépôt ne contient ni mot de passe, ni clé, ni l'adresse IP du serveur.

## Structure du dépôt

```text
mboa-market-serveur/
├── README.md                        ce fichier
├── nginx/
│   └── mboamarket                   le site Nginx (dans /etc/nginx/sites-available/)
├── systemd/
│   └── mboa-stock.service           le service de l'API (dans /etc/systemd/system/)
└── docs/
    └── post-mortem-2026-11-08.md    l'incident de la version de novembre
```

## Installer sur un serveur

Il faut un serveur Ubuntu 24.04, un compte avec `sudo`, et le code livré par l'équipe de développement dans `/srv/mboamarket` : le site dans `site/`, l'API dans `stock/`.

```bash
git clone git@github.com:<ton-compte>/mboa-market-serveur.git
cd mboa-market-serveur

# Le dossier du site, pour l'équipe web
sudo groupadd web
sudo chown root:web /srv/mboamarket/site
sudo chmod 2775 /srv/mboamarket/site

# Le serveur web
sudo apt install -y nginx
sudo cp nginx/mboamarket /etc/nginx/sites-available/mboamarket
sudo ln -s /etc/nginx/sites-available/mboamarket /etc/nginx/sites-enabled/
sudo rm /etc/nginx/sites-enabled/default
sudo nginx -t && sudo systemctl reload nginx

# L'API du stock, en service
sudo useradd --system --no-create-home --shell /usr/sbin/nologin stock
sudo cp systemd/mboa-stock.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now mboa-stock
```

Pour donner la main sur le site à un intégrateur : `sudo usermod -aG web <son-compte>`.

## Vérifier que tout marche

```bash
curl -I http://localhost/              # 200 : la boutique
curl -I http://localhost/promo.html    # 200 : la page des promotions
curl http://localhost/api/stock        # le stock, en JSON, à travers Nginx
systemctl status mboa-stock            # active (running)
sudo tail -n 3 /var/log/nginx/mboamarket.access.log
```

Sur mon serveur : `HTTP/1.1 200 OK` pour l'accueil et pour la page des promotions, `"version": "novembre"` dans la réponse de l'API, `active (running)` pour le service, et dans le journal d'accès :

```text
127.0.0.1 - - [08/Nov/2026:16:52:10 +0000] "HEAD /promo.html HTTP/1.1" 200 0 "-" "curl/8.5.0"
```

## L'incident du 8 novembre 2026

Juste après la publication de la version de novembre, la page des promotions répondait **403** et l'API du stock **502**.

- **Le 403** : l'outil de publication `mboa-publier` fixait `umask 077` : les nouveaux fichiers de la version (`promo.html`, `novembre.svg`) sont nés en `600`, et Nginx, qui lit le site sous le compte `www-data`, ne pouvait pas les ouvrir.
- **Le 502** : la nouvelle API exige la variable d'environnement `STOCK_FICHIER`, que le service ne lui donnait pas : elle plantait au démarrage, et Nginx ne trouvait plus personne derrière `/api/`.

Le diagnostic, la chronologie, la correction et les actions pour que ça ne revienne pas sont dans le [post-mortem](docs/post-mortem-2026-11-08.md).

## Ce que j'ai appris

- Lire les journaux avant de toucher à quoi que ce soit : le journal d'erreurs de Nginx a donné la cause du 403, `journalctl` celle du 502.
- Un service, ça se prouve : `kill -9` sur l'API, puis un nouveau PID dans `systemctl status`, et la ligne de systemd dans le journal.
- Les droits d'un fichier se décident à sa naissance, par l'umask de celui qui le crée : c'est là qu'il faut corriger, pas fichier par fichier.

## Auteur

Ing. Tedom, formateur — formation « Devenir Ingénieur DevOps » de Runbookly, atelier du 8 novembre 2026.
````

Ton post-mortem (mets tes vraies heures) :

```markdown
# Incident : la page des promotions en 403, et plus de stock sur la boutique (502)

- **Date** : 8 novembre 2026
- **Durée** : de 17 h 16 à 17 h 40, heure de Douala
- **Rédigé par** : Ing. Tedom

## Impact
De 17 h 16 à 17 h 40, heure de Douala : la page des promotions de novembre répondait « 403 Forbidden », et la boutique n'affichait plus aucun stock, parce que l'API du stock répondait 502.

## Chronologie
- 17:16 publication de la version de novembre avec sudo mboa-publier, qui annonce « publiée ».
- 17:17 curl -I : 200 sur l'accueil, 403 sur /promo.html, 502 sur /api/stock.
- 17:22 le journal d'erreurs de Nginx : open() … promo.html failed (13: Permission denied).
- 17:28 chmod 664 sur les deux nouveaux fichiers : la page des promotions répond 200.
- 17:32 journalctl -u mboa-stock : KeyError: 'STOCK_FICHIER', et systemd a abandonné.
- 17:38 Environment= dans le service : l'API répond, en version de novembre.

## Causes racines
1. Le 403 : mboa-publier fixe umask 077. Les nouveaux fichiers de la version (promo.html, novembre.svg) sont nés en 600 : Nginx (www-data) ne pouvait pas les lire.
2. Le 502 : la nouvelle API exige la variable STOCK_FICHIER. Les notes de version le disaient, mais le service ne la donnait pas, et personne n'a lu les notes avant de publier.
3. L'outil a annoncé « publiée » sans rien vérifier.

## Correction
- sudo chmod 664 /srv/mboamarket/site/promo.html /srv/mboamarket/site/images/novembre.svg
- Environment=STOCK_FICHIER=/srv/mboamarket/stock/stock.csv dans mboa-stock.service, puis daemon-reload, reset-failed et restart.

## Pour que ça ne revienne pas
- mboa-publier : umask 002 au lieu de 077 (fait, OPS-313). Responsable : l'équipe ops.
- Lire les notes de version avant chaque publication. Responsable : celui qui publie.
- mboa-publier vérifie la boutique après la publication (les codes HTTP), au lieu d'annoncer « publiée ». Responsable : Koffi.

---

Ce post-mortem ne cherche pas de coupable : il cherche ce qui, dans les outils et les habitudes, a laissé passer l'erreur.
```

| La partie | Ce qu'elle dit |
|---|---|
| `# Incident : …` | Ce que les clients ont vu, pas la cause technique. |
| `## Impact` | Qui a été touché, quoi, de quelle heure à quelle heure. |
| `## Chronologie` | L'heure de chaque événement et de chaque commande de diagnostic : c'est ton devops-journal qui la donne. |
| `## Causes racines` | Pour chaque symptôme, ce que les journaux ont montré, et ce qui a rendu l'erreur possible. |
| `## Correction` | Ce qui a été changé, exactement : les commandes. |
| `## Pour que ça ne revienne pas` | Les actions, chacune avec un responsable. |

---

## 6. Fin (3:55 → 4:00 · 11 h 55 · 17 h 55)

```bash
bash tp.sh notes tp03
```

Partage le tableau (diapo 38).

**Dis :** « Ce qui est rouge est à finir d'ici mercredi, 18 h à Montréal, minuit à Douala, avec le TP 2. Et toutes les commandes de l'atelier, dans l'ordre, dans votre journal : mercredi, elles deviendront un script Bash qui refait tout l'atelier tout seul. Et le lien de votre projet `mboa-market-serveur` dans le groupe, dès qu'il est poussé. » (diapos 39 et 40)

---

## Le plan de secours

**Avant la pause.**
- À 1:35 (15 h 35 à Douala), OPS-305 n'est pas fini : finis-le, puis pars en pause. OPS-306 prend 5 minutes au début de la reprise.
- Un élève a deux tickets de retard : pendant le **Vous faites** suivant, un camarade qui a fini l'aide, ou toi. Sinon, il finit pendant la pause.

**Après la pause.**
- À 3:30 (17 h 30), OPS-311 n'est pas fini : finis-le, fais OPS-312 en direct, puis montre OPS-313 en 3 minutes (la ligne `umask 077`, `002`, l'essai). OPS-313 et OPS-314 sont pour mercredi.
- À 3:45 (17 h 45), OPS-312 n'est pas fini : finis-le. OPS-313 et OPS-314 sont pour mercredi : tout est dans leurs tickets (`cat /srv/mboamarket/TICKETS.md`) et dans le support.

**Un élève a tout cassé.** Depuis ton ordinateur :

```bash
bash tp.sh reinitialiser tp03 <prénom>
```

- `reinitialiser` : efface son travail sur le TP 3 : les comptes nadia et stock, le site, le service, la publication. Nginx reste installé, avec son site `default` ; son devops-journal et son projet `mboa-market-serveur` ne sont pas touchés.
- le script te demande de taper son prénom pour confirmer.

Il refait ensuite les tickets dans l'ordre, avec `TICKETS.md` et le support.

---

## Si ça coince (partout)

| Ce qu'ils voient | Ce qui se passe | Quoi faire |
|---|---|---|
| `Permission denied (publickey)` à la connexion | ils ne se connectent pas avec la bonne clé, ou au bon compte | `ssh prénom@IP` avec leur prénom ; sinon après l'atelier |
| `[sudo] password for …` | ils ne sont pas sur leur VM du labo (sur leur VM, sudo ne demande pas de mot de passe) | `hostname` : le nom doit être leur prénom |
| nano : comment enregistrer et quitter ? | — | `Ctrl+O`, Entrée, puis `Ctrl+X` |
| Le terminal ne rend plus la main | `tail -f`, ou `status` qui attend | `Ctrl+C` ; `q` pour une sortie qui s'arrête sur `lines 1-20` |
| `bash tp.sh notes` : `pas de réponse` pour un élève | sa VM est éteinte ou injoignable, ou le TP n'est pas installé | `bash tp.sh installer tp03 <prénom>` |
| Le navigateur ne montre pas le changement | il a gardé l'ancienne page | `Ctrl+Maj+R` pour recharger sans le cache |
| `labo-verifier` est rouge alors que tout marche | il a été lancé avant la dernière commande, ou juste après un reload | le relancer une seconde après |

---

## Le message à poster dans le groupe avant l'atelier

> Bonjour à tous ! Atelier aujourd'hui, dimanche 8 novembre, **8 h à Montréal, 14 h à Douala** : « Administrer un serveur Linux ». 4 heures, avec 1 heure de pause.
>
> Avant la séance :
> 1. Postez ici vos blocages sur le TP 1, et vos questions sur le TP 2 : la commande tapée et le message d'erreur exact.
> 2. Vérifiez que vous entrez bien sur votre VM : `ssh prénom@IP`. Puis, sur la VM, que GitHub reconnaît sa clé : `ssh -T git@github.com` doit répondre « Hi … ». Aujourd'hui, chacun pousse son projet sur son GitHub.
> 3. Le TP 3 vous attend sur votre VM : `cat /srv/mboamarket/TICKETS.md`. Quatorze tickets, qu'on fait ensemble pendant l'atelier : je fais, vous faites, on vérifie avec `sudo labo-verifier tp03`, et on passe au suivant.
>
> À tout à l'heure !

## Le message à poster après l'atelier

> Merci pour cet atelier ! D'ici **mercredi 11 novembre, 18 h à Montréal (minuit à Douala)** :
> 1. Fermez les tickets du TP 3 encore rouges : `sudo labo-verifier tp03`.
> 2. Votre projet `mboa-market-serveur` sur votre GitHub, poussé en SSH : la configuration de votre serveur, le README complet et le post-mortem (OPS-314). Postez ici le lien de votre dépôt !
> 3. Le TP 2 : `sudo labo-verifier tp02`.
> 4. Toutes les commandes de l'atelier, dans l'ordre, dans votre journal : mercredi, on en fait un script Bash.
>
> Bloqué ? Postez ici la commande tapée, le message d'erreur exact, et la ligne `→` du vérificateur.

