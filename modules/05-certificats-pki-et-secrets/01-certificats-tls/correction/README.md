# Corrigé du TP 11 — certificats TLS : lire, surveiller, prévenir

Ce dossier est `~/tp11` tel qu'il est à la fin du TP : la fiche (un exemple), et le rôle
`certificats` complet. Dans `roles/certificats/defaults/main.yml`, `@ELEVE@` et `@DOMAINE@` sont
remplacés à l'installation par ton nom et ton domaine. Vérification : `sudo labo-verifier tp11` donne 2/2.

## OPS-1101 · Le certificat de ton application, lu avec openssl ★

```bash
site=boutique.$(hostname -s).formationdevops.xyz
openssl s_client -connect "$site:443" -servername "$site" -showcerts < /dev/null
```

Le début de la sortie, la chaîne :

```text
Certificate chain
 0 s:CN = boutique.alice.formationdevops.xyz          ← ton certificat (s: le sujet)
   i:C = US, O = Let's Encrypt, CN = R11              ← signé par l'intermédiaire R11 (i: l'émetteur)
   v:NotBefore: Nov 26 21:13:06 2026 GMT; NotAfter: Feb 24 21:13:05 2027 GMT
 1 s:C = US, O = Let's Encrypt, CN = R11              ← l'intermédiaire
   i:C = US, O = Internet Security Research Group, CN = ISRG Root X1
```

Deux certificats envoyés : `chaine: 2`. La racine, ISRG Root X1, n'est pas envoyée : ton système
l'a déjà, dans `/etc/ssl/certs`. Le nom de l'intermédiaire change d'un certificat à l'autre (R10, R11…,
E5, E6…, et ceux de la nouvelle génération, YR1 à YR3, YE1 à YE3) : recopie celui que montre **ton** serveur.

```bash
openssl s_client -connect "$site:443" -servername "$site" < /dev/null 2> /dev/null \
  | openssl x509 -noout -issuer -dates -ext subjectAltName
```

```text
issuer=C = US, O = Let's Encrypt, CN = R11
notBefore=Nov 26 21:13:06 2026 GMT
notAfter=Feb 24 21:13:05 2027 GMT
X509v3 Subject Alternative Name:
    DNS:boutique.alice.formationdevops.xyz
```

La fiche :

```text
site: boutique.alice.formationdevops.xyz
emetteur: R11
expire: Feb 24 21:13:05 2027 GMT
san: boutique.alice.formationdevops.xyz
chaine: 2
```

**Les erreurs fréquentes**

- **Oublier `-servername`.** Sans lui, le serveur ne sait pas quel site tu demandes (pas de SNI) :
  Traefik répond avec son certificat par défaut, `TRAEFIK DEFAULT CERT`, qui n'est pas le tien.
- **Compter la racine dans la chaîne.** Le serveur n'envoie pas la racine : compte les blocs
  `BEGIN CERTIFICATE` de `-showcerts`.
- **Recopier `notBefore`.** La date d'expiration, c'est `notAfter`.
- **Chercher les noms dans le CN.** Les navigateurs ne regardent que le SAN, qui peut contenir
  plusieurs noms.

## OPS-1102 · Le script d'alerte, déployé par ton Ansible ★★

Les trois tâches, `roles/certificats/tasks/main.yml` :

```yaml
- name: Le script d'alerte
  ansible.builtin.template:
    src: alerte-certificats.j2
    dest: /usr/local/bin/alerte-certificats
    owner: root
    group: root
    mode: "0755"

- name: Les sites à surveiller
  ansible.builtin.template:
    src: alerte-certificats.conf.j2
    dest: /etc/alerte-certificats.conf
    owner: root
    group: root
    mode: "0644"

- name: Chaque matin à 7 h
  ansible.builtin.cron:
    name: alerte des certificats
    cron_file: alerte-certificats
    user: root
    minute: "0"
    hour: "7"
    job: /usr/local/bin/alerte-certificats
```

Le cœur du script, `roles/certificats/templates/alerte-certificats.j2` :

```bash
	# 1. La date de fin : notAfter=Mar  9 12:00:00 2027 GMT → Mar  9 12:00:00 2027 GMT
	fin=$(timeout 10 openssl s_client -connect "$nom:$port" -servername "$nom" < /dev/null 2> /dev/null |
		openssl x509 -noout -enddate 2> /dev/null | cut -d= -f2)

	if [ -z "$fin" ]; then
		message="$site : aucun certificat lu (le site répond-il ?)"
	else
		# 2. Les jours qui restent : deux dates en secondes depuis 1970, et la différence
		jours=$((($(date -d "$fin" +%s) - $(date +%s)) / 86400))
		if [ "$jours" -ge "$seuil" ]; then
			echo "OK      $site : $jours jours ($fin)"
			continue
		fi
		message="$site : le certificat expire dans $jours jours ($fin)"
	fi

	# 3. Prévenir : dans le journal, et sur la sortie d'erreur
	logger -t alerte-certificats -p user.warning "$message"
	echo "ALERTE  $message" >&2
	alertes=$((alertes + 1))
```

Déployer, puis essayer :

```bash
cd ~/tp11
ansible-playbook site.yml -K
alerte-certificats court.tp11.test:8441; echo "code : $?"
# ALERTE  court.tp11.test:8441 : le certificat expire dans 9 jours (Dec 19 19:31:39 2026 GMT)
# code : 1
alerte-certificats long.tp11.test:8442; echo "code : $?"
# OK      long.tp11.test:8442 : 89 jours (Mar  9 19:31:39 2027 GMT)
# code : 0
sudo journalctl -t alerte-certificats -n 5
cat /etc/cron.d/alerte-certificats
# #Ansible: alerte des certificats
# 0 7 * * * root /usr/local/bin/alerte-certificats
```

Un deuxième `ansible-playbook site.yml -K` affiche `changed=0` : le rôle est idempotent.

**Les erreurs fréquentes**

- **`openssl s_client` sans `< /dev/null`.** Il attend que tu tapes quelque chose : le script ne
  s'arrête jamais. `timeout 10` protège aussi d'un site qui ne répond pas.
- **`${#tableau[@]}` dans un template.** Jinja lit `{#` comme le début d'un commentaire : le template
  casse. Compte autrement, comme ici avec `alertes`.
- **Un fichier cron avec un point dans le nom** (`alerte-certificats.cron`). cron ignore les fichiers de
  `/etc/cron.d` dont le nom contient un point.
- **`journalctl -t alerte-certificats` sans sudo.** Tu ne vois que tes propres lignes, pas celles du
  cron, qui tourne en root.
- **`date -d` avec un format inconnu.** La date d'openssl (`Feb 24 21:13:05 2027 GMT`) est lue telle
  quelle par `date -d` : ne la transforme pas.

Pour aller plus loin : copie le rôle dans `~/mboa-jenkins/roles/`, ajoute `certificats` à son
`site.yml`, et mets ton Jenkins dans la liste (`jenkins.alice.formationdevops.xyz:8443`) : son
certificat est signé par ta propre autorité, celle du projet 4. La PKI, c'est samedi.
