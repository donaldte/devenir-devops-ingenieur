#!/usr/bin/env python3
"""mboa-boutique : la boutique de Mboa Market (TP 5).

Elle écoute sur MBOA_ADRESSE:MBOA_PORT, réglés dans /etc/mboa/boutique.conf.
  /         la page de la boutique
  /whoami   ce que la boutique sait de la requête : le nom demandé, le client,
            et les en-têtes ajoutés par un reverse proxy
  /sante    « ok », pour les vérifications
"""
import html
import json
import os
import socket
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

ADRESSE = os.environ.get("MBOA_ADRESSE", "127.0.0.1")
PORT = int(os.environ.get("MBOA_PORT", "8080"))

PAGE = """<!doctype html>
<html lang="fr"><head><meta charset="utf-8"><title>Mboa Market</title></head>
<body style="font-family: sans-serif; max-width: 40rem; margin: 3rem auto; line-height: 1.5">
<!-- mboa-boutique -->
<h1>Mboa Market · la boutique</h1>
<p>Bienvenue ! Les produits du marché, livrés à Douala et à Yaoundé.</p>
<p>Page servie par <code>{machine}</code> pour <code>{hote}</code>.</p>
</body></html>
"""


class Boutique(BaseHTTPRequestHandler):
    server_version = "mboa-boutique"
    sys_version = ""

    def envoyer(self, code, corps, type_contenu):
        donnees = corps.encode("utf-8")
        self.send_response(code)
        self.send_header("Content-Type", type_contenu)
        self.send_header("Content-Length", str(len(donnees)))
        self.end_headers()
        if self.command != "HEAD":
            self.wfile.write(donnees)

    def do_GET(self):
        chemin = self.path.split("?", 1)[0]
        if chemin == "/whoami":
            infos = {
                "service": "mboa-boutique",
                "host": self.headers.get("Host", ""),
                "client": self.client_address[0],
                "x_forwarded_for": self.headers.get("X-Forwarded-For", ""),
                "x_real_ip": self.headers.get("X-Real-IP", ""),
                "x_forwarded_proto": self.headers.get("X-Forwarded-Proto", ""),
            }
            self.envoyer(200, json.dumps(infos, indent=2) + "\n", "application/json")
        elif chemin == "/sante":
            self.envoyer(200, "ok\n", "text/plain; charset=utf-8")
        elif chemin == "/":
            page = PAGE.format(machine=html.escape(socket.gethostname()),
                               hote=html.escape(self.headers.get("Host", "?")))
            self.envoyer(200, page, "text/html; charset=utf-8")
        else:
            self.envoyer(404, "introuvable\n", "text/plain; charset=utf-8")

    do_HEAD = do_GET

    def log_message(self, format, *args):
        # Le journal (journalctl -u mboa-boutique) : qui demande quoi, et ce que dit le proxy.
        code = args[1] if len(args) > 1 else "-"
        print(f'client={self.client_address[0]} x-forwarded-for={self.headers.get("X-Forwarded-For", "-")} '
              f'host={self.headers.get("Host", "-")} "{self.requestline}" {code}', flush=True)


class Serveur(ThreadingHTTPServer):
    address_family = socket.AF_INET6 if ":" in ADRESSE else socket.AF_INET
    daemon_threads = True


if __name__ == "__main__":
    print(f"mboa-boutique écoute sur {ADRESSE}:{PORT}", flush=True)
    Serveur((ADRESSE, PORT), Boutique).serve_forever()
