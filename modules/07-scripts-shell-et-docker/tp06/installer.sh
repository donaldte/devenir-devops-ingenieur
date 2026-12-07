#!/usr/bin/env bash
# TP 6 · Rattrapage shell : les scripts de Mboa Market.
#
# Lancé en root par labo.sh (sudo ./labo.sh installer …) ; pendant la formation, par tp.sh,
# depuis l'ordinateur du formateur :
#   bash tp.sh installer tp06 [prénom…]       installe le TP, ou le met à jour sans toucher au travail de l'élève
#   bash tp.sh reinitialiser tp06 <prénom>    remet ~/tp06 à neuf (l'ancien est mis de côté, pas effacé)
#
# Il pose les tickets dans /srv/mboamarket/tickets/tp06.md (à côté de ceux du TP 1), y range aussi
# les tickets des TP 4, 5 et du projet 1, prépare ~/tp06 pour l'élève, installe ShellCheck, et le
# vérificateur (« sudo labo-verifier tp06 »), par le relais de /usr/local/sbin.
set -euo pipefail
export LC_ALL=C.UTF-8 DEBIAN_FRONTEND=noninteractive

ici=$(cd "$(dirname "$0")" && pwd)
fichiers="$ici/fichiers"
reinitialiser=0
[ "${1:-}" = --reinitialiser ] && reinitialiser=1

LIB=/usr/local/lib/labo-tp06
VAR=/var/lib/labo-tp06
TICKETS=/srv/mboamarket/tickets

erreur() {
	printf '   TP 6 : %s\n' "$*" >&2
	exit 1
}
[ "$(id -u)" -eq 0 ] || erreur "à lancer en root (tp.sh le fait pour toi)"

# Le compte de l'élève sur sa VM porte le nom de la machine (preparer.sh).
eleve=$(hostname -s)
maison=$(getent passwd "$eleve" | cut -d: -f6 || true)
[ -n "$maison" ] && [ -d "$maison" ] || erreur "le compte « $eleve » n'existe pas sur cette machine (preparer.sh est-il passé ?)"

manquants=()
command -v shellcheck > /dev/null || manquants+=(shellcheck)
command -v python3 > /dev/null || manquants+=(python3)
command -v flock > /dev/null || manquants+=(util-linux)
if [ "${#manquants[@]}" -gt 0 ]; then
	echo "   TP 6 : installation de ${manquants[*]}…"
	apt-get -o DPkg::Lock::Timeout=300 update -qq > /dev/null 2>&1 || true
	apt-get -o DPkg::Lock::Timeout=300 install -y -qq --no-install-recommends "${manquants[@]}" > /dev/null 2>&1 ||
		erreur "apt n'a pas pu installer ${manquants[*]} (sudo apt install ${manquants[*]})"
fi

if [ "$reinitialiser" = 1 ] && [ -d "$maison/tp06" ]; then
	mv "$maison/tp06" "$maison/tp06.avant-$(date +%Y%m%d-%H%M%S)"
	rm -f "$VAR/dernier-score"
	echo "   TP 6 remis à zéro : l'ancien ~/tp06 est mis de côté"
fi

# Le dossier de l'élève : les fichiers de départ, posés seulement s'ils manquent (son travail est gardé).
install -d -m 755 -o "$eleve" -g "$eleve" "$maison/tp06" "$maison/tp06/lire" "$maison/tp06/donnees"
poser_eleve() { # poser_eleve SOURCE DESTINATION MODE
	[ -e "$2" ] || install -m "$3" -o "$eleve" -g "$eleve" "$1" "$2"
}
poser_eleve "$fichiers/eleve/lire/sauvegarde.sh" "$maison/tp06/lire/sauvegarde.sh" 755
poser_eleve "$fichiers/eleve/donnees/ventes.csv" "$maison/tp06/donnees/ventes.csv" 644
poser_eleve "$fichiers/eleve/donnees/acces.log" "$maison/tp06/donnees/acces.log" 644
poser_eleve "$fichiers/eleve/reponses.txt" "$maison/tp06/reponses.txt" 644

# Les tickets, tous au même endroit : /srv/mboamarket/tickets/.
# Le dossier du TP 1 existe déjà : on ne touche pas à ses droits, on le crée seulement s'il manque.
[ -d "$TICKETS" ] || install -d -m 755 "$TICKETS"
install -m 644 "$fichiers/tp06.md" "$TICKETS/tp06.md"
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
	install -m 755 "$fichiers/99-labo-tp06" /etc/update-motd.d/99-labo-tp06
fi
touch "$VAR/installe"

if [ "$premiere" = 1 ]; then
	echo "   TP 6 installé : 6 tickets dans $TICKETS/tp06.md, le travail dans ~$eleve/tp06 (sudo labo-verifier tp06)"
elif [ "$reinitialiser" = 0 ]; then
	echo "   TP 6 mis à jour, le travail de l'élève est gardé"
fi
