#!/usr/bin/env bash
# Projet 1 · Ton serveur durci et automatisé, en code sur GitHub.
#
# Lancé en root par labo.sh (sudo ./labo.sh installer …) ; pendant la formation, par tp.sh,
# depuis l'ordinateur du formateur :
#   bash tp.sh installer projet1 [prénom…]       installe le projet, ou le met à jour sans toucher au travail de l'élève
#   bash tp.sh reinitialiser projet1 <prénom>    remet le serveur de l'élève comme avant le projet
#
# Le projet n'installe rien sur le serveur de l'élève : c'est son dépôt GitHub qui le fait
# (/opt/serveur-durci, deployer.sh). Ce kit pose les tickets, l'accueil à la connexion, et le
# vérificateur (« sudo labo-verifier projet1 »), par le relais de /usr/local/sbin.
# Le dépôt modèle du formateur est dans fichiers/modele (compte/dépôt sur GitHub) : un élève
# qui clone le modèle au lieu de son propre dépôt est prévenu.
set -euo pipefail
export LC_ALL=C.UTF-8 DEBIAN_FRONTEND=noninteractive

ici=$(cd "$(dirname "$0")" && pwd)
fichiers="$ici/fichiers"
reinitialiser=0
[ "${1:-}" = --reinitialiser ] && reinitialiser=1

LIB=/usr/local/lib/labo-projet1
VAR=/var/lib/labo-projet1
DEPOT=/opt/serveur-durci

erreur() {
	printf '   Projet 1 : %s\n' "$*" >&2
	exit 1
}
[ "$(id -u)" -eq 0 ] || erreur "à lancer en root (tp.sh le fait pour toi)"
command -v systemctl > /dev/null || erreur "il faut systemd"

# Les outils du vérificateur.
manquants=()
command -v git > /dev/null || manquants+=(git)
command -v curl > /dev/null || manquants+=(curl)
command -v python3 > /dev/null || manquants+=(python3)
command -v openssl > /dev/null || manquants+=(openssl)
if [ "${#manquants[@]}" -gt 0 ]; then
	echo "   Projet 1 : installation de ${manquants[*]}…"
	apt-get -o DPkg::Lock::Timeout=300 update -qq > /dev/null 2>&1 || true
	apt-get -o DPkg::Lock::Timeout=300 install -y -qq --no-install-recommends "${manquants[@]}" > /dev/null 2>&1 ||
		erreur "apt n'a pas pu installer ${manquants[*]} (sudo apt install ${manquants[*]})"
fi

if [ "$reinitialiser" = 1 ]; then
	quand=$(date +%Y%m%d-%H%M%S)
	# 1. Le pare-feu d'abord : coupé, filet désarmé. Le port 22 est la porte de tout le monde.
	if command -v ufw > /dev/null; then
		ufw --force disable > /dev/null 2>&1 || true
	fi
	systemctl stop serveur-durci-filet.timer > /dev/null 2>&1 || true
	# 2. Les fichiers que le dépôt avait posés, chacun retiré seulement si le service reste valide.
	if [ -f /etc/ssh/sshd_config.d/10-serveur-durci.conf ]; then
		mv /etc/ssh/sshd_config.d/10-serveur-durci.conf "/root/10-serveur-durci.conf.avant-$quand"
		if sshd -t 2> /dev/null; then
			systemctl reload ssh > /dev/null 2>&1 || true
		else
			mv "/root/10-serveur-durci.conf.avant-$quand" /etc/ssh/sshd_config.d/10-serveur-durci.conf
		fi
	fi
	if [ -f /etc/sudoers.d/serveur-durci ]; then
		mv /etc/sudoers.d/serveur-durci "/root/sudoers-serveur-durci.avant-$quand"
	fi
	if [ -f /etc/fail2ban/jail.d/serveur-durci.local ]; then
		mv /etc/fail2ban/jail.d/serveur-durci.local "/root/fail2ban-serveur-durci.local.avant-$quand"
		systemctl reload-or-restart fail2ban > /dev/null 2>&1 || true
	fi
	if [ -f /etc/apt/apt.conf.d/52serveur-durci ]; then
		mv /etc/apt/apt.conf.d/52serveur-durci "/root/52serveur-durci.avant-$quand"
	fi
	# 3. Le dépôt du serveur et son journal : mis de côté, pas effacés.
	[ ! -d "$DEPOT" ] || mv "$DEPOT" "$DEPOT.avant-$quand"
	[ ! -f /var/log/serveur-durci.log ] || mv /var/log/serveur-durci.log "/var/log/serveur-durci.log.avant-$quand"
	rm -f /var/lib/serveur-durci/pare-feu-confirme "$VAR/dernier-score"
	rm -f "$VAR"/ci-ok-*
	echo "   Projet 1 remis à zéro : pare-feu coupé, fichiers du dépôt retirés, $DEPOT mis de côté (nginx, certificats et paquets ne bougent pas)"
fi

install -d -m 755 "$LIB" "$VAR" /opt/mboa
premiere=0
[ -f "$VAR/installe" ] || premiere=1
install -m 644 "$fichiers/TICKETS-PROJET1" /opt/mboa/TICKETS-PROJET1
install -m 755 "$fichiers/verifier" "$LIB/verifier"
install -m 755 "$fichiers/labo-verifier" /usr/local/sbin/labo-verifier
install -m 644 "$fichiers/modele" "$VAR/modele"
if [ -d /etc/update-motd.d ]; then
	install -m 755 "$fichiers/99-labo-projet1" /etc/update-motd.d/99-labo-projet1
fi
touch "$VAR/installe"

eleve=$(hostname -s)
if [ "$premiere" = 1 ]; then
	echo "   Projet 1 installé : $eleve.$(cat /etc/labo/domaine 2> /dev/null || echo formationdevops.xyz), 10 tickets (sudo labo-verifier projet1), modèle $(head -n1 "$VAR/modele")"
elif [ "$reinitialiser" = 0 ]; then
	echo "   Projet 1 mis à jour, le travail de l'élève est gardé"
fi
