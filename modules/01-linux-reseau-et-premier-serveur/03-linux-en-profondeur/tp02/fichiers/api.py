#!/usr/bin/env python3
"""L'API de Mboa Market en préproduction (labo Runbookly, entreprise fictive).

GET /sante      répond « OK Mboa Market API »
GET /commandes  le nombre de commandes du fichier de données
Elle écoute sur 127.0.0.1:8080 et écrit ses messages dans le journal (stdout).
"""
import http.server
import json
import os
import pathlib
import socketserver

PORT = int(os.environ.get("API_PORT", "8080"))
DONNEES = pathlib.Path(os.environ.get("API_DONNEES", "/srv/mboamarket/data/commandes.csv"))


class Api(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path == "/sante":
            self.repondre(200, "OK Mboa Market API\n")
        elif self.path == "/commandes":
            lignes = DONNEES.read_text(encoding="utf-8").splitlines()[1:] if DONNEES.exists() else []
            self.repondre(200, json.dumps({"commandes": len(lignes)}) + "\n", "application/json")
        else:
            self.repondre(404, "introuvable\n")

    def repondre(self, code, corps, type_contenu="text/plain; charset=utf-8"):
        donnees = corps.encode("utf-8")
        self.send_response(code)
        self.send_header("Content-Type", type_contenu)
        self.send_header("Content-Length", str(len(donnees)))
        self.end_headers()
        self.wfile.write(donnees)

    def log_message(self, format, *args):
        print(f"{self.address_string()} {format % args}", flush=True)


class Serveur(socketserver.TCPServer):
    allow_reuse_address = True


if __name__ == "__main__":
    print(f"API Mboa Market : à l'écoute sur 127.0.0.1:{PORT}", flush=True)
    with Serveur(("127.0.0.1", PORT), Api) as serveur:
        serveur.serve_forever()
