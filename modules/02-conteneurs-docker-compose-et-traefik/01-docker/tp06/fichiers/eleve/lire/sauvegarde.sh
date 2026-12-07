#!/usr/bin/env bash
#
# sauvegarde.sh : sauvegarde un dossier de Mboa Market dans une archive datée,
# vérifie que l'archive se relit, puis ne garde que les plus récentes.
#
# Utilisation : sauvegarde.sh [-n] [-g NOMBRE] SOURCE DESTINATION
#   -n          essai : montre ce qui serait fait, sans rien changer
#   -g NOMBRE   le nombre d'archives à garder (par défaut 7, ou la variable GARDER)
#   -h          cette aide
#
# Codes de sortie : 0 tout va bien, 1 erreur imprévue, 2 mauvaise utilisation,
#                   3 SOURCE introuvable, 4 une autre sauvegarde tourne déjà.
#
# En production, chaque nuit à 2 h (crontab -e) :
#   0 2 * * * /opt/mboa/sauvegarde.sh /srv/mboamarket/data /var/backups/mboa
set -Eeuo pipefail

readonly PROGRAMME=${0##*/}
readonly JOURNAL=${JOURNAL:-$HOME/sauvegarde.log}
GARDER=${GARDER:-7}
ESSAI=0
TEMPORAIRE=""

journal() {
	printf '%s %s\n' "$(date '+%F %T')" "$*" | tee -a "$JOURNAL"
}

erreur() {
	local code=$1
	shift
	printf '%s : %s\n' "$PROGRAMME" "$*" >&2
	exit "$code"
}

usage() {
	sed -n '6,9p' "$0" | cut -c3-
}

nettoyer() {
	if [[ -n $TEMPORAIRE && -d $TEMPORAIRE ]]; then
		rm -rf -- "$TEMPORAIRE"
	fi
}
trap nettoyer EXIT
trap 'erreur 1 "échec ligne $LINENO : $BASH_COMMAND"' ERR

# faire COMMANDE… : lance la commande, ou la montre seulement en essai (-n).
faire() {
	if ((ESSAI)); then
		journal "[essai] $*"
	else
		"$@"
	fi
}

# --- 1. Les options, puis les arguments ---
while getopts ':ng:h' option; do
	case $option in
	n) ESSAI=1 ;;
	g) GARDER=$OPTARG ;;
	h)
		usage
		exit 0
		;;
	:) erreur 2 "l'option -$OPTARG attend une valeur" ;;
	*) erreur 2 "option inconnue : -$OPTARG (voir -h)" ;;
	esac
done
shift $((OPTIND - 1))

(($# == 2)) || erreur 2 "il faut SOURCE et DESTINATION (voir -h)"
SOURCE=${1%/}
DESTINATION=${2%/}
[[ $GARDER =~ ^[0-9]+$ ]] || erreur 2 "-g attend un nombre, pas « $GARDER »"
[[ -d $SOURCE ]] || erreur 3 "le dossier $SOURCE n'existe pas"

# --- 2. Une seule sauvegarde à la fois ---
mkdir -p -- "$DESTINATION"
exec 9> "$DESTINATION/.verrou"
flock -n 9 || erreur 4 "une sauvegarde tourne déjà dans $DESTINATION"

# --- 3. L'archive : fabriquée à côté, relue, puis rangée ---
nom="$(basename -- "$SOURCE")-$(date +%Y%m%d-%H%M%S).tar.gz"
TEMPORAIRE=$(mktemp -d)
journal "début : $SOURCE → $DESTINATION/$nom"
faire tar -czf "$TEMPORAIRE/$nom" -C "$(dirname -- "$SOURCE")" "$(basename -- "$SOURCE")"
if ((!ESSAI)); then
	tar -tzf "$TEMPORAIRE/$nom" > /dev/null
	mv -- "$TEMPORAIRE/$nom" "$DESTINATION/"
	taille=$(du -h -- "$DESTINATION/$nom" | cut -f1)
	journal "archive vérifiée : $nom ($taille)"
fi

# --- 4. On ne garde que les GARDER plus récentes ---
mapfile -t anciennes < <(
	find "$DESTINATION" -maxdepth 1 -name '*.tar.gz' -printf '%T@ %p\n' |
		sort -rn | tail -n +$((GARDER + 1)) | cut -d' ' -f2-
)
for ancienne in "${anciennes[@]}"; do
	faire rm -f -- "$ancienne"
	journal "supprimée : ${ancienne##*/}"
done

journal "fin : ${#anciennes[@]} ancienne(s) supprimée(s)"
