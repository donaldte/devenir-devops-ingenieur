#!/usr/bin/env python3
"""mboa-admin : la console d'administration de Mboa Market (TP 5).

Elle écoute sur MBOA_ADRESSE:MBOA_PORT, réglés dans /etc/mboa/admin.conf.
Une console d'administration ne doit jamais être visible depuis Internet.
"""
import os
import socket
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

ADRESSE = os.environ.get("MBOA_ADRESSE", "127.0.0.1")
PORT = int(os.environ.get("MBOA_PORT", "9000"))

PAGE = """<!doctype html>
<html lang="fr"><head><meta charset="utf-8"><title>Mboa Market · administration</title></head>
<body style="font-family: sans-serif; max-width: 40rem; margin: 3rem auto; line-height: 1.5">
<!-- mboa-admin -->
<h1>Mboa Market · console d'administration</h1>
<p>Commandes, clients, remboursements… (c'est un exemple : il n'y a rien derrière).</p>
<p><strong>Cette page ne doit jamais être visible depuis Internet.</strong></p>
</body></html>
"""


class Console(BaseHTTPRequestHandler):
    server_version = "mboa-admin"
    sys_version = ""

    def do_GET(self):
        donnees = PAGE.encode("utf-8")
        self.send_response(200)
        self.send_header("Content-Type", "text/html; charset=utf-8")
        self.send_header("Content-Length", str(len(donnees)))
        self.end_headers()
        if self.command != "HEAD":
            self.wfile.write(donnees)

    do_HEAD = do_GET

    def log_message(self, format, *args):
        # Qui frappe à la porte : sur une console publique, des robots du monde entier.
        code = args[1] if len(args) > 1 else "-"
        print(f'client={self.client_address[0]} "{self.requestline}" {code}', flush=True)


class Serveur(ThreadingHTTPServer):
    address_family = socket.AF_INET6 if ":" in ADRESSE else socket.AF_INET
    daemon_threads = True


if __name__ == "__main__":
    print(f"mboa-admin écoute sur {ADRESSE}:{PORT}", flush=True)
    Serveur((ADRESSE, PORT), Console).serve_forever()
