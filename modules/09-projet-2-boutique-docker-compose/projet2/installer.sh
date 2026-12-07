#!/usr/bin/env bash
# Projet 2 · Mboa Market : la boutique complète en Docker Compose, de zéro à GitHub.
#
# Lancé en root par labo.sh (sudo ./labo.sh installer …) ; pendant la formation, par tp.sh,
# depuis l'ordinateur du formateur :
#   bash tp.sh installer projet2 [prénom…]       installe le projet, ou le met à jour sans toucher au travail de l'élève
#   bash tp.sh reinitialiser projet2 <prénom>    remet ~/mboa-market à neuf (l'ancien est mis de côté) ; supprime la boutique dans Docker
#
# Il pose le point de départ dans ~/mboa-market (le code de l'API et du site, les modèles à
# compléter), les étapes dans /srv/mboamarket/tickets/projet2.md, et le vérificateur
# (« sudo labo-verifier projet2 »), par le relais de /usr/local/sbin. Si Docker tourne, il lance en
# fond le téléchargement des images du projet, pour gagner du temps pendant l'atelier.
# Il ne crée ni conteneur, ni réseau, ni volume, ne fait aucun commit, et ne touche pas à GitHub.
set -euo pipefail
export LC_ALL=C.UTF-8 DEBIAN_FRONTEND=noninteractive

ici=$(cd "$(dirname "$0")" && pwd)
fichiers="$ici/fichiers"
reinitialiser=0
[ "${1:-}" = --reinitialiser ] && reinitialiser=1

LIB=/usr/local/lib/labo-projet2
VAR=/var/lib/labo-projet2
TICKETS=/srv/mboamarket/tickets
IMAGES="postgres:18-alpine redis:8.10-alpine nginx:1.30-alpine traefik:v3.7 python:3.12 python:3.12-slim alpine:3.22"

erreur() {
	printf '   Projet 2 : %s\n' "$*" >&2
	exit 1
}
[ "$(id -u)" -eq 0 ] || erreur "à lancer en root (tp.sh le fait pour toi)"

# Le compte de l'élève sur sa VM porte le nom de la machine (preparer.sh).
eleve=$(hostname -s)
maison=$(getent passwd "$eleve" | cut -d: -f6 || true)
[ -n "$maison" ] && [ -d "$maison" ] || erreur "le compte « $eleve » n'existe pas sur cette machine (preparer.sh est-il passé ?)"
depot="$maison/mboa-market"

# Les outils du vérificateur.
manquants=()
command -v git > /dev/null || manquants+=(git)
command -v curl > /dev/null || manquants+=(curl)
command -v python3 > /dev/null || manquants+=(python3)
command -v openssl > /dev/null || manquants+=(openssl)
if [ "${#manquants[@]}" -gt 0 ]; then
	echo "   Projet 2 : installation de ${manquants[*]}…"
	apt-get -o DPkg::Lock::Timeout=300 update -qq > /dev/null 2>&1 || true
	apt-get -o DPkg::Lock::Timeout=300 install -y -qq --no-install-recommends "${manquants[@]}" > /dev/null 2>&1 ||
		erreur "apt n'a pas pu installer ${manquants[*]} (sudo apt install ${manquants[*]})"
fi

if [ "$reinitialiser" = 1 ]; then
	quand=$(date +%Y%m%d-%H%M%S)
	if [ -d "$depot" ]; then
		mv "$depot" "$depot.avant-$quand"
	fi
	# La boutique dans Docker : les six conteneurs, les réseaux, les volumes (la base, Redis), les images
	# construites. Le certificat (/var/lib/mboa-market/letsencrypt) reste : Let's Encrypt n'en
	# donne que 5 par semaine pour un même nom. nginx (le projet 1) n'est pas rallumé.
	if command -v docker > /dev/null && timeout 20 docker info > /dev/null 2>&1; then
		(cd / && docker compose -p mboa-market down -v --remove-orphans > /dev/null 2>&1) || true
		docker image rm mboa-api:3.0 mboa-frontend:1.0 mboa-sauvegarde:1.0 > /dev/null 2>&1 || true
	fi
	# Les sauvegardes : mises de côté, comme le dépôt (root seul les lit).
	if [ -d /var/backups/mboa-market ]; then
		mv /var/backups/mboa-market "/var/backups/mboa-market.avant-$quand"
	fi
	rm -f "$VAR/dernier-score" "$VAR"/github-ok-* "$VAR"/ci-ok-*
	rm -rf "$VAR/acquis"
	echo "   Projet 2 remis à zéro : ~/mboa-market et les sauvegardes mis de côté ; conteneurs, volumes et images supprimés (le certificat et le dépôt GitHub restent)"
fi

# Le point de départ : chaque fichier posé seulement s'il manque (le travail de l'élève est gardé).
source_depart="$fichiers/depart/mboa-market"
while IFS= read -r -d '' dossier; do
	relatif=${dossier#"$source_depart"}
	install -d -m 755 -o "$eleve" -g "$eleve" "$depot$relatif"
done < <(find "$source_depart" -type d -print0)
while IFS= read -r -d '' fichier; do
	relatif=${fichier#"$source_depart"}
	[ -e "$depot$relatif" ] && continue
	# Les scripts sont exécutables, même si le kit a perdu ce droit en route (un zip ouvert sous Windows).
	case "$relatif" in
	*.sh) mode=755 ;;
	*) mode=644 ;;
	esac
	install -m "$mode" -o "$eleve" -g "$eleve" "$fichier" "$depot$relatif"
done < <(find "$source_depart" -type f -print0)

# Les étapes, avec les tickets des autres TP : /srv/mboamarket/tickets/.
# Le dossier du TP 1 existe déjà : on ne touche pas à ses droits, on le crée seulement s'il manque.
[ -d "$TICKETS" ] || install -d -m 755 "$TICKETS"
install -m 644 "$fichiers/projet2.md" "$TICKETS/projet2.md"

install -d -m 755 "$LIB" "$VAR"
premiere=0
[ -f "$VAR/installe" ] || premiere=1
install -m 755 "$fichiers/verifier" "$LIB/verifier"
install -m 755 "$fichiers/labo-verifier" /usr/local/sbin/labo-verifier
printf '%s\n' "$eleve" > "$VAR/eleve"
if [ -d /etc/update-motd.d ]; then
	install -m 755 "$fichiers/99-labo-projet2" /etc/update-motd.d/99-labo-projet2
fi
touch "$VAR/installe"

if [ "$premiere" = 1 ]; then
	echo "   Projet 2 installé : 9 étapes dans $TICKETS/projet2.md, le point de départ dans ~$eleve/mboa-market (sudo labo-verifier projet2)"
elif [ "$reinitialiser" = 0 ]; then
	echo "   Projet 2 mis à jour, le travail de l'élève est gardé"
fi

# Les ports 80 et 443 : Traefik les prend à l'étape 5. Le nginx du projet 1 doit s'arrêter d'ici là.
if ss -ltnpH '( sport = :80 or sport = :443 )' 2> /dev/null | grep -q '"nginx"'; then
	echo "   Projet 2 : nginx (le projet 1) tient encore les ports 80 et 443 ; l'étape 5 l'arrête (sudo systemctl disable --now nginx)"
fi

# Les images du projet, téléchargées en fond : l'atelier ne les attendra pas.
if ! command -v docker > /dev/null; then
	echo "   Projet 2 : Docker n'est pas encore installé sur cette machine (OPS-701 du TP 7, à faire en premier)"
elif docker info > /dev/null 2>&1 && command -v systemd-run > /dev/null; then
	if systemd-run --quiet --collect --unit "labo-projet2-images-$(date +%s)" \
		/bin/sh -c "for image in $IMAGES; do docker image inspect \"\$image\" > /dev/null 2>&1 || docker pull -q \"\$image\"; done" > /dev/null 2>&1; then
		echo "   Projet 2 : les images se téléchargent en fond (sudo docker images pour suivre)"
	fi
fi
