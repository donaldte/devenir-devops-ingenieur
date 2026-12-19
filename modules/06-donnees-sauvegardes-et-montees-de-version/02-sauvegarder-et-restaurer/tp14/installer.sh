#!/usr/bin/env bash
# TP 14 · Sauvegarder et restaurer : RPO, RTO et plan de reprise.
#
# Lancé en root par labo.sh (sudo ./labo.sh installer …) ; pendant la formation, par tp.sh,
# depuis l'ordinateur du formateur :
#   bash tp.sh installer tp14 [prénom…]       installe le TP, ou le met à jour sans toucher au travail de l'élève
#   bash tp.sh reinitialiser tp14 <prénom>    supprime le serveur d'essai et remet ~/tp14 à neuf (l'ancien est mis de côté)
#
# Il pose ~/tp14 (le serveur d'essai dans compose.yaml, le plan de reprise à remplir) et écrit
# ~/tp14/.env : le compte et le dossier des sauvegardes de la boutique du projet 2 (lus dans ses
# conteneurs), et un mot de passe tiré au hasard pour le serveur d'essai (chmod 600). Il pose aussi
# /usr/local/sbin/mboa-incident, l'exercice d'OPS-1405. La boutique n'est pas touchée par
# l'installation ; le sshd et le pare-feu de la VM non plus.
set -euo pipefail
export LC_ALL=C.UTF-8

ici=$(cd "$(dirname "$0")" && pwd)
fichiers="$ici/fichiers"
reinitialiser=0
[ "${1:-}" = --reinitialiser ] && reinitialiser=1

LIB=/usr/local/lib/labo-tp14
VAR=/var/lib/labo-tp14
TICKETS=/srv/mboamarket/tickets
IMAGE=postgres:18-alpine

erreur() {
	printf '   TP 14 : %s\n' "$*" >&2
	exit 1
}
[ "$(id -u)" -eq 0 ] || erreur "à lancer en root (tp.sh le fait pour toi)"

eleve=$(hostname -s)
maison=$(getent passwd "$eleve" | cut -d: -f6 || true)
if [ -z "$maison" ] || [ ! -d "$maison" ]; then
	erreur "le compte « $eleve » n'existe pas sur cette machine (preparer.sh est-il passé ?)"
fi
command -v docker > /dev/null || erreur "Docker n'est pas installé (il s'installe au TP 7)"
docker compose version > /dev/null 2>&1 || erreur "docker compose manque (le paquet docker-compose-plugin)"
command -v openssl > /dev/null || erreur "openssl manque (sudo apt install openssl)"

# La boutique du projet 2 : son compte PostgreSQL et son dossier de sauvegardes, lus dans ses conteneurs.
conteneur() {
	docker ps -aq --filter label=com.docker.compose.project=mboa-market \
		--filter "label=com.docker.compose.service=$1" | head -n 1
}
db=$(conteneur db)
sauvegarde=$(conteneur sauvegarde)
utilisateur=""
dossier=""
if [ -n "$db" ]; then
	utilisateur=$(docker inspect -f '{{range .Config.Env}}{{println .}}{{end}}' "$db" | sed -n 's/^POSTGRES_USER=//p' | head -n 1)
fi
if [ -n "$sauvegarde" ]; then
	dossier=$(docker inspect -f '{{range .Mounts}}{{if eq .Destination "/sauvegardes"}}{{.Source}}{{end}}{{end}}' "$sauvegarde")
fi
if [ -z "$dossier" ] && [ -f "$maison/mboa-market/.env" ]; then
	dossier=$(sed -n 's/^DOSSIER_SAUVEGARDES=//p' "$maison/mboa-market/.env" | tail -n 1)
fi
utilisateur=${utilisateur:-mboa}
dossier=${dossier:-/var/backups/mboa-market}
if [ -z "$db" ] || [ -z "$sauvegarde" ]; then
	echo "   TP 14 : la boutique du projet 2 ne tourne pas ici (cd ~/mboa-market && sudo docker compose up -d) : le TP en a besoin"
fi

if [ "$reinitialiser" = 1 ]; then
	quand=$(date +%Y%m%d-%H%M%S)
	# Le serveur d'essai et sa base seulement : les sauvegardes et les archives de la boutique restent.
	docker compose -p tp14 down --volumes --remove-orphans > /dev/null 2>&1 || true
	docker rm -f tp14-essai > /dev/null 2>&1 || true
	docker volume rm tp14_essai > /dev/null 2>&1 || true
	if [ -d "$maison/tp14" ]; then
		mv "$maison/tp14" "$maison/tp14.avant-$quand"
	fi
	rm -f /etc/cron.d/mboa-archiver /usr/local/sbin/mboa-archiver "$VAR/avant-incident" "$VAR/heure-incident" "$VAR/dernier-score"
	echo "   TP 14 remis à zéro : le serveur d'essai est supprimé, l'ancien ~/tp14 est mis de côté (les sauvegardes et les archives restent)"
fi

if [ ! -d "$maison/tp14" ]; then
	cp -R "$fichiers/depart" "$maison/tp14"
	chown -R "$eleve:$eleve" "$maison/tp14"
	find "$maison/tp14" -type d -exec chmod 755 {} +
	find "$maison/tp14" -type f -exec chmod 644 {} +
fi

# .env : écrit une seule fois, lisible par l'élève seul.
if [ ! -f "$maison/tp14/.env" ]; then
	umask 077
	{
		echo "# TP 14 : ce fichier ne va jamais dans Git, ni au projecteur."
		echo "UTILISATEUR=$utilisateur"
		echo "DOSSIER_SAUVEGARDES=$dossier"
		echo "MOT_DE_PASSE_ESSAI=$(openssl rand -hex 16)"
	} > "$maison/tp14/.env"
	umask 022
	chown "$eleve:$eleve" "$maison/tp14/.env"
	chmod 600 "$maison/tp14/.env"
fi

timeout 300 docker pull -q "$IMAGE" > /dev/null 2>&1 || echo "   TP 14 : $IMAGE pas téléchargée maintenant (elle le sera au premier docker compose up)"

install -d -m 755 "$LIB"
install -d -m 700 "$VAR"
[ -d "$TICKETS" ] || install -d -m 755 "$TICKETS"
install -m 644 "$fichiers/tp14.md" "$TICKETS/tp14.md"
premiere=0
[ -f "$VAR/installe" ] || premiere=1
install -m 755 "$fichiers/verifier" "$LIB/verifier"
install -m 755 "$fichiers/labo-verifier" /usr/local/sbin/labo-verifier
install -m 755 "$fichiers/mboa-incident" /usr/local/sbin/mboa-incident
printf '%s\n' "$eleve" > "$VAR/eleve"
if [ -d /etc/update-motd.d ]; then
	install -m 755 "$fichiers/99-labo-tp14" /etc/update-motd.d/99-labo-tp14
fi
touch "$VAR/installe"

if [ "$premiere" = 1 ]; then
	echo "   TP 14 installé : ~/tp14, les sauvegardes lues dans $dossier, 5 tickets dans $TICKETS/tp14.md (sudo labo-verifier tp14)"
elif [ "$reinitialiser" = 0 ]; then
	echo "   TP 14 mis à jour, le travail de l'élève est gardé"
fi
