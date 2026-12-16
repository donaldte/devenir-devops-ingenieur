-- Le rapport de Nadia : les 20 dernières commandes d'un client. pgbench le lance en boucle (OPS-1303).
\set client random(1, 20000)
SELECT id, produit_id, quantite, total, cree_le
FROM commandes
WHERE client_id = :client
ORDER BY cree_le DESC
LIMIT 20;
