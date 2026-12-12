#!/usr/bin/env bash
# TP 12 · La PKI de Mboa Market : une racine, une intermédiaire, HTTPS et mTLS dans des conteneurs.
#
# Lancé en root par labo.sh (sudo ./labo.sh installer …) ; pendant la formation, par tp.sh,
# depuis l'ordinateur du formateur :
#   bash tp.sh installer tp12 [prénom…]       installe le TP, ou le met à jour sans toucher au travail de l'élève
#   bash tp.sh reinitialiser tp12 <prénom>    arrête les conteneurs et remet ~/tp12 à neuf (l'ancien est mis de côté)
#
# Il pose ~/tp12 (compose.yaml, nginx, les extensions commentées, des dossiers vides pour la PKI) et
# télécharge à l'avance les images nginx:alpine et alpine:3.21. Les conteneurs n'écoutent que sur
# 127.0.0.1 (ports 8443 et 8444). Le sshd et le pare-feu de la VM ne sont pas touchés.
set -euo pipefail
export LC_ALL=C.UTF-8

ici=$(cd "$(dirname "$0")" && pwd)
fichiers="$ici/fichiers"
reinitialiser=0
[ "${1:-}" = --reinitialiser ] && reinitialiser=1

LIB=/usr/local/lib/labo-tp12
VAR=/var/lib/labo-tp12
TICKETS=/srv/mboamarket/tickets

erreur() {
	printf '   TP 12 : %s\n' "$*" >&2
	exit 1
}
[ "$(id -u)" -eq 0 ] || erreur "à lancer en root (tp.sh le fait pour toi)"

eleve=$(hostname -s)
maison=$(getent passwd "$eleve" | cut -d: -f6 || true)
if [ -z "$maison" ] || [ ! -d "$maison" ]; then
	erreur "le compte « $eleve » n'existe pas sur cette machine (preparer.sh est-il passé ?)"
fi
command -v docker > /dev/null || erreur "Docker n'est pas installé (il s'installe au TP 7)"
command -v openssl > /dev/null || erreur "openssl manque (sudo apt install openssl)"

if [ "$reinitialiser" = 1 ]; then
	quand=$(date +%Y%m%d-%H%M%S)
	if [ -f "$maison/tp12/compose.yaml" ]; then
		docker compose -f "$maison/tp12/compose.yaml" down --remove-orphans > /dev/null 2>&1 || true
	fi
	if [ -d "$maison/tp12" ]; then
		mv "$maison/tp12" "$maison/tp12.avant-$quand"
	fi
	rm -f "$VAR/dernier-score"
	echo "   TP 12 remis à zéro : conteneurs arrêtés, l'ancien ~/tp12 est mis de côté"
fi

if [ ! -d "$maison/tp12" ]; then
	cp -R "$fichiers/depart" "$maison/tp12"
	# Les dossiers vides de la PKI (Git ne garde pas les dossiers vides).
	mkdir -p "$maison/tp12/ca" "$maison/tp12/serveurs" "$maison/tp12/clients" "$maison/tp12/confiance"
	chown -R "$eleve:$eleve" "$maison/tp12"
	find "$maison/tp12" -type d -exec chmod 755 {} +
	find "$maison/tp12" -type f -exec chmod 644 {} +
	chmod 700 "$maison/tp12/ca" # les clés de l'autorité : l'élève seul
fi

# Les images, à l'avance : en cours, docker compose up démarre tout de suite.
for image in nginx:alpine alpine:3.21; do
	timeout 300 docker pull -q "$image" > /dev/null 2>&1 || echo "   TP 12 : $image pas téléchargée maintenant (elle le sera au premier docker compose up)"
done

install -d -m 755 "$LIB" "$VAR"
[ -d "$TICKETS" ] || install -d -m 755 "$TICKETS"
install -m 644 "$fichiers/tp12.md" "$TICKETS/tp12.md"
premiere=0
[ -f "$VAR/installe" ] || premiere=1
install -m 755 "$fichiers/verifier" "$LIB/verifier"
install -m 755 "$fichiers/labo-verifier" /usr/local/sbin/labo-verifier
printf '%s\n' "$eleve" > "$VAR/eleve"
if [ -d /etc/update-motd.d ]; then
	install -m 755 "$fichiers/99-labo-tp12" /etc/update-motd.d/99-labo-tp12
fi
touch "$VAR/installe"

if [ "$premiere" = 1 ]; then
	echo "   TP 12 installé : ~/tp12, les images Docker, 5 tickets dans $TICKETS/tp12.md (sudo labo-verifier tp12)"
elif [ "$reinitialiser" = 0 ]; then
	echo "   TP 12 mis à jour, le travail de l'élève est gardé"
fi
