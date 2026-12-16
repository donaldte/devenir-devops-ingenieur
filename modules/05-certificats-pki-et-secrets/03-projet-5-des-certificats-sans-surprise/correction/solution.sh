#!/usr/bin/env bash
# correction/solution.sh : le projet 5 joué sur ta machine, avec ton compte (pas en root), dans
# l'ordre des étapes. Pour tout rejouer, ou pour répéter avant de le montrer.
#
#   bash solution.sh pki          P5-01, P5-02 : la PKI installée, puis créée (demande la phrase de passe)
#   bash solution.sh depot        P5-03, la moitié Git : ~/mboa-pki commité, puis sur GitHub (gh)
#   bash solution.sh builds       P5-04, P5-05 : quatre builds de pki-emettre, par l'API de Jenkins
#   bash solution.sh ansible      P5-06 : mboa-jenkins modifié, ansible-playbook, commit, push
#   bash solution.sh revocation   P5-07, P5-08 : pki-revoquer (confirmé par l'API), puis l'incident
#   bash solution.sh renouveler   P5-09
#   bash solution.sh tout         tout, dans l'ordre, avec une pause pour la partie Jenkins de P5-03
#
# Ce qu'il ne fait pas : dans Jenkins, les plugins et les deux jobs (P5-03, la démo), et la racine sur
# ton poste (P5-05). Il attend le projet installé (sudo ./labo.sh installer projet5) et le projet 4 fait.
# Le mot de passe admin de Jenkins est demandé une fois (ou JENKINS_MDP dans l'environnement).
# shellcheck disable=SC2088  # « ~/mboa-pki » : du texte affiché, pas un chemin à développer
set -euo pipefail
export LC_ALL=C.UTF-8

ici=$(cd "$(dirname "$0")" && pwd)
moi=$(id -un)
nom=$(hostname -s)
domaine=$(cat /etc/labo/domaine 2> /dev/null || echo formationdevops.xyz)
JENKINS_NOM="jenkins.$nom.$domaine"
JENKINS=https://127.0.0.1:8443
REFERENCE=/srv/mboamarket/projet5/mboa-jenkins

erreur() {
	printf 'solution.sh : %s\n' "$*" >&2
	exit 1
}
titre() { printf '\n== %s\n' "$*"; }
[ "$(id -u)" -ne 0 ] || erreur "lance-le avec ton compte, pas en root (il utilise sudo quand il faut)"
[ -d "$HOME/mboa-pki" ] || erreur "~/mboa-pki manque : sudo ./labo.sh installer projet5, depuis le dossier du dépôt"

# --------------------------------------------------------------- l'API de Jenkins
JAR=""
CRUMB=""
jenkins_connexion() {
	[ -n "$CRUMB" ] && return 0
	if [ -z "${JENKINS_MDP:-}" ]; then
		read -rsp "Mot de passe du compte admin de Jenkins : " JENKINS_MDP
		echo
	fi
	JAR=$(mktemp)
	trap 'rm -f "$JAR"' EXIT
	CRUMB=$(curl -sS -k --noproxy '*' -u "admin:$JENKINS_MDP" -c "$JAR" -b "$JAR" "$JENKINS/crumbIssuer/api/json" |
		python3 -c 'import json, sys; d = json.load(sys.stdin); print(d["crumbRequestField"] + ":" + d["crumb"])') ||
		erreur "Jenkins refuse la connexion : le mot de passe admin ?"
}
jenkins_get() { curl -sS -k --noproxy '*' -u "admin:$JENKINS_MDP" -c "$JAR" -b "$JAR" "$@"; }
jenkins_post() { curl -sS -k --noproxy '*' -u "admin:$JENKINS_MDP" -c "$JAR" -b "$JAR" -H "$CRUMB" -X POST "$@"; }
json() { python3 -c "import json, sys; d = json.load(sys.stdin); print($1)"; }

build() { # build JOB PARAMÈTRE=VALEUR… : lance un build, confirme pki-revoquer, attend la fin
	local job=$1 entete file numero="" resultat="" code p
	shift
	local donnees=()
	for p in "$@"; do donnees+=(--data-urlencode "$p"); done
	jenkins_connexion
	entete=$(jenkins_post -D - -o /dev/null "$JENKINS/job/$job/buildWithParameters" "${donnees[@]}")
	file=$(grep -io '/queue/item/[0-9]*/' <<< "$entete" | head -n 1)
	[ -n "$file" ] || erreur "Jenkins refuse de lancer $job : le job existe-t-il, avec ses paramètres (P5-03, un Build Now) ?"
	for _ in $(seq 90); do
		numero=$(jenkins_get "$JENKINS${file}api/json" | json 'd["executable"]["number"] if d.get("executable") else ""' 2> /dev/null || true)
		[ -n "$numero" ] && break
		sleep 2
	done
	[ -n "$numero" ] || erreur "$job attend un exécuteur depuis trois minutes (Built-In Node : Number of executors ?)"
	if [ "$job" = pki-revoquer ]; then
		# La confirmation : le bouton Révoquer de l'étape Confirmer.
		for _ in $(seq 60); do
			code=$(jenkins_post -o /dev/null -w '%{http_code}' "$JENKINS/job/$job/$numero/input/Confirmer/proceedEmpty")
			case "$code" in 200 | 302 | 303) break ;; esac
			[ "$(jenkins_get "$JENKINS/job/$job/$numero/api/json" | json 'd["building"]' 2> /dev/null || true)" = True ] || break
			sleep 2
		done
	fi
	for _ in $(seq 150); do
		resultat=$(jenkins_get "$JENKINS/job/$job/$numero/api/json" | json '"" if d["building"] else d["result"]' 2> /dev/null || true)
		[ -n "$resultat" ] && break
		sleep 2
	done
	printf '   %s #%s : %s   (%s/job/%s/%s/console)\n' "$job" "$numero" "${resultat:-pas fini}" "https://$JENKINS_NOM:8443" "$job" "$numero"
	[ "$resultat" = SUCCESS ]
}

ansible_deployer() {
	[ -x "$HOME/ansible-venv/bin/ansible-playbook" ] || erreur "~/ansible-venv manque (le projet 4)"
	echo "   ansible-playbook site.yml : le mot de passe du coffre…"
	(cd "$HOME/mboa-jenkins" && "$HOME/ansible-venv/bin/ansible-playbook" site.yml --ask-vault-pass)
}

curl_crl() { # le Jenkins vu d'ici, avec la racine et la CRL de la PKI
	curl -sS -o /dev/null -w '%{http_code}' --noproxy '*' --resolve "$JENKINS_NOM:8443:127.0.0.1" \
		--cacert /srv/pki/publics/racine.crt --crlfile /srv/pki/publics/crl.pem "https://$JENKINS_NOM:8443/login" 2>&1 || true
}

# --------------------------------------------------------------- les étapes
etape_pki() {
	titre "P5-01 · la PKI sur la machine"
	(cd "$HOME/mboa-pki" && sudo ./installer)
	titre "P5-02 · la racine et l'intermédiaire"
	if sudo test -f /srv/pki/racine/racine.crt; then
		echo "   la PKI existe déjà : rien à créer"
	else
		sudo pki-init
	fi
}

etape_depot() {
	titre "P5-03 · ~/mboa-pki dans Git, puis sur GitHub"
	cd "$HOME/mboa-pki"
	[ -d .git ] || git init -q -b main
	git add -A
	git diff --cached --quiet || git commit -q -m "La PKI de Mboa Market et ses pipelines"
	if ! git remote get-url origin > /dev/null 2>&1; then
		command -v gh > /dev/null || erreur "gh n'est pas installé : crée le dépôt mboa-pki (public) sur GitHub, puis git remote add origin … && git push -u origin main"
		gh repo create mboa-pki --public --source . --push
	else
		git push -q
	fi
	echo "   Dans Jenkins, Repository URL : $(git remote get-url origin)"
	echo "   (Manage Jenkins → Plugins : Pipeline, Git, Pipeline Graph View ; puis les jobs pki-emettre et pki-revoquer)"
}

etape_builds() {
	titre "P5-04 · trois types, par le pipeline"
	build pki-emettre CN=web.mboa.internal SAN=DNS:www.mboa.internal TYPE=serveur DUREE=30 RENOUVELER=true
	build pki-emettre "CN=$nom" TYPE=client DUREE=7 RENOUVELER=false P12=moderne MOT_DE_PASSE_P12=demonstration-p12
	build pki-emettre CN=sauvegardes TYPE=donnees DUREE=365 RENOUVELER=false
	echo "   et une demande refusée (attendu : FAILURE, à l'étape Valider) :"
	build pki-emettre CN=www.google.com TYPE=serveur || true
	titre "P5-05 · le certificat de Jenkins"
	build pki-emettre "CN=$JENKINS_NOM" TYPE=serveur DUREE=90 RENOUVELER=true
	sudo pki-lister
}

etape_ansible() {
	titre "P5-06 · mboa-jenkins : Ansible insère"
	[ -d "$HOME/mboa-jenkins/.git" ] || erreur "~/mboa-jenkins n'est pas un dépôt Git (le projet 4)"
	cd "$HOME/mboa-jenkins"
	git rm -q -r --ignore-unmatch autorite.yml pki
	# group_vars : les variables de l'autorité partent, celle de la livraison arrive.
	sed -i "/^# L'autorité de certification de Mboa Market/d; /^jenkins_ca_certificat:/d; /^jenkins_ca_cle:/d" group_vars/all/main.yml
	if ! grep -q '^jenkins_certificat_dossier:' group_vars/all/main.yml; then
		cat >> group_vars/all/main.yml << 'FIN'
# Le certificat de Jenkins : émis par la PKI de la machine (pipeline pki-emettre), livré ici.
# Ansible ne fait que l'insérer dans le keystore.
jenkins_certificat_dossier: "/srv/pki/emis/{{ jenkins_domaine }}"
FIN
	fi
	cp "$ici/mboa-jenkins/roles/jenkins/defaults/main.yml" roles/jenkins/defaults/main.yml
	cp "$ici/mboa-jenkins/roles/jenkins/tasks/certificat.yml" roles/jenkins/tasks/certificat.yml
	cp "$REFERENCE"/roles/jenkins/molecule/default/*.yml roles/jenkins/molecule/default/
	cp "$REFERENCE/.github/workflows/ci.yml" .github/workflows/ci.yml
	git status --short
	ansible_deployer
	git add -A
	git diff --cached --quiet || git commit -q -m "Le certificat de Jenkins vient de la PKI : Ansible l'insère"
	git push -q
	echo "   Jenkins sert maintenant :"
	timeout 15 openssl s_client -connect 127.0.0.1:8443 -servername "$JENKINS_NOM" -verify_hostname "$JENKINS_NOM" \
		-CAfile /srv/pki/publics/racine.crt < /dev/null 2>/dev/null | grep -E "^ ?[0-9] s:|Verify return code"
}

etape_revocation() {
	titre "P5-07 · le pipeline de révocation"
	build pki-revoquer "CN=$nom" RAISON=affiliationChanged
	titre "P5-08 · l'incident : la clé de Jenkins a fuité"
	build pki-revoquer "CN=$JENKINS_NOM" RAISON=keyCompromise
	echo "   curl avec la CRL, avant (attendu : 000, certificate revoked) : $(curl_crl | tail -n 1)"
	build pki-emettre "CN=$JENKINS_NOM" TYPE=serveur DUREE=90 RENOUVELER=true
	ansible_deployer
	echo "   curl avec la CRL, après (attendu : 200) : $(curl_crl | tail -n 1)"
}

etape_renouveler() {
	titre "P5-09 · le renouvellement"
	sudo pki-renouveler --essai
	sudo systemctl start pki-renouveler.service
	sudo pki-renouveler --forcer web.mboa.internal | tail -n 2
	systemctl list-timers pki-renouveler.timer --no-pager | head -n 3
}

case "${1:-}" in
pki) etape_pki ;;
depot) etape_depot ;;
builds) etape_builds ;;
ansible) etape_ansible ;;
revocation) etape_revocation ;;
renouveler) etape_renouveler ;;
tout)
	etape_pki
	etape_depot
	read -rp $'\nÀ toi dans Jenkins (P5-03) : les plugins, les deux jobs, un « Build Now » chacun. Puis Entrée… ' _
	etape_builds
	etape_ansible
	etape_revocation
	etape_renouveler
	;;
*)
	sed -n '2,16p' "$0" | sed 's/^# \{0,1\}//'
	exit 1
	;;
esac
titre "Le vérificateur"
sudo labo-verifier projet5 || true
echo "(utilisateur $moi, machine $nom)"
