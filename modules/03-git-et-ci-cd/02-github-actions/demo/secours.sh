#!/usr/bin/env bash
# Plan B, seulement si GitHub refuse la syntaxe « uses: $/… » (le run affiche « Invalid workflow file »).
# Remplace $/ par ./ (l'ancienne forme, qui demande un checkout avant) et pousse le correctif sur main.
# À faire AVANT le cours : une fois main protégé par la règle, le push direct est refusé.
#   bash secours.sh [~/mboa-ci-demo]
set -euo pipefail
ici=$(cd "$(dirname "$0")" && pwd)
depot=${1:-$HOME/mboa-ci-demo}
cd "$depot"
[ -z "$(git status --porcelain)" ] || { echo "Des changements non commités dans $depot : commit-les ou mets-les de côté." >&2; exit 1; }
git switch -q main
git pull -q --ff-only
sed -i 's#uses: \$/#uses: ./#' .github/workflows/*.yml
cp "$ici/secours/titre-pr.yml" .github/workflows/titre-pr.yml
cp "$ici/secours/zizmor.yml" .github/zizmor.yml
git add .github
git commit -q -m "ci: uses ./ au lieu de \$/ (plan B)"
git push -q origin main
echo "C'est poussé. La livraison repart sur main (un commit ci: : pas de nouvelle version)."
