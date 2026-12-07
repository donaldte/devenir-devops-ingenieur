#!/usr/bin/env bash
# ranger.sh : range les fichiers d'un dossier selon leur extension, sans jamais rien écraser.
# Utilisation : ranger.sh DOSSIER
set -euo pipefail

usage() {
	echo "Utilisation : ${0##*/} DOSSIER" >&2
	exit 2
}

# rangement FICHIER : le sous-dossier où il doit aller.
rangement() {
	local nom=${1##*/} extension=""
	[[ $nom == *.* ]] && extension=${nom##*.}
	case ${extension,,} in
	jpg | jpeg | png | gif) echo images ;;
	pdf | txt | csv | odt | docx) echo documents ;;
	*) echo autres ;;
	esac
}

(($# == 1)) || usage
dossier=${1%/}
if [[ ! -d $dossier ]]; then
	echo "${0##*/} : « $dossier » n'est pas un dossier" >&2
	exit 2
fi

ranges=0
for fichier in "$dossier"/*; do # * ne donne pas les fichiers cachés
	[[ -f $fichier ]] || continue # les sous-dossiers ne bougent pas
	sous=$(rangement "$fichier")
	cible="$dossier/$sous/${fichier##*/}"
	if [[ -e $cible ]]; then
		echo "${0##*/} : $sous/${fichier##*/} existe déjà, ${fichier##*/} reste où il est" >&2
		continue
	fi
	mkdir -p -- "$dossier/$sous"
	mv -n -- "$fichier" "$cible"
	ranges=$((ranges + 1))
	echo "${fichier##*/} → $sous/"
done
((ranges > 0)) || echo "Rien à ranger."
