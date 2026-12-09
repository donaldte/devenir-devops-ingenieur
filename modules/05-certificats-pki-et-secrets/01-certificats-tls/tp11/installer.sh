#!/usr/bin/env bash
# TP 11 · Certificats TLS : lire, surveiller, prévenir.
#
# Lancé en root par labo.sh (sudo ./labo.sh installer …) ; pendant la formation, par tp.sh,
# depuis l'ordinateur du formateur :
#   bash tp.sh installer tp11 [prénom…]       installe le TP, ou le met à jour sans toucher au travail de l'élève
#   bash tp.sh reinitialiser tp11 <prénom>    remet ~/tp11 à neuf (l'ancien est mis de côté)
#
# Il pose ~/tp11 (la fiche du ticket 1, un petit projet Ansible pour le ticket 2), installe Ansible
# s'il manque (ansible-core d'Ubuntu), et démarre deux serveurs HTTPS de test, sur 127.0.0.1
# seulement : court.tp11.test:8441 (certificat qui expire dans 10 jours) et long.tp11.test:8442
# (dans 90 jours). Le sshd et le pare-feu de la VM ne sont pas touchés.
set -euo pipefail
export LC_ALL=C.UTF-8 DEBIAN_FRONTEND=noninteractive

ici=$(cd "$(dirname "$0")" && pwd)
fichiers="$ici/fichiers"
reinitialiser=0
[ "${1:-}" = --reinitialiser ] && reinitialiser=1

LIB=/usr/local/lib/labo-tp11
VAR=/var/lib/labo-tp11
TICKETS=/srv/mboamarket/tickets
DOMAINE=$(cat /etc/labo/domaine 2> /dev/null || echo formationdevops.xyz)

erreur() {
	printf '   TP 11 : %s\n' "$*" >&2
	exit 1
}
[ "$(id -u)" -eq 0 ] || erreur "à lancer en root (tp.sh le fait pour toi)"

# Le compte de l'élève sur sa VM porte le nom de la machine (preparer.sh).
eleve=$(hostname -s)
maison=$(getent passwd "$eleve" | cut -d: -f6 || true)
if [ -z "$maison" ] || [ ! -d "$maison" ]; then
	erreur "le compte « $eleve » n'existe pas sur cette machine (preparer.sh est-il passé ?)"
fi

# --------------------------------------------------------------------------- les paquets
manque=()
command -v openssl > /dev/null || manque+=(openssl)
command -v ansible-playbook > /dev/null || manque+=(ansible-core)
if [ ! -d /etc/cron.d ] || ! command -v cron > /dev/null; then manque+=(cron); fi
if [ "${#manque[@]}" -gt 0 ]; then
	echo "   TP 11 : installation de ${manque[*]}…"
	apt-get -o DPkg::Lock::Timeout=300 update -qq > /dev/null 2>&1 || true
	apt-get -o DPkg::Lock::Timeout=300 install -y -qq --no-install-recommends "${manque[@]}" > /dev/null 2>&1 ||
		erreur "apt n'a pas pu installer ${manque[*]} (sudo apt install ${manque[*]})"
fi

if [ "$reinitialiser" = 1 ]; then
	quand=$(date +%Y%m%d-%H%M%S)
	if [ -d "$maison/tp11" ]; then
		mv "$maison/tp11" "$maison/tp11.avant-$quand"
	fi
	# Ce que le rôle de l'élève a déployé : mis de côté, pas effacé.
	for f in /usr/local/bin/alerte-certificats /etc/alerte-certificats.conf /etc/cron.d/alerte-certificats; do
		if [ -e "$f" ]; then
			install -d -m 700 "$VAR/avant-$quand"
			mv "$f" "$VAR/avant-$quand/"
		fi
	done
	rm -f "$VAR/dernier-score"
	echo "   TP 11 remis à zéro : l'ancien ~/tp11 et les fichiers déployés sont mis de côté"
fi

# --------------------------------------------------------------------------- le dossier de travail
if [ ! -d "$maison/tp11" ]; then
	cp -R "$fichiers/depart" "$maison/tp11"
	sed -i "s/@ELEVE@/$eleve/g; s/@DOMAINE@/$DOMAINE/g" \
		"$maison/tp11/fiche.txt" "$maison/tp11/roles/certificats/defaults/main.yml"
	chown -R "$eleve:$eleve" "$maison/tp11"
	find "$maison/tp11" -type d -exec chmod 755 {} +
	find "$maison/tp11" -type f -exec chmod 644 {} +
fi

# --------------------------------------------------------------------------- les serveurs de test
install -d -m 755 "$LIB" "$VAR"
install -m 755 "$fichiers/serveurs-de-test" "$LIB/serveurs-de-test"
for nom in court:8441 long:8442; do
	n=${nom%%:*} port=${nom##*:}
	cat > "/etc/systemd/system/labo-tp11-$n.service" << SERVICE
[Unit]
Description=TP 11 : serveur HTTPS de test $n.tp11.test:$port
After=network.target

[Service]
ExecStart=/usr/bin/openssl s_server -quiet -www -accept 127.0.0.1:$port -cert $LIB/test/$n.pem -key $LIB/test/$n.key
DynamicUser=yes
Restart=always

[Install]
WantedBy=multi-user.target
SERVICE
done
systemctl daemon-reload
systemctl enable --quiet labo-tp11-court labo-tp11-long
"$LIB/serveurs-de-test" || erreur "les serveurs de test ne démarrent pas (systemctl status labo-tp11-court)"

# --------------------------------------------------------------------------- tickets, vérificateur
[ -d "$TICKETS" ] || install -d -m 755 "$TICKETS"
sed "s/formationdevops\.xyz/$DOMAINE/g" "$fichiers/tp11.md" > "$TICKETS/tp11.md"
chmod 644 "$TICKETS/tp11.md"
premiere=0
[ -f "$VAR/installe" ] || premiere=1
install -m 755 "$fichiers/verifier" "$LIB/verifier"
install -m 755 "$fichiers/labo-verifier" /usr/local/sbin/labo-verifier
printf '%s\n' "$eleve" > "$VAR/eleve"
if [ -d /etc/update-motd.d ]; then
	install -m 755 "$fichiers/99-labo-tp11" /etc/update-motd.d/99-labo-tp11
fi
touch "$VAR/installe"

if [ "$premiere" = 1 ]; then
	echo "   TP 11 installé : ~/tp11, deux serveurs de test, 2 tickets dans $TICKETS/tp11.md (sudo labo-verifier tp11)"
elif [ "$reinitialiser" = 0 ]; then
	echo "   TP 11 mis à jour, le travail de l'élève est gardé"
fi
