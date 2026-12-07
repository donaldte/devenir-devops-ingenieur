#!/usr/bin/env bash
# TP 7 · Mboa Market en conteneurs.
#
# Lancé en root par labo.sh (sudo ./labo.sh installer …) ; pendant la formation, par tp.sh,
# depuis l'ordinateur du formateur :
#   bash tp.sh installer tp07 [prénom…]       installe le TP, ou le met à jour sans toucher au travail de l'élève
#   bash tp.sh reinitialiser tp07 <prénom>    remet ~/tp07 à neuf (l'ancien est mis de côté) ; supprime son conteneur, son volume, ses images
#
# Il pose les tickets dans /srv/mboamarket/tickets/tp07.md (à côté de ceux du TP 1), y range aussi
# les tickets des TP 4, 5 et du projet 1, prépare ~/tp07/api (l'API à mettre en image) et le
# vérificateur (« sudo labo-verifier tp07 »), par le relais de /usr/local/sbin.
# Il n'installe PAS Docker : c'est le ticket ① de l'élève (OPS-701).
set -euo pipefail
export LC_ALL=C.UTF-8 DEBIAN_FRONTEND=noninteractive

ici=$(cd "$(dirname "$0")" && pwd)
fichiers="$ici/fichiers"
reinitialiser=0
[ "${1:-}" = --reinitialiser ] && reinitialiser=1

LIB=/usr/local/lib/labo-tp07
VAR=/var/lib/labo-tp07
TICKETS=/srv/mboamarket/tickets

erreur() {
	printf '   TP 7 : %s\n' "$*" >&2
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
if [ "${#manquants[@]}" -gt 0 ]; then
	echo "   TP 7 : installation de ${manquants[*]}…"
	apt-get -o DPkg::Lock::Timeout=300 update -qq > /dev/null 2>&1 || true
	apt-get -o DPkg::Lock::Timeout=300 install -y -qq --no-install-recommends "${manquants[@]}" > /dev/null 2>&1 ||
		erreur "apt n'a pas pu installer ${manquants[*]} (sudo apt install ${manquants[*]})"
fi

if [ "$reinitialiser" = 1 ]; then
	if [ -d "$maison/tp07" ]; then
		mv "$maison/tp07" "$maison/tp07.avant-$(date +%Y%m%d-%H%M%S)"
	fi
	# Ce que le TP a créé dans Docker : le conteneur, son volume, les deux images.
	# Docker et /etc/docker/daemon.json restent : le TP 8 et le projet 2 en ont besoin.
	if command -v docker > /dev/null && timeout 20 docker info > /dev/null 2>&1; then
		docker rm -f mboa-api > /dev/null 2>&1 || true
		docker volume rm mboa-donnees > /dev/null 2>&1 || true
		docker image rm mboa-api:1.0 mboa-api:naif > /dev/null 2>&1 || true
	fi
	rm -f "$VAR/dernier-score"
	echo "   TP 7 remis à zéro : l'ancien ~/tp07 est mis de côté ; le conteneur mboa-api, son volume et ses images sont supprimés (Docker reste)"
fi

# Le dossier de l'élève : les fichiers de départ, posés seulement s'ils manquent (son travail est gardé).
install -d -m 755 -o "$eleve" -g "$eleve" "$maison/tp07" "$maison/tp07/api"
poser_eleve() { # poser_eleve SOURCE DESTINATION MODE
	[ -e "$2" ] || install -m "$3" -o "$eleve" -g "$eleve" "$1" "$2"
}
poser_eleve "$fichiers/eleve/api/app.py" "$maison/tp07/api/app.py" 644
poser_eleve "$fichiers/eleve/api/requirements.txt" "$maison/tp07/api/requirements.txt" 644
poser_eleve "$fichiers/eleve/api/Dockerfile.naif" "$maison/tp07/api/Dockerfile.naif" 644

# Les tickets, tous au même endroit : /srv/mboamarket/tickets/.
# Le dossier du TP 1 existe déjà : on ne touche pas à ses droits, on le crée seulement s'il manque.
[ -d "$TICKETS" ] || install -d -m 755 "$TICKETS"
install -m 644 "$fichiers/tp07.md" "$TICKETS/tp07.md"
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
	install -m 755 "$fichiers/99-labo-tp07" /etc/update-motd.d/99-labo-tp07
fi
touch "$VAR/installe"

if [ "$premiere" = 1 ]; then
	echo "   TP 7 installé : 6 tickets dans $TICKETS/tp07.md, l'API dans ~$eleve/tp07/api (sudo labo-verifier tp07)"
elif [ "$reinitialiser" = 0 ]; then
	echo "   TP 7 mis à jour, le travail de l'élève est gardé"
fi
