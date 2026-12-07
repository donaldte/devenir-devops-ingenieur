#!/usr/bin/env bash
# Installe le TP 1 (Mboa Market, semaine 1) sur une machine du labo, en root.
#
#   bash installer.sh                 installe, ou met à jour sans toucher au travail de l'élève
#   bash installer.sh --reinitialiser remet le TP à zéro : efface le travail de l'élève sur ce TP
#
# Ce qui est posé :
#   - l'application dans /srv/mboamarket, avec les défauts à corriger (OPS-104, OPS-105) ;
#   - l'utilisateur de service mboa et le stagiaire jules ;
#   - le journal de l'incident dans /var/log/mboamarket ;
#   - /usr/local/bin/mboa-deploy (OPS-106) ;
#   - les tickets (/srv/mboamarket/TICKETS.md), le message de connexion et labo-verifier.
# Le journal devops-journal de l'élève n'est jamais touché.

set -euo pipefail
umask 022
ICI=$(cd "$(dirname "$0")" && pwd)
FICHIERS="$ICI/fichiers"
APP=/srv/mboamarket
JOURNAUX=/var/log/mboamarket
ETAT=/var/lib/labo
MARQUE="$ETAT/tp01.installe"

if [ "$(id -u)" -ne 0 ]; then
	echo "installer.sh : à lancer en root." >&2
	exit 1
fi
reinitialiser=0
[ "${1:-}" = --reinitialiser ] && reinitialiser=1

# --------------------------------------------------------------------------
# Remise à zéro : le travail de l'élève sur ce TP disparaît
# --------------------------------------------------------------------------
if [ "$reinitialiser" = 1 ]; then
	rm -rf "$APP/partage"
	for regle in /etc/sudoers.d/*; do
		[ -f "$regle" ] && grep -q 'mboa-deploy' "$regle" && rm -f "$regle"
	done
	for compte in amina koffi; do
		if getent passwd "$compte" >/dev/null; then
			pkill -u "$compte" 2>/dev/null || true
			userdel -r "$compte" 2>/dev/null || userdel "$compte"
		fi
	done
	getent group equipe >/dev/null && groupdel equipe
	rm -f "$MARQUE" "$ETAT/tp01.resultat"
	echo "   TP 1 remis à zéro."
fi

# --------------------------------------------------------------------------
# Les comptes du scénario
# --------------------------------------------------------------------------
getent group mboa >/dev/null || groupadd --system mboa
if ! getent passwd mboa >/dev/null; then
	useradd --system --gid mboa --home-dir "$APP" --no-create-home --shell /usr/sbin/nologin \
		--comment "Application Mboa Market" mboa
fi
if ! getent passwd jules >/dev/null; then
	useradd --create-home --shell /bin/bash --comment "Jules, stagiaire" jules
	usermod -p '*' jules
fi

# --------------------------------------------------------------------------
# L'application et son journal
# --------------------------------------------------------------------------
install -d -m 755 -o root -g root "$APP" "$APP/app" "$APP/config"
install -m 644 -o root -g root "$FICHIERS/app.py" "$APP/app/app.py"
install -m 644 -o root -g root "$FICHIERS/index.html" "$APP/app/index.html"
install -d -m 755 -o root -g root "$JOURNAUX"

if [ ! -f "$MARQUE" ]; then
	# Les défauts que l'élève corrige, posés une seule fois : une mise à jour
	# du TP ne défait pas son travail.
	install -m 666 -o root -g root "$FICHIERS/env" "$APP/config/.env"
	install -d -m 755 -o root -g root "$APP/uploads"
	install -m 644 -o root -g root "$FICHIERS/app.log" "$JOURNAUX/app.log"
	: >"$JOURNAUX/deploy.log"
	chmod 644 "$JOURNAUX/deploy.log"
fi

# --------------------------------------------------------------------------
# Les outils : mboa-deploy, labo-verifier, les tickets, le message de connexion
# --------------------------------------------------------------------------
install -m 755 -o root -g root "$FICHIERS/mboa-deploy" /usr/local/bin/mboa-deploy
install -d -m 755 /usr/local/lib/labo "$ETAT"
install -m 644 -o root -g root "$ICI/verifications.sh" /usr/local/lib/labo/tp01.sh
install -m 755 -o root -g root "$ICI/../labo-verifier" /usr/local/bin/labo-verifier
# Les tickets de la semaine restent dans tickets/ ; TICKETS.md montre ceux du
# dernier TP installé (un TP plus récent prend la place s'il est là).
install -d -m 755 -o root -g root "$APP/tickets"
install -m 644 -o root -g root "$ICI/TICKETS.md" "$APP/tickets/tp01.md"
dernier=$(find "$ETAT" -maxdepth 1 -name 'tp[0-9][0-9].installe' -printf '%f\n' | sort | tail -n 1)
case "$dernier" in
tp0[2-9].installe | tp[1-9][0-9].installe) ;;
*) install -m 644 -o root -g root "$ICI/TICKETS.md" "$APP/TICKETS.md" ;;
esac
if [ -d /etc/update-motd.d ]; then
	install -m 755 -o root -g root "$FICHIERS/motd" /etc/update-motd.d/99-labo
fi

date '+%F %T' >"$MARQUE"
echo "   TP 1 installé sur $(hostname) : tickets dans $APP/TICKETS.md, score avec sudo labo-verifier tp01."
