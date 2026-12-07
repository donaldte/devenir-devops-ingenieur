# TP 8 · OPS-802 et OPS-803 : la boutique à la main, dans l'ordre.
# À lire et à taper bloc par bloc (pas à lancer d'un coup) : sur la VM de l'élève, dans
# ~/tp08/boutique, avec son compte.

# --- OPS-802 · le mot de passe, l'image, le réseau, les deux conteneurs ----------------------
cd ~/tp08/boutique
cp db.env.exemple db.env && chmod 600 db.env
sed -i "s/^POSTGRES_PASSWORD=.*/POSTGRES_PASSWORD=$(openssl rand -hex 16)/" db.env
sudo docker build -t mboa-api:2.0 api
sudo docker network create boutique
sudo docker run -d --name db --network boutique --env-file db.env postgres:18-alpine
sudo docker run -d --name api --network boutique --env-file db.env -e MBOA_DB_HOST=db mboa-api:2.0
sleep 8
sudo docker run --rm --network boutique alpine:3.22 wget -qO- http://api:8000/sante
# {"etat":"ok"}
sudo labo-verifier tp08                # OPS-802 ✓ (acquis)

# --- OPS-803 · sans volume nommé, le produit se perd --------------------------------------------
sudo docker run --rm --network boutique alpine:3.22 wget -qO- \
    --header 'Content-Type: application/json' \
    --post-data '{"nom": "Savon", "prix": 450}' http://api:8000/produits
sudo docker stop db && sudo docker rm db
sudo docker run -d --name db --network boutique --env-file db.env postgres:18-alpine
sleep 5
sudo docker run --rm --network boutique alpine:3.22 wget -qO- http://api:8000/produits
# []

# --- OPS-803 · avec le volume nommé et init.sql --------------------------------------------------
sudo docker volume create pgdata
sudo docker stop db && sudo docker rm db
sudo docker run -d --name db --network boutique --env-file db.env \
    -v pgdata:/var/lib/postgresql \
    -v ./db/init.sql:/docker-entrypoint-initdb.d/init.sql:ro \
    postgres:18-alpine
sleep 5
sudo docker run --rm --network boutique alpine:3.22 wget -qO- \
    --header 'Content-Type: application/json' \
    --post-data '{"nom": "Savon noir", "prix": 600}' http://api:8000/produits
sudo docker stop db && sudo docker rm db
sudo docker run -d --name db --network boutique --env-file db.env \
    -v pgdata:/var/lib/postgresql \
    -v ./db/init.sql:/docker-entrypoint-initdb.d/init.sql:ro \
    postgres:18-alpine
sleep 5
sudo docker run --rm --network boutique alpine:3.22 wget -qO- http://api:8000/produits
# … Savon noir est toujours là
sudo labo-verifier tp08                # OPS-803 ✓ (acquis)

# --- Ranger, pour laisser la place à Compose --------------------------------------------------
sudo docker stop api db && sudo docker rm api db
sudo docker network rm boutique
