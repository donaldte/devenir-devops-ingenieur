#!/usr/bin/env bash
# Installe le TP 2 (Mboa Market, semaine 2) sur une machine du labo, en root.
#
#   bash installer.sh                 installe, ou met à jour sans toucher au travail de l'élève
#   bash installer.sh --reinitialiser remet le TP à zéro : efface le travail de l'élève sur ce TP
#
# Ce qui est posé la première fois (les incidents de la semaine) :
#   - mboa-miniatures, un processus qui mange le processeur (OPS-201) ;
#   - l'API /srv/mboamarket/app/api.py et son service mboa-api, avec deux erreurs (OPS-203) ;
#   - les commandes à sauvegarder : /srv/mboamarket/data/commandes.csv (OPS-204) ;
#   - une erreur du module de paiement, au milieu de ses messages dans le journal (OPS-205) ;
#   - le dossier exports/, un gros fichier caché et l'indexeur qui le garde ouvert (OPS-206).
# À chaque fois : les tickets, le message de connexion et labo-verifier.
# Le travail du TP 1 et le devops-journal de l'élève ne sont jamais touchés.

set -euo pipefail
umask 022
ICI=$(cd "$(dirname "$0")" && pwd)
FICHIERS="$ICI/fichiers"
APP=/srv/mboamarket
ETAT=/var/lib/labo
MARQUE="$ETAT/tp02.installe"
EXPORTS="$APP/exports"
GROS="$EXPORTS/2026-03/.tmp/rapport annuel (copie).csv"
SAUVEGARDES=/var/backups/mboamarket

if [ "$(id -u)" -ne 0 ]; then
	echo "installer.sh : à lancer en root." >&2
	exit 1
fi
reinitialiser=0
[ "${1:-}" = --reinitialiser ] && reinitialiser=1
command -v systemctl >/dev/null 2>&1 || { echo "installer.sh : cette machine n'a pas systemd." >&2; exit 1; }

eleve() { # le compte de l'élève : celui qui porte le nom de la machine
	local nom
	nom=$(hostname)
	getent passwd "$nom" >/dev/null 2>&1 && printf '%s' "$nom"
}

# --------------------------------------------------------------------------
# Remise à zéro : le travail de l'élève sur ce TP disparaît
# --------------------------------------------------------------------------
if [ "$reinitialiser" = 1 ]; then
	systemctl disable --now mboa-sauvegarde.timer >/dev/null 2>&1 || true
	systemctl stop mboa-sauvegarde.service mboa-miniatures.service >/dev/null 2>&1 || true
	systemctl disable --now mboa-api.service mboa-indexeur.service >/dev/null 2>&1 || true
	rm -f /etc/systemd/system/mboa-sauvegarde.timer /etc/systemd/system/mboa-sauvegarde.service \
		/etc/systemd/system/mboa-api.service /etc/systemd/system/mboa-indexeur.service \
		/usr/local/bin/mboa-sauvegarde
	rm -rf /etc/systemd/system/mboa-api.service.d "$SAUVEGARDES" "$EXPORTS"
	if qui=$(eleve); then
		rm -f "$(getent passwd "$qui" | cut -d: -f6)/incident-paiement.txt"
	fi
	systemctl daemon-reload
	systemctl reset-failed mboa-api.service mboa-miniatures.service mboa-sauvegarde.service >/dev/null 2>&1 || true
	rm -f "$MARQUE" "$ETAT/tp02.resultat"
	echo "   TP 2 remis à zéro."
fi

# --------------------------------------------------------------------------
# La base du TP 1 : l'application et son compte de service
# --------------------------------------------------------------------------
getent group mboa >/dev/null || groupadd --system mboa
if ! getent passwd mboa >/dev/null; then
	useradd --system --gid mboa --home-dir "$APP" --no-create-home --shell /usr/sbin/nologin \
		--comment "Application Mboa Market" mboa
fi
install -d -m 755 -o root -g root "$APP" "$APP/app" "$APP/tickets" "$ETAT"
install -d -m 755 -o mboa -g mboa "$APP/data"

# --------------------------------------------------------------------------
# Les programmes : à jour à chaque installation
# --------------------------------------------------------------------------
install -m 644 -o root -g root "$FICHIERS/api.py" "$APP/app/api.py"
install -m 755 -o root -g root "$FICHIERS/mboa-miniatures" /usr/local/bin/mboa-miniatures
install -m 755 -o root -g root "$FICHIERS/mboa-indexeur" /usr/local/bin/mboa-indexeur

if [ ! -f "$MARQUE" ]; then
	# Les incidents, posés une seule fois : une mise à jour du TP ne défait pas
	# le travail de l'élève.

	# OPS-204 : les commandes du jour, à sauvegarder.
	python3 - "$APP/data/commandes.csv" <<'PY'
import random, sys
random.seed(2026)
villes = ["Douala", "Yaoundé", "Bafoussam", "Montréal", "Laval", "Garoua", "Kribi", "Québec"]
statuts = ["payée", "payée", "payée", "expédiée", "livrée", "annulée"]
with open(sys.argv[1], "w", encoding="utf-8") as sortie:
    sortie.write("commande,date,ville,montant_fcfa,statut\n")
    for numero in range(1, 241):
        heure = 7 + numero * 13 // 240
        sortie.write(f"C-{20000 + numero},2026-11-07 {heure:02d}:{numero % 60:02d},{random.choice(villes)},{random.randrange(2500, 185000, 500)},{random.choice(statuts)}\n")
PY
	chown mboa:mboa "$APP/data/commandes.csv"
	chmod 644 "$APP/data/commandes.csv"

	# OPS-203 : le service de l'API, avec ses deux erreurs. Il tombe en panne au démarrage.
	install -m 644 -o root -g root "$FICHIERS/mboa-api.service" /etc/systemd/system/mboa-api.service
	systemctl daemon-reload
	systemctl reset-failed mboa-api.service >/dev/null 2>&1 || true
	systemctl start mboa-api.service >/dev/null 2>&1 || true

	# OPS-205 : une nuit de paiements dans le journal, et une seule erreur. Le journal
	# ne s'efface pas : après une remise à zéro, on garde la même transaction
	# tant que son erreur y est encore.
	transaction=$(cat "$ETAT/tp02-paiement" 2>/dev/null || true)
	if [ -z "$transaction" ] || ! journalctl -t mboa-paiement -p err -o cat --no-pager 2>/dev/null | grep -q "$transaction"; then
		python3 - "$ETAT/tp02-paiement" <<'PY'
import os, random, subprocess, sys
aleatoire = random.SystemRandom()
numeros = aleatoire.sample(range(10000, 99999), 40)
montants = lambda: f"{aleatoire.randrange(2500, 185000, 500):,} FCFA".replace(",", " ")
lignes = []
for numero in numeros[:28]:
    lignes.append(("info", f"Transaction TX-{numero} acceptée : {montants()} ({aleatoire.choice(['carte', 'Orange Money', 'MTN MoMo'])})"))
for numero in numeros[28:32]:
    lignes.append(("info", f"Transaction TX-{numero} refusée par le client : panier abandonné"))
for numero in numeros[32:37]:
    lignes.append(("warning", f"Transaction TX-{numero} : le prestataire répond lentement (2,8 s), nouvelle tentative"))
for numero in numeros[37:39]:
    lignes.append(("notice", f"Transaction TX-{numero} remboursée à la demande du service client"))
aleatoire.shuffle(lignes)
coupable = f"TX-{numeros[39]}"
lignes.insert(aleatoire.randrange(10, len(lignes) - 5), ("err", f"Transaction {coupable} en échec : le prestataire de paiement n'a pas répondu (délai dépassé, 30 s). Client débité ?"))
for priorite, message in lignes:
    subprocess.run(["logger", "-t", "mboa-paiement", "-p", f"user.{priorite}", message], check=True)
with open(sys.argv[1], "w", encoding="utf-8") as sortie:
    sortie.write(coupable + "\n")
os.chmod(sys.argv[1], 0o600)
PY
	fi

	# OPS-206 : les exports de l'année, et un gros fichier caché que l'indexeur garde ouvert.
	python3 - "$EXPORTS" <<'PY'
import os, sys
racine = sys.argv[1]
contenu = "commande,ville,montant_fcfa\n" + "".join(f"C-{20000 + i},Douala,{2500 + 500 * i}\n" for i in range(60))
for mois in range(1, 11):
    dossier = os.path.join(racine, f"2026-{mois:02d}")
    os.makedirs(dossier, exist_ok=True)
    for numero in range(1, 151):
        with open(os.path.join(dossier, f"export-2026-{mois:02d}-{numero:03d}.csv"), "w", encoding="utf-8") as sortie:
            sortie.write(contenu)
PY
	install -d -m 755 "$(dirname "$GROS")"
	libre=$(df -Pk "$APP" | awk 'NR == 2 { print $4 }')
	taille=300M
	[ "${libre:-0}" -gt 3000000 ] || taille=120M
	fallocate -l "$taille" "$GROS" 2>/dev/null || head -c "$taille" /dev/zero >"$GROS"
	chown -R mboa:mboa "$EXPORTS"
	install -m 644 -o root -g root "$FICHIERS/mboa-indexeur.service" /etc/systemd/system/mboa-indexeur.service
	systemctl daemon-reload
	systemctl enable mboa-indexeur.service >/dev/null 2>&1
	systemctl restart mboa-indexeur.service

	# OPS-201 : la génération des miniatures, lancée à la main, qui tourne en rond.
	systemctl stop mboa-miniatures.service >/dev/null 2>&1 || true
	systemctl reset-failed mboa-miniatures.service >/dev/null 2>&1 || true
	systemd-run --quiet --unit=mboa-miniatures --uid=mboa --gid=mboa --property=CPUQuota=60% \
		--description="Miniatures des photos des produits (lancé à la main)" /usr/local/bin/mboa-miniatures
fi

# --------------------------------------------------------------------------
# Les tickets, le message de connexion et labo-verifier
# --------------------------------------------------------------------------
# Les tickets de la semaine 1 restent lisibles dans tickets/, ceux de la semaine
# deviennent TICKETS.md, sauf si un TP plus récent est déjà installé.
if [ ! -f "$APP/tickets/tp01.md" ] && [ -f "$APP/TICKETS.md" ] && grep -q 'semaine 1' "$APP/TICKETS.md"; then
	install -m 644 -o root -g root "$APP/TICKETS.md" "$APP/tickets/tp01.md"
fi
install -m 644 -o root -g root "$ICI/TICKETS.md" "$APP/tickets/tp02.md"
dernier=$(find "$ETAT" -maxdepth 1 -name 'tp[0-9][0-9].installe' -printf '%f\n' | sort | tail -n 1)
case "$dernier" in
tp0[3-9].installe | tp[1-9][0-9].installe) ;;
*) install -m 644 -o root -g root "$ICI/TICKETS.md" "$APP/TICKETS.md" ;;
esac
install -d -m 755 /usr/local/lib/labo
install -m 644 -o root -g root "$ICI/verifications.sh" /usr/local/lib/labo/tp02.sh
install -m 755 -o root -g root "$ICI/../labo-verifier" /usr/local/bin/labo-verifier
if [ -d /etc/update-motd.d ]; then
	install -m 755 -o root -g root "$FICHIERS/motd" /etc/update-motd.d/99-labo
fi

[ -f "$MARQUE" ] || date '+%F %T' >"$MARQUE"
echo "   TP 2 installé sur $(hostname) : tickets dans $APP/TICKETS.md, score avec sudo labo-verifier tp02."
