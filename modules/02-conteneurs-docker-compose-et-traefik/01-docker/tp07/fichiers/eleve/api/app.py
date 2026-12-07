"""L'API du stock de Mboa Market : une petite API HTTP, pour apprendre à la mettre en image.

  GET  /          qui répond : le service, sa version, et l'utilisateur qui le fait tourner
  GET  /sante     l'état de l'API (pour le healthcheck) : la base répond-elle ?
  GET  /produits  la liste des produits
  POST /produits  ajoute un produit : {"nom": "savon", "prix": 450}

Les données sont dans une base SQLite, dans le dossier MBOA_DONNEES (par défaut ./donnees).
"""
import os
import sqlite3

from flask import Flask, jsonify, request

VERSION = "1.0"
DONNEES = os.environ.get("MBOA_DONNEES", "donnees")
BASE = os.path.join(DONNEES, "stock.db")

app = Flask(__name__)


def base():
    os.makedirs(DONNEES, exist_ok=True)
    connexion = sqlite3.connect(BASE)
    connexion.execute(
        "CREATE TABLE IF NOT EXISTS produits (id INTEGER PRIMARY KEY, nom TEXT NOT NULL, prix INTEGER NOT NULL)"
    )
    return connexion


@app.get("/")
def accueil():
    return jsonify(service="mboa-api", version=VERSION, uid=os.getuid(), donnees=os.path.abspath(DONNEES))


@app.get("/sante")
def sante():
    try:
        with base() as connexion:
            connexion.execute("SELECT 1")
        return jsonify(etat="ok")
    except sqlite3.Error as probleme:
        return jsonify(etat="ko", raison=str(probleme)), 503


@app.get("/produits")
def lister():
    with base() as connexion:
        lignes = connexion.execute("SELECT id, nom, prix FROM produits ORDER BY id").fetchall()
    return jsonify([{"id": i, "nom": n, "prix": p} for i, n, p in lignes])


@app.post("/produits")
def ajouter():
    produit = request.get_json(silent=True) or {}
    nom, prix = produit.get("nom"), produit.get("prix")
    if not isinstance(nom, str) or not nom or not isinstance(prix, int) or prix < 0:
        return jsonify(erreur='il faut {"nom": "…", "prix": un entier}'), 400
    with base() as connexion:
        curseur = connexion.execute("INSERT INTO produits (nom, prix) VALUES (?, ?)", (nom, prix))
    return jsonify(id=curseur.lastrowid, nom=nom, prix=prix), 201
