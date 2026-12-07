#!/usr/bin/env bash
# TP 4 · Mboa Market : la passerelle de déploiement (SSH) et le script des comptes (Bash).
#
# Lancé en root par labo.sh (sudo ./labo.sh installer …) ; pendant la formation, par tp.sh,
# depuis l'ordinateur du formateur :
#   bash tp.sh installer tp04 [prénom…]       installe le TP, ou le met à jour sans toucher au travail de l'élève
#   bash tp.sh reinitialiser tp04 <prénom>    remet le TP de l'élève à zéro
#
# Le serveur SSH de la machine (port 22) n'est jamais touché : le TP a sa propre
# passerelle, un deuxième sshd qui n'écoute que sur 127.0.0.1, port 2222.
# labo-verifier non plus : « labo-verifier tp04 » passe par un relais posé dans
# /usr/local/sbin, qui laisse les autres TP au labo-verifier d'avant.
set -euo pipefail
export LC_ALL=C.UTF-8

ici=$(cd "$(dirname "$0")" && pwd)
fichiers="$ici/fichiers"
reinitialiser=0
[ "${1:-}" = --reinitialiser ] && reinitialiser=1

ETC=/etc/mboa/passerelle
LIB=/usr/local/lib/labo-tp04
VAR=/var/lib/labo-tp04
SERVICE=mboa-passerelle
EQUIPE=(awa koffi nadia bertrand)
TESTS=(mboa-test-a mboa-test-b mboa-test-c mboa-test-z)

erreur() {
	printf '   TP 4 : %s\n' "$*" >&2
	exit 1
}
[ "$(id -u)" -eq 0 ] || erreur "à lancer en root (tp.sh le fait pour toi)"
[ -x /usr/sbin/sshd ] || erreur "OpenSSH server est absent (apt install openssh-server)"
command -v ssh-keygen > /dev/null || erreur "ssh-keygen est absent (apt install openssh-client)"
command -v systemctl > /dev/null || erreur "il faut systemd"

# Un compte que le TP ne supprime jamais : root, l'élève de la machine, un administrateur,
# ou un compte qui existait avant la première installation du TP.
protege() {
	local login="$1"
	[ "$login" = root ] && return 0
	[ "$login" = "$(hostname -s)" ] && return 0
	grep -qx "$login" "$VAR/comptes-d-avant" 2> /dev/null && return 0
	id -nG "$login" 2> /dev/null | tr ' ' '\n' | grep -qxE 'sudo|admin|wheel' && return 0
	return 1
}

supprimer_compte() {
	local login="$1"
	getent passwd "$login" > /dev/null || return 0
	protege "$login" && return 0
	pkill -KILL -u "$login" 2> /dev/null || true
	userdel -r "$login" > /dev/null 2>&1 || true
	if getent passwd "$login" > /dev/null; then
		echo "   (le compte $login n'a pas pu être supprimé)"
	fi
}

if [ "$reinitialiser" = 1 ]; then
	systemctl disable --now "$SERVICE" > /dev/null 2>&1 || true
	for login in deploy "${EQUIPE[@]}" "${TESTS[@]}" stagiaire; do
		supprimer_compte "$login"
	done
	# deploy existait avant le TP (un TP d'avant ?) : on lui retire seulement la clé de la CI.
	if getent passwd deploy > /dev/null && [ -f /home/deploy/.ssh/authorized_keys ] && [ -f "$VAR/ci_ed25519.pub" ]; then
		cle=$(awk '{print $2}' "$VAR/ci_ed25519.pub")
		grep -vF "$cle" /home/deploy/.ssh/authorized_keys > "$VAR/ak.tmp" || true
		cat "$VAR/ak.tmp" > /home/deploy/.ssh/authorized_keys
		rm -f "$VAR/ak.tmp"
	fi
	if getent group mboa > /dev/null && ! grep -qx mboa "$VAR/groupes-d-avant" 2> /dev/null; then
		groupdel mboa 2> /dev/null || true
	fi
	# La clé d'hôte de la passerelle reste : sinon « REMOTE HOST IDENTIFICATION HAS CHANGED ».
	rm -rf /etc/mboa/passerelle/sshd_config.d
	rm -f /etc/mboa/passerelle/sshd_config /opt/mboa/equipe.txt /opt/mboa/cles/ci.pub /opt/mboa/TICKETS-TP4 /usr/local/bin/mboa-comptes
	rm -f /var/lib/labo-tp04/ci_ed25519 /var/lib/labo-tp04/ci_ed25519.pub \
		/var/lib/labo-tp04/stagiaire_ed25519 /var/lib/labo-tp04/stagiaire_ed25519.pub \
		/var/lib/labo-tp04/dernier-score /var/lib/labo-tp04/installe
	echo "   TP 4 remis à zéro"
fi

install -d -m 700 "$VAR"
premiere=0
[ -f "$VAR/installe" ] || premiere=1

# À la toute première installation : ce qui existe déjà ne sera jamais supprimé par le TP.
if [ ! -f "$VAR/comptes-d-avant" ]; then
	for login in deploy stagiaire "${EQUIPE[@]}"; do
		if getent passwd "$login" > /dev/null; then echo "$login"; fi
	done > "$VAR/comptes-d-avant"
	if getent group mboa > /dev/null; then echo mboa; fi > "$VAR/groupes-d-avant"
fi

# La passerelle : sa clé d'hôte, sa configuration (réglée « pour que ça marche »), son service.
install -d -m 755 /etc/mboa "$ETC" "$ETC/sshd_config.d"
if [ ! -f "$ETC/ssh_host_ed25519_key" ]; then
	ssh-keygen -q -t ed25519 -N '' -C "passerelle-mboa@$(hostname -s)" -f "$ETC/ssh_host_ed25519_key"
fi
if [ "$premiere" = 1 ]; then
	install -m 644 "$fichiers/sshd_config" "$ETC/sshd_config"
	install -m 600 "$fichiers/50-cloud-init.conf" "$ETC/sshd_config.d/50-cloud-init.conf"
fi

if ! cmp -s "$fichiers/$SERVICE.service" "/etc/systemd/system/$SERVICE.service"; then
	install -m 644 "$fichiers/$SERVICE.service" "/etc/systemd/system/$SERVICE.service"
	systemctl daemon-reload
fi

# La CI : sa paire de clés. La privée reste à root (sur une vraie CI, elle serait dans un coffre).
install -d -m 755 /opt/mboa /opt/mboa/cles
if [ ! -f "$VAR/ci_ed25519" ]; then
	ssh-keygen -q -t ed25519 -N '' -C "ci@mboa-market" -f "$VAR/ci_ed25519"
fi
install -m 644 "$VAR/ci_ed25519.pub" /opt/mboa/cles/ci.pub

# stagiaire : un compte avec une clé qui marche partout ; la passerelle devra le refuser (OPS-404).
if ! getent passwd stagiaire > /dev/null; then
	useradd -m -s /bin/bash -c "Stagiaire de Mboa Market (TP 4)" stagiaire
fi
if [ ! -f "$VAR/stagiaire_ed25519" ]; then
	ssh-keygen -q -t ed25519 -N '' -C "stagiaire@mboa-market" -f "$VAR/stagiaire_ed25519"
fi
groupe=$(id -gn stagiaire)
install -d -m 700 -o stagiaire -g "$groupe" /home/stagiaire/.ssh
cle=$(cat "$VAR/stagiaire_ed25519.pub")
if ! grep -qxF "$cle" /home/stagiaire/.ssh/authorized_keys 2> /dev/null; then
	printf '%s\n' "$cle" >> /home/stagiaire/.ssh/authorized_keys
fi
chown stagiaire:"$groupe" /home/stagiaire/.ssh/authorized_keys
chmod 600 /home/stagiaire/.ssh/authorized_keys

# Le travail de l'élève : posé une fois, jamais écrasé par une mise à jour.
if [ "$premiere" = 1 ]; then
	install -m 644 "$fichiers/equipe.txt" /opt/mboa/equipe.txt
	install -m 755 "$fichiers/mboa-comptes" /usr/local/bin/mboa-comptes
fi

# Ce qui n'est pas à l'élève : remis à jour à chaque installation.
install -m 755 "$fichiers/mboa-deployer" /usr/local/bin/mboa-deployer
install -m 644 "$fichiers/TICKETS-TP4" /opt/mboa/TICKETS-TP4
install -d -m 755 "$LIB"
install -m 755 "$fichiers/verifier" "$LIB/verifier"
install -m 755 "$fichiers/labo-verifier" /usr/local/sbin/labo-verifier
if [ -d /etc/update-motd.d ]; then
	install -m 755 "$fichiers/99-labo-tp04" /etc/update-motd.d/99-labo-tp04
fi

systemctl enable "$SERVICE" > /dev/null 2>&1
if ! systemctl is-active --quiet "$SERVICE"; then
	if [ "$premiere" = 1 ]; then
		systemctl start "$SERVICE" || erreur "la passerelle ne démarre pas : journalctl -u $SERVICE"
	elif ! systemctl start "$SERVICE" 2> /dev/null; then
		echo "   (la passerelle est arrêtée : sa configuration est refusée. C'est le travail de l'élève : rien n'est changé)"
	fi
fi

touch "$VAR/installe"
if [ "$premiere" = 1 ]; then
	echo "   TP 4 installé : passerelle $SERVICE sur 127.0.0.1:2222, 8 tickets (sudo labo-verifier tp04)"
else
	echo "   TP 4 mis à jour, le travail de l'élève est gardé"
fi
