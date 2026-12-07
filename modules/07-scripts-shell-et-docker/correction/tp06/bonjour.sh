#!/usr/bin/env bash
# bonjour.sh : salue chaque prénom donné en argument.
set -euo pipefail

usage() {
	echo "Utilisation : ${0##*/} PRÉNOM…" >&2
	exit 2
}

(($# >= 1)) || usage
for prenom in "$@"; do
	echo "Bonjour $prenom !"
done
