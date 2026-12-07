#!/usr/bin/env python3
"""L'API du stock de Mboa Market, en pré-production (labo Runbookly, entreprise fictive).

Version de novembre : le chemin du fichier du stock se règle par la variable
d'environnement STOCK_FICHIER, au lieu d'être écrit dans le code.

GET /stock   le stock de chaque produit, en JSON
GET /sante   répond « OK »

Elle écoute sur 127.0.0.1:8090 : seul Nginx, sur la même machine, peut la joindre.
Elle écrit une ligne par requête sur sa sortie, qui va dans le journal.
"""
import csv
import http.server
import json
import os
import pathlib

VERSION = "novembre"
PORT = 8090
FICHIER = pathlib.Path(os.environ["STOCK_FICHIER"])


def lire_stock():
    with FICHIER.open(encoding="utf-8", newline="") as source:
        return [
            {"id": ligne["id"], "nom": ligne["nom"], "stock": int(ligne["stock"])}
            for ligne in csv.DictReader(source)
        ]


class Api(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path == "/sante":
            self.repondre(200, "OK\n")
        elif self.path == "/stock":
            corps = json.dumps({"version": VERSION, "produits": lire_stock()}, ensure_ascii=False)
            self.repondre(200, corps + "\n", "application/json; charset=utf-8")
        else:
            self.repondre(404, "introuvable\n")

    # HEAD (curl -I) : la même réponse que GET, sans le corps.
    do_HEAD = do_GET

    def repondre(self, code, corps, type_contenu="text/plain; charset=utf-8"):
        donnees = corps.encode("utf-8")
        self.send_response(code)
        self.send_header("Content-Type", type_contenu)
        self.send_header("Content-Length", str(len(donnees)))
        self.end_headers()
        if self.command != "HEAD":
            self.wfile.write(donnees)

    def log_message(self, format, *args):
        print(f"{self.address_string()} {format % args}", flush=True)


if __name__ == "__main__":
    print(f"API du stock Mboa Market ({VERSION}) : lit {FICHIER}, à l'écoute sur 127.0.0.1:{PORT}", flush=True)
    with http.server.ThreadingHTTPServer(("127.0.0.1", PORT), Api) as serveur:
        serveur.serve_forever()
