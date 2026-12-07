#!/usr/bin/env bash
# La répétition de l'atelier CI/CD sur le vrai GitHub, dans un dépôt neuf et vide (PAS ton vrai dépôt).
#
#   1. Sur GitHub : New repository → mboa-cicd-essai, Public, vide (ni README, ni .gitignore, ni licence).
#   2. Sur ton ordinateur (Git Bash), avec ta clé SSH de GitHub (cours 7) :
#        bash atelier-cicd/essai/preparer-essai.sh git@github.com:<ton-compte>/mboa-cicd-essai.git [dossier]
#
# Il pousse la chaîne finie de l'atelier (le dossier reference/ du kit), avec des images nommées
# essai-mboa-* (les vrais noms, mboa-*, restent à ton vrai dépôt), puis le tag v0.0.1.
# Attendu dans l'onglet Actions, en 5 à 7 minutes :
#   - CI : vert ;
#   - Les VM, vues de GitHub : vert, avec l'empreinte de centrale ;
#   - Livraison : Tests, Images, Release verts ; Production ROUGE, « il manque le secret
#     CLE_DEPLOIEMENT » (normal : ce dépôt d'essai n'a pas de secrets).
# Il ne supprime rien, et refuse un dossier qui existe ou un dépôt GitHub qui n'est pas vide.
set -euo pipefail

kit=$(cd "$(dirname "$0")/.." && pwd)
url=${1:-}
dossier=${2:-$HOME/mboa-cicd-essai}

erreur() {
	printf '\033[31m%s\033[0m\n' "$*" >&2
	exit 1
}
etape() { printf '\033[36m→ %s\033[0m\n' "$*"; }

[ -n "$url" ] || erreur "usage : bash preparer-essai.sh git@github.com:<ton-compte>/mboa-cicd-essai.git [dossier]"
command -v git > /dev/null || erreur "git n'est pas installé"
[ -n "$(git config --global user.name || true)" ] && [ -n "$(git config --global user.email || true)" ] ||
	erreur "règle d'abord ton identité : git config --global user.name … et user.email … (cours 7)"
[ -d "$kit/reference/mboa-market/.github" ] || erreur "le dossier reference/mboa-market du kit est introuvable (dézippe le kit en entier)"
[ ! -e "$dossier" ] || erreur "$dossier existe déjà : choisis un autre dossier (2e argument), ou mets-le de côté"

# compte/dépôt, depuis git@github.com:compte/depot.git ou https://github.com/compte/depot(.git)
depot=$(printf '%s' "$url" | sed -E 's#^(git@github\.com:|https://github\.com/)##; s#\.git$##')
[[ "$depot" =~ ^[A-Za-z0-9-]+/[A-Za-z0-9._-]+$ ]] || erreur "je ne reconnais pas l'adresse GitHub : $url"
[ "${depot#*/}" != mboa-market ] || erreur "pas ton vrai dépôt : la répétition se fait dans un dépôt neuf (mboa-cicd-essai)"
compte=$(printf '%s' "${depot%%/*}" | tr '[:upper:]' '[:lower:]') # ghcr.io veut des minuscules

etape "Le dépôt $depot est-il joignable, et vide ?"
if ! distant=$(git ls-remote "$url" 2>&1); then
	printf '%s\n' "$distant" >&2
	erreur "GitHub refuse : le dépôt existe-t-il ? Ta clé SSH est-elle sur ton compte ? (ssh -T git@github.com)"
fi
[ -z "$distant" ] || erreur "le dépôt $depot n'est pas vide : crée un dépôt neuf, sans README"

etape "La chaîne finie, dans $dossier (images : ghcr.io/$compte/essai-mboa-*)"
mkdir -p "$dossier"
cp -R "$kit/reference/mboa-market/." "$dossier/"
cp "$kit/essai/verifier-vm.yml" "$dossier/.github/workflows/verifier-vm.yml"
sed -i -E "s#image: ghcr\.io/[A-Za-z0-9-]+/mboa-#image: ghcr.io/$compte/essai-mboa-#" "$dossier/compose.yaml"
[ "$(grep -c "image: ghcr.io/$compte/essai-mboa-" "$dossier/compose.yaml")" = 3 ] ||
	erreur "compose.yaml : les trois lignes image: n'ont pas été renommées"
chmod +x "$dossier/deploiement/mboa-deployer" "$dossier/restaurer.sh"

cd "$dossier"
git init -q -b main
git remote add origin "$url"
git add -A
git update-index --chmod=+x deploiement/mboa-deployer restaurer.sh # sous Windows, la copie perd le droit d'exécution
git commit -q -m "ci: la répétition de l'atelier CI/CD"

etape "Le push de main (CI, et « Les VM, vues de GitHub »)"
git push -q origin main
etape "Le tag v0.0.1 (la livraison)"
git tag -a v0.0.1 -m "Répétition de l'atelier CI/CD"
git push -q origin v0.0.1

printf '\033[32mPoussé.\033[0m Ouvre https://github.com/%s/actions\n' "$depot"
printf 'Après : supprime le dépôt d'"'"'essai (Settings → General → Delete this repository),\n'
printf 'et les trois paquets essai-mboa-* (ton profil → Packages → le paquet → Package settings → Delete).\n'
