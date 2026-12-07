# TP 5 · Mboa Market en ligne : le corrigé

> **Essaie d'abord sans regarder.** Fais le TP, vérifie avec `sudo labo-verifier tp05`, et ne viens ici
> qu'après, ou quand tu bloques vraiment. Ce corrigé a été écrit pour le formateur de la formation :
> quand il parle de « centrale » (sa machine) ou des « élèves », lis « ta machine » et « toi ».

## OPS-501 ★ La résolution, de la racine à l'IP

```bash
dig +trace diane.formationdevops.xyz
```

Un exemple de `~/tp05/resolution.txt` qui passe :

```text
0. Mon ordinateur demande diane.formationdevops.xyz à son résolveur (la box, ou 1.1.1.1).
1. Le résolveur demande à un serveur racine, a.root-servers.net. Il ne connaît pas le nom,
   mais il connaît les serveurs de .xyz : il répond par une délégation (des NS).
2. Le résolveur demande à un serveur de .xyz (x.nic.xyz). Lui renvoie vers les serveurs de
   formationdevops.xyz : dns1.registrar-servers.com et dns2.registrar-servers.com (Namecheap).
3. dns1.registrar-servers.com connaît la zone : il répond avec l'enregistrement A,
   diane.formationdevops.xyz → 198.51.100.x, avec un TTL de 300 secondes.
4. Le résolveur garde la réponse 300 secondes en cache et la donne à mon ordinateur.
```

Le vérificateur relance lui-même `dig +trace` sur la VM. Il demande que le fichier nomme au moins un serveur de chaque niveau, l'IP finale, et fasse au moins 4 lignes. Les noms des serveurs de .xyz viennent de la vraie trace : n'importe lequel convient.

## OPS-502 ★ La console d'administration en local

```bash
sudo ss -tlnp                                   # 0.0.0.0:9000 … python3 : ouvert à tous
sudo sed -i 's/^MBOA_ADRESSE=.*/MBOA_ADRESSE=127.0.0.1/' /etc/mboa/admin.conf
sudo systemctl restart mboa-admin
sudo ss -tlnp 'sport = :9000'                   # 127.0.0.1:9000
curl -s http://127.0.0.1:9000/ | head -3        # elle répond toujours, en local
```

Arrêter le service ne compte pas : la console doit rester utilisable depuis la VM (`ssh -L 9000:127.0.0.1:9000 labo` pour l'ouvrir depuis son ordinateur : un bonus à leur montrer). Un pare-feu qui bloque le 9000 ne compte pas non plus : le service écouterait encore partout.

## OPS-503 ★★ nginx en reverse proxy

```bash
sudo apt install -y nginx
sudo nano /etc/nginx/sites-available/mboa
```

```nginx
server {
    listen 80;
    listen [::]:80;
    server_name diane.formationdevops.xyz;

    location / {
        proxy_pass http://127.0.0.1:8080;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

```bash
sudo ln -s /etc/nginx/sites-available/mboa /etc/nginx/sites-enabled/
sudo nginx -t && sudo systemctl reload nginx
sudo sed -i 's/^MBOA_ADRESSE=.*/MBOA_ADRESSE=127.0.0.1/' /etc/mboa/boutique.conf
sudo systemctl restart mboa-boutique
curl -s http://diane.formationdevops.xyz/ | grep 'Mboa Market'
```

Les messages qu'ils verront en chemin, tous testés :

| Situation | Ce que dit le vérificateur |
|---|---|
| la page par défaut de nginx | « répond, mais pas avec la boutique : un server_name … avec proxy_pass … ? » |
| la boutique arrêtée | « mboa-boutique n'écoute plus sur le port 8080 » (nginx, lui, répond 502 Bad Gateway) |
| la boutique encore sur 0.0.0.0 | « nginx sert bien la boutique, mais elle écoute encore sur 0.0.0.0:8080 » |

## OPS-504 ★★ Host et X-Forwarded-*

Ce sont les quatre `proxy_set_header` ci-dessus. Sans eux, `/whoami` montre `"host": "127.0.0.1:8080"`, et `"x_forwarded_for": ""`. En HTTPS, il faut `X-Forwarded-Proto $scheme` dans le bloc 443 (certbot le recopie depuis le bloc 80).

```bash
curl -s https://diane.formationdevops.xyz/whoami
```

## OPS-505 ★★ HTTPS avec Let's Encrypt

```bash
sudo apt install -y certbot python3-certbot-nginx
sudo certbot --nginx -d diane.formationdevops.xyz --dry-run     # l'essai, hors limites
sudo certbot --nginx -d diane.formationdevops.xyz --redirect -m <son e-mail> --agree-tos
openssl s_client -connect diane.formationdevops.xyz:443 -servername diane.formationdevops.xyz < /dev/null 2> /dev/null | grep -E 'subject=|issuer=|Verify return code'
```

- certbot ajoute `listen 443 ssl`, `ssl_certificate …/fullchain.pem` et le renouvellement automatique (`systemctl list-timers | grep certbot`).
- **Les limites de Let's Encrypt** pour formationdevops.xyz : 50 certificats par semaine pour tout le domaine, 5 identiques par semaine. Avec `--dry-run` d'abord, on reste très loin.
- La CAA du domaine (`0 issue "letsencrypt.org"`) n'autorise que Let's Encrypt : une autre autorité serait refusée.
- Testés : auto-signé, chaîne incomplète (`cert.pem` au lieu de `fullchain.pem`), certificat de staging. Chacun a son message.

## OPS-506 ★ La redirection

C'est `--redirect` de certbot, ou à la main dans le bloc du port 80 :

```nginx
return 301 https://$host$request_uri;
```

```bash
curl -sI http://diane.formationdevops.xyz/ | head -3      # 301 Moved Permanently, Location: https://…
```

Une 302 est refusée, avec le message : « la redirection est temporaire (302) : vers HTTPS, elle est permanente (301) ».

## OPS-507 ★ Les métriques UDP en local

```bash
sudo ss -ulnp                                    # 0.0.0.0:8125 … python3
sudo sed -i 's/^MBOA_ADRESSE=.*/MBOA_ADRESSE=127.0.0.1/' /etc/mboa/metriques.conf
sudo systemctl restart mboa-metriques
echo ping | nc -u -w1 127.0.0.1 8125             # pong
```

Le piège : `ss -tlnp` ne montre que le TCP. Ceux qui ne regardent que lui ne trouvent pas ce port.

## OPS-508 ★★★ Une requête de bout en bout

Sur la VM :

```bash
mkdir -p ~/tp05
sudo tcpdump -i any -nn -w ~/tp05/capture.pcap 'tcp port 443'
```

Depuis son ordinateur, pendant ce temps :

```bash
curl -v https://diane.formationdevops.xyz/
```

Puis, sur la VM : Ctrl+C, et

```bash
tcpdump -nn -r ~/tp05/capture.pcap | head      # SYN, SYN-ACK, ACK, puis le ClientHello
tcpdump -nn -A -r ~/tp05/capture.pcap | grep -m1 formationdevops      # le SNI, en clair
```

- **Garder l'extension `.pcap`** : le profil AppArmor d'Ubuntu ne laisse tcpdump écrire que des fichiers `.pcap` (ou `.cap`, `.pcapng`). Sinon : « Permission denied ».
- **Ce que vérifie le vérificateur** : un SYN venu d'une adresse qui n'est pas la VM, vers le port 443 (ou 80) ; le SYN-ACK de la VM ; le nom du sous-domaine dans la capture (le SNI) ; enfin un `bout-en-bout.txt` d'au moins 6 lignes qui cite l'adresse du client vue par la VM.
- **Le point clé de leur texte** : l'adresse vue par la VM est l'IP publique de leur box, pas celle de leur ordinateur (192.168.x.x). C'est le NAT.

Un exemple de `~/tp05/bout-en-bout.txt` :

```text
1. DNS : curl demande diane.formationdevops.xyz au résolveur, qui répond 198.51.100.x.
2. TCP : mon ordinateur envoie SYN au port 443, la VM répond SYN-ACK, j'envoie ACK.
3. TLS : le ClientHello porte le nom (SNI) en clair ; nginx présente le certificat Let's Encrypt,
   curl vérifie la chaîne et le nom, puis tout est chiffré.
4. HTTP : GET / avec Host: diane.formationdevops.xyz.
5. nginx (port 443) passe la requête à la boutique sur 127.0.0.1:8080, avec X-Forwarded-For.
6. La VM a vu 102.244.x.x : l'IP publique de ma box. Mon ordinateur, lui, a 192.168.1.23 :
   la box traduit l'adresse (NAT). Pendant la requête, ss -tnp montrait la connexion ESTAB.
```

## Le résultat attendu

- **Avant tout travail** : 0/8 sur chaque VM, chaque ticket avec sa raison.
- **Après ce corrigé** : 8/8.

## Recommencer de zéro

```bash
sudo labo-reinitialiser tp05      # ton travail est mis de côté, pas effacé
sudo labo-verifier tp05
```
