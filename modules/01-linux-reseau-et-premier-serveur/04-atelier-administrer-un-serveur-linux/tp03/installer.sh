#!/usr/bin/env bash
# Installe le TP 3 (Mboa Market, atelier du dimanche 8 novembre) sur une machine du labo, en root.
#
#   bash installer.sh                 installe, ou met à jour sans toucher au travail de l'élève
#   bash installer.sh --reinitialiser remet le TP à zéro : efface le travail de l'élève sur ce TP
#
# Ce qui est posé :
#   - la première version du site, livrée par Nadia : /srv/mboamarket/livraisons/site-v1 (OPS-304) ;
#   - l'API du stock, /srv/mboamarket/stock/stock.py, sans service : l'élève l'écrit (OPS-306 à OPS-309) ;
#   - la version de novembre, prête à publier : /srv/mboamarket/livraisons/novembre (OPS-310 à OPS-312) ;
#   - l'outil de publication de l'équipe, /usr/local/bin/mboa-publier, avec son défaut (OPS-310, OPS-313) ;
#   - les modèles du projet de la semaine, le README et le post-mortem : /srv/mboamarket/modeles (OPS-314) ;
#   - les tickets (/srv/mboamarket/TICKETS.md), le message de connexion et labo-verifier.
# Nginx n'est pas installé ici : c'est le ticket OPS-303.
# L'API et l'outil de publication ne sont posés que s'ils manquent : une mise à jour du TP
# ne défait ni la publication de novembre, ni la correction de l'outil (OPS-313). Seule
# exception : un outil encore tel qu'une version précédente du TP l'avait posé est remplacé.
# Le travail des TP 1 et 2, le devops-journal et le projet de l'élève ne sont jamais touchés.

set -euo pipefail
umask 022
ICI=$(cd "$(dirname "$0")" && pwd)
FICHIERS="$ICI/fichiers"
APP=/srv/mboamarket
ETAT=/var/lib/labo
MARQUE="$ETAT/tp03.installe"
LIVRAISONS="$APP/livraisons"
STOCK="$APP/stock"
SITE="$APP/site"
JOURNAUX=/var/log/mboamarket

if [ "$(id -u)" -ne 0 ]; then
	echo "installer.sh : à lancer en root." >&2
	exit 1
fi
reinitialiser=0
[ "${1:-}" = --reinitialiser ] && reinitialiser=1
command -v systemctl >/dev/null 2>&1 || { echo "installer.sh : cette machine n'a pas systemd." >&2; exit 1; }

# --------------------------------------------------------------------------
# Remise à zéro : le travail de l'élève sur ce TP disparaît. Nginx reste
# installé (OPS-302), avec son site default comme au premier jour.
# --------------------------------------------------------------------------
if [ "$reinitialiser" = 1 ]; then
	systemctl disable --now mboa-stock.service >/dev/null 2>&1 || true
	rm -f /etc/systemd/system/mboa-stock.service
	rm -rf /etc/systemd/system/mboa-stock.service.d
	systemctl daemon-reload
	systemctl reset-failed mboa-stock.service >/dev/null 2>&1 || true
	# nadia a un dossier personnel, stock n'en a pas.
	if getent passwd nadia >/dev/null; then
		pkill -u nadia 2>/dev/null || true
		userdel -r nadia 2>/dev/null || userdel nadia 2>/dev/null || true
	fi
	if getent passwd stock >/dev/null; then
		pkill -u stock 2>/dev/null || true
		userdel stock 2>/dev/null || true
	fi
	for compte in nadia stock; do
		if getent passwd "$compte" >/dev/null; then
			echo "   Attention : le compte $compte n'a pas pu être supprimé (un processus l'utilise encore ?)." >&2
		fi
	done
	if getent group web >/dev/null; then groupdel web 2>/dev/null || true; fi
	if getent group stock >/dev/null; then groupdel stock 2>/dev/null || true; fi
	if [ -d /etc/nginx/sites-enabled ]; then
		rm -f /etc/nginx/sites-enabled/mboamarket /etc/nginx/sites-available/mboamarket
		if [ -f /etc/nginx/sites-available/default ] && [ ! -e /etc/nginx/sites-enabled/default ]; then
			ln -s /etc/nginx/sites-available/default /etc/nginx/sites-enabled/default
		fi
		rm -f /var/log/nginx/mboamarket.access.log* /var/log/nginx/mboamarket.error.log*
		systemctl reload nginx >/dev/null 2>&1 || true
	fi
	rm -rf "$SITE" "$STOCK"
	rm -f /usr/local/bin/mboa-publier "$JOURNAUX/publications.log"
	rm -f "$MARQUE" "$ETAT/tp03.resultat"
	rm -rf "$APP/modeles"
	echo "   TP 3 remis à zéro (Nginx reste installé)."
fi

# --------------------------------------------------------------------------
# Les livraisons : la version 1 du site (Nadia) et la version de novembre
# (Koffi). L'élève les lit sans les modifier : on les remet à chaque fois.
# --------------------------------------------------------------------------
install -d -m 755 -o root -g root "$APP" "$APP/tickets" "$LIVRAISONS" "$ETAT" "$JOURNAUX"
for livraison in site-v1 novembre; do
	rm -rf "${LIVRAISONS:?}/$livraison"
	cp -r "$FICHIERS/$livraison" "$LIVRAISONS/$livraison"
	chown -R root:root "$LIVRAISONS/$livraison"
	find "$LIVRAISONS/$livraison" -type d -exec chmod 755 {} +
	find "$LIVRAISONS/$livraison" -type f -exec chmod 644 {} +
done

# --------------------------------------------------------------------------
# L'API du stock et l'outil de publication : posés seulement s'ils manquent
# --------------------------------------------------------------------------
install -d -m 755 -o root -g root "$STOCK"
if [ ! -f "$STOCK/stock.py" ]; then
	install -m 644 -o root -g root "$FICHIERS/stock.py" "$STOCK/stock.py"
else
	# Une API posée par la première version du TP 3, encore intacte, est remplacée par
	# la même version qui répond aussi à HEAD (curl -I) : la v1 par la v1, novembre par novembre.
	case "$(sha256sum "$STOCK/stock.py" | cut -d' ' -f1)" in
	c6a5893e595b1dc0fb797c07755a230eb9521ad97a3f12e44ef65a75fc4a755e)
		install -m 644 -o root -g root "$FICHIERS/stock.py" "$STOCK/stock.py"
		systemctl try-restart mboa-stock.service >/dev/null 2>&1 || true
		;;
	6e4c7b81e20cae25a91b0fdcd2786f1e4dba60032424f95a6181d9c35491c19b)
		install -m 644 -o root -g root "$FICHIERS/novembre/stock.py" "$STOCK/stock.py"
		systemctl try-restart mboa-stock.service >/dev/null 2>&1 || true
		;;
	esac
fi
[ -f "$STOCK/stock.csv" ] || install -m 644 -o root -g root "$FICHIERS/stock.csv" "$STOCK/stock.csv"
# L'outil tel que l'a posé la première version du TP 3 (avant le découpage en 14 tickets) :
# ses messages citent d'anciens numéros de tickets. S'il n'a pas été modifié, on le remplace.
ANCIENS_OUTILS=(6fc935b4b6eea8b663c000806c7ec927b43c802aeab8bfe45c56626b4b1d8e3a)
if [ ! -f /usr/local/bin/mboa-publier ] ||
	printf '%s\n' "${ANCIENS_OUTILS[@]}" | grep -qxF "$(sha256sum /usr/local/bin/mboa-publier | cut -d' ' -f1)"; then
	install -m 755 -o root -g root "$FICHIERS/mboa-publier" /usr/local/bin/mboa-publier
fi

# --------------------------------------------------------------------------
# Les tickets, le message de connexion et labo-verifier
# --------------------------------------------------------------------------
# Les tickets des semaines d'avant restent lisibles dans tickets/ ; TICKETS.md
# montre ceux du dernier TP installé.
if [ -f "$APP/TICKETS.md" ]; then
	if [ ! -f "$APP/tickets/tp01.md" ] && grep -q 'semaine 1' "$APP/TICKETS.md"; then
		install -m 644 -o root -g root "$APP/TICKETS.md" "$APP/tickets/tp01.md"
	fi
	if [ ! -f "$APP/tickets/tp02.md" ] && grep -q 'semaine 2' "$APP/TICKETS.md"; then
		install -m 644 -o root -g root "$APP/TICKETS.md" "$APP/tickets/tp02.md"
	fi
fi
install -m 644 -o root -g root "$ICI/TICKETS.md" "$APP/tickets/tp03.md"
dernier=$(find "$ETAT" -maxdepth 1 -name 'tp[0-9][0-9].installe' -printf '%f\n' | sort | tail -n 1)
case "$dernier" in
tp0[4-9].installe | tp[1-9][0-9].installe) ;;
*) install -m 644 -o root -g root "$ICI/TICKETS.md" "$APP/TICKETS.md" ;;
esac
install -d -m 755 -o root -g root "$APP/modeles"
install -m 644 -o root -g root "$FICHIERS/modeles/README.md" "$FICHIERS/modeles/post-mortem.md" "$APP/modeles/"
install -d -m 755 /usr/local/lib/labo
install -m 644 -o root -g root "$ICI/verifications.sh" /usr/local/lib/labo/tp03.sh
install -m 755 -o root -g root "$ICI/../labo-verifier" /usr/local/bin/labo-verifier
if [ -d /etc/update-motd.d ]; then
	install -m 755 -o root -g root "$FICHIERS/motd" /etc/update-motd.d/99-labo
fi

[ -f "$MARQUE" ] || date '+%F %T' >"$MARQUE"
echo "   TP 3 installé sur $(hostname) : tickets dans $APP/TICKETS.md, score avec sudo labo-verifier tp03."
