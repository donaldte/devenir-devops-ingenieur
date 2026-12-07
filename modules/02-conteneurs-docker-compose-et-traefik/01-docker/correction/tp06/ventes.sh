#!/usr/bin/env bash
# ventes.sh : le chiffre d'affaires de chaque ville, du plus grand au plus petit, puis le total.
# Utilisation : ventes.sh FICHIER.csv   (colonnes : date,ville,produit,quantite,prix_unitaire)
set -euo pipefail

usage() {
	echo "Utilisation : ${0##*/} FICHIER.csv" >&2
	exit 2
}

erreur() {
	echo "${0##*/} : $*" >&2
	exit 2
}

(($# == 1)) || usage
fichier=$1
[[ -f $fichier && -r $fichier ]] || erreur "impossible de lire « $fichier »"

declare -A total=()
somme=0
# || [[ -n $ville ]] : la dernière ligne, même sans retour à la ligne.
while IFS=, read -r _date ville _produit quantite prix || [[ -n ${ville:-} ]]; do
	montant=$((quantite * prix))
	total[$ville]=$((${total[$ville]:-0} + montant))
	somme=$((somme + montant))
done < <(tail -n +2 -- "$fichier")

for ville in "${!total[@]}"; do
	printf '%s %d\n' "$ville" "${total[$ville]}"
done | sort -k2,2nr
echo "TOTAL $somme"
