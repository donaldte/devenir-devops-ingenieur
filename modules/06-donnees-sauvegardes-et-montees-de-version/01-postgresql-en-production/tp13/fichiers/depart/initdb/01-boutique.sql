-- La base d'entraînement de la boutique, au premier démarrage seulement (quand le volume est vide).
-- Les tables de la boutique du projet 2, en plus grand : 20 000 clients, 600 000 commandes.
-- Tout est créé par postgres, le superutilisateur : c'est à toi de créer les comptes de l'application.

CREATE TABLE produits (
    id      SERIAL PRIMARY KEY,                      -- comme la boutique : un SERIAL, donc une séquence (produits_id_seq)
    nom     TEXT NOT NULL,
    prix    INTEGER NOT NULL CHECK (prix >= 0),
    cree_le TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE clients (
    id      INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nom     TEXT NOT NULL,
    ville   TEXT NOT NULL,
    cree_le TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE commandes (
    id         BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    client_id  INTEGER NOT NULL REFERENCES clients (id),
    produit_id INTEGER NOT NULL REFERENCES produits (id),
    quantite   INTEGER NOT NULL CHECK (quantite > 0),
    total      INTEGER NOT NULL,
    cree_le    TIMESTAMPTZ NOT NULL
);
-- Aucun index sur commandes.client_id : c'est voulu (OPS-1303).

CREATE TABLE incidents (
    id          INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    description TEXT NOT NULL,
    note_le     TIMESTAMPTZ NOT NULL DEFAULT now()
);

INSERT INTO produits (nom, prix) VALUES
    ('Savon de Marseille', 450),
    ('Riz parfumé 5 kg', 4500),
    ('Huile de palme 1 L', 1600),
    ('Poivre de Penja 100 g', 1500),
    ('Café de l''Ouest 250 g', 2000),
    ('Miel blanc d''Oku 500 g', 3500);

INSERT INTO clients (nom, ville)
SELECT 'Client ' || g, (ARRAY['Douala', 'Yaoundé', 'Bafoussam', 'Garoua', 'Montréal'])[1 + g % 5]
FROM generate_series(1, 20000) AS g;

INSERT INTO commandes (client_id, produit_id, quantite, total, cree_le)
SELECT h.client_id, p.id, h.quantite, h.quantite * p.prix, now() - h.age
FROM (
    SELECT 1 + floor(random() * 20000)::int AS client_id,
           1 + floor(random() * 6)::int     AS produit_id,
           1 + floor(random() * 5)::int     AS quantite,
           random() * interval '365 days'   AS age
    FROM generate_series(1, 600000)
) AS h
JOIN produits AS p ON p.id = h.produit_id;

INSERT INTO incidents (description) VALUES ('La base d''entraînement est créée');

-- Les statistiques du planificateur, tout de suite (sinon, autovacuum les calcule un peu plus tard).
ANALYZE;
