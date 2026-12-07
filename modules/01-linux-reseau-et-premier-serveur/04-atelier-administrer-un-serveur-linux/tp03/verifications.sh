# TP 3 — Mboa Market, atelier du dimanche 8 novembre : administrer un serveur Linux.
# Les vérifications de chaque ticket, lancées par labo-verifier (en root).
# Une vérification réussie ne dit rien et renvoie 0 ; sinon elle écrit un
# indice (une ligne) et renvoie 1.
# Pendant l'atelier, les tickets se font un par un, tous ensemble : chacun
# passe au vert dès qu'il est fait, sans attendre les suivants.
# shellcheck shell=bash disable=SC2034

TP_TITRE="Mboa Market · TP 3 — atelier : Nginx, ton service systemd et une panne"
APP=/srv/mboamarket
SITE=$APP/site
UNITE=mboa-stock.service
MARQUE=/var/lib/labo/tp03.installe
TICKETS=(
	"OPS-301|★|Le compte de Nadia|verifier_ops301"
	"OPS-302|★|Le dossier du site|verifier_ops302"
	"OPS-303|★|Nginx sur le serveur|verifier_ops303"
	"OPS-304|★|Nadia livre la boutique|verifier_ops304"
	"OPS-305|★★|La boutique en ligne, avec ses journaux|verifier_ops305"
	"OPS-306|★|Le compte de l'API du stock|verifier_ops306"
	"OPS-307|★★|L'API du stock devient un service|verifier_ops307"
	"OPS-308|★|La preuve : systemd relance l'API|verifier_ops308"
	"OPS-309|★★|Nginx devant l'API|verifier_ops309"
	"OPS-310|★|Publier la version de novembre|verifier_ops310"
	"OPS-311|★★|Incident : les promotions en 403|verifier_ops311"
	"OPS-312|★★|Incident : le stock en 502|verifier_ops312"
	"OPS-313|★★★|Défi : corriger l'outil de publication|verifier_ops313"
	"OPS-314|★★|Le projet sur GitHub|verifier_ops314"
)

installe() { # le paquet est-il installé ?
	[ "$(dpkg-query -W -f='${Status}' "$1" 2>/dev/null)" = "install ok installed" ]
}
actif() { [ "$(systemctl is-active "$1" 2>/dev/null)" = active ]; }
existe_unite() { [ -n "$(systemctl show -p FragmentPath --value "$1" 2>/dev/null)" ]; }
publiee() { grep -q 'version novembre' /var/log/mboamarket/publications.log 2>/dev/null; }

# http <adresse> : le code HTTP sur la première ligne (0 si personne ne répond), puis la réponse.
http() {
	python3 - "$1" 2>/dev/null <<'PY'
import sys
import urllib.error
import urllib.request

ouvreur = urllib.request.build_opener(urllib.request.ProxyHandler({}))
requete = urllib.request.Request(sys.argv[1], headers={"User-Agent": "labo-verifier"})
try:
    with ouvreur.open(requete, timeout=4) as reponse:
        code, corps = reponse.status, reponse.read(65536)
except urllib.error.HTTPError as erreur:
    code, corps = erreur.code, erreur.read(65536)
except Exception:
    code, corps = 0, b""
print(code)
print(corps.decode("utf-8", "replace"))
PY
}
code_de() { printf '%s\n' "$1" | head -n 1; }
corps_de() { printf '%s\n' "$1" | tail -n +2; }

verifier_ops301() {
	local ligne
	getent group web >/dev/null || { echo "Le groupe web n'existe pas : sudo groupadd web."; return 1; }
	ligne=$(getent passwd nadia) || { echo "Le compte nadia n'existe pas : sudo useradd -m -s /bin/bash -G web nadia."; return 1; }
	[ "$(printf '%s' "$ligne" | cut -d: -f3)" -ge 1000 ] || { echo "nadia est une personne : son compte doit être un compte humain (UID 1000 ou plus), sans --system."; return 1; }
	[ -d "$(printf '%s' "$ligne" | cut -d: -f6)" ] || { echo "nadia n'a pas de dossier personnel : il fallait -m avec useradd."; return 1; }
	[ "$(printf '%s' "$ligne" | cut -d: -f7)" = /bin/bash ] || { echo "Le shell de nadia n'est pas /bin/bash : sudo usermod -s /bin/bash nadia."; return 1; }
	dans_groupe nadia web || { echo "nadia n'est pas dans le groupe web : sudo usermod -aG web nadia (sans oublier le -a)."; return 1; }
	if dans_groupe nadia sudo || dans_groupe nadia admin; then
		echo "nadia est administratrice (groupe sudo) : elle n'en a pas besoin pour modifier le site. Retire-la du groupe : sudo gpasswd -d nadia sudo."
		return 1
	fi
}

verifier_ops302() {
	local mode droits essai groupe
	existe nadia || { echo "Commence par OPS-301 : le compte nadia n'existe pas encore."; return 1; }
	[ -d "$SITE" ] || { echo "Le dossier $SITE n'existe pas : sudo mkdir $SITE."; return 1; }
	[ "$(stat -c %U "$SITE")" = root ] || { echo "$SITE appartient à $(stat -c %U "$SITE") : il doit appartenir à root, et au groupe web (sudo chown root:web $SITE)."; return 1; }
	[ "$(stat -c %G "$SITE")" = web ] || { echo "$SITE est au groupe $(stat -c %G "$SITE") : il doit être au groupe web (sudo chown root:web $SITE)."; return 1; }
	mode=$(stat -c %a "$SITE")
	droits=$((8#$mode))
	if [ $((droits & 8#070)) -ne $((8#070)) ]; then
		echo "Le groupe web n'a pas tous les droits sur $SITE ($(stat -c %A "$SITE")) : il faut rwx pour le groupe (chmod 2775)."
		return 1
	fi
	if [ $((droits & 8#002)) -ne 0 ]; then
		echo "Tout le monde peut écrire dans $SITE ($(stat -c %A "$SITE")) : les autres doivent seulement lire et traverser (chmod 2775)."
		return 1
	fi
	if [ $((droits & 8#005)) -ne $((8#005)) ]; then
		echo "Nginx ne pourra pas lire $SITE ($(stat -c %A "$SITE")) : il n'est pas dans le groupe web, les autres ont besoin de r et de x (chmod 2775)."
		return 1
	fi
	if [ $((droits & 8#2000)) -eq 0 ]; then
		echo "Le bit setgid manque sur $SITE ($(stat -c %A "$SITE")) : sans lui, les fichiers de nadia ne seront pas au groupe web (chmod 2775)."
		return 1
	fi
	essai="$SITE/.labo-verifier-$$"
	if ! en_tant_que nadia touch "$essai" 2>/dev/null; then
		echo "nadia ne peut pas créer de fichier dans $SITE : vérifie ses groupes (id nadia) et les droits du dossier."
		return 1
	fi
	groupe=$(stat -c %G "$essai")
	rm -f "$essai"
	[ "$groupe" = web ] || { echo "Un fichier créé par nadia est au groupe $groupe, pas web : le setgid manque."; return 1; }
}

verifier_ops303() {
	installe nginx || { echo "Nginx n'est pas installé : sudo apt update, puis sudo apt install -y nginx."; return 1; }
	actif nginx.service || { echo "Nginx est installé, mais ne tourne pas ($(systemctl is-active nginx 2>/dev/null)) : systemctl status nginx, puis sudo journalctl -u nginx."; return 1; }
	[ "$(systemctl is-enabled nginx 2>/dev/null)" = enabled ] || { echo "Nginx ne redémarrera pas avec la machine : sudo systemctl enable nginx."; return 1; }
	ss -Htlnp 'sport = :80' 2>/dev/null | grep -q '"nginx"' || { echo "Nginx n'écoute pas sur le port 80 : sudo ss -tlnp, puis la ligne listen de ton site."; return 1; }
	ps -o user= -C nginx 2>/dev/null | tr -d ' ' | grep -qx www-data || { echo "Les workers de Nginx ne tournent pas sous www-data : ne change pas la ligne user de /etc/nginx/nginx.conf."; return 1; }
}

verifier_ops304() {
	local fichier
	[ -d "$SITE" ] || { echo "Commence par OPS-302 : le dossier $SITE n'existe pas encore."; return 1; }
	if [ ! -f "$SITE/index.html" ]; then
		if [ -f "$SITE/site-v1/index.html" ]; then
			echo "La livraison est dans $SITE/site-v1/ : il fallait copier son contenu, avec /. à la fin de la source. sudo -u nadia mv $SITE/site-v1/* $SITE/, puis sudo rmdir $SITE/site-v1."
		else
			echo "La livraison de Nadia n'est pas dans $SITE : sudo -u nadia cp -r $APP/livraisons/site-v1/. $SITE/"
		fi
		return 1
	fi
	grep -q 'name="mboa-site"' "$SITE/index.html" || { echo "$SITE/index.html n'est pas la page de la boutique : recopie la livraison de Nadia."; return 1; }
	for fichier in style.css stock.js images/logo.svg; do
		[ -f "$SITE/$fichier" ] || { echo "Il manque $fichier dans $SITE : recopie toute la livraison, avec cp -r."; return 1; }
	done
	[ "$(stat -c %G "$SITE/index.html")" = web ] || { echo "index.html est au groupe $(stat -c %G "$SITE/index.html"), pas web : le setgid du dossier manquait pendant la copie. sudo chgrp -R web $SITE"; return 1; }
	en_tant_que nadia test -w "$SITE/index.html" 2>/dev/null || { echo "Nadia ne peut pas modifier index.html ($(stat -c '%A %U:%G' "$SITE/index.html")) : la livraison a été copiée par root. Rends-la à Nadia : sudo chown -R nadia:web $SITE/*"; return 1; }
	# Seulement la livraison de Nadia : les fichiers de novembre, c'est l'incident (OPS-311).
	for fichier in "$SITE" "$SITE/images" "$SITE/index.html" "$SITE/style.css" "$SITE/stock.js" "$SITE/images/logo.svg"; do
		if [ -d "$fichier" ]; then
			[ -n "$(find "$fichier" -maxdepth 0 -perm -o=rx)" ] || { echo "Nginx ne pourra pas entrer dans ${fichier#"$APP"/} ($(stat -c %A "$fichier")) : les autres ont besoin de r et de x."; return 1; }
		else
			[ -n "$(find "$fichier" -maxdepth 0 -perm -o=r)" ] || { echo "Nginx ne pourra pas lire ${fichier#"$SITE"/} ($(stat -c %A "$fichier")) : les autres ont besoin de r."; return 1; }
		fi
	done
}

verifier_ops305() {
	local reponse code jeton essai
	installe nginx || { echo "Commence par OPS-303 : Nginx n'est pas installé."; return 1; }
	[ -f "$SITE/index.html" ] || { echo "Commence par OPS-304 : la livraison de Nadia n'est pas dans $SITE."; return 1; }
	[ -f /etc/nginx/sites-available/mboamarket ] || { echo "Le fichier du site n'existe pas : sudo nano /etc/nginx/sites-available/mboamarket."; return 1; }
	if [ ! -L /etc/nginx/sites-enabled/mboamarket ]; then
		if [ -e /etc/nginx/sites-enabled/mboamarket ]; then
			echo "sites-enabled/mboamarket est une copie : ce doit être un lien vers sites-available (sudo ln -s)."
		else
			echo "Le site n'est pas activé : sudo ln -s /etc/nginx/sites-available/mboamarket /etc/nginx/sites-enabled/"
		fi
		return 1
	fi
	[ "$(readlink -f /etc/nginx/sites-enabled/mboamarket)" = /etc/nginx/sites-available/mboamarket ] || { echo "Le lien sites-enabled/mboamarket ne pointe pas vers /etc/nginx/sites-available/mboamarket : refais-le avec le chemin complet."; return 1; }
	[ ! -e /etc/nginx/sites-enabled/default ] || { echo "Le site default de Nginx est encore activé : sudo rm /etc/nginx/sites-enabled/default, puis sudo nginx -t."; return 1; }
	nginx -t >/dev/null 2>&1 || { echo "La configuration de Nginx a une erreur : sudo nginx -t te dit laquelle, et à quelle ligne."; return 1; }
	jeton="labo-$$-$RANDOM"
	reponse=$(http "http://127.0.0.1/?verification=$jeton")
	code=$(code_de "$reponse")
	case "$code" in
	200) ;;
	0) echo "Nginx ne répond pas sur http://localhost/ : systemctl status nginx."; return 1 ;;
	*) echo "http://localhost/ répond $code au lieu de 200 : sudo tail -n 5 /var/log/nginx/mboamarket.error.log."; return 1 ;;
	esac
	corps_de "$reponse" | grep -q 'name="mboa-site"' || { echo "Nginx répond, mais pas avec la boutique : as-tu rechargé Nginx (sudo systemctl reload nginx) ? Le root de ton site doit être $SITE."; return 1; }
	for essai in 1 2 3 4 5; do
		grep -q "$jeton" /var/log/nginx/mboamarket.access.log 2>/dev/null && break
		[ "$essai" = 5 ] && { echo "Les visites ne vont pas dans /var/log/nginx/mboamarket.access.log : vérifie la ligne access_log de ton site, puis recharge Nginx."; return 1; }
		sleep 0.3
	done
	nginx -T 2>/dev/null | grep -Eq '^[[:space:]]*error_log[[:space:]]+/var/log/nginx/mboamarket\.error\.log' || { echo "Ton site n'a pas son journal d'erreurs : ajoute la ligne error_log /var/log/nginx/mboamarket.error.log;, puis recharge."; return 1; }
}

verifier_ops306() {
	local ligne
	ligne=$(getent passwd stock) || { echo "Le compte stock n'existe pas : sudo useradd --system --no-create-home --shell /usr/sbin/nologin stock."; return 1; }
	[ "$(printf '%s' "$ligne" | cut -d: -f3)" -lt 1000 ] || { echo "stock est un compte humain (UID 1000 ou plus) : un service a un compte système. sudo userdel -r stock, puis recrée-le avec --system."; return 1; }
	case "$(printf '%s' "$ligne" | cut -d: -f7)" in
	/usr/sbin/nologin | /sbin/nologin | /bin/false | /usr/bin/false) ;;
	*) echo "Le compte stock a un vrai shell ($(printf '%s' "$ligne" | cut -d: -f7)) : un service ne se connecte pas. sudo usermod -s /usr/sbin/nologin stock."; return 1 ;;
	esac
}

verifier_ops307() {
	local pid proprietaire reponse
	existe stock || { echo "Commence par OPS-306 : le compte stock n'existe pas encore."; return 1; }
	existe_unite "$UNITE" || { echo "Le service mboa-stock n'existe pas : écris /etc/systemd/system/mboa-stock.service, puis sudo systemctl daemon-reload."; return 1; }
	actif "$UNITE" || { echo "mboa-stock ne tourne pas ($(systemctl is-active "$UNITE" 2>/dev/null)) : systemctl status mboa-stock, puis sudo journalctl -u mboa-stock -n 20."; return 1; }
	[ "$(systemctl is-enabled "$UNITE" 2>/dev/null)" = enabled ] || { echo "mboa-stock tourne, mais ne redémarrera pas avec la machine : sudo systemctl enable mboa-stock."; return 1; }
	pid=$(systemctl show -p MainPID --value "$UNITE")
	proprietaire=$(ps -o user= -p "$pid" 2>/dev/null | tr -d ' ')
	[ "$proprietaire" = stock ] || { echo "L'API tourne sous « ${proprietaire:-?} » : elle doit tourner sous son compte, stock (User=stock et Group=stock dans [Service])."; return 1; }
	reponse=$(http http://127.0.0.1:8090/stock)
	if [ "$(code_de "$reponse")" != 200 ] || ! corps_de "$reponse" | grep -q '"produits"'; then
		echo "Le service tourne, mais http://127.0.0.1:8090/stock ne répond pas : sudo journalctl -u mboa-stock -n 20."
		return 1
	fi
}

verifier_ops308() {
	local depuis=() journal
	existe_unite "$UNITE" || { echo "Commence par OPS-307 : le service mboa-stock n'existe pas encore."; return 1; }
	[ "$(systemctl show -p Restart --value "$UNITE")" != no ] || { echo "Si l'API plante, systemd ne la relancera pas : ajoute Restart=on-failure dans [Service], puis sudo systemctl daemon-reload et sudo systemctl restart mboa-stock."; return 1; }
	# Le journal depuis l'installation du TP : une preuve d'avant une remise à zéro ne compte pas.
	[ -f "$MARQUE" ] && depuis=(--since "$(date -r "$MARQUE" '+%Y-%m-%d %H:%M:%S')")
	journal=$(journalctl -u "$UNITE" "${depuis[@]}" --no-pager -q -o cat 2>/dev/null)
	printf '%s\n' "$journal" | grep -q 'status=9/KILL' || { echo "La preuve n'est pas encore faite : tue l'API comme un plantage, sudo kill -9 suivi du Main PID que donne systemctl status mboa-stock."; return 1; }
	printf '%s\n' "$journal" | grep -q 'Scheduled restart job' || { echo "L'API a été tuée, mais systemd ne l'a pas relancée : vérifie Restart=on-failure (systemctl cat mboa-stock), puis refais la preuve."; return 1; }
}

verifier_ops309() {
	local reponse code
	[ -f /etc/nginx/sites-available/mboamarket ] || { echo "Commence par OPS-305 : le site mboamarket n'existe pas encore."; return 1; }
	reponse=$(http http://127.0.0.1/api/stock)
	code=$(code_de "$reponse")
	case "$code" in
	200)
		corps_de "$reponse" | grep -q '"produits"' || { echo "http://localhost/api/stock répond, mais pas avec le stock : vérifie le proxy_pass de ta location /api/."; return 1; }
		;;
	404)
		if corps_de "$reponse" | grep -q '^introuvable'; then
			echo "La requête arrive à l'API avec le chemin /api/stock : termine proxy_pass par un / (http://127.0.0.1:8090/)."
		else
			echo "Nginx ne sait pas où envoyer /api/ (404) : ajoute la location /api/ avec proxy_pass dans ton site, puis sudo nginx -t et reload."
		fi
		return 1
		;;
	502) echo "Nginx n'arrive pas à joindre l'API (502) : tourne-t-elle (systemctl status mboa-stock) ? Le port de proxy_pass est-il 8090 ?"; return 1 ;;
	0) echo "Nginx ne répond pas sur http://localhost/ : systemctl status nginx."; return 1 ;;
	*) echo "http://localhost/api/stock répond $code au lieu de 200 : sudo tail -n 5 /var/log/nginx/mboamarket.error.log."; return 1 ;;
	esac
}

verifier_ops310() {
	publiee || { echo "La version de novembre n'est pas encore publiée : sudo mboa-publier (il refuse tant qu'OPS-301 à OPS-309 ne sont pas faits)."; return 1; }
}

verifier_ops311() {
	local code fichier
	publiee || { echo "Commence par OPS-310 : la version de novembre n'est pas encore publiée."; return 1; }
	code=$(code_de "$(http http://127.0.0.1/promo.html)")
	case "$code" in
	200) ;;
	403) echo "La page des promotions est interdite (403) : sudo tail -n 5 /var/log/nginx/mboamarket.error.log te dit ce que Nginx n'arrive pas à faire."; return 1 ;;
	*) echo "La page des promotions répond $code au lieu de 200 : sudo tail -n 5 /var/log/nginx/mboamarket.error.log."; return 1 ;;
	esac
	code=$(code_de "$(http http://127.0.0.1/images/novembre.svg)")
	[ "$code" = 200 ] || { echo "L'affiche des promotions (/images/novembre.svg) répond $code : regarde ses droits, et ceux de son dossier."; return 1; }
	fichier=$(find "$SITE" -perm -o=w ! -type l -print -quit 2>/dev/null)
	if [ -n "$fichier" ]; then
		echo "Tout le monde peut modifier ${fichier#"$SITE"/} ($(stat -c %A "$fichier")) : c'est trop. Nginx a seulement besoin de lire."
		return 1
	fi
	for fichier in "$SITE/promo.html" "$SITE/images/novembre.svg"; do
		if ! en_tant_que nadia test -w "$fichier" 2>/dev/null; then
			echo "Nginx lit ${fichier#"$SITE"/}, mais Nadia, de l'équipe web, ne peut pas le modifier ($(stat -c %A "$fichier")) : il manque un droit au groupe."
			return 1
		fi
		if [ -n "$(find "$fichier" -maxdepth 0 -perm /111)" ]; then
			echo "${fichier#"$SITE"/} est exécutable ($(stat -c %A "$fichier")) : une page ou une image n'a besoin que de r et de w."
			return 1
		fi
	done
}

verifier_ops312() {
	local reponse code
	publiee || { echo "Commence par OPS-310 : la version de novembre n'est pas encore publiée."; return 1; }
	if ! cmp -s "$APP/stock/stock.py" "$APP/livraisons/novembre/stock.py"; then
		echo "stock.py n'est plus celui de la version de novembre : on ne corrige pas le code d'une application en production, on configure son service. Remets-le : sudo cp $APP/livraisons/novembre/stock.py $APP/stock/"
		return 1
	fi
	reponse=$(http http://127.0.0.1/api/stock)
	code=$(code_de "$reponse")
	case "$code" in
	200) corps_de "$reponse" | grep -q '"novembre"' || { echo "L'API répond, mais pas en version de novembre : sudo systemctl restart mboa-stock."; return 1; } ;;
	502) echo "Le stock répond 502 : Nginx ne joint plus l'API. systemctl status mboa-stock, puis sudo journalctl -u mboa-stock -n 30 --no-pager (lis la trace par la fin)."; return 1 ;;
	0) echo "Nginx ne répond pas sur http://localhost/ : systemctl status nginx."; return 1 ;;
	*) echo "http://localhost/api/stock répond $code au lieu de 200."; return 1 ;;
	esac
	actif "$UNITE" || { echo "L'API répond, mais pas par son service (mboa-stock : $(systemctl is-active "$UNITE" 2>/dev/null)) : arrête le programme lancé à la main, et configure le service."; return 1; }
}

verifier_ops313() {
	local essai fichier
	# On répare la panne avant l'outil : l'indice de ce ticket donnerait la cause du 403.
	[ "$(code_de "$(http http://127.0.0.1/promo.html)")" = 200 ] || { echo "Commence par OPS-311 : la page des promotions ne répond pas encore 200."; return 1; }
	[ -x /usr/local/bin/mboa-publier ] || { echo "L'outil /usr/local/bin/mboa-publier a disparu, ou n'est plus exécutable : il fallait le corriger, pas le supprimer."; return 1; }
	essai=$(mktemp -d) || return 1
	if ! /usr/local/bin/mboa-publier --essai "$essai" >/dev/null 2>&1; then
		rm -rf "$essai"
		echo "sudo mboa-publier --essai ne marche plus : vérifie ton script (bash -n /usr/local/bin/mboa-publier)."
		return 1
	fi
	if [ ! -f "$essai/promo.html" ]; then
		rm -rf "$essai"
		echo "mboa-publier --essai ne publie plus le site : garde la même copie pour l'essai et pour la vraie publication."
		return 1
	fi
	# Les fichiers d'abord, puis les dossiers : l'indice montre un fichier quand il le peut.
	fichier=$( {
		find "$essai" -mindepth 1 -type f ! -perm -o=r -print -quit
		find "$essai" -mindepth 1 -type d ! -perm -o=rx -print -quit
	} | head -n 1)
	if [ -n "$fichier" ]; then
		echo "Une publication donne encore des fichiers en $(stat -c %A "$fichier") : Nginx ne pourra pas les lire. Qu'est-ce qui, dans mboa-publier, décide des droits d'un nouveau fichier ?"
		rm -rf "$essai"
		return 1
	fi
	fichier=$( {
		find "$essai" -mindepth 1 -type f -perm -o=w -print -quit
		find "$essai" -mindepth 1 -type d -perm -o=w -print -quit
	} | head -n 1)
	if [ -n "$fichier" ]; then
		echo "Une publication donne des fichiers modifiables par tout le monde ($(stat -c %A "$fichier")) : c'est trop."
		rm -rf "$essai"
		return 1
	fi
	fichier=$( {
		find "$essai" -mindepth 1 -type f ! -perm -g=w -print -quit
		find "$essai" -mindepth 1 -type d ! -perm -g=w -print -quit
	} | head -n 1)
	if [ -n "$fichier" ]; then
		echo "Nginx pourra lire, mais l'équipe web ne pourra pas modifier les fichiers publiés ($(stat -c %A "$fichier")) : il manque w au groupe."
		rm -rf "$essai"
		return 1
	fi
	rm -rf "$essai"
}

# OPS-314 : le projet de la semaine. Chaque atelier du dimanche se termine par un
# vrai projet, poussé en SSH sur le GitHub de l'élève, avec son README. Sur la
# machine du formateur, qui n'a pas de compte élève, c'est le projet de root.
PROJET=mboa-market-serveur
MODELES=$APP/modeles

# git_eleve <qui> <dépôt> <arguments de git…> : git, lancé par l'élève dans son dépôt.
git_eleve() {
	local qui="$1" depot="$2"
	shift 2
	en_tant_que "$qui" git -C "$depot" "$@"
}

# a_completer <fichier> : la première ligne qui garde un trou du modèle (rien s'il n'y en a plus).
a_completer() { grep -n -m 1 -e '<à compléter' -e '<ton-compte>' "$1" 2>/dev/null | cut -d: -f1; }

verifier_ops314() {
	local qui maison depot unite fichier titre manque presents ligne origine chemin i
	local trouve="" rapport="" candidats=()
	local sections=(
		'architecture|sch.{1,2}ma' "Architecture"
		'install|d.{1,2}plo|reproduire' "Installer sur un serveur"
		'rifi|test' "Vérifier que tout marche"
		'incident|panne|post-mortem' "L'incident du 8 novembre 2026"
		'appris|retenu|le.{1,2}ons' "Ce que j'ai appris"
	)
	publiee || { echo "Commence par OPS-310 : il n'y a pas encore eu d'incident à raconter."; return 1; }
	qui=$(eleve) || qui=root
	maison=$(getent passwd "$qui" | cut -d: -f6)
	depot="$maison/$PROJET"
	if [ ! -d "$depot/.git" ]; then
		echo "Ton projet n'existe pas encore : mkdir ~/$PROJET, puis dedans : git init -b main."
		return 1
	fi
	# 1. La configuration du serveur, telle qu'elle tourne.
	if ! cmp -s "$depot/nginx/mboamarket" /etc/nginx/sites-available/mboamarket; then
		echo "nginx/mboamarket manque dans ton projet, ou ce n'est plus le site qui tourne : cp /etc/nginx/sites-available/mboamarket ~/$PROJET/nginx/"
		return 1
	fi
	unite=$(systemctl show -p FragmentPath --value "$UNITE" 2>/dev/null)
	if [ -z "$unite" ] || ! cmp -s "$depot/systemd/$UNITE" "$unite"; then
		echo "systemd/$UNITE manque dans ton projet, ou ce n'est plus le service qui tourne : cp ${unite:-/etc/systemd/system/$UNITE} ~/$PROJET/systemd/"
		return 1
	fi
	# 2. Le post-mortem, dans docs/ : la fiche qui parle des deux symptômes, la plus récente d'abord.
	while IFS= read -r -d '' fichier; do
		fichier="${fichier#* }"
		grep -q '403' "$fichier" 2>/dev/null && grep -q '502' "$fichier" 2>/dev/null && candidats+=("$fichier")
	done < <(find "$depot/docs" -type f -name '*.md' -printf '%T@ %p\0' 2>/dev/null | sort -zrn)
	# Une fiche sans aucun des titres du modèle n'est pas un post-mortem.
	for fichier in "${candidats[@]}"; do
		manque=""
		presents=0
		for titre in 'impact' 'chronologie' 'causes? racines?' 'correction' 'pour que .*revienne'; do
			if grep -Eiq "^#{1,4}[[:space:]]*$titre" "$fichier"; then
				presents=$((presents + 1))
			elif [ -z "$manque" ]; then
				manque="$titre"
			fi
		done
		[ "$presents" -gt 0 ] || continue
		if [ -z "$manque" ]; then
			trouve="$fichier"
			break
		fi
		[ -n "$rapport" ] || rapport="$manque|$fichier"
	done
	if [ -z "$trouve" ] && [ -z "$rapport" ]; then
		echo "Pas encore de post-mortem dans docs/ : cp $MODELES/post-mortem.md ~/$PROJET/docs/post-mortem-2026-11-08.md, puis écris-le, avec les deux symptômes (le 403 et le 502)."
		return 1
	fi
	if [ -z "$trouve" ]; then
		manque="${rapport%%|*}"
		fichier="${rapport#*|}"
		case "$manque" in
		'causes? racines?') manque="Causes racines" ;;
		'pour que .*revienne') manque="Pour que ça ne revienne pas" ;;
		*) manque="${manque^}" ;;
		esac
		echo "Ton post-mortem (${fichier#"$depot"/}) n'a pas de partie « $manque » : le modèle en a cinq, chacune avec son titre ##."
		return 1
	fi
	ligne=$(a_completer "$trouve")
	if [ -n "$ligne" ]; then
		echo "Ton post-mortem (${trouve#"$depot"/}) garde un trou du modèle ligne $ligne (<à compléter …>) : remplace-le par ton texte."
		return 1
	fi
	# 3. Le README : la page d'accueil du projet sur GitHub.
	fichier="$depot/README.md"
	if [ ! -s "$fichier" ]; then
		echo "Ton projet n'a pas de README : cp $MODELES/README.md ~/$PROJET/README.md, puis complète-le."
		return 1
	fi
	grep -q '^# ' "$fichier" || { echo "Ton README n'a pas de titre : une ligne qui commence par « # », puis le nom du projet."; return 1; }
	for ((i = 0; i < ${#sections[@]}; i += 2)); do
		grep -Eiq "^#{2,4}[[:space:]].*(${sections[i]})" "$fichier" && continue
		echo "Ton README n'a pas de partie « ${sections[i + 1]} » (un titre ##) : le modèle en a une, garde-la."
		return 1
	done
	ligne=$(a_completer "$fichier")
	if [ -n "$ligne" ]; then
		echo "Ton README garde un trou du modèle ligne $ligne (<à compléter …> ou <ton-compte>) : remplace-le par ton texte."
		return 1
	fi
	# 4. Tout est enregistré dans Git.
	if ! git_eleve "$qui" "$depot" log -1 >/dev/null 2>&1; then
		echo "Ton projet n'a encore aucun commit : git add . puis git commit -m \"…\"."
		return 1
	fi
	for fichier in README.md nginx/mboamarket "systemd/$UNITE" "${trouve#"$depot"/}"; do
		if ! git_eleve "$qui" "$depot" ls-files --error-unmatch -- "$fichier" >/dev/null 2>&1; then
			echo "$fichier n'est pas enregistré dans Git : git add $fichier, git commit, puis git push."
			return 1
		fi
	done
	if [ -n "$(git_eleve "$qui" "$depot" status --porcelain 2>/dev/null)" ]; then
		echo "Ton projet a des changements qui ne sont pas enregistrés (git status) : git add ., git commit, puis git push."
		return 1
	fi
	# 5. Sur GitHub, en SSH, et poussé.
	origine=$(git_eleve "$qui" "$depot" remote get-url origin 2>/dev/null)
	case "$origine" in
	git@github.com:* | ssh://git@github.com/* | ssh://git@ssh.github.com*) ;;
	https://github.com/* | http://github.com/*)
		chemin="${origine#*github.com/}"
		echo "Ton projet est relié à GitHub en HTTPS : on pousse en SSH, avec la clé de ta VM. git remote set-url origin git@github.com:${chemin%.git}.git"
		return 1
		;;
	"")
		echo "Ton projet n'est pas relié à GitHub : crée le dépôt vide $PROJET sur GitHub, puis git remote add origin git@github.com:<ton-compte>/$PROJET.git"
		return 1
		;;
	*)
		echo "Le dépôt origin de ton projet n'est pas sur GitHub ($origine) : git remote set-url origin git@github.com:<ton-compte>/$PROJET.git"
		return 1
		;;
	esac
	if ! git_eleve "$qui" "$depot" rev-parse --abbrev-ref '@{u}' >/dev/null 2>&1; then
		echo "Ton projet n'est pas encore sur GitHub : git push -u origin main (avec -u, la première fois)."
		return 1
	fi
	if [ "$(git_eleve "$qui" "$depot" rev-list --count '@{u}..HEAD' 2>/dev/null)" != 0 ]; then
		echo "Tu as des commits qui ne sont pas sur GitHub : git push. Ce qui n'est pas poussé n'existe pas."
		return 1
	fi
}
