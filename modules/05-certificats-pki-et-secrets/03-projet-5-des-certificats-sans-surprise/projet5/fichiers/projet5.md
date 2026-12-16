# Projet 5 · Des certificats sans surprise : ta PKI, ses pipelines, et un Jenkins qui n'invente plus rien

Tes dossiers : `~/mboa-pki` (nouveau : la PKI et ses pipelines) et `~/mboa-jenkins` (celui du
projet 4). À la fin :

- ta machine a **sa PKI** : une racine, une intermédiaire, limitées à tes noms ;
- Jenkins émet et révoque les certificats par **deux pipelines** qui demandent le CN, les SAN, le
  type, la durée et le renouvellement ;
- ton poste fait confiance à ta racine : `https://jenkins.<prénom>.formationdevops.xyz:8443` a son
  **cadenas** ;
- Ansible ne fabrique plus le certificat de Jenkins : **il insère** celui que la PKI a livré.

```text
 Jenkins : pki-emettre, pki-revoquer ── sudo -u pki ──► la PKI (/srv/pki, compte pki)
                                                          │ livre /srv/pki/emis/<cn>/ : cle.pem, certificat.pem, chaine.pem
 Ansible (mboa-jenkins) ─── lit la livraison, l'insère ───┘──► le keystore de Jenkins (HTTPS :8443)
 ton poste : la racine dans le magasin de la machine ─► le cadenas
```

Vérifie autant que tu veux : `sudo labo-verifier projet5`.

Les règles :

- la PKI appartient au compte `pki` : tu passes par `sudo pki-…` ou par Jenkins, jamais par `cat` ou
  `cp` sur ses clés ;
- aucune clé dans Git, ni dans `mboa-pki`, ni dans `mboa-jenkins` ;
- la phrase de passe de la racine est la tienne : note-la hors de la machine, jamais au projecteur ;
- le certificat de ton Jenkins passe par le pipeline, pas par la ligne de commande : le journal de la
  PKI (`/srv/pki/journal`) le montre.

---

## P5-01 ★ La PKI sur ta machine

```bash
cd ~/mboa-pki
less README.md                          # ce que tu installes, et pourquoi
sudo ./installer
id pki                                  # un compte système, sans shell
ls -la /srv/pki                         # racine/ et intermediaire/ : drwx------ pki
sudo -l -U jenkins                      # (pki) NOPASSWD: /usr/local/sbin/pki-emettre, …
systemctl list-timers pki-renouveler.timer
```

C'est fait quand : le compte `pki`, les commandes `pki-*`, la règle sudo de Jenkins et le minuteur
sont en place.

## P5-02 ★★ La racine et l'intermédiaire

```bash
sudo pki-init                           # choisis la phrase de passe de la racine, et note-la hors de la machine
openssl x509 -in /srv/pki/publics/racine.crt -noout -subject -dates -ext basicConstraints,nameConstraints
openssl x509 -in /srv/pki/publics/intermediaire.crt -noout -subject -issuer -ext basicConstraints
openssl verify -CAfile /srv/pki/publics/racine.crt /srv/pki/publics/intermediaire.crt
sudo head -1 /srv/pki/racine/racine.key  # -----BEGIN ENCRYPTED PRIVATE KEY-----
```

Note l'empreinte SHA-256 de la racine qu'affiche `pki-init` : tu la compareras sur ton poste (P5-05).

C'est fait quand : la racine (clé chiffrée, limitée à tes noms) a signé l'intermédiaire (`pathlen:0`),
et la CRL est publiée dans `/srv/pki/publics/`.

## P5-03 ★ Jenkins sait faire des pipelines

Le dépôt sur GitHub (public : il ne contient que du code, et Jenkins le lit sans mot de passe) :

```bash
cd ~/mboa-pki
git init -b main
git add .
git commit -m "La PKI de Mboa Market et ses pipelines"
gh repo create mboa-pki --public --source . --push
```

Dans Jenkins (`https://jenkins.<prénom>.formationdevops.xyz:8443`, compte admin) :

1. **Manage Jenkins → Plugins → Available plugins** : coche **Pipeline**, **Git** et **Pipeline Graph
   View**, puis **Install**, et coche « Restart Jenkins when installation is complete ».
2. **New Item** → `pki-emettre` → **Pipeline** → OK. En bas, *Definition* : **Pipeline script from
   SCM** → SCM **Git** → *Repository URL* `https://github.com/<ton-compte>/mboa-pki.git` → *Branch*
   `*/main` → *Script Path* `jenkins/emettre.Jenkinsfile` → **Save**.
3. **Build Now** une fois : le build finit gris, « not built ». C'est normal : Jenkins vient de lire
   le Jenkinsfile et d'enregistrer ses paramètres. Le menu dit maintenant **Build with Parameters**.
4. Pareil pour `pki-revoquer`, avec *Script Path* `jenkins/revoquer.Jenkinsfile`.

C'est fait quand : les deux jobs existent, lisent leur Jenkinsfile sur GitHub, et ont leurs paramètres.

## P5-04 ★★ Le pipeline d'émission, trois types

`pki-emettre` → **Build with Parameters**, trois fois :

| CN | SAN | TYPE | DUREE | RENOUVELER | P12 |
|---|---|---|---|---|---|
| `web.mboa.internal` | `DNS:www.mboa.internal` | serveur | 30 | coché | non |
| `<prénom>` | (vide) | client | 7 | décoché | moderne, avec un mot de passe |
| `sauvegardes` | (vide) | donnees | 365 | décoché | non |

Ouvre un build : les étapes (Paramètres, Valider, Émettre, Vérifier, Livrer), la console, les
artefacts. Puis essaie une demande que la PKI doit refuser : CN `www.google.com`. Le build est rouge
à l'étape Valider ; lis pourquoi.

```bash
sudo pki-lister
sudo tail -n 5 /srv/pki/journal          # par=admin trace=jenkins-pki-emettre-…
```

C'est fait quand : trois certificats de trois types différents ont été émis par des builds de
`pki-emettre`.

## P5-05 ★★ La racine sur ton poste, et le certificat de ton Jenkins

1. **Récupère la racine** : les artefacts d'un build de `pki-emettre` → `racine.crt`, ou depuis ton
   poste : `scp <ton-compte>@<ton-ip>:/srv/pki/publics/racine.crt .`
2. **Compare son empreinte** avec celle de `pki-init` (P5-02) : Windows l'affiche dans Détails →
   Empreinte numérique (SHA-1, aussi affichée par `pki-init`).
3. **Installe-la dans le magasin de ta machine**, parmi les autorités racines de confiance :
    - Windows : double-clic → Installer le certificat → **Ordinateur local** → Placer tous les
      certificats dans le magasin suivant → **Autorités de certification racines de confiance** ;
    - macOS : `sudo security add-trusted-cert -d -r trustRoot -k /Library/Keychains/System.keychain racine.crt` ;
    - Linux : `sudo cp racine.crt /usr/local/share/ca-certificates/mboa-<prénom>.crt && sudo update-ca-certificates`,
      puis dans les réglages de Chrome et de Firefox (Autorités → Importer).
4. Ferme et rouvre le navigateur, ouvre ton Jenkins : **toujours l'avertissement**. Pourquoi ? Son
   certificat vient encore de l'autorité du projet 4, pas de ta PKI.
5. `pki-emettre` → **Build with Parameters** : CN `jenkins.<prénom>.formationdevops.xyz`, TYPE
   serveur, DUREE 90, RENOUVELER coché.

```bash
sudo ls -l /srv/pki/emis/jenkins.<prénom>.formationdevops.xyz/
sudo cat /srv/pki/emis/jenkins.<prénom>.formationdevops.xyz/infos
```

C'est fait quand : le certificat de `jenkins.<prénom>.formationdevops.xyz` est émis par le pipeline,
de type serveur, et renouvelé tout seul. Le cadenas : à l'étape suivante.

## P5-06 ★★ Ansible n'invente plus de certificat : il l'insère

Dans `~/mboa-jenkins`, on retire tout ce qui fabriquait un certificat, et le rôle insère ce que la PKI
a livré :

```bash
cd ~/mboa-jenkins
git rm -r --ignore-unmatch autorite.yml pki      # l'autorité du projet 4 : son playbook, son certificat, sa clé
nano group_vars/all/main.yml             # supprime jenkins_ca_certificat et jenkins_ca_cle, ajoute jenkins_certificat_dossier
nano roles/jenkins/defaults/main.yml     # la même variable, et le commentaire « À fournir » sans l'autorité
nano roles/jenkins/tasks/certificat.yml  # le nouveau fichier, ci-dessous
```

`group_vars/all/main.yml`, à la place des deux variables de l'autorité :

```yaml
# Le certificat de Jenkins : émis par la PKI de la machine (pipeline pki-emettre), livré ici.
# Ansible ne fait que l'insérer dans le keystore.
jenkins_certificat_dossier: "/srv/pki/emis/{{ jenkins_domaine }}"
```

`roles/jenkins/defaults/main.yml`, la fin :

```yaml
# Le dossier où la PKI livre le certificat de Jenkins, sur la machine : cle.pem, certificat.pem,
# chaine.pem. Le rôle l'insère dans le keystore ; il ne fabrique plus rien.
jenkins_certificat_dossier: "/srv/pki/emis/{{ jenkins_domaine }}"

# À fournir, chiffrés par Vault :
#   jenkins_admin_mot_de_passe       le mot de passe du compte admin
#   jenkins_keystore_mot_de_passe    celui du keystore
```

`roles/jenkins/tasks/certificat.yml`, tout le fichier :

```yaml
# Le certificat de Jenkins vient de la PKI de Mboa Market (le pipeline pki-emettre) : le rôle ne le
# fabrique plus. Il prend ce que la PKI a livré dans jenkins_certificat_dossier (cle.pem,
# certificat.pem, chaine.pem), le contrôle, et l'insère dans le keystore de Jenkins.
- name: Le certificat livré par la PKI est-il là ?
  ansible.builtin.stat:
    path: "{{ jenkins_certificat_dossier }}/certificat.pem"
  register: jenkins_certificat_livre

- name: Sans certificat livré, on s'arrête (le rôle n'en fabrique plus)
  ansible.builtin.assert:
    that: jenkins_certificat_livre.stat.exists
    fail_msg: >-
      Aucun certificat dans {{ jenkins_certificat_dossier }}. Émets-le d'abord avec le pipeline
      pki-emettre : CN {{ jenkins_domaine }}, type serveur.
    quiet: true

- name: Ce que dit le certificat
  community.crypto.x509_certificate_info:
    path: "{{ jenkins_certificat_dossier }}/certificat.pem"
    valid_at:
      dans_15_jours: "+15d"
  register: jenkins_certificat_infos

- name: La partie publique de sa clé
  community.crypto.openssl_privatekey_info:
    path: "{{ jenkins_certificat_dossier }}/cle.pem"
  register: jenkins_cle_infos

- name: On n'insère qu'un certificat valide, à notre nom, pour un serveur, avec sa clé
  ansible.builtin.assert:
    that:
      - not jenkins_certificat_infos.expired
      - ("DNS:" ~ jenkins_domaine) in jenkins_certificat_infos.subject_alt_name
      - jenkins_certificat_infos.extended_key_usage | default([]) | intersect(["serverAuth", "TLS Web Server Authentication"]) | length > 0
      - jenkins_certificat_infos.public_key == jenkins_cle_infos.public_key
    fail_msg: >-
      Le certificat de {{ jenkins_certificat_dossier }} ne convient pas : il est expiré, ou pas pour
      {{ jenkins_domaine }}, ou pas de type serveur, ou sa clé n'est pas la sienne. Réémets-le avec
      le pipeline pki-emettre.
    quiet: true

- name: Il expire dans moins de 15 jours, on le dit (la PKI aurait dû le renouveler)
  ansible.builtin.debug:
    msg: >-
      Attention : le certificat de Jenkins expire le
      {{ (jenkins_certificat_infos.not_after | ansible.builtin.to_datetime('%Y%m%d%H%M%SZ')).strftime('%d/%m/%Y') }}
      (sudo pki-renouveler --essai).
  when: not jenkins_certificat_infos.valid_at.dans_15_jours

- name: Le keystore de Jenkins (PKCS#12) avec la clé, le certificat et la chaîne, tels que livrés
  community.crypto.openssl_pkcs12:
    path: /var/lib/jenkins/jenkins.p12
    privatekey_path: "{{ jenkins_certificat_dossier }}/cle.pem"
    certificate_path: "{{ jenkins_certificat_dossier }}/certificat.pem"
    # L'intermédiaire dans le keystore : Jenkins l'envoie avec son certificat, et le navigateur,
    # qui ne connaît que la racine, peut remonter la chaîne.
    other_certificates:
      - "{{ jenkins_certificat_dossier }}/chaine.pem"
    other_certificates_parse_all: true
    friendly_name: jenkins
    passphrase: "{{ jenkins_keystore_mot_de_passe }}"
    owner: jenkins
    group: jenkins
    mode: "0600"
  no_log: true
  notify: Redémarrer Jenkins

- name: L'ancien certificat, fabriqué par Ansible au projet 4, disparaît
  ansible.builtin.file:
    path: "{{ item }}"
    state: absent
  loop:
    - /etc/jenkins/jenkins.key
    - /etc/jenkins/jenkins.crt
```

Le test Molecule et la CI changent aussi (une PKI de test, et plus de clé d'autorité à vérifier) :
les fichiers sont prêts, copie-les.

```bash
cp /srv/mboamarket/projet5/mboa-jenkins/roles/jenkins/molecule/default/*.yml roles/jenkins/molecule/default/
cp /srv/mboamarket/projet5/mboa-jenkins/.github/workflows/ci.yml .github/workflows/ci.yml
ansible-lint
ansible-playbook site.yml --ask-vault-pass       # « Le keystore… : changed », puis Jenkins redémarre
git add -A
git commit -m "Le certificat de Jenkins vient de la PKI : Ansible l'insère"
git push
```

Rouvre ton Jenkins : **le cadenas**. Clique dessus : émis par *Mboa Market Intermediaire <prénom>*,
lui-même par *Mboa Market Racine <prénom>*.

L'ancienne autorité reste dans l'historique Git, chiffrée : elle ne signe plus rien. Si tu avais
installé son certificat (`mboa-ca.crt`) sur ton poste, retire-le : une racine qui ne sert plus est
un risque sans contrepartie.

C'est fait quand : Jenkins présente le certificat de la PKI avec sa chaîne, le dépôt n'a plus ni
autorité ni signature, et tout est sur GitHub.

## P5-07 ★★ Le pipeline de révocation

`pki-revoquer` → **Build with Parameters** : CN `<prénom>` (ton certificat client de P5-04), RAISON
`affiliationChanged`. Le build montre le certificat, puis s'arrête sur **Confirmer** : survole
l'étape (ou ouvre la console) et clique **Révoquer**. L'étape Vérifier doit dire `certificate
revoked`.

```bash
sudo pki-lister                          # révoqué (affiliationChanged, le …)
openssl crl -in /srv/pki/publics/intermediaire.crl -noout -text | grep -A 4 "Serial Number"
```

C'est fait quand : un certificat a été révoqué par un build de `pki-revoquer`, et la CRL publiée le
contient.

## P5-08 ★★★ L'incident : la clé de Jenkins a fuité

Ce matin, le contenu de `cle.pem` de Jenkins a été collé dans un ticket de support. Elle est
**compromise**. Tu as dix minutes :

**1.** `pki-revoquer` : CN `jenkins.<prénom>.formationdevops.xyz`, RAISON `keyCompromise`, Révoquer.

**2.** Constate que Jenkins sert maintenant un certificat révoqué :

```bash
d=jenkins.<prénom>.formationdevops.xyz
curl -sS -o /dev/null --resolve $d:8443:127.0.0.1 --cacert /srv/pki/publics/racine.crt \
    --crlfile /srv/pki/publics/crl.pem https://$d:8443/login       # (60) certificate revoked
```

**3.** `pki-emettre` : un nouveau certificat pour le même nom (serveur, 90 jours, RENOUVELER coché).
Pas besoin de REMPLACER : l'ancien est déjà révoqué.

**4.** Ansible l'insère : `ansible-playbook site.yml --ask-vault-pass` (ou le workflow Déploiement).

**5.** Le même `curl` répond, sans erreur. Le cadenas est toujours là : la racine n'a pas changé.

C'est fait quand : l'ancien certificat de Jenkins est révoqué (`keyCompromise`) par le pipeline, et
Jenkins sert un nouveau certificat, avec une nouvelle clé.

## P5-09 ★ Le renouvellement, sans y penser

```bash
sudo pki-renouveler --essai                       # quand chaque certificat sera renouvelé
sudo systemctl start pki-renouveler.service       # un tour, maintenant, comme cette nuit à 3 h
sudo journalctl -u pki-renouveler -n 20
systemctl list-timers pki-renouveler.timer
sudo pki-renouveler --forcer web.mboa.internal    # un renouvellement tout de suite, pour le voir
sudo pki-lister                                   # deux web.mboa.internal valides : l'ancien vit jusqu'à sa fin
```

C'est fait quand : le minuteur est actif, il a déjà tourné une fois, et le certificat de Jenkins est
marqué « renouveler ».
