#!/usr/bin/env bash
# Projet 5 · des certificats sans surprise : la PKI de la machine, ses pipelines Jenkins, et un rôle
# Ansible qui insère le certificat livré au lieu de le fabriquer.
#
# Lancé en root par labo.sh (sudo ./labo.sh installer …) ; pendant la formation, par tp.sh,
# depuis l'ordinateur du formateur :
#   bash tp.sh installer projet5 [prénom…]       installe le projet, ou le met à jour sans toucher au travail de l'élève
#   bash tp.sh reinitialiser projet5 <prénom>    remet ~/mboa-pki à neuf, et met /srv/pki de côté (rien n'est effacé)
#
# Il pose le point de départ dans ~/mboa-pki (les scripts de la PKI, ses profils, ses pipelines),
# les fichiers prêts à copier dans /srv/mboamarket/projet5/ (les tests et la CI de mboa-jenkins),
# les étapes dans /srv/mboamarket/tickets/projet5.md, et le vérificateur (« sudo labo-verifier projet5 »).
# Il n'installe pas la PKI (c'est l'élève : sudo ./installer, puis sudo pki-init), ne touche ni à
# Jenkins, ni à ~/mboa-jenkins, ni à GitHub.
set -euo pipefail
export LC_ALL=C.UTF-8 DEBIAN_FRONTEND=noninteractive

ici=$(cd "$(dirname "$0")" && pwd)
fichiers="$ici/fichiers"
reinitialiser=0
[ "${1:-}" = --reinitialiser ] && reinitialiser=1

LIB=/usr/local/lib/labo-projet5
VAR=/var/lib/labo-projet5
TICKETS=/srv/mboamarket/tickets
REFERENCE=/srv/mboamarket/projet5

erreur() {
	printf '   Projet 5 : %s\n' "$*" >&2
	exit 1
}
[ "$(id -u)" -eq 0 ] || erreur "à lancer en root (tp.sh le fait pour toi)"

# Le compte de l'élève sur sa VM porte le nom de la machine (preparer.sh).
eleve=$(hostname -s)
maison=$(getent passwd "$eleve" | cut -d: -f6 || true)
[ -n "$maison" ] && [ -d "$maison" ] || erreur "le compte « $eleve » n'existe pas sur cette machine (preparer.sh est-il passé ?)"
depot="$maison/mboa-pki"

# Ce qu'il faut pour la PKI et pour le vérificateur.
manquants=()
for paquet in git curl openssl util-linux sudo; do
	dpkg-query -W -f='${Status}' "$paquet" 2> /dev/null | grep -q "install ok installed" || manquants+=("$paquet")
done
if [ "${#manquants[@]}" -gt 0 ]; then
	echo "   Projet 5 : installation de ${manquants[*]}…"
	apt-get -o DPkg::Lock::Timeout=300 update -qq > /dev/null 2>&1 || true
	apt-get -o DPkg::Lock::Timeout=300 install -y -qq --no-install-recommends "${manquants[@]}" > /dev/null 2>&1 ||
		erreur "apt n'a pas pu installer ${manquants[*]} (sudo apt install ${manquants[*]})"
fi

if [ "$reinitialiser" = 1 ]; then
	quand=$(date +%Y%m%d-%H%M%S)
	if [ -d "$depot" ]; then
		mv "$depot" "$depot.avant-$quand"
	fi
	if [ -d /srv/pki ]; then
		mv /srv/pki "/srv/pki.avant-$quand"
	fi
	rm -f "$VAR/dernier-score"
	echo "   Projet 5 remis à zéro : ~/mboa-pki et /srv/pki mis de côté (.avant-$quand) ; Jenkins et ~/mboa-jenkins n'ont pas bougé"
fi

# Le point de départ : chaque fichier posé seulement s'il manque (le travail de l'élève est gardé).
source_depart="$fichiers/depart/mboa-pki"
while IFS= read -r -d '' dossier; do
	relatif=${dossier#"$source_depart"}
	install -d -m 755 -o "$eleve" -g "$eleve" "$depot$relatif"
done < <(find "$source_depart" -type d -print0)
while IFS= read -r -d '' fichier; do
	relatif=${fichier#"$source_depart"}
	[ -e "$depot$relatif" ] && continue
	mode=644
	case "$relatif" in
	/installer | /bin/*) mode=755 ;;
	esac
	install -m "$mode" -o "$eleve" -g "$eleve" "$fichier" "$depot$relatif"
done < <(find "$source_depart" -type f -print0)

# Les fichiers prêts à copier dans mboa-jenkins (lecture seule, remis à jour à chaque installation).
install -d -m 755 "$REFERENCE"
cp -r "$fichiers/reference/." "$REFERENCE/"
find "$REFERENCE" -type d -exec chmod 755 {} +
find "$REFERENCE" -type f -exec chmod 644 {} +

# Les étapes, avec les tickets des autres TP : /srv/mboamarket/tickets/.
[ -d "$TICKETS" ] || install -d -m 755 "$TICKETS"
install -m 644 "$fichiers/projet5.md" "$TICKETS/projet5.md"

install -d -m 755 "$LIB" "$VAR"
premiere=0
[ -f "$VAR/installe" ] || premiere=1
install -m 755 "$fichiers/verifier" "$LIB/verifier"
install -m 755 "$fichiers/labo-verifier" /usr/local/sbin/labo-verifier
printf '%s\n' "$eleve" > "$VAR/eleve"
if [ -d /etc/update-motd.d ]; then
	install -m 755 "$fichiers/99-labo-projet5" /etc/update-motd.d/99-labo-projet5
fi
touch "$VAR/installe"

# Ce qui doit déjà être là : le Jenkins et le dépôt du projet 4.
avis=""
[ -d "$maison/mboa-jenkins" ] || avis="$avis ~/mboa-jenkins manque (projet 4) ;"
dpkg-query -W -f='${Status}' jenkins 2> /dev/null | grep -q "install ok installed" || avis="$avis Jenkins n'est pas installé (projet 4) ;"

if [ "$premiere" = 1 ]; then
	echo "   Projet 5 installé : 9 étapes dans $TICKETS/projet5.md, le point de départ dans ~$eleve/mboa-pki (sudo labo-verifier projet5)"
elif [ "$reinitialiser" = 0 ]; then
	echo "   Projet 5 mis à jour, le travail de l'élève est gardé"
fi
if [ -n "$avis" ]; then
	echo "   Projet 5, attention :${avis% ;}"
fi
