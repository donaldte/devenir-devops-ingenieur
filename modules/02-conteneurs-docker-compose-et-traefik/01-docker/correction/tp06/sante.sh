#!/usr/bin/env bash
#
# sante.sh : le bilan de santé de la VM (disque, services, mémoire).
#
# Utilisation : sante.sh [-s SEUIL] [-o FICHIER] [-h]
#   -s SEUIL     alerte si le disque / est rempli à SEUIL % ou plus (1 à 100, par défaut 80)
#   -o FICHIER   écrit aussi le bilan dans FICHIER
#   -h           cette aide
# Variables : SERVICES (par défaut « ssh nginx »), MEMOIRE en Mo (par défaut 100).
# Codes de sortie : 0 tout va bien, 1 au moins une alerte, 2 mauvaise utilisation.
set -euo pipefail

readonly PROGRAMME=${0##*/}
SEUIL=80
SORTIE=""
SERVICES=${SERVICES:-ssh nginx}
MEMOIRE=${MEMOIRE:-100}

usage() {
	sed -n '5,9p' "$0" | cut -c3-
}

erreur() {
	echo "$PROGRAMME : $*" >&2
	exit 2
}

# resultat ETAT MESSAGE… : une ligne du bilan.
resultat() {
	local etat=$1
	shift
	printf '%-6s %s\n' "$etat" "$*"
}

verifier_disque() {
	local rempli
	rempli=$(df --output=pcent / | tail -n1 | tr -dc '0-9')
	if ((rempli < SEUIL)); then
		resultat OK "disque / rempli à $rempli % (seuil : $SEUIL %)"
	else
		resultat ALERTE "disque / rempli à $rempli % (seuil : $SEUIL %)"
	fi
}

verifier_services() {
	local service
	for service in $SERVICES; do
		if systemctl is-active --quiet "$service"; then
			resultat OK "service $service actif"
		else
			resultat ALERTE "service $service inactif"
		fi
	done
}

verifier_memoire() {
	local disponible
	disponible=$(awk '/^MemAvailable:/ { print int($2 / 1024) }' /proc/meminfo)
	if ((disponible >= MEMOIRE)); then
		resultat OK "mémoire disponible : $disponible Mo (minimum : $MEMOIRE Mo)"
	else
		resultat ALERTE "mémoire disponible : $disponible Mo (minimum : $MEMOIRE Mo)"
	fi
}

bilan() {
	verifier_disque
	verifier_services
	verifier_memoire
}

# --- Le programme ---
while getopts ':s:o:h' option; do
	case $option in
	s) SEUIL=$OPTARG ;;
	o) SORTIE=$OPTARG ;;
	h)
		usage
		exit 0
		;;
	:) erreur "l'option -$OPTARG attend une valeur" ;;
	*) erreur "option inconnue : -$OPTARG (voir -h)" ;;
	esac
done
shift $((OPTIND - 1))
if ! [[ $SEUIL =~ ^[0-9]+$ ]] || ((SEUIL < 1 || SEUIL > 100)); then
	erreur "SEUIL doit être un entier de 1 à 100, pas « $SEUIL »"
fi
[[ $MEMOIRE =~ ^[0-9]+$ ]] || erreur "MEMOIRE doit être un nombre de Mo, pas « $MEMOIRE »"

rapport=$(bilan)
printf '%s\n' "$rapport"
if [[ -n $SORTIE ]]; then
	printf '%s\n' "$rapport" > "$SORTIE"
fi
if grep -q '^ALERTE' <<< "$rapport"; then
	exit 1
fi
