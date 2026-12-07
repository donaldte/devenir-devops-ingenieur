"""Vérifie le dépôt : la syntaxe des scripts, et les liens de la documentation.

    python3 outils/verifier_depot.py syntaxe     bash -n (ou sh -n) sur chaque script
    python3 outils/verifier_depot.py liens       chaque lien relatif des .md mène à un fichier qui existe
"""
import pathlib
import re
import subprocess
import sys
import urllib.parse

RACINE = pathlib.Path(__file__).resolve().parent.parent


def fichiers():
    for p in sorted(RACINE.rglob("*")):
        if ".git" in p.parts or not p.is_file():
            continue
        yield p


def interpreteur(p):
    try:
        premiere = p.open("rb").readline().decode("utf-8", "replace").strip()
    except OSError:
        return None
    if premiere.startswith("#!") and ("bash" in premiere):
        return "bash"
    if premiere in ("#!/bin/sh", "#!/usr/bin/env sh"):
        return "sh"
    if p.suffix == ".sh":
        return "bash"
    return None


def syntaxe():
    erreurs = 0
    nb = 0
    for p in fichiers():
        shell = interpreteur(p)
        if not shell:
            continue
        nb += 1
        r = subprocess.run([shell, "-n", str(p)], capture_output=True, text=True)
        if r.returncode != 0:
            erreurs += 1
            print(f"✗ {p.relative_to(RACINE)} : {r.stderr.strip()}")
    print(f"{nb} scripts relus, {erreurs} en erreur")
    return erreurs == 0


LIEN = re.compile(r"(?<!!)\[[^\]]*\]\(([^)\s]+)(?:\s+\"[^\"]*\")?\)|<img[^>]+src=\"([^\"]+)\"|<a[^>]+href=\"([^\"]+)\"")


def liens():
    erreurs = 0
    nb = 0
    for p in fichiers():
        rel = p.relative_to(RACINE)
        # la documentation du dépôt : les pages des modules et des séances, leurs cours et leurs corrections ;
        # pas les modèles des TP, qui parlent des dépôts des élèves
        doc = (len(rel.parts) == 1 or rel.parts[0] == "docs"
               or (rel.parts[0] == "modules" and (
                   (p.name == "README.md" and len(rel.parts) in (3, 4))
                   or (len(rel.parts) == 5 and rel.parts[3] in ("cours", "correction")))))
        if p.suffix != ".md" or not doc:
            continue
        dans_code = False
        for i, ligne in enumerate(p.read_text(encoding="utf-8").splitlines(), 1):
            if ligne.lstrip().startswith("```"):
                dans_code = not dans_code
                continue
            if dans_code:
                continue
            ligne = re.sub(r"`[^`]*`", "", ligne)
            for m in LIEN.finditer(ligne):
                cible = next(g for g in m.groups() if g)
                if re.match(r"^(https?:|mailto:|#)", cible):
                    continue
                chemin = urllib.parse.unquote(cible.split("#")[0])
                if not chemin:
                    continue
                nb += 1
                if not (p.parent / chemin).exists():
                    erreurs += 1
                    print(f"✗ {p.relative_to(RACINE)}:{i} : {cible}")
    print(f"{nb} liens relatifs vérifiés, {erreurs} cassés")
    return erreurs == 0


if __name__ == "__main__":
    action = sys.argv[1] if len(sys.argv) > 1 else ""
    if action == "syntaxe":
        sys.exit(0 if syntaxe() else 1)
    if action == "liens":
        sys.exit(0 if liens() else 1)
    print(__doc__)
    sys.exit(2)
