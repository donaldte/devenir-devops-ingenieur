#!/usr/bin/env bash
# TP 5 · Mboa Market en ligne : DNS, ports, reverse proxy et TLS.
#
# Lancé en root par labo.sh (sudo ./labo.sh installer …) ; pendant la formation, par tp.sh,
# depuis l'ordinateur du formateur :
#   bash tp.sh installer tp05 [prénom…]       installe le TP, ou le met à jour sans toucher au travail de l'élève
#   bash tp.sh reinitialiser tp05 <prénom>    remet le TP de l'élève à zéro
#
# Il pose trois services réglés « pour que ça marche » (la boutique sur 8080, la console
# d'administration sur 9000, les métriques en UDP sur 8125, tous ouverts à Internet) et
# les outils du diagnostic (dig, tcpdump, curl, openssl). Il ne touche ni au port 22, ni au
# pare-feu, ni à nginx : nginx et le certificat, c'est le travail de l'élève.
# « labo-verifier tp05 » passe par le relais de /usr/local/sbin, qui laisse les autres TP
# au labo-verifier d'avant.
set -euo pipefail
export LC_ALL=C.UTF-8 DEBIAN_FRONTEND=noninteractive

ici=$(cd "$(dirname "$0")" && pwd)
fichiers="$ici/fichiers"
reinitialiser=0
[ "${1:-}" = --reinitialiser ] && reinitialiser=1

DOMAINE=$(cat /etc/labo/domaine 2> /dev/null || echo formationdevops.xyz)
LIB=/usr/local/lib/labo-tp05
VAR=/var/lib/labo-tp05
SERVICES=(mboa-boutique mboa-admin mboa-metriques)
COMPTE=mboa-web

erreur() {
	printf '   TP 5 : %s\n' "$*" >&2
	exit 1
}
[ "$(id -u)" -eq 0 ] || erreur "à lancer en root (tp.sh le fait pour toi)"
command -v systemctl > /dev/null || erreur "il faut systemd"

# Les outils du cours et du vérificateur.
manquants=()
command -v python3 > /dev/null || manquants+=(python3)
command -v dig > /dev/null || manquants+=(bind9-dnsutils)
command -v tcpdump > /dev/null || manquants+=(tcpdump)
command -v curl > /dev/null || manquants+=(curl)
command -v openssl > /dev/null || manquants+=(openssl)
command -v nc > /dev/null || manquants+=(netcat-openbsd)
if [ "${#manquants[@]}" -gt 0 ]; then
	echo "   TP 5 : installation de ${manquants[*]}…"
	apt-get -o DPkg::Lock::Timeout=300 update -qq > /dev/null 2>&1 || true
	apt-get -o DPkg::Lock::Timeout=300 install -y -qq --no-install-recommends "${manquants[@]}" > /dev/null 2>&1 ||
		erreur "apt n'a pas pu installer ${manquants[*]} (sudo apt install ${manquants[*]})"
fi

# Le compte de l'élève sur sa VM porte le nom de la machine (preparer.sh).
eleve=$(hostname -s)

if [ "$reinitialiser" = 1 ]; then
	for service in "${SERVICES[@]}"; do
		systemctl disable --now "$service" > /dev/null 2>&1 || true
	done
	rm -f /etc/mboa/boutique.conf /etc/mboa/admin.conf /etc/mboa/metriques.conf
	rm -f "$VAR/dernier-score" "$VAR/installe"
	# Les réponses écrites de l'élève sont mises de côté, pas effacées.
	if [ -d "/home/$eleve/tp05" ]; then
		mv "/home/$eleve/tp05" "/home/$eleve/tp05.avant-$(date +%Y%m%d-%H%M%S)"
	fi
	echo "   TP 5 remis à zéro (nginx et les certificats ne sont pas touchés)"
fi

install -d -m 755 "$VAR"
premiere=0
[ -f "$VAR/installe" ] || premiere=1

if ! getent passwd "$COMPTE" > /dev/null; then
	useradd --system --no-create-home --home-dir /nonexistent --shell /usr/sbin/nologin "$COMPTE"
fi

# Les applications, leurs services, et ce qui n'est pas à l'élève : remis à jour à chaque fois.
install -d -m 755 "$LIB" /etc/mboa /opt/mboa
redemarrer=()
for nom in boutique admin metriques; do
	if ! cmp -s "$fichiers/$nom.py" "$LIB/$nom.py"; then
		install -m 755 "$fichiers/$nom.py" "$LIB/$nom.py"
		redemarrer+=("mboa-$nom")
	fi
	if ! cmp -s "$fichiers/mboa-$nom.service" "/etc/systemd/system/mboa-$nom.service"; then
		install -m 644 "$fichiers/mboa-$nom.service" "/etc/systemd/system/mboa-$nom.service"
		redemarrer+=("mboa-$nom")
	fi
	# La configuration est le travail de l'élève : posée une fois, jamais écrasée.
	if [ ! -f "/etc/mboa/$nom.conf" ]; then
		install -m 644 "$fichiers/$nom.conf" "/etc/mboa/$nom.conf"
		redemarrer+=("mboa-$nom")
	fi
done
systemctl daemon-reload

install -m 644 "$fichiers/TICKETS-TP5" /opt/mboa/TICKETS-TP5
install -m 755 "$fichiers/verifier" "$LIB/verifier"
install -m 755 "$fichiers/labo-verifier" /usr/local/sbin/labo-verifier
if [ -d /etc/update-motd.d ]; then
	install -m 755 "$fichiers/99-labo-tp05" /etc/update-motd.d/99-labo-tp05
fi

refuses=()
for service in "${SERVICES[@]}"; do
	systemctl enable "$service" > /dev/null 2>&1
	if printf '%s\n' "${redemarrer[@]}" | grep -qx "$service"; then
		systemctl restart "$service" > /dev/null 2>&1 || true
	elif ! systemctl is-active --quiet "$service"; then
		systemctl start "$service" > /dev/null 2>&1 || true
	fi
	sleep 0.3
	systemctl is-active --quiet "$service" || refuses+=("$service")
done

touch "$VAR/installe"
if [ "${#refuses[@]}" -gt 0 ]; then
	echo "   (ne démarre pas : ${refuses[*]}. Un port déjà pris ? sudo journalctl -u ${refuses[0]} -n 20)"
fi
if [ "$premiere" = 1 ]; then
	echo "   TP 5 installé : $eleve.$DOMAINE, 3 services (8080, 9000, 8125/udp), 8 tickets (sudo labo-verifier tp05)"
else
	echo "   TP 5 mis à jour, le travail de l'élève est gardé"
fi
