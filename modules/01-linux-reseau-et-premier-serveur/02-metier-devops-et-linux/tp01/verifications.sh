# TP 1 — Mboa Market, semaine 1 : Linux, utilisateurs, groupes et droits.
# Les vérifications de chaque ticket, lancées par labo-verifier (en root).
# Une vérification réussie ne dit rien et renvoie 0 ; sinon elle écrit un
# indice (une ligne) et renvoie 1.
# shellcheck shell=bash disable=SC2034

TP_TITRE="Mboa Market · TP 1 — Linux : utilisateurs, groupes et droits"
APP=/srv/mboamarket
TICKETS=(
	"OPS-101|★|Ton journal de bord devops-journal|verifier_ops101"
	"OPS-102|★|Onboarding : amina et koffi dans le groupe equipe|verifier_ops102"
	"OPS-103|★★|Le dossier d'équipe $APP/partage|verifier_ops103"
	"OPS-104|★★|Le secret de l'application ($APP/config/.env)|verifier_ops104"
	"OPS-105|★★|Incident : les photos ne s'envoient plus|verifier_ops105"
	"OPS-106|★★★|Défi : koffi déploie avec sudo, et rien d'autre|verifier_ops106"
)

droits_autres() { # le dernier chiffre des droits : ce que les « autres » peuvent faire
	local mode
	mode=$(stat -c %a "$1")
	printf '%s' "${mode: -1}"
}

essai_ecriture() { # essai_ecriture <utilisateur> <dossier> : peut-il y créer un fichier ?
	local fichier="$2/.labo-essai-$1-$$"
	if en_tant_que "$1" touch "$fichier" >/dev/null 2>&1; then
		rm -f "$fichier"
		return 0
	fi
	return 1
}

verifier_ops101() {
	local qui maison depot origine
	if ! qui=$(eleve); then
		echo "Le compte élève de cette machine n'existe pas encore : sudo ./labo.sh preparer."
		return 1
	fi
	command -v git >/dev/null 2>&1 || { echo "git n'est pas installé : sudo apt install -y git"; return 1; }
	maison=$(getent passwd "$qui" | cut -d: -f6)
	depot="$maison/devops-journal"
	if [ ! -d "$depot/.git" ]; then
		echo "Clone ton dépôt dans ton home : cd ~ && git clone git@github.com:<ton-compte>/devops-journal.git"
		return 1
	fi
	if ! en_tant_que "$qui" git -C "$depot" log -1 >/dev/null 2>&1; then
		echo "Ton dépôt n'a encore aucun commit : note tes commandes, puis git add et git commit."
		return 1
	fi
	origine=$(en_tant_que "$qui" git -C "$depot" remote get-url origin 2>/dev/null)
	case "$origine" in
	*github.com*) ;;
	*)
		echo "Ton dépôt n'est pas relié à GitHub (git remote -v ne montre pas github.com)."
		return 1
		;;
	esac
	if ! en_tant_que "$qui" git -C "$depot" rev-parse --abbrev-ref '@{u}' >/dev/null 2>&1; then
		echo "Ta branche ne suit pas GitHub : pousse-la une fois avec git push -u origin main."
		return 1
	fi
	if [ "$(en_tant_que "$qui" git -C "$depot" rev-list --count '@{u}..HEAD' 2>/dev/null)" != 0 ]; then
		echo "Tu as des commits qui ne sont pas sur GitHub : git push. Ce qui n'est pas poussé n'existe pas."
		return 1
	fi
}

verifier_ops102() {
	local qui coquille maison
	getent group equipe >/dev/null 2>&1 || { echo "Le groupe equipe n'existe pas encore (groupadd)."; return 1; }
	for qui in amina koffi; do
		existe "$qui" || { echo "Le compte $qui n'existe pas encore (useradd)."; return 1; }
		if [ "$(id -u "$qui")" -lt 1000 ]; then
			echo "$qui est un compte système : un humain a un UID à partir de 1000 (useradd sans --system)."
			return 1
		fi
		coquille=$(getent passwd "$qui" | cut -d: -f7)
		if [ "$coquille" != /bin/bash ]; then
			echo "Le shell de $qui est « $coquille » : il faut /bin/bash (useradd -s, ou usermod -s)."
			return 1
		fi
		maison=$(getent passwd "$qui" | cut -d: -f6)
		[ -d "$maison" ] || { echo "$qui n'a pas de dossier personnel $maison (useradd -m)."; return 1; }
		[ "$(stat -c %U "$maison")" = "$qui" ] || { echo "Le dossier $maison n'appartient pas à $qui."; return 1; }
		dans_groupe "$qui" equipe || { echo "$qui n'est pas dans le groupe equipe (usermod -aG equipe $qui)."; return 1; }
	done
}

verifier_ops103() {
	local dossier="$APP/partage" droits fichier
	[ -d "$dossier" ] || { echo "Le dossier $dossier n'existe pas encore."; return 1; }
	if [ "$(stat -c %G "$dossier")" != equipe ]; then
		echo "Le dossier appartient au groupe « $(stat -c %G "$dossier") » : il doit appartenir au groupe equipe."
		return 1
	fi
	droits=$(stat -c %A "$dossier")
	case "${droits:4:3}" in
	rw[xs]) ;;
	*)
		echo "Le groupe equipe n'a pas tous les droits sur le dossier (${droits:4:3}) : il lui faut rwx."
		return 1
		;;
	esac
	if [ "$(droits_autres "$dossier")" != 0 ]; then
		echo "Les « autres » ont encore des droits ($(stat -c %a "$dossier")) : seul le groupe doit y entrer."
		return 1
	fi
	if [ ! -g "$dossier" ]; then
		echo "Les fichiers créés ne resteront pas au groupe equipe : il manque le bit setgid sur le dossier."
		return 1
	fi
	existe amina && dans_groupe amina equipe || { echo "Fais d'abord OPS-102 : l'essai se fait avec amina."; return 1; }
	fichier="$dossier/.labo-essai-amina-$$"
	if ! en_tant_que amina touch "$fichier" >/dev/null 2>&1; then
		echo "amina, du groupe equipe, n'arrive pas à écrire dans le dossier."
		return 1
	fi
	if [ "$(stat -c %G "$fichier")" != equipe ]; then
		rm -f "$fichier"
		echo "Le fichier créé par amina n'appartient pas au groupe equipe."
		return 1
	fi
	rm -f "$fichier"
	if dans_groupe jules equipe; then
		echo "jules est stagiaire : il ne doit pas être dans le groupe equipe."
		return 1
	fi
	if essai_ecriture jules "$dossier"; then
		echo "jules, qui n'est pas dans l'équipe, peut écrire dans le dossier."
		return 1
	fi
	if en_tant_que jules ls "$dossier" >/dev/null 2>&1; then
		echo "jules, qui n'est pas dans l'équipe, peut lire le dossier."
		return 1
	fi
}

verifier_ops104() {
	local fichier="$APP/config/.env"
	[ -f "$fichier" ] || { echo "$fichier a disparu : réinstalle le TP : sudo ./labo.sh installer tp01."; return 1; }
	if [ "$(stat -c %a "$fichier")" != 640 ]; then
		echo "Ses droits sont $(stat -c %a "$fichier") : il faut 640 (root lit et écrit, mboa lit, les autres rien)."
		return 1
	fi
	[ "$(stat -c %U "$fichier")" = root ] || { echo "Le fichier appartient à $(stat -c %U "$fichier") : il doit appartenir à root."; return 1; }
	if [ "$(stat -c %G "$fichier")" != mboa ]; then
		echo "Le groupe du fichier est $(stat -c %G "$fichier") : il doit être mboa, le groupe de l'application."
		return 1
	fi
	en_tant_que mboa cat "$fichier" >/dev/null 2>&1 || { echo "L'application (mboa) n'arrive plus à lire sa configuration."; return 1; }
	if en_tant_que jules cat "$fichier" >/dev/null 2>&1; then
		echo "jules peut encore lire le secret."
		return 1
	fi
}

verifier_ops105() {
	local dossier="$APP/uploads"
	[ -d "$dossier" ] || { echo "Le dossier $dossier a disparu : l'application en a besoin."; return 1; }
	if ! essai_ecriture mboa "$dossier"; then
		echo "L'application (mboa) ne peut toujours pas écrire dans uploads/ : à qui appartient le dossier (ls -ld) ?"
		return 1
	fi
	case "$(droits_autres "$dossier")" in
	2 | 3 | 6 | 7)
		echo "Tout le monde peut écrire dans uploads/ ($(stat -c %a "$dossier")) : seule l'application doit pouvoir."
		return 1
		;;
	esac
	if essai_ecriture jules "$dossier"; then
		echo "jules peut écrire dans uploads/ : seule l'application doit pouvoir."
		return 1
	fi
}

verifier_ops106() {
	local regle
	existe koffi || { echo "Fais d'abord OPS-102 : le compte koffi n'existe pas."; return 1; }
	if dans_groupe koffi sudo || dans_groupe koffi admin || dans_groupe koffi wheel; then
		echo "koffi est dans le groupe sudo : il peut tout faire en root. Retire-le du groupe."
		return 1
	fi
	visudo -c >/dev/null 2>&1 || { echo "La configuration de sudo a une erreur : lance sudo visudo -c pour la voir."; return 1; }
	regle=$(grep -lE '^[^#]*koffi.*mboa-deploy' /etc/sudoers.d/* 2>/dev/null | head -n 1)
	[ -n "$regle" ] || { echo "Aucune règle pour koffi et mboa-deploy dans /etc/sudoers.d/."; return 1; }
	if [ "$(stat -c %a "$regle")" != 440 ]; then
		echo "$regle doit être en 440, en lecture seule (sudo visudo -f le crée ainsi)."
		return 1
	fi
	if ! en_tant_que koffi sudo -n /usr/local/bin/mboa-deploy --verifier >/dev/null 2>&1; then
		echo "koffi ne peut pas lancer /usr/local/bin/mboa-deploy avec sudo sans mot de passe."
		return 1
	fi
	if en_tant_que koffi sudo -n /usr/bin/id >/dev/null 2>&1 || en_tant_que koffi sudo -n /bin/bash -c true >/dev/null 2>&1; then
		echo "koffi peut lancer d'autres commandes en root : la règle est trop large."
		return 1
	fi
}
