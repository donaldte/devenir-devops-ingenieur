# TP 2 — Mboa Market, semaine 2 : processus, systemd, paquets, journaux et disques.
# Les vérifications de chaque ticket, lancées par labo-verifier (en root).
# Une vérification réussie ne dit rien et renvoie 0 ; sinon elle écrit un
# indice (une ligne) et renvoie 1.
# shellcheck shell=bash disable=SC2034

TP_TITRE="Mboa Market · TP 2 — processus, services, paquets, journaux et disques"
APP=/srv/mboamarket
TICKETS=(
	"OPS-201|★|Le serveur rame : un processus fou|verifier_ops201"
	"OPS-202|★|Les outils de l'équipe : htop et ncdu|verifier_ops202"
	"OPS-203|★★|L'API mboa-api ne démarre plus|verifier_ops203"
	"OPS-204|★★|La sauvegarde toutes les 5 minutes|verifier_ops204"
	"OPS-205|★★|Incident : la transaction en échec|verifier_ops205"
	"OPS-206|★★★|Défi : le disque se remplit|verifier_ops206"
)

installe() { # le paquet est-il installé ?
	[ "$(dpkg-query -W -f='${Status}' "$1" 2>/dev/null)" = "install ok installed" ]
}

actif() { [ "$(systemctl is-active "$1" 2>/dev/null)" = active ]; }
existe_unite() { [ -n "$(systemctl show -p FragmentPath --value "$1" 2>/dev/null)" ]; }

verifier_ops201() {
	local pid
	pid=$(pgrep -f '^/bin/bash /usr/local/bin/mboa-miniatures' | head -n 1)
	if [ -n "$pid" ]; then
		echo "Un processus mange encore le processeur : regarde top (ou ps aux --sort=-%cpu | head), puis arrête-le proprement avec kill."
		return 1
	fi
}

verifier_ops202() {
	local paquet
	for paquet in htop ncdu; do
		installe "$paquet" || { echo "$paquet n'est pas installé : sudo apt update, puis sudo apt install."; return 1; }
	done
}

verifier_ops203() {
	local unite=mboa-api.service pid proprietaire reponse
	existe_unite "$unite" || { echo "Le service mboa-api a disparu : réinstalle le TP : sudo ./labo.sh installer tp02."; return 1; }
	if ! actif "$unite"; then
		echo "mboa-api ne tourne pas ($(systemctl is-active "$unite" 2>/dev/null)) : systemctl status mboa-api, puis sudo journalctl -u mboa-api pour trouver pourquoi."
		return 1
	fi
	if [ "$(systemctl is-enabled "$unite" 2>/dev/null)" != enabled ]; then
		echo "mboa-api tourne, mais ne redémarrera pas avec la machine : il n'est pas activé (enable)."
		return 1
	fi
	pid=$(systemctl show -p MainPID --value "$unite")
	proprietaire=$(ps -o user= -p "$pid" 2>/dev/null | tr -d ' ')
	if [ "$proprietaire" != mboa ]; then
		echo "L'API tourne sous « ${proprietaire:-?} » : elle doit tourner sous le compte de l'application, mboa."
		return 1
	fi
	reponse=$(python3 -c 'import urllib.request; print(urllib.request.urlopen("http://127.0.0.1:8080/sante", timeout=3).read().decode().strip())' 2>/dev/null)
	case "$reponse" in
	OK*) ;;
	*)
		echo "Le service tourne, mais l'API ne répond pas OK sur http://127.0.0.1:8080/sante (curl)."
		return 1
		;;
	esac
}

verifier_ops204() {
	local timer=mboa-sauvegarde.timer service=mboa-sauvegarde.service prochain maintenant source="$APP/data/commandes.csv" copie trouve=0
	[ -x /usr/local/bin/mboa-sauvegarde ] || { echo "Le script /usr/local/bin/mboa-sauvegarde n'existe pas, ou n'est pas exécutable (chmod +x)."; return 1; }
	existe_unite "$service" || { echo "Le service $service n'existe pas : crée-le dans /etc/systemd/system/."; return 1; }
	existe_unite "$timer" || { echo "Le timer $timer n'existe pas : crée-le à côté du service, du même nom."; return 1; }
	[ "$(systemctl is-enabled "$timer" 2>/dev/null)" = enabled ] || { echo "Le timer n'est pas activé : il ne repartira pas après un redémarrage (enable --now)."; return 1; }
	actif "$timer" || { echo "Le timer n'est pas démarré (systemctl list-timers ne le montre pas)."; return 1; }
	prochain=$(systemctl list-timers --all --output=json "$timer" 2>/dev/null | python3 -c 'import json, sys; t = json.load(sys.stdin); print(t[0]["next"] // 1000000 if t and t[0].get("next") else "")' 2>/dev/null)
	maintenant=$(date +%s)
	if [ -z "$prochain" ] || [ "$((prochain - maintenant))" -gt 330 ]; then
		echo "Le timer ne repasse pas dans les 5 minutes : vérifie OnCalendar avec systemd-analyze calendar."
		return 1
	fi
	if [ -z "$(journalctl _SYSTEMD_UNIT="$service" -q --no-pager -n 1 2>/dev/null)" ]; then
		echo "Le service n'a encore rien écrit dans le journal : lance-le une fois (sudo systemctl start $service), puis sudo journalctl -u $service."
		return 1
	fi
	if [ "$(systemctl show -p Result --value "$service")" != success ]; then
		echo "Le dernier passage de la sauvegarde a échoué : sudo journalctl -u $service."
		return 1
	fi
	for copie in /var/backups/mboamarket/commandes-*.csv; do
		[ -f "$copie" ] && cmp -s "$copie" "$source" && trouve=1 && break
	done
	[ "$trouve" = 1 ] || { echo "Aucune copie de commandes.csv dans /var/backups/mboamarket/ (commandes-AAAAMMJJ-HHMM.csv)."; return 1; }
}

verifier_ops205() {
	local qui maison fichier attendu numeros
	attendu=$(cat /var/lib/labo/tp02-paiement 2>/dev/null)
	[ -n "$attendu" ] || { echo "L'incident n'est pas installé sur cette machine : sudo ./labo.sh installer tp02."; return 1; }
	qui=$(eleve) || { echo "Le compte élève de cette machine n'existe pas encore : sudo ./labo.sh preparer."; return 1; }
	maison=$(getent passwd "$qui" | cut -d: -f6)
	fichier="$maison/incident-paiement.txt"
	[ -f "$fichier" ] || { echo "Écris le numéro de la transaction (TX-…) dans $fichier."; return 1; }
	numeros=$(grep -oE 'TX-[0-9]+' "$fichier" | sort -u)
	if [ -z "$numeros" ]; then
		echo "$fichier ne contient aucun numéro de transaction (TX-…)."
		return 1
	fi
	if [ "$(printf '%s\n' "$numeros" | wc -l)" -gt 1 ]; then
		echo "$fichier contient plusieurs transactions : une seule a échoué. Filtre le journal par priorité."
		return 1
	fi
	if [ "$numeros" != "$attendu" ]; then
		echo "Ce n'est pas la transaction en échec : cherche le message d'erreur (priorité err) de mboa-paiement."
		return 1
	fi
}

verifier_ops206() {
	local exports="$APP/exports" fd cible taille restants
	[ -d "$exports" ] || { echo "Le dossier $exports a disparu : il ne fallait supprimer que le coupable."; return 1; }
	if [ -n "$(find "$exports" -type f -size +50M -print -quit 2>/dev/null)" ]; then
		echo "Un très gros fichier est encore dans exports/ : du et ncdu le trouvent, même caché."
		return 1
	fi
	for fd in /proc/[0-9]*/fd/*; do
		cible=$(readlink "$fd" 2>/dev/null) || continue
		case "$cible" in
		"$exports"/*" (deleted)")
			taille=$(stat -L -c %s "$fd" 2>/dev/null || echo 0)
			if [ "${taille:-0}" -gt 52428800 ]; then
				echo "Le fichier est supprimé, mais la place n'est pas revenue : un processus le garde ouvert (sudo lsof +L1)."
				return 1
			fi
			;;
		esac
	done
	restants=$(find "$exports" -path '*/.*' -prune -o -type f -name 'export-*.csv' -print 2>/dev/null | wc -l)
	if [ "$restants" -lt 1500 ]; then
		echo "Il manque des exports ($restants sur 1500) : il ne fallait supprimer que le coupable."
		return 1
	fi
	actif mboa-indexeur.service || { echo "L'indexeur des exports (mboa-indexeur) ne tourne plus : l'application en a besoin, redémarre-le."; return 1; }
}
