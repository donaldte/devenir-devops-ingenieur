#!/usr/bin/env python3
"""mboa-metriques : reçoit les métriques de Mboa Market, en UDP (TP 5).

Il écoute sur MBOA_ADRESSE:MBOA_PORT, réglés dans /etc/mboa/metriques.conf.
Une ligne par métrique, comme statsd : « commandes:1|c ». À « ping », il répond « pong ».
"""
import os
import socket

ADRESSE = os.environ.get("MBOA_ADRESSE", "127.0.0.1")
PORT = int(os.environ.get("MBOA_PORT", "8125"))

famille = socket.AF_INET6 if ":" in ADRESSE else socket.AF_INET
prise = socket.socket(famille, socket.SOCK_DGRAM)
prise.bind((ADRESSE, PORT))
print(f"mboa-metriques écoute en UDP sur {ADRESSE}:{PORT}", flush=True)

while True:
    donnees, client = prise.recvfrom(2048)
    texte = donnees.decode("utf-8", "replace").strip()
    if texte == "ping":
        prise.sendto(b"pong\n", client)
        continue
    for ligne in texte.splitlines()[:20]:
        print(f"client={client[0]} {ligne[:200]}", flush=True)
