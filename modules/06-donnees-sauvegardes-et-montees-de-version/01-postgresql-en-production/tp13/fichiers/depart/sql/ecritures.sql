-- Ce que fait la boutique quand on achète : une commande de plus. pgbench la lance en boucle.
\set client random(1, 20000)
\set produit random(1, 6)
\set quantite random(1, 5)
INSERT INTO commandes (client_id, produit_id, quantite, total, cree_le)
SELECT :client, id, :quantite, :quantite * prix, now() FROM produits WHERE id = :produit;
