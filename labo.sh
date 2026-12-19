#!/usr/bin/env bash
# labo.sh : le labo de la formation « Devenir DevOps », sur ta propre machine Ubuntu 24.04.
#
#   sudo ./labo.sh preparer [prénom] [--domaine DOMAINE]   une fois : ton compte, le nom de la machine, ton domaine
#   sudo ./labo.sh installer <tp>                          installe un TP ou un projet (tp01 … tp14, projet1, projet2, projet4, projet5)
#   sudo ./labo.sh reinitialiser <tp>                      remet un TP à zéro (ton travail est mis de côté, pas effacé)
#   ./labo.sh liste                                        les TP et les projets, module par module
#
# Ensuite, sur la machine :
#   sudo labo-verifier <tp>       ton score, ticket par ticket, et ce qui manque
#   sudo labo-reinitialiser <tp>  la même remise à zéro, depuis n'importe quel dossier
#
# C'est exactement ce que faisait le formateur pendant la formation, depuis son ordinateur, avec
# « tp.sh » : ici, tout se passe sur ta machine. Le guide complet : DEMARRER.md.
set -euo pipefail
export LC_ALL=C.UTF-8

ICI=$(cd "$(dirname "$0")" && pwd)
NOM_TP='^(tp[0-9][0-9]|projet[0-9])$'
ETC=/etc/labo

if [ -t 1 ]; then
	rouge=$'\033[31m' vert=$'\033[32m' jaune=$'\033[33m' gras=$'\033[1m' gris=$'\033[2m' fin=$'\033[0m'
else
	rouge="" vert="" jaune="" gras="" gris="" fin=""
fi
erreur() {
	printf '%slabo.sh : %s%s\n' "$rouge" "$*" "$fin" >&2
	exit 1
}
info() { printf '%s\n' "$*"; }

aide() {
	sed -n '2,15p' "$0" | sed 's/^# \{0,1\}//'
	exit "${1:-0}"
}

en_root() {
	[ "$(id -u)" -eq 0 ] || erreur "lance-le avec sudo : sudo ./labo.sh $*"
}

# tp1, TP01, 1 → tp01 ; projet1 reste projet1
normaliser() {
	local n
	n=$(printf '%s' "$1" | tr '[:upper:]' '[:lower:]')
	case "$n" in
	projet[0-9]) printf '%s' "$n" ;;
	tp[0-9] | tp[0-9][0-9] | [0-9] | [0-9][0-9])
		n=${n#tp}
		printf 'tp%02d' "$((10#$n))"
		;;
	*) printf '%s' "$n" ;;
	esac
}

# Le dossier du kit d'un TP : modules/<module>/<séance>/<tp>/installer.sh
kit_de() {
	local d
	for d in "$ICI"/modules/*/*/"$1"; do
		if [ -f "$d/installer.sh" ]; then
			printf '%s' "$d"
			return 0
		fi
	done
	return 1
}

titre_de() { # titre_de <dossier du kit>
	case "$(basename "$1")" in
	tp01) echo "Mboa Market, semaine 1 : comptes, groupes, droits, sudo" ;;
	tp02) echo "Mboa Market, semaine 2 : processus, services, journaux, disques" ;;
	tp03) echo "L'atelier : Nginx, ton service systemd, deux incidents" ;;
	tp04) echo "La passerelle de déploiement (SSH) et le script des comptes (Bash)" ;;
	tp05) echo "Mboa Market en ligne : DNS, ports, reverse proxy et HTTPS" ;;
	tp06) echo "Les scripts de Mboa Market" ;;
	tp07) echo "Mboa Market en conteneurs" ;;
	tp08) echo "La boutique : réseaux, volumes, Compose" ;;
	tp09) echo "Git en équipe : branches, rebase, revert, reflog, versions" ;;
	tp10) echo "Ansible : inventaires, playbooks, idempotence" ;;
	tp11) echo "Certificats TLS : lire, surveiller, prévenir" ;;
	tp12) echo "La PKI de Mboa Market : HTTPS et mTLS" ;;
	tp13) echo "PostgreSQL en production : rôles, connexions, performances, réplication" ;;
	tp14) echo "Sauvegarder et restaurer : RPO, RTO et plan de reprise" ;;
	projet1) echo "Projet 1 · ton serveur durci et automatisé" ;;
	projet2) echo "Projet 2 · la boutique complète en Docker Compose" ;;
	projet4) echo "Projet 4 · Jenkins en HTTPS, par Ansible et GitHub Actions" ;;
	projet5) echo "Projet 5 · la PKI de ta machine, ses pipelines, et Jenkins qui insère son certificat" ;;
	*) sed -n '2s/^#[[:space:]]*//p' "$1/installer.sh" ;;
	esac
}

liste() {
	local kit tp seance module
	info "${gras}Les TP et les projets du labo${fin}"
	for kit in "$ICI"/modules/*/*/*/installer.sh; do
		tp=$(basename "$(dirname "$kit")")
		[[ $tp =~ $NOM_TP ]] || continue
		seance=$(basename "$(dirname "$(dirname "$kit")")")
		module=$(basename "$(dirname "$(dirname "$(dirname "$kit")")")")
		printf '  %s%-9s%s %s %s· module %s, séance %s%s\n' "$gras" "$tp" "$fin" "$(titre_de "$(dirname "$kit")")" "$gris" \
			"$((10#${module%%-*}))" "$((10#${seance%%-*}))" "$fin"
	done
	info ""
	info "Installer : sudo ./labo.sh installer tp01      Vérifier : sudo labo-verifier tp01"
}

eleve_de_la_machine() {
	hostname -s
}

verifier_machine() {
	command -v systemctl > /dev/null || erreur "il faut une machine avec systemd (une VM Ubuntu 24.04, pas un conteneur)"
	if [ -r /etc/os-release ]; then
		# shellcheck disable=SC1091
		. /etc/os-release
		if [ "${ID:-}" != ubuntu ] || [ "${VERSION_ID:-}" != 24.04 ]; then
			printf '%sAttention : le labo est fait pour Ubuntu 24.04 (ici : %s).%s\n' "$jaune" "${PRETTY_NAME:-inconnu}" "$fin" >&2
		fi
	fi
	local eleve
	eleve=$(eleve_de_la_machine)
	if ! getent passwd "$eleve" > /dev/null || [ "$(id -u "$eleve")" -lt 1000 ]; then
		erreur "la machine s'appelle « $eleve », mais il n'y a pas de compte « $eleve » : commence par sudo ./labo.sh preparer"
	fi
}

# ------------------------------------------------------------------ preparer
preparer() {
	local nom="" domaine="" source regle groupe cles
	while [ "$#" -gt 0 ]; do
		case "$1" in
		--domaine)
			[ "$#" -ge 2 ] || erreur "--domaine attend un nom : --domaine mondomaine.com"
			domaine=$(printf '%s' "$2" | tr '[:upper:]' '[:lower:]')
			shift 2
			;;
		--domaine=*)
			domaine=$(printf '%s' "${1#--domaine=}" | tr '[:upper:]' '[:lower:]')
			shift
			;;
		-*) erreur "option inconnue : $1" ;;
		*)
			nom=$1
			shift
			;;
		esac
	done
	source=${SUDO_USER:-}
	[ -n "$nom" ] || nom=$source
	if [ -z "$nom" ] || [ "$nom" = root ]; then
		erreur "donne ton prénom : sudo ./labo.sh preparer <prénom>"
	fi
	nom=$(printf '%s' "$nom" | tr '[:upper:]' '[:lower:]')
	[[ $nom =~ ^[a-z][a-z0-9-]{1,30}$ ]] || erreur "« $nom » : des minuscules, des chiffres et des tirets, sans accent ni espace (ex. : alice)"
	if [ -n "$domaine" ] && ! [[ $domaine =~ ^[a-z0-9]([a-z0-9-]*[a-z0-9])?(\.[a-z0-9]([a-z0-9-]*[a-z0-9])?)+$ ]]; then
		erreur "« $domaine » n'est pas un nom de domaine (ex. : mondomaine.com)"
	fi
	if getent passwd "$nom" > /dev/null && [ "$(id -u "$nom")" -lt 1000 ]; then
		erreur "« $nom » est un compte du système : choisis un autre prénom"
	fi

	# 1. Ton compte, avec sudo (comme pendant la formation).
	if ! getent passwd "$nom" > /dev/null; then
		useradd --create-home --shell /bin/bash "$nom"
		usermod -p '*' "$nom" # pas de mot de passe : on entre avec une clé
		info "   Compte créé : $nom"
		# Tes clés SSH, pour entrer directement sur ce compte.
		if [ -n "$source" ] && [ "$source" != "$nom" ]; then
			cles="$(getent passwd "$source" | cut -d: -f6)/.ssh/authorized_keys"
			if [ -f "$cles" ]; then
				install -d -m 700 -o "$nom" -g "$nom" "/home/$nom/.ssh"
				install -m 600 -o "$nom" -g "$nom" "$cles" "/home/$nom/.ssh/authorized_keys"
				info "   Tes clés SSH ouvrent aussi le compte $nom"
			fi
		fi
	fi
	groupe=sudo
	getent group sudo > /dev/null || groupe=wheel
	usermod -aG "$groupe" "$nom"
	regle="/etc/sudoers.d/90-labo-$nom"
	printf '%s ALL=(ALL) NOPASSWD:ALL\n' "$nom" > "$regle.tmp"
	chmod 440 "$regle.tmp"
	if visudo -cf "$regle.tmp" > /dev/null; then
		mv "$regle.tmp" "$regle"
	else
		rm -f "$regle.tmp"
		erreur "la règle sudo de $nom est refusée par visudo"
	fi

	# 2. La machine porte ton prénom : les TP retrouvent ainsi ton compte.
	if [ "$(hostname)" != "$nom" ]; then
		hostnamectl set-hostname "$nom" 2> /dev/null || {
			echo "$nom" > /etc/hostname
			hostname "$nom"
		}
	fi
	if grep -q '^127\.0\.1\.1[[:space:]]' /etc/hosts; then
		sed -i "s/^127\.0\.1\.1[[:space:]].*/127.0.1.1 $nom/" /etc/hosts
	else
		printf '127.0.1.1 %s\n' "$nom" >> /etc/hosts
	fi
	if [ -d /etc/cloud/cloud.cfg.d ]; then
		# Sinon cloud-init remet l'ancien nom au prochain démarrage.
		printf 'preserve_hostname: true\nmanage_etc_hosts: false\n' > /etc/cloud/cloud.cfg.d/99-labo.cfg
	fi

	# 3. Ton domaine (TP 5 et projets) : ta machine sera <prénom>.<domaine>.
	install -d -m 755 "$ETC"
	if [ -n "$domaine" ]; then
		printf '%s\n' "$domaine" > "$ETC/domaine"
	fi

	# 4. Les outils de base des TP.
	if ! command -v git > /dev/null || ! command -v curl > /dev/null; then
		apt-get update -qq > /dev/null 2>&1 || true
		DEBIAN_FRONTEND=noninteractive apt-get install -y -qq git curl > /dev/null 2>&1 || true
	fi

	# 5. Une copie de ce dépôt chez toi, si tu l'as cloné avec un autre compte.
	local maison copie
	maison=$(getent passwd "$nom" | cut -d: -f6)
	copie="$maison/$(basename "$ICI")"
	case "$ICI/" in
	"$maison"/*) ;;
	*)
		if [ ! -e "$copie" ]; then
			cp -a "$ICI" "$copie"
			chown -R "$nom:$nom" "$copie"
			info "   Ce dépôt est copié chez toi : $copie"
		fi
		;;
	esac

	info ""
	info "${vert}Ta machine est prête.${fin}"
	info "   Compte : $nom (sudo sans mot de passe)    Machine : $(hostname)"
	if [ -f "$ETC/domaine" ]; then
		info "   Domaine : $(cat "$ETC/domaine")   → ta machine : $nom.$(cat "$ETC/domaine")"
	else
		info "   Domaine : aucun pour l'instant (il en faudra un à partir du TP 5 : sudo ./labo.sh preparer --domaine mondomaine.com)"
	fi
	info ""
	info "Ensuite, travaille avec TON compte :"
	if [ "${SUDO_USER:-}" != "$nom" ]; then
		info "   sudo -iu $nom          (ou : ssh $nom@<adresse de ta machine>)"
	fi
	info "   sudo ./labo.sh installer tp01"
	info "   sudo labo-verifier tp01"
}

# ------------------------------------------------------------------ installer / reinitialiser
avertir_domaine() {
	case "$1" in
	tp05 | tp11 | projet1 | projet2 | projet4 | projet5)
		if [ ! -s "$ETC/domaine" ]; then
			printf '%sAttention : %s a besoin d'"'"'un nom de domaine qui pointe vers ta machine.%s\n' "$jaune" "$1" "$fin"
			printf '   sudo ./labo.sh preparer --domaine mondomaine.com     (le guide : docs/nom-de-domaine.md)\n'
		fi
		;;
	esac
}

DOSSIER=""
nettoyer() {
	case "$DOSSIER" in
	/tmp/labo.*) rm -rf -- "$DOSSIER" ;;
	esac
}
trap nettoyer EXIT

installer() {
	local tp option="${2:-}" kit d
	local options=()
	tp=$(normaliser "$1")
	[[ $tp =~ $NOM_TP ]] || erreur "« $1 » : donne un TP (tp01 … tp14) ou un projet (projet1, projet2, projet4, projet5). La liste : ./labo.sh liste"
	kit=$(kit_de "$tp") || erreur "pas de $tp dans ce dépôt. La liste : ./labo.sh liste"
	verifier_machine
	avertir_domaine "$tp"

	# Le même dossier que celui qu'envoyait tp.sh : le TP, le vérificateur commun, la remise à zéro.
	DOSSIER=$(mktemp -d /tmp/labo.XXXXXX)
	for d in "$ICI"/modules/*/*/*/installer.sh; do
		cp -R "$(dirname "$d")" "$DOSSIER/"
	done
	cp "$ICI/labo/labo-verifier" "$ICI/labo/labo-reinitialiser" "$DOSSIER/"
	chmod -R u+rwX,go+rX,go-w "$DOSSIER"
	[ "$option" = --reinitialiser ] && options+=(--reinitialiser)

	if [ "$option" = --reinitialiser ]; then
		printf '%s== %s : remise à zéro%s\n' "$gras" "$tp" "$fin"
	else
		printf '%s== %s%s : %s\n' "$gras" "$tp" "$fin" "$(titre_de "$kit")"
	fi
	if ! bash "$DOSSIER/$tp/installer.sh" "${options[@]}"; then
		erreur "l'installation de $tp a échoué (le message est au-dessus)"
	fi
	bash "$DOSSIER/labo-reinitialiser" --installer-kit "$DOSSIER" "$tp" > /dev/null
	info ""
	info "${vert}C'est prêt.${fin} Tes tickets s'affichent à chaque connexion (déconnecte-toi, puis reconnecte-toi)."
	info "   Vérifier ton travail : sudo labo-verifier $tp"
	info "   Recommencer de zéro  : sudo labo-reinitialiser $tp"
}

reinitialiser() {
	local tp
	tp=$(normaliser "$1")
	if [ -t 0 ]; then
		printf '%sTon travail sur %s va être mis de côté (renommé, pas effacé). Tape %s pour confirmer : %s' "$jaune" "$tp" "$tp" "$fin"
		read -r reponse
		[ "$reponse" = "$tp" ] || {
			info "Rien n'est changé."
			exit 1
		}
	fi
	installer "$tp" --reinitialiser
}

# ------------------------------------------------------------------ point d'entrée
action=${1:-}
[ -n "$action" ] || aide 1
shift
case "$action" in
preparer)
	en_root preparer "$@"
	preparer "$@"
	;;
installer)
	[ "$#" -eq 1 ] || aide 1
	en_root installer "$@"
	installer "$1"
	;;
reinitialiser)
	[ "$#" -eq 1 ] || aide 1
	en_root reinitialiser "$@"
	reinitialiser "$1"
	;;
liste) liste ;;
-h | --help | aide) aide 0 ;;
*) aide 1 ;;
esac
