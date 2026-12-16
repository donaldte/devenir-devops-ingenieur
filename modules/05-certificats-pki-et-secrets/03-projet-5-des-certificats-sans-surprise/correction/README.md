# Corrigé du projet 5 — des certificats sans surprise

> **Essaie d'abord sans regarder.** Fais les étapes, vérifie avec `sudo labo-verifier projet5`, et ne
> viens ici qu'après, ou quand tu bloques vraiment.

| Quoi | Où |
|---|---|
| la PKI et ses deux pipelines (le point de départ, déjà complet) | [`projet5/fichiers/depart/mboa-pki/`](../projet5/fichiers/depart/mboa-pki/), posé dans `~/mboa-pki` |
| le projet Ansible **après** le projet 5 | [`mboa-jenkins/`](mboa-jenkins/) |
| le projet joué sur une machine, étape par étape | [`solution.sh`](solution.sh) |

## Ce qui change dans mboa-jenkins

| Fichier | Avant (projet 4) | Après (projet 5) |
|---|---|---|
| `autorite.yml`, `pki/` | l'autorité de Mboa Market, clé chiffrée dans Git | **supprimés** : l'autorité vit dans la PKI de la machine |
| `group_vars/all/main.yml` | `jenkins_ca_certificat`, `jenkins_ca_cle` | `jenkins_certificat_dossier: "/srv/pki/emis/{{ jenkins_domaine }}"` |
| `roles/jenkins/tasks/certificat.yml` | crée la clé, la CSR, signe (`ownca`), fait le keystore | contrôle la livraison (là, valide, à son nom, serveur, la bonne clé), puis l'insère dans le keystore **avec la chaîne** |
| `roles/jenkins/defaults/main.yml` | « à fournir : l'autorité » | la variable du dossier de livraison |
| `molecule/default/*.yml` | une autorité de test, passée en variables | une PKI de test (racine, intermédiaire), livrée dans le conteneur ; le test ne fait confiance qu'à la racine : il prouve que Jenkins envoie la chaîne |
| `.github/workflows/ci.yml` | vérifie que `pki/mboa-ca.key` est chiffrée | vérifie le coffre, et qu'**aucune** clé privée en clair n'est dans le dépôt |

`deploiement.yml` ne change pas : la livraison est sur la machine visée, le runner n'en a pas besoin.

## Étape par étape

| Étape | La preuve | Le piège fréquent |
|---|---|---|
| P5-01 | `sudo -l -U jenkins` montre les quatre commandes, en `(pki) NOPASSWD` | lancer `./installer` sans sudo |
| P5-02 | `openssl verify -CAfile racine.crt intermediaire.crt` : OK ; la clé de la racine commence par `ENCRYPTED` | une phrase de passe oubliée : il faut tout recréer (la racine sur les postes aussi) |
| P5-03 | les jobs lisent `jenkins/<job>.Jenkinsfile` sur GitHub ; le premier build finit « not built » | un dépôt privé : Jenkins ne peut pas le lire sans identifiants |
| P5-04 | `sudo pki-lister` ; dans le journal, `trace=jenkins-pki-emettre-<n>` | un CN en majuscules, un espace, un nom hors de `<prénom>.formationdevops.xyz` ou `mboa.internal` : refusé à Valider, c'est voulu |
| P5-05 | `/srv/pki/emis/jenkins.<prénom>.formationdevops.xyz/infos` : `type=serveur`, `renouveler=oui` | la racine installée pour l'utilisateur (Windows : « Utilisateur actuel ») au lieu de la machine ; ou l'avertissement qui reste : normal tant qu'Ansible n'a pas inséré |
| P5-06 | `openssl s_client … -CAfile /srv/pki/publics/racine.crt` : `Verify return code: 0`, deux certificats envoyés | oublier `other_certificates` : Jenkins n'envoie pas l'intermédiaire, le navigateur refuse (« unable to verify the first certificate ») |
| P5-07 | l'étape Vérifier : `certificate revoked` ; la série est dans `intermediaire.crl` | ne pas cliquer **Révoquer** : le build attend, puis abandonne au bout de 15 minutes |
| P5-08 | l'ancien : `révoqué (keyCompromise)` ; le nouveau : servi par Jenkins, autre série, autre clé | réémettre avant de révoquer : refusé (le nom est pris), il fallait REMPLACER ou révoquer d'abord |
| P5-09 | `renouveler-tour` dans le journal ; le minuteur actif | — |

## Les sorties à connaître

```text
$ openssl s_client -connect 127.0.0.1:8443 -servername jenkins.<prénom>.formationdevops.xyz \
    -CAfile /srv/pki/publics/racine.crt < /dev/null 2>/dev/null | grep -E "^ ?[0-9] s:|Verify"
 0 s:O = Mboa Market, OU = serveur, CN = jenkins.<prénom>.formationdevops.xyz
 1 s:O = Mboa Market, OU = PKI de <prénom>, CN = Mboa Market Intermediaire <prénom>
Verify return code: 0 (ok)

$ curl -sS -o /dev/null --resolve jenkins.<prénom>.formationdevops.xyz:8443:127.0.0.1 \
    --cacert /srv/pki/publics/racine.crt --crlfile /srv/pki/publics/crl.pem https://jenkins.<prénom>.formationdevops.xyz:8443/login
curl: (60) SSL certificate problem: certificate revoked        ← pendant l'incident, avant la réinsertion
```

`curl --crlfile` (comme nginx avec `ssl_crl`) vérifie **toute** la chaîne : il lui faut la CRL de
l'intermédiaire **et** celle de la racine. C'est pourquoi la PKI publie `crl.pem`, qui contient les
deux ; avec la seule `intermediaire.crl`, curl répond `unable to get certificate CRL`.
