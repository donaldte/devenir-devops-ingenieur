"""L'API du stock de Mboa Market, version 2 : les produits sont maintenant dans PostgreSQL.

  GET  /          qui répond : le service, sa version, le conteneur, et où il cherche sa base
  GET  /sante     l'état de l'API (pour le healthcheck) : la base répond-elle ?
  GET  /produits  la liste des produits
  POST /produits  ajoute un produit : {"nom": "savon", "prix": 450}

Où est la base ? L'API lit les mêmes variables que l'image postgres : un seul fichier db.env sert
aux deux conteneurs.
  MBOA_DB_HOST                    le nom du conteneur de la base (par défaut « db »)
  POSTGRES_USER, POSTGRES_DB      l'utilisateur et la base (par défaut mboa et boutique)
  POSTGRES_PASSWORD               le mot de passe, ou POSTGRES_PASSWORD_FILE : le fichier qui le contient
"""
import os
import socket

import psycopg
from flask import Flask, jsonify, request

VERSION = "2.0"
HOTE = os.environ.get("MBOA_DB_HOST", "db")

TABLE = """
CREATE TABLE IF NOT EXISTS produits (
    id      SERIAL PRIMARY KEY,
    nom     TEXT NOT NULL,
    prix    INTEGER NOT NULL CHECK (prix >= 0),
    cree_le TIMESTAMPTZ NOT NULL DEFAULT now()
)
"""

app = Flask(__name__)
app.json.ensure_ascii = False  # « Riz parfumé », pas « Riz parfumé »
app.json.sort_keys = False  # les champs dans l'ordre où on les écrit


def mot_de_passe():
    fichier = os.environ.get("POSTGRES_PASSWORD_FILE")
    if fichier:
        with open(fichier, encoding="utf-8") as contenu:
            return contenu.read().strip()
    return os.environ.get("POSTGRES_PASSWORD", "")


def connexion():
    return psycopg.connect(
        host=HOTE,
        port=int(os.environ.get("MBOA_DB_PORT", "5432")),
        dbname=os.environ.get("POSTGRES_DB", "boutique"),
        user=os.environ.get("POSTGRES_USER", "mboa"),
        password=mot_de_passe(),
        connect_timeout=3,
        autocommit=True,
    )


def base():
    """Une connexion, et la table produits : créée si elle manque, par un seul worker à la fois."""
    conn = connexion()
    with conn.transaction():
        conn.execute("SELECT pg_advisory_xact_lock(4242)")
        conn.execute(TABLE)
    return conn


def en_texte(produit):
    i, nom, prix, cree_le = produit
    return {"id": i, "nom": nom, "prix": prix, "cree_le": cree_le.isoformat(timespec="seconds")}


@app.errorhandler(psycopg.Error)
def base_injoignable(probleme):
    return jsonify(erreur="la base ne répond pas", raison=str(probleme).strip()), 503


@app.get("/")
def accueil():
    return jsonify(service="mboa-api", version=VERSION, conteneur=socket.gethostname(), base=HOTE, uid=os.getuid())


@app.get("/sante")
def sante():
    try:
        with connexion() as conn:
            conn.execute("SELECT 1")
    except (psycopg.Error, OSError) as probleme:
        return jsonify(etat="ko", raison=str(probleme).strip()), 503
    return jsonify(etat="ok")


@app.get("/produits")
def lister():
    with base() as conn:
        lignes = conn.execute("SELECT id, nom, prix, cree_le FROM produits ORDER BY id").fetchall()
    return jsonify([en_texte(ligne) for ligne in lignes])


@app.post("/produits")
def ajouter():
    produit = request.get_json(silent=True) or {}
    nom, prix = produit.get("nom"), produit.get("prix")
    if not isinstance(nom, str) or not nom.strip() or isinstance(prix, bool) or not isinstance(prix, int) or prix < 0:
        return jsonify(erreur='il faut {"nom": "…", "prix": un entier positif}'), 400
    with base() as conn:
        ligne = conn.execute(
            "INSERT INTO produits (nom, prix) VALUES (%s, %s) RETURNING id, nom, prix, cree_le", (nom.strip(), prix)
        ).fetchone()
    return jsonify(en_texte(ligne)), 201
