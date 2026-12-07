#!/usr/bin/env bash
# TP 8 · La boutique Mboa Market : réseaux, volumes, Compose.
#
# Lancé en root par labo.sh (sudo ./labo.sh installer …) ; pendant la formation, par tp.sh,
# depuis l'ordinateur du formateur :
#   bash tp.sh installer tp08 [prénom…]       installe le TP, ou le met à jour sans toucher au travail de l'élève
#   bash tp.sh reinitialiser tp08 <prénom>    remet ~/tp08 à neuf (l'ancien est mis de côté) ; supprime ses conteneurs, réseaux, volumes
#
# Il pose les tickets dans /srv/mboamarket/tickets/tp08.md (à côté de ceux du TP 1), prépare
# ~/tp08 (la boutique : l'API version 2, la base, nginx, le modèle compose.yaml) et le vérificateur
# (« sudo labo-verifier tp08 »), par le relais de /usr/local/sbin.
# Il n'installe PAS Docker (c'est OPS-701 du TP 7), et ne touche à aucun conteneur, réseau ou volume.
set -euo pipefail
export LC_ALL=C.UTF-8 DEBIAN_FRONTEND=noninteractive

ici=$(cd "$(dirname "$0")" && pwd)
fichiers="$ici/fichiers"
reinitialiser=0
[ "${1:-}" = --reinitialiser ] && reinitialiser=1

LIB=/usr/local/lib/labo-tp08
VAR=/var/lib/labo-tp08
TICKETS=/srv/mboamarket/tickets

erreur() {
	printf '   TP 8 : %s\n' "$*" >&2
	exit 1
}
[ "$(id -u)" -eq 0 ] || erreur "à lancer en root (tp.sh le fait pour toi)"

# Le compte de l'élève sur sa VM porte le nom de la machine (preparer.sh).
eleve=$(hostname -s)
maison=$(getent passwd "$eleve" | cut -d: -f6 || true)
[ -n "$maison" ] && [ -d "$maison" ] || erreur "le compte « $eleve » n'existe pas sur cette machine (preparer.sh est-il passé ?)"

manquants=()
command -v python3 > /dev/null || manquants+=(python3)
command -v curl > /dev/null || manquants+=(curl)
command -v openssl > /dev/null || manquants+=(openssl)
if [ "${#manquants[@]}" -gt 0 ]; then
	echo "   TP 8 : installation de ${manquants[*]}…"
	apt-get -o DPkg::Lock::Timeout=300 update -qq > /dev/null 2>&1 || true
	apt-get -o DPkg::Lock::Timeout=300 install -y -qq --no-install-recommends "${manquants[@]}" > /dev/null 2>&1 ||
		erreur "apt n'a pas pu installer ${manquants[*]} (sudo apt install ${manquants[*]})"
fi

if [ "$reinitialiser" = 1 ]; then
	if [ -d "$maison/tp08" ]; then
		mv "$maison/tp08" "$maison/tp08.avant-$(date +%Y%m%d-%H%M%S)"
	fi
	# Ce que le TP a créé dans Docker : la boutique de Compose (conteneurs, réseaux, volumes), puis
	# ce qui a été fait à la main (conteneurs, réseaux, le volume pgdata) et l'image de l'API.
	if command -v docker > /dev/null && timeout 20 docker info > /dev/null 2>&1; then
		(cd / && docker compose -p boutique down -v --remove-orphans > /dev/null 2>&1) || true
		docker rm -f un deux trois quatre cinq db api > /dev/null 2>&1 || true
		for reseau in labo labo-isole boutique; do
			docker network rm "$reseau" > /dev/null 2>&1 || true
		done
		docker volume rm pgdata > /dev/null 2>&1 || true
		docker image rm mboa-api:2.0 > /dev/null 2>&1 || true
	fi
	rm -f "$VAR/dernier-score"
	rm -rf "$VAR/acquis"
	echo "   TP 8 remis à zéro : l'ancien ~/tp08 est mis de côté ; ses conteneurs, réseaux, volumes et l'image mboa-api:2.0 sont supprimés"
fi

# Le dossier de l'élève : les fichiers de départ, posés seulement s'ils manquent (son travail est gardé).
install -d -m 755 -o "$eleve" -g "$eleve" "$maison/tp08" "$maison/tp08/boutique" \
	"$maison/tp08/boutique/api" "$maison/tp08/boutique/db" "$maison/tp08/boutique/web"
# Les sauvegardes, c'est toutes les données : personne d'autre que l'élève n'y entre.
install -d -m 700 -o "$eleve" -g "$eleve" "$maison/tp08/sauvegardes"
poser_eleve() { # poser_eleve CHEMIN MODE : de fichiers/eleve/CHEMIN vers ~/tp08/CHEMIN
	[ -e "$maison/tp08/$1" ] || install -m "$2" -o "$eleve" -g "$eleve" "$fichiers/eleve/$1" "$maison/tp08/$1"
}
poser_eleve reponses.txt 644
poser_eleve boutique/compose.yaml 644
poser_eleve boutique/db.env.exemple 644
poser_eleve boutique/.gitignore 644
poser_eleve boutique/api/app.py 644
poser_eleve boutique/api/requirements.txt 644
poser_eleve boutique/api/Dockerfile 644
poser_eleve boutique/api/.dockerignore 644
poser_eleve boutique/db/init.sql 644
poser_eleve boutique/web/default.conf 644

# Les tickets, tous au même endroit : /srv/mboamarket/tickets/.
# Le dossier du TP 1 existe déjà : on ne touche pas à ses droits, on le crée seulement s'il manque.
[ -d "$TICKETS" ] || install -d -m 755 "$TICKETS"
install -m 644 "$fichiers/tp08.md" "$TICKETS/tp08.md"
ranger_ticket() { # ranger_ticket SOURCE NOM : un lien, si le ticket existe et que la place est libre
	if [ -f "$1" ] && { [ ! -e "$TICKETS/$2" ] || [ -L "$TICKETS/$2" ]; }; then
		ln -sfn "$1" "$TICKETS/$2"
	fi
}
ranger_ticket /opt/mboa/TICKETS-TP4 tp04.md
ranger_ticket /opt/mboa/TICKETS-TP5 tp05.md
ranger_ticket /opt/mboa/TICKETS-PROJET1 projet1.md

install -d -m 755 "$LIB" "$VAR"
premiere=0
[ -f "$VAR/installe" ] || premiere=1
install -m 755 "$fichiers/verifier" "$LIB/verifier"
install -m 755 "$fichiers/labo-verifier" /usr/local/sbin/labo-verifier
printf '%s\n' "$eleve" > "$VAR/eleve"
if [ -d /etc/update-motd.d ]; then
	install -m 755 "$fichiers/99-labo-tp08" /etc/update-motd.d/99-labo-tp08
fi
touch "$VAR/installe"

if [ "$premiere" = 1 ]; then
	echo "   TP 8 installé : 6 tickets dans $TICKETS/tp08.md, la boutique dans ~$eleve/tp08/boutique (sudo labo-verifier tp08)"
elif [ "$reinitialiser" = 0 ]; then
	echo "   TP 8 mis à jour, le travail de l'élève est gardé"
fi
if ! command -v docker > /dev/null; then
	echo "   TP 8 : Docker n'est pas encore installé sur cette machine (OPS-701 du TP 7, à faire en premier)"
fi
