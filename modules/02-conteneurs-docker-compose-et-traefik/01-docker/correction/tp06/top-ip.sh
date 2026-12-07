#!/usr/bin/env bash
# top-ip.sh : les adresses IP qui ont fait le plus de requêtes dans un journal d'accès nginx.
# Utilisation : top-ip.sh [-n NOMBRE] FICHIER   (NOMBRE : 5 par défaut)
set -euo pipefail

usage() {
	echo "Utilisation : ${0##*/} [-n NOMBRE] FICHIER" >&2
	exit 2
}

erreur() {
	echo "${0##*/} : $*" >&2
	exit 2
}

nombre=5
while getopts ':n:' option; do
	case $option in
	n) nombre=$OPTARG ;;
	*) usage ;;
	esac
done
shift $((OPTIND - 1))

[[ $nombre =~ ^[1-9][0-9]*$ ]] || erreur "-n attend un entier positif, pas « $nombre »"
(($# == 1)) || usage
[[ -f $1 && -r $1 ]] || erreur "impossible de lire « $1 »"

# awk au lieu de head : head s'arrête tôt, et pipefail verrait l'erreur de sort (SIGPIPE).
cut -d' ' -f1 -- "$1" | sort | uniq -c | sort -rn | awk -v n="$nombre" 'NR <= n { print $1, $2 }'
