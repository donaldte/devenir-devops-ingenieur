#!/usr/bin/env bash
# Projet 4 · mboa-jenkins : ton Jenkins en HTTPS, refait par toi, avec Ansible et GitHub Actions.
#
# Lancé en root par labo.sh (sudo ./labo.sh installer …) ; pendant la formation, par tp.sh,
# depuis l'ordinateur du formateur :
#   bash tp.sh installer projet4 [prénom…]       installe le projet, ou le met à jour sans toucher au travail de l'élève
#   bash tp.sh reinitialiser projet4 <prénom>    remet ~/mboa-jenkins à neuf (l'ancien est mis de côté)
#
# Il pose le point de départ dans ~/mboa-jenkins (la configuration, les inventaires, le test Molecule et
# les deux workflows), les étapes dans /srv/mboamarket/tickets/projet4.md, et le vérificateur
# (« sudo labo-verifier projet4 »). Il n'installe ni Java ni Jenkins, et ne touche pas à GitHub.
set -euo pipefail
export LC_ALL=C.UTF-8 DEBIAN_FRONTEND=noninteractive

ici=$(cd "$(dirname "$0")" && pwd)
fichiers="$ici/fichiers"
reinitialiser=0
[ "${1:-}" = --reinitialiser ] && reinitialiser=1

LIB=/usr/local/lib/labo-projet4
VAR=/var/lib/labo-projet4
TICKETS=/srv/mboamarket/tickets

erreur() {
	printf '   Projet 4 : %s\n' "$*" >&2
	exit 1
}
[ "$(id -u)" -eq 0 ] || erreur "à lancer en root (tp.sh le fait pour toi)"

# Le compte de l'élève sur sa VM porte le nom de la machine (preparer.sh).
eleve=$(hostname -s)
maison=$(getent passwd "$eleve" | cut -d: -f6 || true)
[ -n "$maison" ] && [ -d "$maison" ] || erreur "le compte « $eleve » n'existe pas sur cette machine (preparer.sh est-il passé ?)"
depot="$maison/mboa-jenkins"

# Ce qu'il faut pour Ansible (un environnement Python) et pour le vérificateur.
manquants=()
for paquet in git curl openssl python3-venv; do
	dpkg-query -W -f='${Status}' "$paquet" 2> /dev/null | grep -q "install ok installed" || manquants+=("$paquet")
done
if [ "${#manquants[@]}" -gt 0 ]; then
	echo "   Projet 4 : installation de ${manquants[*]}…"
	apt-get -o DPkg::Lock::Timeout=300 update -qq > /dev/null 2>&1 || true
	apt-get -o DPkg::Lock::Timeout=300 install -y -qq --no-install-recommends "${manquants[@]}" > /dev/null 2>&1 ||
		erreur "apt n'a pas pu installer ${manquants[*]} (sudo apt install ${manquants[*]})"
fi

if [ "$reinitialiser" = 1 ]; then
	if [ -d "$depot" ]; then
		mv "$depot" "$depot.avant-$(date +%Y%m%d-%H%M%S)"
	fi
	rm -f "$VAR/dernier-score"
	echo "   Projet 4 remis à zéro : ~/mboa-jenkins mis de côté (Jenkins, lui, reste installé)"
fi

# L'adresse de la machine, pour l'inventaire (celle par où elle sort sur Internet).
ip=$(ip -4 route get 1.1.1.1 2> /dev/null | awk '{ for (i = 1; i < NF; i++) if ($i == "src") print $(i + 1) }' | head -n 1)
[ -n "$ip" ] || ip=IP_DE_TA_MACHINE

# Le point de départ : chaque fichier posé seulement s'il manque (le travail de l'élève est gardé).
source_depart="$fichiers/depart/mboa-jenkins"
while IFS= read -r -d '' dossier; do
	relatif=${dossier#"$source_depart"}
	install -d -m 755 -o "$eleve" -g "$eleve" "$depot$relatif"
done < <(find "$source_depart" -type d -print0)
while IFS= read -r -d '' fichier; do
	relatif=${fichier#"$source_depart"}
	[ -e "$depot$relatif" ] && continue
	install -m 644 -o "$eleve" -g "$eleve" "$fichier" "$depot$relatif"
	case "$relatif" in
	*/hosts.ini) sed -i "s/NOM_DE_TA_MACHINE/$eleve/g; s/IP_DE_TA_MACHINE/$ip/g" "$depot$relatif" ;;
	esac
done < <(find "$source_depart" -type f -print0)

# Les étapes, avec les tickets des autres TP : /srv/mboamarket/tickets/.
[ -d "$TICKETS" ] || install -d -m 755 "$TICKETS"
install -m 644 "$fichiers/projet4.md" "$TICKETS/projet4.md"

install -d -m 755 "$LIB" "$VAR"
premiere=0
[ -f "$VAR/installe" ] || premiere=1
install -m 755 "$fichiers/verifier" "$LIB/verifier"
install -m 755 "$fichiers/labo-verifier" /usr/local/sbin/labo-verifier
printf '%s\n' "$eleve" > "$VAR/eleve"
if [ -d /etc/update-motd.d ]; then
	install -m 755 "$fichiers/99-labo-projet4" /etc/update-motd.d/99-labo-projet4
fi
touch "$VAR/installe"

if [ "$premiere" = 1 ]; then
	echo "   Projet 4 installé : 7 étapes dans $TICKETS/projet4.md, le point de départ dans ~$eleve/mboa-jenkins (sudo labo-verifier projet4)"
elif [ "$reinitialiser" = 0 ]; then
	echo "   Projet 4 mis à jour, le travail de l'élève est gardé"
fi
