# Ton nom de domaine : de `mondomaine.com` à `https://alice.mondomaine.com`

À partir du TP 5 (module 1, séance 6), ta machine répond à un nom, en HTTPS, avec un vrai certificat Let's Encrypt.
Pendant la formation, chaque élève avait `prénom.formationdevops.xyz`. Chez toi, ce sera
`alice.mondomaine.com` (avec ton prénom et ton domaine).

## Ce qu'il te faut

1. **Un serveur joignable depuis Internet**, avec une adresse IP publique (l'option B de
   [DEMARRER.md](../DEMARRER.md)). Une VM Multipass sur ton ordinateur ne suffit pas : Let's Encrypt
   doit pouvoir la joindre sur les ports 80 et 443.
2. **Un nom de domaine à toi.** Chez n'importe quel registraire (Namecheap, OVH, Gandi, Porkbun,
   Cloudflare…), un `.xyz`, `.dev` ou `.com` coûte de 1 à 15 € par an. Tu le gardes pour toute la
   formation, et après.

## Les enregistrements à créer

Chez ton registraire, dans la zone DNS de ton domaine (chez Namecheap : *Domain List → Manage →
Advanced DNS*). Mets un TTL court (5 minutes) : tes corrections se verront vite.

| Type | Nom (Host) | Valeur | Pour |
|---|---|---|---|
| A | `alice` | l'adresse IP de ton serveur | ta machine : `alice.mondomaine.com` (TP 5, projet 1) |
| CNAME | `boutique.alice` | `alice.mondomaine.com.` | la boutique du projet 2 et du projet 3 |
| CNAME | `jenkins.alice` | `alice.mondomaine.com.` | le Jenkins du projet 4 |

Si tu viens d'acheter le domaine, supprime d'abord les enregistrements « de parking » que le
registraire a mis (souvent un `CNAME www` et une redirection de `@`).

Les exemples de la séance Réseau pour DevOps (facultatifs, pour t'exercer à `dig`) :

| Type | Nom | Valeur | Ce que ça dit |
|---|---|---|---|
| TXT | `@` | `v=spf1 -all` | ce domaine n'envoie jamais d'e-mail : personne ne peut se faire passer pour lui |
| TXT | `_dmarc` | `v=DMARC1; p=reject` | les messageries rejettent tout faux e-mail à son nom |
| CAA | `@` | flag `0`, tag `issue`, valeur `letsencrypt.org` | seul Let's Encrypt peut émettre un certificat pour ce domaine |

## Vérifier

Depuis ton ordinateur ou ta machine :

```bash
dig +short alice.mondomaine.com              # l'adresse IP de ton serveur
dig +short boutique.alice.mondomaine.com     # alice.mondomaine.com., puis l'adresse
nslookup alice.mondomaine.com 1.1.1.1        # sous Windows (PowerShell)
```

Puis, sur ta machine, dis au labo quel est ton domaine (les TP et les vérificateurs s'en servent) :

```bash
sudo ./labo.sh preparer alice --domaine mondomaine.com
```

## Les ports

Let's Encrypt vérifie que tu contrôles le nom en appelant ton serveur sur le port **80**, puis tes
visiteurs arrivent sur le **443**. Chez la plupart des hébergeurs, rien n'est filtré devant le
serveur ; si le tien a un pare-feu dans son interface (« security group », « firewall »), ouvre 22, 80
et 443. Sur le serveur, c'est **ton** pare-feu (`ufw`) qui décide : le projet 1 l'installe (étape
P1-03), sans t'enfermer dehors.

> **Les limites de Let's Encrypt.** 5 certificats identiques par semaine, 50 par domaine. Teste avec
> `--dry-run` (le TP 5 te montre comment) avant de demander le vrai.
