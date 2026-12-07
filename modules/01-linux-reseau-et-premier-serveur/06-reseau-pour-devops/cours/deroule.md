# Déroulé de la séance · Réseau pour DevOps : IP, ports, DNS, HTTP et TLS

> **Le déroulé de la séance**, tel que le formateur l'a suivi pendant le cours enregistré : ce qu'il dit,
> ce qu'il tape, et ce qui s'affiche. Pendant la formation, `centrale` était la machine du formateur, et
> chaque élève avait `prénom.formationdevops.xyz` ; chez toi, c'est **ta** machine de labo et **ton** domaine.
> Les commandes `bash tp.sh …` du formateur deviennent `sudo ./labo.sh …` ([DEMARRER.md](../../../../DEMARRER.md)).

**Samedi 14 novembre 2026 · minuit à Douala (18 h à Montréal) · 3 heures sans pause · 38 diapos**

À la fin de la soirée, chaque élève :

1. sait suivre une requête de bout en bout : le nom, l'IP, le port, TLS, HTTP, l'application ;
2. lit un CIDR et sait ce que font le NAT de sa box et une adresse privée ;
3. sait qui écoute sur sa VM (`ss`), sur quelle adresse, et comment fermer ou ouvrir un port sans s'enfermer dehors ;
4. sait ce que sont un domaine, un FQDN, les enregistrements A, CNAME, TXT et CAA, et explique la résolution de son sous-domaine de la racine à l'IP ;
5. sait mettre nginx en reverse proxy, obtenir un certificat Let's Encrypt, et diagnostiquer avec `dig`, `curl`, `ss`, `openssl` et `tcpdump`.

**Comment lire ce déroulé.** Chaque bloc a la même forme :

- **Le but** : ce qu'ils doivent avoir compris à la fin du bloc.
- **Tu dis** : l'explication, à dire avec tes mots.
- **Tu montres** : les commandes à taper. Après `#`, ce qui s'affiche ou ton commentaire.
- **Ils retiennent** : à répéter à la fin du bloc.

**Où taper** : **[centrale]** = ton terminal sur centrale (`ssh labo-centrale`) ; **[PowerShell]** = ton ordinateur.

**Ce qui a été testé.** Toutes les commandes passent sur une VM Ubuntu 24.04 où le TP 5 est installé ; les sorties notées après `#` sont réelles, à l'adresse près. Deux exceptions, qui ne pouvaient pas sortir sur Internet depuis le bac à sable :
- le DNS public (`dig` sur formationdevops.xyz) : le format des sorties est exact, mais les valeurs se lisent en direct ;
- Let's Encrypt : le certificat a été testé avec une autorité de test.

## Le plan

| Heure | À Douala | Durée | Bloc | Diapos |
|---|---|---|---|---|
| 0:00 | minuit | 10 min | Accueil, le TP 4, l'incident de la semaine | 1–3 |
| 0:10 | 00 h 10 | 10 min | Le voyage d'une requête, les mots du jour | 4–6 |
| 0:20 | 00 h 20 | 25 min | **Adresses** : IP, CIDR, privé et public, NAT | 7–11 |
| 0:45 | 00 h 45 | 30 min | **Ports** : TCP et UDP, `ss`, fermer et ouvrir | 12–18 |
| 1:15 | 01 h 15 | 40 min | **DNS** : domaine, FQDN, enregistrements, résolution, exercice ③ | 19–26 |
| 1:55 | 01 h 55 | 25 min | **HTTP et reverse proxy** | 27–30 |
| 2:20 | 02 h 20 | 20 min | **TLS et certificats** | 31–33 |
| 2:40 | 02 h 40 | 12 min | **Le diagnostic**, tcpdump | 34–35 |
| 2:52 | 02 h 52 | 8 min | Le TP 5, à retenir, la suite | 36–38 |

## Avant le cours (20 minutes)

1. **Le DNS chez Namecheap** (le fichier `dns-namecheap.md`). Vérifie depuis ton PowerShell :
   ```powershell
   nslookup centrale.formationdevops.xyz 1.1.1.1
   nslookup diane.formationdevops.xyz 1.1.1.1
   nslookup -type=TXT bienvenue.formationdevops.xyz 1.1.1.1
   ```
2. **Le TP 5 sur toutes les machines.** Dézippe `tp05-kit.zip` à côté de `tp.sh` : il ajoute `tp/tp05/` et met à jour le relais de `tp/tp04/`. Puis, dans Git Bash :
   ```bash
   bash tp.sh installer tp05          # environ 1 minute par machine : apt installe dig, tcpdump…
   bash tp.sh notes tp05              # tout le monde à 0/8
   ```
3. **Sur centrale**, pour que les démos n'attendent pas apt :
   ```bash
   sudo apt install -y nginx certbot python3-certbot-nginx
   sudo labo-verifier                 # les TP 1 à 3, puis 4, puis 5
   dig +short centrale.formationdevops.xyz      # l'IP de centrale
   ```
4. **Deux fenêtres** : PowerShell sur ton ordinateur, et `ssh labo-centrale`.

> **En partage d'écran** : ni clé privée, ni `machines.csv`, ni tout `~/.ssh/labo_config`, ni `dns-namecheap.md`. Les adresses IP des VM, elles, sont publiques par nature (n'importe qui les obtient avec `dig`) : les montrer dans `dig` ne pose pas de problème.

> **Sous PowerShell, `curl` n'est pas curl** (c'est un alias d'Invoke-WebRequest dans Windows PowerShell). Tape toujours `curl.exe`, et dis-le aux élèves sous Windows.

---

# 0:00 · Accueil, le TP 4, l'incident (10 min) · diapos 1 à 3

**Le but** : démarrer à l'heure, faire le point sur le TP 4, et poser le fil de la soirée.

**Tu dis**

- 3 heures sans pause. Deux terminaux ouverts : leur ordinateur et leur VM.
- Le TP 4 : une remarque, l'erreur la plus fréquente de `bash tp.sh notes tp04`. Ceux qui n'ont pas fini continuent cette semaine.
- **L'incident de la semaine (diapo 3)**, sans nommer l'élève. Une commande du dossier partagé du TP 1, `sudo chmod 2770 .`, tapée depuis `/home` : plus personne ne pouvait traverser `/home`. SSH lit `authorized_keys` avec les droits du compte qui se connecte, donc toutes les clés étaient refusées, celle de l'élève comme la tienne. Root passe partout, mais il est fermé à SSH sur OVH : il a fallu le mode rescue de l'hébergeur.
- La morale, pour ce soir : un message d'erreur (`Permission denied`) ne dit pas où est la panne. Un diagnostic, c'est éliminer les hypothèses une par une, dans l'ordre. C'est le fil de la soirée.

**Ils retiennent** : avec `sudo`, toujours le chemin complet, et `ls -ld` avant et après.

# 0:10 · Le voyage d'une requête (10 min) · diapos 4 à 6

**Le but** : avoir en tête les cinq étapes d'une requête, et les dix mots du jour.

**Tu dis** (diapo 5, dessine la chaîne au tableau, tu y reviendras à chaque partie)

1. **DNS** : le nom devient une adresse IP.
2. **TCP** : une connexion s'ouvre vers cette IP, sur le port 443.
3. **TLS** : la connexion est chiffrée, et le serveur prouve qu'il est bien celui du nom.
4. **HTTP** : la requête `GET /`, avec l'en-tête `Host` qui dit quel site on veut.
5. **Le reverse proxy** : nginx passe la requête à l'application, qui écoute en local.

Chaque étape a son outil : `dig` pour le DNS, `ss` et `nc` pour les ports, `openssl` pour TLS, `curl` pour HTTP, `tcpdump` pour tout voir. Une panne casse une étape : on les vérifie dans l'ordre.

**Diapo 6, les mots du jour.** Lis-les, une phrase chacun : IP, port, TCP/UDP, NAT, pare-feu, nom de domaine, FQDN, enregistrement, reverse proxy, TLS et certificat. Annonce qu'on les reprend tous un par un.

**Ils retiennent** : une requête = DNS, TCP, TLS, HTTP, l'appli.

---

# Partie 1 · Adresses (0:20 → 0:45)

## 0:20 · Une adresse IP, et le CIDR (10 min) · diapos 7 à 9

**Le but** : savoir lire une adresse et un CIDR.

**Tu dis**

- Une adresse **IPv4**, ce sont 4 octets, 32 bits : `192.168.1.23`. Il en existe 4,3 milliards, et il n'y en a plus de libres : d'où le NAT, et IPv6.
- Une adresse **IPv6** fait 128 bits, écrite en hexadécimal : `2001:db8::23` (`::` remplace une suite de zéros). Assez pour tout le monde. L'enregistrement DNS qui la donne s'appelle AAAA.
- **127.0.0.1** (et `::1`) : la machine elle-même, « localhost ». Un service qui n'écoute que là est invisible du réseau. Retiens-le, c'est la clé de la partie 2.
- **Le CIDR** (diapo 9) écrit un réseau en une ligne : l'adresse, puis le nombre de bits fixes.

| CIDR | Combien d'adresses | Où on le voit |
|---|---|---|
| `10.0.0.0/16` | 65 536 | le réseau privé d'une entreprise dans le cloud (un VPC) |
| `10.0.1.0/24` | 256 | un sous-réseau |
| `203.0.113.10/32` | 1 | « mon IP » dans une règle de pare-feu |
| `0.0.0.0/0` | toutes | tout Internet |

- La règle : plus le nombre est grand, plus le réseau est petit. `/24` → 2^(32-24) = 256.
- **Le scénario d'entreprise** : « SSH ouvert à 0.0.0.0/0 » est la première ligne de tous les audits de sécurité dans le cloud. On ouvre le 22 à son IP/32, ou à un bastion.

**Tu montres** [centrale] :

```bash
ip -br a
# eth0   UP   <IP publique de centrale>/…   ← l'IP publique est directement sur la carte réseau
python3 -c "import ipaddress as i; n=i.ip_network('10.0.1.0/24'); print(n.num_addresses, n[1], n[-2], n.netmask)"
# 256 10.0.1.1 10.0.1.254 255.255.255.0
```

**Ils retiennent** : /24 = 256 adresses, /32 = une seule, 0.0.0.0/0 = tout Internet.

## 0:30 · Privé, public, et le NAT (10 min) · diapo 10

**Le but** : comprendre pourquoi leur ordinateur et Internet ne donnent pas la même adresse.

**Tu dis**

- Les plages privées (RFC 1918) : `10.0.0.0/8`, `172.16.0.0/12` (de 172.16 à 172.31), `192.168.0.0/16`. Elles ne circulent pas sur Internet.
- **Le NAT** : la box remplace l'adresse privée de l'ordinateur par son adresse publique, et retient qui a demandé quoi pour rendre la réponse.
- Conséquence : de l'extérieur, personne ne peut ouvrir une connexion vers ton ordinateur. Vers ta VM, si : son IP publique est directement sur sa carte réseau, sans NAT (OVH et Contabo).
- Les opérateurs mobiles font souvent un deuxième NAT (le CGNAT, `100.64.0.0/10`) : deux élèves chez le même opérateur peuvent avoir la même IP publique.
- **En entreprise, dans le cloud** : les serveurs sont dans des sous-réseaux privés. Une « NAT gateway » les fait sortir (mises à jour), et un load balancer fait entrer les clients.

**Tu montres** [PowerShell] :

```powershell
ipconfig | findstr IPv4          # 192.168.x.x : ton adresse privée
curl.exe -4 ifconfig.me          # ce que voit Internet : l'IP publique de ta box
```

**Ils retiennent** : leur ordinateur a une adresse privée ; Internet voit celle de la box. On s'en resservira dans le défi : c'est l'adresse que la VM verra dans tcpdump.

## 0:40 · À toi : tes adresses, et deux calculs (5 min) · diapo 11

Chacun lance, sur son ordinateur puis sur sa VM (`ssh labo`) :

```bash
ip -br a                         # Windows : ipconfig
curl -4 ifconfig.me              # PowerShell : curl.exe -4 ifconfig.me
python3 -c "import ipaddress as i; print(i.ip_address('10.0.5.7') in i.ip_network('10.0.0.0/16'))"
# True
python3 -c "import ipaddress as i; print(i.ip_address('172.32.0.1').is_private)"
# False : 172.16.0.0/12 s'arrête à 172.31.255.255
```

Les réponses : la box fait le NAT ; oui ; non.

---

# Partie 2 · Ports, TCP et UDP (0:45 → 1:15)

## 0:45 · Un port, TCP et UDP (8 min) · diapos 12 à 14

**Le but** : savoir ce qu'est un port, et la différence entre TCP et UDP.

**Tu dis**

- L'IP est l'immeuble, le port est la porte d'un appartement. 65 535 portes par adresse. Sous 1024, il faut être root pour écouter.
- Les ports à connaître (diapo 13) : 22 SSH, 80 HTTP, 443 HTTPS (aussi en UDP pour HTTP/3), 53 DNS, 123 NTP, 5432 PostgreSQL, 3306 MySQL, 6379 Redis, 27017 MongoDB.
- **Le scénario d'entreprise** : en 2017, des dizaines de milliers de bases MongoDB ouvertes sur Internet, sans mot de passe, ont été vidées puis rançonnées. Un port ouvert par erreur, c'est l'incident le plus banal du métier. Sur un serveur web exposé, seuls 22, 80 et 443 devraient répondre.
- **TCP** (diapo 14) : avec connexion. On l'ouvre d'abord (SYN → SYN-ACK → ACK), tout arrive, dans l'ordre, et ce qui se perd est renvoyé. SSH, HTTP, les bases de données. Un port TCP fermé répond « Connection refused », tout de suite.
- **UDP** : sans connexion. On envoie, sans prévenir ni attendre ; rapide, mais ce qui se perd est perdu. DNS, NTP, la visio, HTTP/3, WireGuard, les métriques. Un port UDP fermé ne répond souvent… rien : plus dur à tester.

**Ils retiennent** : TCP = une connexion, d'abord ; UDP = des messages, sans garantie. Et deux commandes pour les voir : `ss -t` et `ss -u`.

## 0:53 · Qui écoute ? ss (7 min) · diapo 15

**Le but** : lire la sortie de `ss` et repérer un service ouvert à Internet.

**Tu montres** [centrale] (le TP 5 y a posé ses trois services) :

```bash
sudo ss -tlnp
# State  Local Address:Port  Process
# LISTEN 0.0.0.0:22          users:(("sshd",…),("systemd",…))
# LISTEN 0.0.0.0:8080        users:(("python3",…))      ← la boutique : Internet aussi
# LISTEN 0.0.0.0:9000        users:(("python3",…))      ← la console d'administration !
# LISTEN 127.0.0.1:2222      users:(("sshd",…))         ← la passerelle du TP 4 : la machine seule
sudo ss -ulnp
# UNCONN 0.0.0.0:8125        users:(("python3",…))      ← les métriques, en UDP
# UNCONN 127.0.0.53%lo:53    users:(("systemd-resolve",…))   ← le résolveur local d'Ubuntu
```

**Tu dis**

- Les options : `-t` le TCP, `-u` l'UDP, `-l` ce qui écoute, `-n` les numéros (pas les noms), `-p` quel programme. Et `sudo ss -tnp` : les connexions en cours (ESTAB).
- `0.0.0.0` (ou `[::]`, `*`) veut dire « toutes les adresses de la machine », donc Internet. `127.0.0.1` veut dire « la machine seule » : un autre programme local, comme nginx, peut lui parler, Internet non.
- `netstat` est l'ancien outil : `ss` le remplace.

**Ils retiennent** : `sudo ss -tlnp` et `sudo ss -ulnp`, et la différence entre 0.0.0.0 et 127.0.0.1.

## 1:00 · Fermer un port, puis le pare-feu (10 min) · diapos 16 et 17

**Le but** : savoir fermer un port de trois façons, et poser un pare-feu sans s'enfermer dehors.

**Tu dis** (diapo 16), les trois façons, dans cet ordre :

1. **Le service ne sert à rien** : on l'arrête, `sudo systemctl disable --now nom`.
2. **Il ne sert qu'à la machine** : on le fait écouter sur 127.0.0.1, dans sa configuration.
3. **Le pare-feu en plus** : `ufw` sur la VM ; dans le cloud, le security group (AWS) ou le NSG (Azure) devant.

Pourquoi pas seulement le pare-feu ? Le jour où quelqu'un le désactive « pour tester », tout redevient public : le service, lui, écoute toujours partout. En entreprise, on veut les deux.

**Tu montres** [PowerShell], d'abord la console ouverte à tous :

```powershell
curl.exe -s -m 3 http://centrale.formationdevops.xyz:9000/
# … <h1>Mboa Market · console d'administration</h1> … : n'importe qui la voit
```

Puis [centrale], la correction (c'est le ticket OPS-502, fait devant eux) :

```bash
cat /etc/mboa/admin.conf                  # MBOA_ADRESSE=0.0.0.0
sudo sed -i 's/^MBOA_ADRESSE=.*/MBOA_ADRESSE=127.0.0.1/' /etc/mboa/admin.conf
sudo systemctl restart mboa-admin
sudo ss -tlnp 'sport = :9000'             # LISTEN 127.0.0.1:9000 … python3
curl -s http://127.0.0.1:9000/ | grep -o 'console d.administration'      # elle marche toujours, en local
```

Et de nouveau [PowerShell] :

```powershell
curl.exe -s -m 3 http://centrale.formationdevops.xyz:9000/
# curl: (7) Failed to connect to … port 9000 …   ← fermé : refusé tout de suite
Test-NetConnection centrale.formationdevops.xyz -Port 9000    # TcpTestSucceeded : False
```

**Diapo 17, ufw sans s'enfermer dehors.** La démo, sur centrale, avec le filet :

```bash
sudo ufw allow OpenSSH                    # D'ABORD le 22
sudo ufw allow 80,443/tcp
sudo ufw default deny incoming
sudo systemd-run --on-active=5min /usr/sbin/ufw disable
# Running timer as unit: run-r8a979d81e13b46889d95df01123fb636.timer    ← note ce nom
# Will run service as unit: run-r8a979d81e13b46889d95df01123fb636.service
sudo ufw enable                           # « Command may disrupt existing ssh connections. Proceed? » : y
sudo ufw status verbose
```

Ouvre un **deuxième** terminal : `ssh labo-centrale` marche ? Alors seulement, retire le filet :

```bash
sudo systemctl stop run-r8a979d81e13b46889d95df01123fb636.timer     # le nom affiché plus haut
```

Montre la différence depuis [PowerShell] : la boutique sur 8080, toujours sur 0.0.0.0 mais bloquée par le pare-feu :

```powershell
curl.exe -s -m 5 http://centrale.formationdevops.xyz:8080/
# curl: (28) … timed out …      ← un pare-feu JETTE les paquets : délai dépassé, pas refusé
```

**Tu dis**

- Le filet : `systemd-run --on-active=5min` crée un minuteur qui coupe le pare-feu dans 5 minutes (le minuteur peut avoir jusqu'à une minute de retard). Si tu t'es enfermé dehors, il te rouvre la porte tout seul. C'est un vrai réflexe de production : toute modification qui peut couper l'accès a un retour arrière automatique.
- Ouvrir un port : `sudo ufw allow 8080/tcp`. Le fermer : `sudo ufw delete allow 8080/tcp`.
- « Refused » ou « timeout » ? **Refused** : la machine répond, mais personne n'écoute (ou un rejet explicite). **Timeout** : rien ne revient, c'est un pare-feu qui jette, ou une machine éteinte.
- Le pare-feu de leur VM, c'est **demain** (projet 1) : ce soir, la méthode.

**Ils retiennent** : arrêter, ou écouter en local, puis le pare-feu en plus. Le 22 d'abord, un filet, une deuxième session.

## 1:10 · À toi : les portes ouvertes de ta VM (5 min) · diapo 18

```bash
ssh labo
sudo ss -tlnp
sudo ss -ulnp
```

Depuis leur ordinateur : `curl -m 3 http://<prénom>.formationdevops.xyz:9000/` (PowerShell : `curl.exe`).

Attendu : 22 (SSH), 8080 (la boutique), 9000 (la console d'administration), 8125/udp (les métriques), plus 2222 et 53 en local. Ils corrigent au TP (OPS-502, OPS-503, OPS-507) : **pas d'ufw ce soir sur leur VM**.

---

# Partie 3 · DNS (1:15 → 1:55)

## 1:15 · Domaine, sous-domaine, FQDN, et qui fait quoi (10 min) · diapos 19 à 21

**Le but** : ne plus confondre domaine, sous-domaine, FQDN, registrar et résolveur.

**Tu dis** (diapo 20, l'arbre au tableau)

- Le DNS est un arbre. En haut, **la racine**, notée `.`. En dessous, les **TLD** : `com`, `cm`, `ca`, `xyz`. En dessous, les domaines.
- **Un domaine** est un nœud de l'arbre. Celui qu'on achète s'appelle le **domaine enregistré** : `formationdevops.xyz`, acheté chez Namecheap.
- **Un sous-domaine** est tout ce qui est en dessous : `diane.formationdevops.xyz`. On ne l'achète pas : c'est une ligne dans la zone.
- **Le FQDN** (*Fully Qualified Domain Name*) est le nom complet, sans ambiguïté, jusqu'à la racine : `diane.formationdevops.xyz.`, avec le point final. Dans un fichier de zone, `www` sans point veut dire `www.formationdevops.xyz` ; `centrale.formationdevops.xyz.` avec le point veut dire exactement ce nom. Les erreurs de point final sont un classique.
- **Le nom d'hôte** est la première étiquette : `diane` (`hostname -s`).

**Diapo 21, qui fait quoi :**

| Qui | Son rôle | Pour notre labo |
|---|---|---|
| Le registre | gère un TLD et sa liste de domaines | le registre de .xyz |
| Le registrar | vend le domaine | Namecheap |
| L'hébergeur DNS | sert la zone : il **fait autorité** | `dns1.registrar-servers.com`, `dns2…` (Namecheap) |
| Le résolveur | cherche pour toi et **garde en cache** | ta box, 1.1.1.1, 8.8.8.8, 127.0.0.53 sur Ubuntu |

- **« La propagation »** n'est pas un mystère : ta modification est vraie tout de suite chez l'hébergeur, mais chaque résolveur garde l'ancienne réponse jusqu'à la fin de son TTL.

**Ils retiennent** : on achète un domaine, on crée des sous-domaines ; le FQDN finit par un point ; l'hébergeur fait autorité, le résolveur garde en cache.

## 1:25 · Les enregistrements, sur le vrai domaine du labo (10 min) · diapos 22 et 23

**Le but** : connaître A, AAAA, CNAME, MX, TXT, CAA, NS, PTR, et les lire avec `dig`.

**Tu dis** (diapo 22)

| Type | Ce qu'il dit | Un scénario d'entreprise |
|---|---|---|
| A, AAAA | nom → IPv4, IPv6 | le site, l'API, chaque serveur |
| CNAME | nom → un autre nom (un alias) ; jamais sur le domaine nu | `www` → le site ; `shop` → le nom donné par un hébergeur (Shopify, Vercel…) |
| MX | où livrer le courrier | Google Workspace, Microsoft 365 |
| TXT | du texte | SPF et DMARC contre l'usurpation d'e-mails ; prouver à Google ou GitHub qu'on possède le domaine ; le défi DNS-01 de Let's Encrypt |
| CAA | quelles autorités peuvent émettre un certificat | « seul Let's Encrypt » : un certificat émis ailleurs pour ton domaine serait refusé |
| NS | quels serveurs font autorité | changer d'hébergeur DNS, déléguer un sous-domaine |
| PTR | l'inverse : IP → nom | réglé chez l'hébergeur de l'IP ; compte pour les serveurs mail |

Et le **TTL** de chaque ligne : combien de secondes un résolveur peut la garder en cache.

L'histoire de la semaine : le PTR nous a servi. `nslookup` sur l'IP de la VM en panne a répondu `vps-….vps.ovh.ca` : on a su qu'elle était chez OVH, donc où chercher la console et le rescue.

**Tu montres** [centrale], puis chacun sur sa VM (diapo 23) :

```bash
dig +short diane.formationdevops.xyz            # A : l'IP de la VM de Diane
dig +short www.formationdevops.xyz              # centrale.formationdevops.xyz.   puis son IP
dig +short TXT formationdevops.xyz              # "v=spf1 -all"
dig +short TXT _dmarc.formationdevops.xyz       # "v=DMARC1; p=reject"
dig +short CAA formationdevops.xyz              # 0 issue "letsencrypt.org"
dig +short NS formationdevops.xyz               # dns1.registrar-servers.com.  dns2.registrar-servers.com.
dig +short TXT bienvenue.formationdevops.xyz    # "Bravo, tu sais lire un TXT. Le mot du jour : Mboa."
dig diane.formationdevops.xyz                   # sans +short : lis la section ANSWER, le TTL, et « SERVER: »
dig +short -x "$(dig +short centrale.formationdevops.xyz)"     # le PTR de centrale : le nom donné par Contabo
```

**Tu dis** : `v=spf1 -all` veut dire « ce domaine n'envoie jamais d'e-mail » ; avec la ligne DMARC, une messagerie rejette tout faux e-mail à son nom. La CAA vaut aussi pour tous les sous-domaines : leurs certificats ne pourront venir que de Let's Encrypt. Sur Windows, pas de `dig` : `nslookup -type=TXT formationdevops.xyz` ou `Resolve-DnsName -Type TXT formationdevops.xyz`.

**Ils retiennent** : `dig +short TYPE nom`, et sans `+short` pour voir le TTL et qui a répondu.

## 1:35 · La résolution, de la racine à l'IP (10 min) · diapos 24 et 25

**Le but** : savoir raconter la résolution d'un nom, étape par étape (c'est l'exercice ③).

**Tu dis** (diapo 24, les quatre boîtes)

1. Ton ordinateur demande `diane.formationdevops.xyz` à son **résolveur**.
2. Le résolveur demande à un **serveur racine** : « je ne connais pas ce nom, mais voici les serveurs de .xyz » (une délégation : des NS).
3. Il demande à un **serveur de .xyz** : « voici les serveurs de formationdevops.xyz : dns1 et dns2.registrar-servers.com ».
4. Il demande à **Namecheap**, qui fait autorité : « A, 198.51.100.x, TTL 300 ».
5. Le résolveur garde la réponse en cache 300 secondes et la rend à ton ordinateur. Les étapes 2 et 3 sont presque toujours déjà en cache.

**Tu montres** [centrale] :

```bash
dig +trace diane.formationdevops.xyz
```

Lis chaque bloc à voix haute. Le format exact :

```text
.                    518400  IN  NS  a.root-servers.net.          ← les serveurs racine (venus du résolveur local)
;; Received … from 127.0.0.53#53(127.0.0.53)
xyz.                 172800  IN  NS  ….nic.xyz.                    ← la racine délègue .xyz
;; Received … from …#53(k.root-servers.net)
formationdevops.xyz.   …     IN  NS  dns1.registrar-servers.com.  ← .xyz délègue la zone à Namecheap
;; Received … from …#53(….nic.xyz)
diane.formationdevops.xyz. 300 IN A  198.51.100.x                    ← la réponse, avec son TTL
;; Received … from …#53(dns1.registrar-servers.com)
```

La ligne `;; Received … from` dit **qui** a répondu à chaque étape : c'est elle qui fait comprendre.

**Diapo 25, tester un domaine : les quatre scénarios d'entreprise.** Montre les deux premiers [centrale] :

```bash
# « Ça marche chez moi, pas chez le client » : le cache, ou la zone ?
dig +short @1.1.1.1 diane.formationdevops.xyz
dig +short @8.8.8.8 diane.formationdevops.xyz
dig @dns1.registrar-servers.com diane.formationdevops.xyz | grep -E 'flags|IN A'    # « aa » : la réponse fait autorité
# « On déménage le site demain » : tester le nouveau serveur sous son vrai nom, sans toucher au DNS
curl -sI --resolve centrale.formationdevops.xyz:80:127.0.0.1 http://centrale.formationdevops.xyz/ | head -1
```

**Tu dis** : pour une migration, on baisse le TTL la veille (300 secondes), on teste le nouveau serveur avec `--resolve`, certificat compris, puis on change l'enregistrement. Les deux autres scénarios : « nos e-mails arrivent en spam » → `dig TXT` et `dig TXT _dmarc.` ; « Let's Encrypt refuse le certificat » → `dig CAA`, et le nom pointe-t-il vers ce serveur ?

**Ils retiennent** : résolveur → racine → .xyz → Namecheap ; `dig +trace` montre chaque saut ; `dig @serveur` compare le cache et la zone.

## 1:45 · Exercice ③ (★) : ta résolution (10 min) · diapo 26

Chacun, sur sa VM :

```bash
dig +trace <prénom>.formationdevops.xyz
mkdir -p ~/tp05 && nano ~/tp05/resolution.txt
```

Une phrase par étape : qui demande, à qui, ce qu'il répond. Nommer un serveur racine, un serveur de .xyz, un serveur de formationdevops.xyz, et l'IP finale avec son TTL. C'est aussi le ticket **OPS-501** : `sudo labo-verifier tp05` le vérifie (il relance lui-même `dig +trace` et compare).

Passe derrière deux ou trois élèves. L'erreur classique : confondre le résolveur (127.0.0.53, la box) avec les serveurs qui font autorité. Un exemple de réponse est dans le corrigé (`corriges/tp05.md`).

---

# Partie 4 · HTTP et reverse proxy (1:55 → 2:20)

## 1:55 · HTTP avec curl -v (8 min) · diapos 27 et 28

**Le but** : lire une requête et une réponse HTTP, et les codes de retour.

**Tu montres** [centrale] :

```bash
curl -v http://127.0.0.1:8080/ -o /dev/null
# *   Trying 127.0.0.1:8080...
# * Connected to 127.0.0.1 (127.0.0.1) port 8080
# > GET / HTTP/1.1
# > Host: 127.0.0.1:8080
# > User-Agent: curl/8.5.0
# > Accept: */*
# < HTTP/1.0 200 OK
# < Server: mboa-boutique
# < Content-Type: text/html; charset=utf-8
```

**Tu dis**

- `>` ce qu'on envoie, `<` ce qu'on reçoit, `*` ce que fait curl (la connexion, TLS).
- L'en-tête **Host** dit quel site on veut : c'est ce qui permet à un seul serveur d'héberger cent sites.
- Les codes : **2xx** ça a marché ; **3xx** va voir ailleurs (301 permanent, 302 temporaire) ou rien de neuf (304) ; **4xx** erreur du client (400, 401 pas identifié, 403 interdit, 404, 429 trop de requêtes) ; **5xx** erreur du serveur (500 l'appli a planté, **502** le proxy n'atteint pas l'appli, 503 indisponible, **504** l'appli ne répond pas à temps).

**Ils retiennent** : `curl -v`, l'en-tête Host, et que 502 et 504 accusent l'appli derrière le proxy.

## 2:03 · Le reverse proxy, en direct (17 min) · diapos 29 et 30

**Le but** : mettre nginx devant une appli, et transmettre au proxy ce que l'appli doit savoir.

**Tu dis** (diapo 29) : un seul serveur d'entrée reçoit tout sur 80 et 443, et passe chaque requête à la bonne appli, qui écoute en local. Pourquoi : TLS et les en-têtes de sécurité à un seul endroit, les applis restent privées, on route par nom ou par chemin, on a un seul journal. En entreprise : nginx, HAProxy, Traefik (module 2), les load balancers du cloud, Cloudflare devant.

**Tu montres** [centrale], étape 1, nginx sans les en-têtes :

```bash
sudo tee /etc/nginx/sites-available/mboa > /dev/null <<'EOF'
server {
    listen 80;
    listen [::]:80;
    server_name centrale.formationdevops.xyz;

    location / {
        proxy_pass http://127.0.0.1:8080;
    }
}
EOF
sudo ln -s /etc/nginx/sites-available/mboa /etc/nginx/sites-enabled/
sudo nginx -t && sudo systemctl reload nginx
# nginx: the configuration file /etc/nginx/nginx.conf syntax is ok
# nginx: configuration file /etc/nginx/nginx.conf test is successful
curl -s http://centrale.formationdevops.xyz/whoami
# "host": "127.0.0.1:8080",        ← l'appli ne sait plus quel nom on a demandé
# "client": "127.0.0.1",           ← et elle croit que tout le monde est 127.0.0.1
# "x_forwarded_for": "",
```

Étape 2, les en-têtes : ajoute dans le bloc `location`, avec `sudo nano /etc/nginx/sites-available/mboa`, les quatre lignes de la diapo 30 :

```nginx
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
```

```bash
sudo nginx -t && sudo systemctl reload nginx
curl -s http://centrale.formationdevops.xyz/whoami
# "host": "centrale.formationdevops.xyz",
# "x_forwarded_for": "<ton IP publique>",      ← le vrai client
# "x_forwarded_proto": "http"
```

Étape 3, la boutique en local, et le 502 :

```bash
sudo sed -i 's/^MBOA_ADRESSE=.*/MBOA_ADRESSE=127.0.0.1/' /etc/mboa/boutique.conf
sudo systemctl restart mboa-boutique
sudo systemctl stop mboa-boutique
curl -sI http://centrale.formationdevops.xyz/ | head -2
# HTTP/1.1 502 Bad Gateway
# Server: nginx/1.24.0 (Ubuntu)
sudo systemctl start mboa-boutique
```

**Tu dis**

- `nginx -t` avant chaque reload : le même réflexe que `sshd -t` mercredi.
- **502** : nginx marche, l'appli derrière non. On regarde son service : `systemctl status`, `journalctl -u mboa-boutique`.
- Sans `Host`, une appli fabrique des liens et des redirections vers `127.0.0.1:8080`. Sans `X-Forwarded-For`, ses journaux et ses limites de débit voient un seul client. Sans `X-Forwarded-Proto`, elle croit être en HTTP et peut rediriger en boucle.

**Ils retiennent** : `proxy_pass` vers 127.0.0.1, plus Host et X-Forwarded-* ; `nginx -t` ; 502 = l'appli derrière.

---

# Partie 5 · TLS et certificats (2:20 → 2:40)

## 2:20 · Ce que TLS garantit (7 min) · diapos 31 et 32

**Le but** : savoir ce que prouve un certificat, et ce qu'il contient.

**Tu dis**

- Trois garanties : **confidentialité** (personne ne lit), **intégrité** (personne ne modifie), **authenticité** (c'est bien le serveur de ce nom).
- Le certificat (X.509) dit : pour quels noms (le **SAN**), signé par qui (une autorité, via un **intermédiaire**, jusqu'à une **racine** connue de ton système), jusqu'à quand (90 jours chez Let's Encrypt ; d'ici 2029, 47 jours maximum pour tous).
- Le serveur doit envoyer son certificat **et** l'intermédiaire : c'est `fullchain.pem`. Oublier l'intermédiaire, c'est « ça marche dans Chrome, pas dans curl ni dans l'appli mobile ».
- Let's Encrypt vérifie que tu contrôles le nom avec le protocole **ACME**. Le défi HTTP-01 : Let's Encrypt vient lire un fichier sur ton port 80. D'où : le DNS doit pointer vers la VM, et le port 80 doit être ouvert.
- Le **SNI** : le nom demandé part en clair dans le premier message (le ClientHello). On le verra dans tcpdump.

**Ils retiennent** : SAN, intermédiaire, expiration ; fullchain ; HTTP-01 a besoin du port 80.

## 2:27 · Le certificat, en direct (13 min) · diapo 33

**Tu montres** [centrale] :

```bash
sudo certbot --nginx -d centrale.formationdevops.xyz --dry-run --register-unsafely-without-email --agree-tos
# The dry run was successful.
sudo certbot --nginx -d centrale.formationdevops.xyz --redirect --register-unsafely-without-email --agree-tos
# Successfully received certificate. … Congratulations! You have successfully enabled HTTPS
```

**Tu dis** : `--dry-run` d'abord, avec un faux certificat, hors des limites de Let's Encrypt (50 certificats par semaine pour tout le domaine, 5 identiques). `--redirect` ajoute la redirection 301 du HTTP vers le HTTPS. L'e-mail est facultatif : Let's Encrypt n'envoie plus d'avertissement avant expiration depuis 2025, et certbot renouvelle seul (`systemctl list-timers | grep certbot`).

Puis lis le certificat :

```bash
openssl s_client -connect centrale.formationdevops.xyz:443 -servername centrale.formationdevops.xyz \
    < /dev/null 2> /dev/null | openssl x509 -noout -subject -issuer -dates -ext subjectAltName
# subject=CN = centrale.formationdevops.xyz
# issuer=C = US, O = Let's Encrypt, CN = …        ← l'intermédiaire
# notBefore=…
# notAfter=…                                       ← dans 90 jours
# X509v3 Subject Alternative Name:
#     DNS:centrale.formationdevops.xyz
openssl s_client -connect centrale.formationdevops.xyz:443 -servername centrale.formationdevops.xyz < /dev/null 2>&1 | grep 'Verify return code'
# Verify return code: 0 (ok)
curl -sI http://centrale.formationdevops.xyz/ | head -3
# HTTP/1.1 301 Moved Permanently
# Location: https://centrale.formationdevops.xyz/
curl -s https://centrale.formationdevops.xyz/whoami | grep proto
# "x_forwarded_proto": "https"
```

[PowerShell] : ouvre `https://centrale.formationdevops.xyz` dans le navigateur et clique sur le cadenas : la même chose, en graphique.

**Si Let's Encrypt échoue** (DNS pas encore là, port 80 fermé) : lis l'erreur avec eux, c'est un très bon exercice de diagnostic (« Timeout during connect (likely firewall problem) » = le port 80 ; « NXDOMAIN » = le DNS). Plan B : lire le certificat de `runbookly.io` avec la même commande `openssl`.

**Les quatre erreurs**, et ce qu'`openssl` répond dans « Verify return code » : expiré (`certificate has expired`), pas pour ce nom (`hostname mismatch`, avec `-verify_hostname`), chaîne incomplète (`unable to verify the first certificate`), auto-signé (`self-signed certificate`).

**Ils retiennent** : `certbot --nginx -d nom --redirect`, puis `openssl s_client … | openssl x509 -noout …` pour vérifier.

---

# 2:40 · Le diagnostic (12 min) · diapos 34 et 35

**Le but** : la méthode, quand « le site ne répond pas ».

**Tu dis** (diapo 34, la diapo à photographier), six questions, dans l'ordre de la chaîne :

1. **Le nom** : `dig +short nom` donne-t-il la bonne IP ?
2. **Le port, de l'extérieur** : `curl -v https://nom/` (ou `nc -vz nom 443`) : refusé, délai dépassé, ou connecté ?
3. **Qui écoute, sur le serveur** : `sudo ss -tlnp`, et sur quelle adresse ?
4. **Le pare-feu** : `sudo ufw status`, et le security group du cloud.
5. **Le certificat** : `openssl s_client …` : `Verify return code: 0 (ok)` ?
6. **L'appli derrière** : `curl -H "Host: nom" http://127.0.0.1:8080/`, puis `journalctl -u service`.

Et quand on doute de tout : **tcpdump**, les paquets ne mentent pas.

**Tu montres** [centrale] puis [PowerShell] (diapo 35, c'est l'aperçu du défi) :

```bash
sudo tcpdump -i any -nn 'tcp port 443'
```

```powershell
curl.exe -s -o NUL https://centrale.formationdevops.xyz/
```

```text
eth0 In  IP <ta box>.53750 > <centrale>.443: Flags [S], …        ← SYN : « on se connecte ? »
eth0 Out IP <centrale>.443 > <ta box>.53750: Flags [S.], …       ← SYN-ACK : « oui »
eth0 In  IP <ta box>.53750 > <centrale>.443: Flags [.], …        ← ACK : connecté
eth0 In  IP <ta box>.53750 > <centrale>.443: Flags [P.], …, length 517   ← le ClientHello
```

Ctrl+C, puis le nom en clair dans le ClientHello :

```bash
sudo timeout 20 tcpdump -i any -nn -A 'tcp port 443' | grep -m1 -o 'centrale.formationdevops.xyz'
# (relance curl.exe depuis PowerShell pendant ces 20 secondes)
# centrale.formationdevops.xyz
```

**Tu dis** : l'adresse de gauche est celle de ta box, pas de ton ordinateur : le NAT, vu du serveur. Pas de SYN du tout ? La requête n'arrive pas jusqu'à la VM : le DNS, ou un pare-feu en chemin. Et le SNI : même en HTTPS, le nom du site demandé circule en clair.

**Ils retiennent** : les six questions dans l'ordre ; tcpdump quand on doute.

# 2:52 · Le TP 5, à retenir, la suite (8 min) · diapos 36 à 38

**Diapo 36, le TP 5.** Chacun se connecte (`ssh labo`) : les tickets s'affichent. Le détail : `less /opt/mboa/TICKETS-TP5`. Point de départ : `sudo labo-verifier tp05`, à 0/8.

- OPS-501 est l'exercice ③ (déjà commencé), OPS-508 le défi ★★★.
- Tu as fait OPS-502 devant eux, et OPS-503, OPS-504, OPS-505 et OPS-506 sur centrale : ils refont la même chose sur leur VM.
- Pendant qu'ils travaillent : `bash tp.sh notes tp05`.
- Les pièges à leur laisser trouver : l'UDP (OPS-507, `ss -tlnp` ne le montre pas) ; `X-Forwarded-Proto` en HTTPS (OPS-504) ; `fullchain.pem` (OPS-505).

**Diapo 37** : les six lignes, lues à voix haute.

**Diapo 38** : l'exercice ③ et le défi, le TP 5, et l'atelier de demain (projet 1 : le pare-feu, fail2ban, les mises à jour automatiques). Leur adresse à montrer : `https://<prénom>.formationdevops.xyz`, en HTTPS, avec un vrai certificat. Envoie `cours-04-support.pdf` dans le groupe après le cours.

---

## Si ça coince

| Problème | Que faire |
|---|---|
| `dig` : « connection timed out; no servers could be reached » | le résolveur local : `resolvectl status`. Essayer `dig @1.1.1.1 nom` |
| Un nom ne résout pas encore | `dig @dns1.registrar-servers.com nom` : s'il répond, c'est le cache du résolveur (le TTL), patience ; sinon, l'enregistrement manque chez Namecheap |
| Sous PowerShell, `curl` affiche un objet bizarre | c'est Invoke-WebRequest : `curl.exe` |
| certbot : « Timeout during connect (likely firewall problem) » | le port 80 n'est pas joignable : ufw (`sudo ufw allow 80,443/tcp`), ou nginx arrêté |
| certbot : « NXDOMAIN » ou « unauthorized » | l'enregistrement A manque, ou pointe ailleurs : `dig +short nom` |
| certbot : « too many certificates » | les limites de Let's Encrypt : `--dry-run` pour les essais, et attendre |
| `nginx -t` : « duplicate default server » | deux `default_server` sur le même port : retirer celui du fichier `default` ou du sien |
| nginx répond 502 | l'appli derrière : `sudo systemctl status mboa-boutique`, `sudo ss -tlnp 'sport = :8080'` |
| Un élève n'entre plus sur sa VM après `ufw enable` | le filet la rouvre en 5 à 6 minutes s'il l'a posé ; sinon `ssh labo-<prénom>` (ta clé), puis `sudo ufw allow OpenSSH` ; en dernier recours, la console de l'hébergeur |
| OPS-501 : « dig +trace … n'aboutit pas » | le DNS sortant est bloqué ou le résolveur ne répond pas : `dig +trace` à la main pour voir où |
| `labo-verifier tp05` ne connaît pas le TP 5 | `bash tp.sh installer tp05 <prénom>` (le travail de l'élève est gardé) |
| Un élève veut tout recommencer | `bash tp.sh reinitialiser tp05 <prénom>` (nginx et ses certificats restent : voir le corrigé) |

## Si on te pose la question

- **« Pourquoi mon navigateur garde l'ancienne IP ? »** Le cache, jusqu'à la fin du TTL : celui de la box, de Windows (`ipconfig /flushdns`), d'Ubuntu (`resolvectl flush-caches`), et du navigateur.
- **« 0.0.0.0/0 et 0.0.0.0, c'est pareil ? »** Non. Dans une règle de pare-feu, `0.0.0.0/0` veut dire « depuis n'importe où ». Comme adresse d'écoute, `0.0.0.0` veut dire « sur toutes les cartes réseau de la machine ». Les deux ensemble, c'est un service ouvert au monde.
- **« Et Cloudflare ? »** En mode proxy (le nuage orange), l'enregistrement A pointe vers Cloudflare : `dig` montre leurs IP, pas celles du serveur, et Cloudflare fait le reverse proxy et TLS devant. Pratique en production, à éviter pour apprendre : on ne voit plus rien.
- **« Pourquoi payer un certificat si Let's Encrypt est gratuit ? »** Pour un site, un certificat Let's Encrypt (validation du domaine) suffit : le cadenas est le même. Les certificats payants servent à des besoins d'organisation, de support, ou de PKI interne (module 5).
- **« HTTP/2, HTTP/3 ? »** HTTP/2 passe plusieurs requêtes dans une seule connexion TCP. HTTP/3 passe sur QUIC, en UDP sur le port 443 : c'est pour ça que le 443 peut être ouvert en UDP aussi.
- **« Ouvrir la capture dans Wireshark ? »** `scp labo:tp05/capture.pcap .` depuis leur ordinateur, puis Wireshark : le même contenu, en graphique.
- **« Pourquoi 127.0.0.53 dans /etc/resolv.conf ? »** C'est systemd-resolved, le résolveur local d'Ubuntu, qui garde un cache et transmet aux résolveurs du réseau (`resolvectl status`).
