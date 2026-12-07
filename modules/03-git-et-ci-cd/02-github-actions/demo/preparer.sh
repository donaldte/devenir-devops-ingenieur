#!/usr/bin/env bash
# Prépare le dépôt de démo du cours 8 et le pousse sur ton GitHub, dans un dépôt neuf et vide.
#
#   1. Sur GitHub : New repository → mboa-ci-demo, Public, sans README, sans .gitignore, sans licence.
#   2. Ici :        bash preparer.sh git@github.com:<ton-compte>/mboa-ci-demo.git [dossier]
#
# Le script crée le dossier (par défaut ~/mboa-ci-demo), une histoire de six commits datés, et quatre
# branches pour les démos, puis pousse le tout. Il ne supprime rien et refuse un dossier ou un dépôt non vides.
set -euo pipefail

ici=$(cd "$(dirname "$0")" && pwd)
url=${1:-}
dossier=${2:-$HOME/mboa-ci-demo}

erreur() {
	printf '\033[31m%s\033[0m\n' "$*" >&2
	exit 1
}
etape() { printf '\033[36m→ %s\033[0m\n' "$*"; }

[ -n "$url" ] || erreur "usage : bash preparer.sh git@github.com:<ton-compte>/mboa-ci-demo.git [dossier]"
command -v git > /dev/null || erreur "git n'est pas installé (sudo apt install git)"
[ -n "$(git config --global user.name || true)" ] && [ -n "$(git config --global user.email || true)" ] ||
	erreur "règle d'abord ton identité : git config --global user.name … et user.email … (module 3, séance 1)"
[ ! -e "$dossier" ] || erreur "$dossier existe déjà : choisis un autre dossier (2e argument), ou mets-le de côté"

# owner/dépôt, depuis git@github.com:owner/depot.git ou https://github.com/owner/depot(.git)
depot=$(printf '%s' "$url" | sed -E 's#^(git@github\.com:|https://github\.com/)##; s#\.git$##')
[[ "$depot" =~ ^[A-Za-z0-9-]+/[A-Za-z0-9._-]+$ ]] || erreur "je ne reconnais pas l'adresse GitHub : $url"

etape "Le dépôt $depot est-il joignable, et vide ?"
if ! distant=$(git ls-remote "$url" 2>&1); then
	printf '%s\n' "$distant" >&2
	erreur "GitHub refuse : le dépôt existe-t-il ? Ta clé SSH est-elle sur ton compte ? (ssh -T git@github.com)"
fi
[ -z "$distant" ] || erreur "le dépôt $depot n'est pas vide : crée un dépôt neuf, sans README"

etape "Les fichiers, dans $dossier"
mkdir -p "$dossier"
cp -R "$ici/depot/." "$dossier/"
sed -i "s#{{DEPOT}}#$depot#g" "$dossier/README.md"
chmod +x "$dossier/scripts/"*.sh "$dossier/scripts/"*.py
cd "$dossier"
git init -q -b main
git remote add origin "$url"

# commit QUAND MESSAGE FICHIERS… : un commit daté (l'histoire est la même pour tous)
commit() {
	local quand=$1 message=$2
	shift 2
	git add -- "$@"
	GIT_AUTHOR_DATE="$quand" GIT_COMMITTER_DATE="$quand" git commit -q -m "$message"
}

etape "L'histoire de main"
commit "2026-10-01T09:12:00+01:00" "feat: les prix de la boutique, en FCFA" \
	.gitignore pyproject.toml requirements.txt requirements-dev.txt boutique/__init__.py boutique/prix.py \
	tests/unit/test_prix.py
commit "2026-10-06T18:40:00+01:00" "feat: le panier, dans Redis" boutique/panier.py tests/integration
commit "2026-11-09T10:05:00+01:00" "feat: l'API et son image Docker" \
	boutique/app.py Dockerfile .dockerignore compose.yaml tests/unit/conftest.py tests/unit/test_api.py tests/e2e
commit "2026-11-23T15:30:00+01:00" "ci: les tests à chaque pull request" \
	.github/actions .github/workflows/bonjour.yml .github/workflows/ci.yml .github/workflows/titre-pr.yml
commit "2026-11-25T11:20:00+01:00" "ci: la livraison, les tâches de nuit et la sécurité" \
	.github/workflows/livraison.yml .github/workflows/nettoyage.yml .github/workflows/nuit.yml \
	.github/workflows/securite.yml .github/dependabot.yml scripts tests/unit/test_prochaine_version.py \
	requirements-securite.txt exemples
commit "2026-11-27T08:45:00+01:00" "docs: le mode d'emploi de la démo" README.md
[ -z "$(git status --porcelain)" ] || erreur "des fichiers ne sont dans aucun commit : $(git status --porcelain | head -3)"

etape "Les branches des démos"
# Déjà dans main : le ménage de minuit la supprimera.
git branch demo/deja-dans-main HEAD~3
# Une vieille idée jamais fusionnée : le ménage la signale, sans la supprimer.
git switch -q -c demo/vieille-idee HEAD~4
cp -R "$ici/branches/vieille-idee/." .
commit "2026-10-10T21:15:00+01:00" "feat: essai du paiement Mobile Money" boutique/paiement.py
# La fonctionnalité du cours… avec un bug : la PR sera rouge.
git switch -q -c demo/livraison-gratuite main
cp -R "$ici/branches/livraison-gratuite/." .
git add boutique tests
git commit -q -m "feat: livraison gratuite dès 20 000 FCFA"
# Un check du titre « simplifié »… qui ouvre la porte à l'injection : zizmor la verra.
git switch -q -c demo/faille main
cp -R "$ici/branches/faille/." .
git add .github/workflows/titre-pr.yml
git commit -q -m "ci: un check du titre plus simple"
git switch -q main

etape "On pousse main (la livraison démarre : v1.0.0), puis les branches"
git push -q -u origin main
git push -q origin demo/deja-dans-main demo/vieille-idee demo/livraison-gratuite demo/faille

printf '\n\033[32mC'"'"'est poussé.\033[0m Suis la livraison : https://github.com/%s/actions\n' "$depot"
printf 'Puis les réglages de LISEZMOI.md (partie 3). Ton clone de travail : %s\n' "$dossier"
