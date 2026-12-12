#!/usr/bin/env bash
# Corrigé du TP 12 : toute la PKI de Mboa Market, de la racine au mTLS, en une fois.
# À lancer par l'élève (pas en root), depuis n'importe où : bash solution.sh
# Il ne refait que ce qui manque ; pour tout recommencer : sudo labo-reinitialiser tp12.
set -euo pipefail
cd ~/tp12

# OPS-1201 · la racine
if [ ! -f ca/racine.crt ]; then
	openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:P-384 -noenc -days 3650 \
		-subj "/O=Mboa Market/CN=Mboa Market Racine" \
		-addext "basicConstraints=critical,CA:TRUE" -addext "keyUsage=critical,keyCertSign,cRLSign" \
		-keyout ca/racine.key -out ca/racine.crt
	chmod 600 ca/racine.key
fi

# OPS-1202 · l'intermédiaire, limitée à mboa.internal
if [ ! -f ca/intermediaire.crt ]; then
	openssl req -new -newkey ec -pkeyopt ec_paramgen_curve:P-256 -noenc \
		-subj "/O=Mboa Market/CN=Mboa Market Intermediaire 1" -keyout ca/intermediaire.key -out ca/intermediaire.csr
	openssl x509 -req -in ca/intermediaire.csr -CA ca/racine.crt -CAkey ca/racine.key -CAcreateserial \
		-days 1825 -extfile extensions/intermediaire.ext -out ca/intermediaire.crt
	chmod 600 ca/intermediaire.key
fi

# OPS-1203 et 1204 · les certificats de web et d'api, et leurs chaînes
for nom in web api; do
	if [ ! -f "serveurs/$nom.crt" ]; then
		openssl req -new -newkey ec -pkeyopt ec_paramgen_curve:P-256 -noenc \
			-subj "/CN=$nom.mboa.internal" -keyout "serveurs/$nom.key" -out "serveurs/$nom.csr"
		openssl x509 -req -in "serveurs/$nom.csr" -CA ca/intermediaire.crt -CAkey ca/intermediaire.key \
			-CAcreateserial -days 90 -extfile "extensions/$nom.ext" -out "serveurs/$nom.crt"
	fi
	cat "serveurs/$nom.crt" ca/intermediaire.crt > "serveurs/$nom-chaine.crt"
done
cat ca/intermediaire.crt ca/racine.crt > serveurs/ca-chaine.crt
cp ca/racine.crt confiance/

# OPS-1205 · le certificat client d'alice
if [ ! -f clients/alice.crt ]; then
	openssl req -new -newkey ec -pkeyopt ec_paramgen_curve:P-256 -noenc \
		-subj "/O=Mboa Market/CN=alice" -keyout clients/alice.key -out clients/alice.csr
	openssl x509 -req -in clients/alice.csr -CA ca/intermediaire.crt -CAkey ca/intermediaire.key \
		-CAcreateserial -days 30 -extfile extensions/client.ext -out clients/alice.crt
fi

docker compose up -d --force-recreate web api poste
sleep 2
echo "--- web, vérifié avec la seule racine :"
curl -s https://web.mboa.internal:8443 --resolve web.mboa.internal:8443:127.0.0.1 --cacert ca/racine.crt
echo "--- api, sans certificat client :"
curl -s -o /dev/null -w '%{http_code}\n' https://api.mboa.internal:8444 --resolve api.mboa.internal:8444:127.0.0.1 --cacert ca/racine.crt
echo "--- api, avec le certificat d'alice :"
curl -s https://api.mboa.internal:8444 --resolve api.mboa.internal:8444:127.0.0.1 --cacert ca/racine.crt \
	--cert clients/alice.crt --key clients/alice.key
echo "--- sudo labo-verifier tp12 :"
sudo labo-verifier tp12
