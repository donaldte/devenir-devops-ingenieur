#!/usr/bin/env bash
# TP 13 · PostgreSQL en production : rôles, connexions, performances et réplication.
#
# Lancé en root par labo.sh (sudo ./labo.sh installer …) ; pendant la formation, par tp.sh,
# depuis l'ordinateur du formateur :
#   bash tp.sh installer tp13 [prénom…]       installe le TP, ou le met à jour sans toucher au travail de l'élève
#   bash tp.sh reinitialiser tp13 <prénom>    supprime la base d'entraînement et remet ~/tp13 à neuf (l'ancien est mis de côté)
#
# Il pose ~/tp13 (compose.yaml, les scripts d'initialisation et de pgbench, ./pg), écrit ~/tp13/.env avec
# deux mots de passe tirés au hasard (chmod 600), et télécharge à l'avance l'image postgres:18-alpine
# (celle de la boutique du projet 2). Les conteneurs n'ouvrent aucun port sur la machine. La boutique
# du projet 2, le sshd et le pare-feu de la VM ne sont pas touchés.
set -euo pipefail
export LC_ALL=C.UTF-8

ici=$(cd "$(dirname "$0")" && pwd)
fichiers="$ici/fichiers"
reinitialiser=0
[ "${1:-}" = --reinitialiser ] && reinitialiser=1

LIB=/usr/local/lib/labo-tp13
VAR=/var/lib/labo-tp13
TICKETS=/srv/mboamarket/tickets
IMAGE=postgres:18-alpine

erreur() {
	printf '   TP 13 : %s\n' "$*" >&2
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

if [ "$reinitialiser" = 1 ]; then
	quand=$(date +%Y%m%d-%H%M%S)
	# Les conteneurs et les volumes du TP seulement (le projet compose « tp13 ») : la base revient à son départ.
	docker compose -p tp13 down --volumes --remove-orphans > /dev/null 2>&1 || true
	docker rm -f tp13-primaire tp13-replique tp13-client > /dev/null 2>&1 || true
	docker volume rm tp13_primaire tp13_replique > /dev/null 2>&1 || true
	if [ -d "$maison/tp13" ]; then
		mv "$maison/tp13" "$maison/tp13.avant-$quand"
	fi
	rm -f "$VAR/dernier-score"
	echo "   TP 13 remis à zéro : la base d'entraînement est supprimée, l'ancien ~/tp13 est mis de côté"
fi

if [ ! -d "$maison/tp13" ]; then
	cp -R "$fichiers/depart" "$maison/tp13"
	chown -R "$eleve:$eleve" "$maison/tp13"
	find "$maison/tp13" -type d -exec chmod 755 {} +
	find "$maison/tp13" -type f -exec chmod 644 {} +
	chmod 755 "$maison/tp13/pg" "$maison/tp13/initdb/02-replication.sh"
fi

# Les mots de passe du TP : tirés au hasard, une seule fois, lisibles par l'élève seul.
if [ ! -f "$maison/tp13/.env" ]; then
	umask 077
	{
		echo "# Les secrets du TP 13 : ce fichier ne va jamais dans Git, ni au projecteur."
		echo "POSTGRES_PASSWORD=$(openssl rand -hex 16)"
		echo "MOT_DE_PASSE_REPLICATION=$(openssl rand -hex 16)"
	} > "$maison/tp13/.env"
	umask 022
	chown "$eleve:$eleve" "$maison/tp13/.env"
	chmod 600 "$maison/tp13/.env"
fi

# L'image, à l'avance : en cours, docker compose up démarre tout de suite.
timeout 300 docker pull -q "$IMAGE" > /dev/null 2>&1 || echo "   TP 13 : $IMAGE pas téléchargée maintenant (elle le sera au premier docker compose up)"

install -d -m 755 "$LIB" "$VAR"
[ -d "$TICKETS" ] || install -d -m 755 "$TICKETS"
install -m 644 "$fichiers/tp13.md" "$TICKETS/tp13.md"
premiere=0
[ -f "$VAR/installe" ] || premiere=1
install -m 755 "$fichiers/verifier" "$LIB/verifier"
install -m 755 "$fichiers/labo-verifier" /usr/local/sbin/labo-verifier
printf '%s\n' "$eleve" > "$VAR/eleve"
if [ -d /etc/update-motd.d ]; then
	install -m 755 "$fichiers/99-labo-tp13" /etc/update-motd.d/99-labo-tp13
fi
touch "$VAR/installe"

if [ "$premiere" = 1 ]; then
	echo "   TP 13 installé : ~/tp13, l'image $IMAGE, 5 tickets dans $TICKETS/tp13.md (sudo labo-verifier tp13)"
elif [ "$reinitialiser" = 0 ]; then
	echo "   TP 13 mis à jour, le travail de l'élève est gardé"
fi
