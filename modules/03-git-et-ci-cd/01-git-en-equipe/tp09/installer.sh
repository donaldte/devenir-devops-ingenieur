#!/usr/bin/env bash
# TP 9 · Git en équipe : branches, rebase, revert, reflog, versions.
#
# Lancé en root par labo.sh (sudo ./labo.sh installer …) ; pendant la formation, par tp.sh,
# depuis l'ordinateur du formateur :
#   bash tp.sh installer tp09 [prénom…]       installe le TP, ou le met à jour sans toucher au travail de l'élève
#   bash tp.sh reinitialiser tp09 <prénom>    remet ~/tp09 à neuf (l'ancien est mis de côté), le dépôt d'équipe compris
#
# Il prépare ~/tp09 : un « GitHub » local (origine.git, où main est protégé contre le push --force)
# et la copie de travail de l'élève (boutique), avec une histoire déjà écrite : un collègue a poussé
# après le clone, trois commits brouillons attendent d'être rangés, une branche a été supprimée.
# Puis les tickets (/srv/mboamarket/tickets/tp09.md) et le vérificateur (« sudo labo-verifier tp09 »).
# Rien n'est installé sur la machine, à part git s'il manque ; rien ne va sur GitHub.
set -euo pipefail
export LC_ALL=C.UTF-8 DEBIAN_FRONTEND=noninteractive

ici=$(cd "$(dirname "$0")" && pwd)
fichiers="$ici/fichiers"
reinitialiser=0
[ "${1:-}" = --reinitialiser ] && reinitialiser=1

LIB=/usr/local/lib/labo-tp09
VAR=/var/lib/labo-tp09
TICKETS=/srv/mboamarket/tickets

erreur() {
	printf '   TP 9 : %s\n' "$*" >&2
	exit 1
}
[ "$(id -u)" -eq 0 ] || erreur "à lancer en root (tp.sh le fait pour toi)"

# Le compte de l'élève sur sa VM porte le nom de la machine (preparer.sh).
eleve=$(hostname -s)
maison=$(getent passwd "$eleve" | cut -d: -f6 || true)
[ -n "$maison" ] && [ -d "$maison" ] || erreur "le compte « $eleve » n'existe pas sur cette machine (preparer.sh est-il passé ?)"

if ! command -v git > /dev/null; then
	echo "   TP 9 : installation de git…"
	apt-get -o DPkg::Lock::Timeout=300 update -qq > /dev/null 2>&1 || true
	apt-get -o DPkg::Lock::Timeout=300 install -y -qq --no-install-recommends git > /dev/null 2>&1 ||
		erreur "apt n'a pas pu installer git (sudo apt install git)"
fi

if [ "$reinitialiser" = 1 ]; then
	if [ -d "$maison/tp09" ]; then
		mv "$maison/tp09" "$maison/tp09.avant-$(date +%Y%m%d-%H%M%S)"
	fi
	rm -f "$VAR/dernier-score"
	rm -rf "$VAR/acquis"
	echo "   TP 9 remis à zéro : l'ancien ~/tp09 est mis de côté, un dépôt d'équipe neuf est prêt"
fi

# --------------------------------------------------------------------------- l'histoire du dépôt
# Toutes les commandes Git tournent sous le compte de l'élève : ses fichiers, son reflog.
en_eleve() { runuser -u "$eleve" -- env HOME="$maison" LC_ALL=C.UTF-8 "$@"; }
# commit_de AUTEUR DATE MESSAGE : un commit daté, au nom d'AUTEUR (« Prénom Nom »)
commit_de() {
	local auteur=$1 quand=$2 message=$3 courriel
	courriel="$(printf '%s' "${auteur%% *}" | tr '[:upper:]' '[:lower:]')@mboa-market.invalid"
	en_eleve env GIT_AUTHOR_DATE="$quand" GIT_COMMITTER_DATE="$quand" \
		git -c user.name="$auteur" -c user.email="$courriel" -c commit.gpgsign=false commit -q -m "$message"
}

preparer_depots() {
	local tp="$maison/tp09" brouillon catalogue moi
	moi="${eleve^}"
	install -d -m 755 -o "$eleve" -g "$eleve" "$tp"
	en_eleve git init -q --bare -b main "$tp/origine.git"
	install -m 755 -o "$eleve" -g "$eleve" "$fichiers/proteger-main" "$tp/origine.git/hooks/update"
	brouillon=$(en_eleve mktemp -d)

	# 1. Ce que l'équipe avait avant ton clone.
	cd "$brouillon"
	en_eleve git init -q -b main .
	catalogue=$'produit;prix\nSavon de Marseille;450\nRiz parfumé 5 kg;4500\nHuile de palme 1 L;1600\nPoivre de Penja 100 g;1500\n'
	en_eleve sh -c "printf '%s' \"\$1\" > catalogue.csv" _ "$catalogue"
	en_eleve sh -c 'printf "%s\n" "# La boutique Mboa Market" "" "Le catalogue est dans catalogue.csv (produit;prix, en FCFA)." > README.md'
	en_eleve git add catalogue.csv README.md
	commit_de "Awa Mbarga" "2026-11-20T09:12:00+01:00" "feat: le catalogue de la boutique"
	en_eleve sh -c 'printf "%s\n" "" "Une ligne par produit. Une branche par sujet, une PR relue : main est toujours livrable." >> README.md'
	en_eleve git add README.md
	commit_de "Awa Mbarga" "2026-11-21T10:30:00+01:00" "docs: comment travailler sur le catalogue"
	en_eleve git push -q "$tp/origine.git" main

	# 2. Ton clone, ce jour-là.
	en_eleve git clone -q "$tp/origine.git" "$tp/boutique"

	# 3. Pendant ce temps, Awa a encore poussé : le café (même endroit que ta promo), et une erreur.
	en_eleve sh -c "printf '%s\n' \"Café de l'Ouest 250 g;2000\" >> catalogue.csv"
	en_eleve git add catalogue.csv
	commit_de "Awa Mbarga" "2026-11-23T15:05:00+01:00" "feat: le café de l'Ouest au catalogue"
	en_eleve sed -i 's/^Riz parfumé 5 kg;4500$/Riz parfumé 5 kg;45000/' catalogue.csv
	en_eleve git add catalogue.csv
	commit_de "Awa Mbarga" "2026-11-24T18:40:00+01:00" "fix: prix du riz à 45 000 FCFA"
	en_eleve git push -q "$tp/origine.git" main
	cd /
	case "$brouillon" in /tmp/*) rm -rf -- "$brouillon" ;; esac

	# 4. Dans ton clone : tes trois commits brouillons d'hier, sur feature/livraison.
	cd "$tp/boutique"
	en_eleve git switch -q -c feature/livraison
	en_eleve sh -c 'printf "%s\n" "Livraison gratuit dès 20 000 FCFA" > livraison.txt'
	en_eleve git add livraison.txt
	commit_de "$moi Mboa" "2026-11-24T20:01:00+01:00" "wip"
	en_eleve sh -c 'printf "%s\n" "Zones : Douala, Yaoundé" >> livraison.txt'
	en_eleve git add livraison.txt
	commit_de "$moi Mboa" "2026-11-24T20:17:00+01:00" "wip 2"
	en_eleve sed -i 's/^Livraison gratuit dès/Livraison gratuite dès/' livraison.txt
	en_eleve git add livraison.txt
	commit_de "$moi Mboa" "2026-11-24T20:22:00+01:00" "corrige une faute"

	# 5. Un correctif de TVA, sur une branche… supprimée par erreur. Il n'existe plus que dans le reflog.
	en_eleve git switch -q main
	en_eleve git switch -q -c fix/tva
	en_eleve sh -c 'printf "%s\n" "TVA;19,25 %" > tva.txt'
	en_eleve git add tva.txt
	commit_de "$moi Mboa" "2026-11-25T08:45:00+01:00" "fix: TVA à 19,25 %"
	en_eleve git switch -q main
	en_eleve git branch -q -D fix/tva
	cd /
}

if [ ! -d "$maison/tp09/boutique/.git" ]; then
	if [ -e "$maison/tp09" ]; then
		mv "$maison/tp09" "$maison/tp09.incomplet-$(date +%Y%m%d-%H%M%S)"
	fi
	preparer_depots
fi

# --------------------------------------------------------------------------- tickets, vérificateur
# Les tickets, tous au même endroit : /srv/mboamarket/tickets/.
[ -d "$TICKETS" ] || install -d -m 755 "$TICKETS"
install -m 644 "$fichiers/tp09.md" "$TICKETS/tp09.md"

install -d -m 755 "$LIB" "$VAR"
premiere=0
[ -f "$VAR/installe" ] || premiere=1
install -m 755 "$fichiers/verifier" "$LIB/verifier"
install -m 755 "$fichiers/labo-verifier" /usr/local/sbin/labo-verifier
printf '%s\n' "$eleve" > "$VAR/eleve"
if [ -d /etc/update-motd.d ]; then
	install -m 755 "$fichiers/99-labo-tp09" /etc/update-motd.d/99-labo-tp09
fi
touch "$VAR/installe"

if [ "$premiere" = 1 ]; then
	echo "   TP 9 installé : 7 tickets dans $TICKETS/tp09.md, le dépôt dans ~$eleve/tp09/boutique (sudo labo-verifier tp09)"
elif [ "$reinitialiser" = 0 ]; then
	echo "   TP 9 mis à jour, le travail de l'élève est gardé"
fi
