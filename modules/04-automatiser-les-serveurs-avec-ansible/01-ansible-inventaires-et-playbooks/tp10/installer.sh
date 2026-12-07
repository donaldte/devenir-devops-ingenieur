#!/usr/bin/env bash
# TP 10 · Ansible : inventaires, playbooks et idempotence.
#
# Lancé en root par labo.sh (sudo ./labo.sh installer …) ; pendant la formation, par tp.sh,
# depuis l'ordinateur du formateur :
#   bash tp.sh installer tp10 [prénom…]       installe le TP, ou le met à jour sans toucher au travail de l'élève
#   bash tp.sh reinitialiser tp10 <prénom>    remet ~/tp10 et les trois machines à neuf (l'ancien ~/tp10 est mis de côté)
#
# Il installe Ansible (le paquet ansible-core d'Ubuntu) et trois petites machines à gérer : web1, web2
# et db1. Ce sont des conteneurs Docker avec un serveur SSH, joignables seulement depuis la VM
# (127.0.0.1, ports 2201, 2202 et 2203), avec le compte deploy (sudo sans mot de passe) et une clé à
# l'élève (~/.ssh/tp10_ed25519). Leurs empreintes sont déjà dans le known_hosts de l'élève.
# Le sshd et le pare-feu de la VM ne sont pas touchés. Il faut Docker (celui du projet 2).
set -euo pipefail
export LC_ALL=C.UTF-8 DEBIAN_FRONTEND=noninteractive

ici=$(cd "$(dirname "$0")" && pwd)
fichiers="$ici/fichiers"
reinitialiser=0
[ "${1:-}" = --reinitialiser ] && reinitialiser=1

LIB=/usr/local/lib/labo-tp10
VAR=/var/lib/labo-tp10
TICKETS=/srv/mboamarket/tickets
IMAGE=labo-tp10-noeud:24.04
NOEUDS="web1:2201 web2:2202 db1:2203"

erreur() {
	printf '   TP 10 : %s\n' "$*" >&2
	exit 1
}
[ "$(id -u)" -eq 0 ] || erreur "à lancer en root (tp.sh le fait pour toi)"

# Le compte de l'élève sur sa VM porte le nom de la machine (preparer.sh).
eleve=$(hostname -s)
maison=$(getent passwd "$eleve" | cut -d: -f6 || true)
[ -n "$maison" ] && [ -d "$maison" ] || erreur "le compte « $eleve » n'existe pas sur cette machine (preparer.sh est-il passé ?)"
command -v docker > /dev/null && docker info > /dev/null 2>&1 || erreur "Docker ne répond pas sur cette machine (il faut le Docker du projet 2)"

if ! command -v ansible-playbook > /dev/null; then
	echo "   TP 10 : installation d'Ansible (ansible-core)…"
	apt-get -o DPkg::Lock::Timeout=300 update -qq > /dev/null 2>&1 || true
	apt-get -o DPkg::Lock::Timeout=300 install -y -qq --no-install-recommends ansible-core > /dev/null 2>&1 ||
		erreur "apt n'a pas pu installer ansible-core (sudo apt install ansible-core)"
fi

en_eleve() { runuser -u "$eleve" -- env HOME="$maison" LC_ALL=C.UTF-8 "$@"; }

if [ "$reinitialiser" = 1 ]; then
	for n in $NOEUDS; do docker rm -f "tp10-${n%%:*}" > /dev/null 2>&1 || true; done
	if [ -d "$maison/tp10" ]; then
		mv "$maison/tp10" "$maison/tp10.avant-$(date +%Y%m%d-%H%M%S)"
	fi
	rm -f "$VAR/dernier-score"
	echo "   TP 10 remis à zéro : l'ancien ~/tp10 est mis de côté, trois machines neuves"
fi

# --------------------------------------------------------------------------- la clé de l'élève
install -d -m 700 -o "$eleve" -g "$eleve" "$maison/.ssh"
if [ ! -f "$maison/.ssh/tp10_ed25519" ]; then
	en_eleve ssh-keygen -q -t ed25519 -N "" -C "$eleve@tp10" -f "$maison/.ssh/tp10_ed25519"
fi

# --------------------------------------------------------------------------- l'image des machines
install -d -m 755 "$LIB" "$VAR"
contexte=$(mktemp -d)
cp "$fichiers/noeud/Dockerfile" "$fichiers/noeud/demarrer" "$fichiers/noeud/sshd-tp10.conf" "$contexte/"
cp "$maison/.ssh/tp10_ed25519.pub" "$contexte/authorized_keys"
if ! docker build -t "$IMAGE" "$contexte" > "$VAR/construction.log" 2>&1; then
	rm -r -- "$contexte"
	erreur "l'image des machines ne se construit pas (voir $VAR/construction.log)"
fi
rm -r -- "$contexte"

# --------------------------------------------------------------------------- les trois machines
# Déjà là : on les garde (le travail de l'élève est dessus). Absentes : on les crée.
for n in $NOEUDS; do
	nom=${n%%:*} port=${n##*:}
	if docker inspect "tp10-$nom" > /dev/null 2>&1; then
		docker start "tp10-$nom" > /dev/null
	else
		docker run -d --name "tp10-$nom" --hostname "$nom" --restart unless-stopped \
			-p "127.0.0.1:$port:22" --label labo=tp10 "$IMAGE" > /dev/null
	fi
done

# Leurs empreintes, dans le known_hosts de l'élève : ssh les connaît, sans « yes/no ».
kh="$maison/.ssh/known_hosts"
for n in $NOEUDS; do
	nom=${n%%:*} port=${n##*:}
	cle=""
	for _ in $(seq 1 30); do
		cle=$(docker exec "tp10-$nom" cat /etc/ssh/ssh_host_ed25519_key.pub 2> /dev/null | cut -d' ' -f1-2) || true
		[ -n "$cle" ] && break
		sleep 1
	done
	[ -n "$cle" ] || erreur "la machine $nom ne démarre pas (docker logs tp10-$nom)"
	if [ -f "$kh" ]; then
		en_eleve ssh-keygen -q -R "[127.0.0.1]:$port" -f "$kh" > /dev/null 2>&1 || true
	fi
	printf '[127.0.0.1]:%s %s\n' "$port" "$cle" | en_eleve tee -a "$kh" > /dev/null
done

# --------------------------------------------------------------------------- le dossier de travail
if [ ! -d "$maison/tp10" ]; then
	install -d -m 755 -o "$eleve" -g "$eleve" "$maison/tp10"
	install -m 644 -o "$eleve" -g "$eleve" "$fichiers/depart/ansible.cfg" "$fichiers/depart/motd.yml" "$maison/tp10/"
fi

# --------------------------------------------------------------------------- tickets, vérificateur
[ -d "$TICKETS" ] || install -d -m 755 "$TICKETS"
install -m 644 "$fichiers/tp10.md" "$TICKETS/tp10.md"
premiere=0
[ -f "$VAR/installe" ] || premiere=1
install -m 755 "$fichiers/verifier" "$LIB/verifier"
install -m 755 "$fichiers/labo-verifier" /usr/local/sbin/labo-verifier
printf '%s\n' "$eleve" > "$VAR/eleve"
if [ -d /etc/update-motd.d ]; then
	install -m 755 "$fichiers/99-labo-tp10" /etc/update-motd.d/99-labo-tp10
fi
touch "$VAR/installe"

if [ "$premiere" = 1 ]; then
	echo "   TP 10 installé : Ansible, les machines web1, web2 et db1, 5 tickets dans $TICKETS/tp10.md (sudo labo-verifier tp10)"
elif [ "$reinitialiser" = 0 ]; then
	echo "   TP 10 mis à jour, le travail de l'élève est gardé"
fi
