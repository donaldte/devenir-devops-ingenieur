# Cours 12 · mboa-jenkins : un Jenkins par machine, livré par GitHub Actions · le déroulé du formateur

> 🎬 **Le déroulé de la séance**, tel que le formateur l'a suivi pendant le cours enregistré : ce qu'il dit,
> ce qu'il tape, et ce qui s'affiche. Pendant la formation, `centrale` était la machine du formateur, et
> chaque élève avait `prénom.formationdevops.xyz` ; chez toi, c'est **ta** machine de labo et **ton** domaine.
> Les commandes `bash tp.sh …` du formateur deviennent `sudo ./labo.sh …` ([DEMARRER.md](../../../DEMARRER.md)).

**3 heures, avec 10 minutes de pause · tu fais, ils regardent leur machine · dans le plan, les heures
comptent depuis le début du cours (0:00)**

Le mini-projet « type entreprise » qui reprend tout le cours d'hier : un **playbook**, **notre rôle**,
un **rôle téléchargé** (`geerlingguy.java`), des **collections** (`community.crypto`,
`community.general`), **Galaxy**, **Vault**, **ansible-lint**, un test **Molecule**, et la **CI/CD
GitHub Actions**, qui se connecte aux machines avec la clé d'Ansible d'hier.

**Ce qu'on livre ce soir.** Sur chaque machine choisie (par nom ou par adresse IP), un Jenkins LTS qui
répond à `https://jenkins.<nom>.formationdevops.xyz:8443` :

- Java 25 (la dernière LTS de Java), puis la dernière LTS de Jenkins, avec la méthode officielle de
  jenkins.io ;
- deux environnements, comme hier : la **préproduction** (centrale), puis la **production** (leurs
  machines) ;
- HTTPS **seulement**, avec un **keystore** PKCS#12 qui contient la clé et le certificat de la machine ;
- un certificat signé par **l'autorité de certification de Mboa Market**, créée ce soir, dont la clé
  vit chiffrée dans le dépôt ;
- un compte **admin** déjà créé, sans l'assistant de démarrage ; son mot de passe vient du coffre ;
- tout ça par **GitHub Actions** : la CI relit et teste chaque pull request, le déploiement se lance
  à la main, en choisissant les machines.

**Comment lire ce déroulé.** Comme hier : **Le but**, **Tu dis**, **Je fais** (sur centrale, au
projecteur), **Ils voient** (sur leur machine, ou dans leur navigateur), **Ils retiennent**. Les
fichiers marqués **à taper** s'écrivent en direct ; ceux marqués **à copier du corrigé** (le test
Molecule et les deux workflows) se copient depuis `corrige/mboa-jenkins`, puis se lisent ligne à ligne
avec eux.

## Le plan

| Début | Bloc | |
|---|---|---|
| 0:00 | Le ticket, et l'architecture | |
| 0:15 | Le dépôt : ansible.cfg, l'inventaire | à taper |
| 0:25 | Galaxy : les collections et le rôle Java | à taper |
| 0:35 | L'autorité de certification de Mboa Market | à taper |
| 0:50 | Les variables et le coffre | à taper |
| 1:00 | Le rôle jenkins, 1/3 : installer | à taper |
| 1:15 | **Pause** (10 min) | |
| 1:25 | Le rôle jenkins, 2/3 : le certificat et le keystore | à taper |
| 1:45 | Le rôle jenkins, 3/3 : HTTPS, le compte admin, le pare-feu | à taper |
| 2:00 | La préproduction : centrale | |
| 2:10 | ansible-lint, et le test Molecule | à copier |
| 2:20 | GitHub Actions : la CI | à copier |
| 2:30 | GitHub Actions : le déploiement, sur leurs machines | à copier |
| 2:50 | À retenir | |

## Avant le cours (la veille si possible, puis une heure avant)

**1. Le DNS, la veille.** Namecheap → Domain List → `formationdevops.xyz` → Manage → Advanced DNS →
Add New Record, huit fois, comme pour la boutique du projet 2 :

| Type | Host | Value | TTL |
|---|---|---|---|
| CNAME Record | `jenkins.centrale` | `centrale.formationdevops.xyz.` | 5 min |
| CNAME Record | `jenkins.nora` | `nora.formationdevops.xyz.` | 5 min |
| CNAME Record | `jenkins.omar` | `omar.formationdevops.xyz.` | 5 min |
| CNAME Record | `jenkins.diane` | `diane.formationdevops.xyz.` | 5 min |
| CNAME Record | `jenkins.bruno` | `bruno.formationdevops.xyz.` | 5 min |
| CNAME Record | `jenkins.carine` | `carine.formationdevops.xyz.` | 5 min |
| CNAME Record | `jenkins.elise` | `elise.formationdevops.xyz.` | 5 min |
| CNAME Record | `jenkins.ulysse` | `ulysse.formationdevops.xyz.` | 5 min |

```bash
nslookup jenkins.nora.formationdevops.xyz        # un alias, puis l'adresse de nora
```

**2. La clé d'Ansible d'hier est toujours là.** Sur centrale (`ssh labo-centrale`) :

```bash
ls ~/.ssh/ansible_ed25519 ~/machines.txt
cd ~/mboa-ansible && ansible -i inventaires/prod all -m ping     # vert partout
ansible -i inventaires/prod all -m command -a "free -m"          # Jenkins veut 1 Go de libre
ansible -i inventaires/prod all -m command -a "ss -tln sport = :8443"   # rien n'écoute sur 8443
```

Une machine manque ? Depuis ton ordinateur : `bash connecter.sh <prénom>`.

**3. GitHub sur centrale, hors projecteur.**

```bash
apt install -y gh
gh auth login                  # GitHub.com, HTTPS, « Login with a web browser » : un code à recopier
gh auth setup-git              # git push passe par gh
git config --global user.name "Donald Tedom"
git config --global user.email "ton-email@exemple.com"
```

**4. Deux mots de passe, choisis avant, jamais au projecteur** : celui du **coffre** (Vault) et
celui du **compte admin** de Jenkins (lettres, chiffres et tirets : pas d'apostrophe ni
d'antislash). Le second, tu le donneras aux élèves de vive voix ou en message privé.

**5. Le corrigé sur centrale** (tu y copieras le test Molecule et les deux workflows). Depuis ton
ordinateur, dans le dossier du kit : `scp -r corrige labo-centrale:`. Il ne va jamais sur leurs machines.

**6. Prévenir les élèves** : Jenkins va s'installer chez eux, sur le port 8443, avec une règle de plus
dans leur pare-feu (`allow 8443/tcp`) ; rien d'autre ne change : ni SSH, ni Traefik, ni la boutique.

---

## 0:00 · Le ticket, et l'architecture (15 min)

**Le but** : partir d'un vrai besoin, comme en entreprise.

**Tu dis** : voilà le ticket que l'équipe plateforme reçoit ce matin.

> **OPS-1201 · Un Jenkins par équipe**
> Chaque équipe veut son propre Jenkins, à son nom, en HTTPS, avec un compte admin prêt à l'emploi.
> Critères d'acceptation :
> 1. `https://jenkins.<équipe>.formationdevops.xyz:8443`, avec un certificat de l'entreprise ;
> 2. pas d'assistant de démarrage : on se connecte avec le compte admin ;
> 3. aucun secret en clair dans le dépôt ;
> 4. jamais d'installation à la main : la CI relit et teste, le déploiement passe par GitHub Actions ;
> 5. on choisit les machines : une, plusieurs, par nom ou par adresse IP ;
> 6. la préproduction d'abord, puis la production.

Au tableau :

```text
   centrale (toi)                        GitHub : donaldte/mboa-jenkins
   ~/mboa-jenkins ── git push ──►  le code ; les secrets : clé SSH, empreintes, mot de passe du coffre
                                      │
                    pull request ─────┤ CI : ansible-lint, puis Molecule (un vrai Jenkins, jeté)
                                      │
                 « Run workflow » ────┤ Déploiement : machines = nora,diane
                                      ▼
                     runner GitHub : ansible-playbook ── SSH, clé d'Ansible ──► leurs machines
                                                                                 Java 25 + Jenkins
                                                                                 HTTPS :8443
```

**Le certificat, en trois mots.** Une **autorité de certification** (CA) est une clé qui signe des
certificats. Le navigateur fait confiance à un certificat s'il connaît l'autorité qui l'a signé.
Let's Encrypt est une autorité publique ; en entreprise, on a souvent **sa propre autorité** pour les
outils internes. C'est ce qu'on fait : l'autorité de Mboa Market signe le certificat de chaque Jenkins,
et vous l'ajouterez une fois à votre navigateur. Pourquoi pas Let's Encrypt ? Il vérifie le nom par le
port 80, et chez vous, le port 80 appartient au Traefik de la boutique.

**Le keystore.** Jenkins est une application Java ; Java range clé et certificat dans un **keystore**,
un fichier protégé par un mot de passe. Le format standard est PKCS#12 (`.p12`).

**Log4Shell ?** La faille de 2021 touchait la bibliothèque Log4j. Le cœur de Jenkins ne s'en sert pas,
et on installe la dernière LTS de Jenkins, à jour, sur la dernière LTS de Java (25).

**Ils retiennent** : un ticket, des critères d'acceptation, et un dépôt qui décrit tout.

## 0:15 · Le dépôt : ansible.cfg, l'inventaire (10 min) · à taper

**Je fais**

```bash
mkdir ~/mboa-jenkins && cd ~/mboa-jenkins
git init -b main
nano ansible.cfg
```

```ini
[defaults]
# La préproduction par défaut ; la production se demande : -i inventaires/prod
inventory = inventaires/preprod
# galaxy/ : les rôles téléchargés (hors de Git) ; roles/ : les nôtres.
roles_path = galaxy:roles
private_key_file = ~/.ssh/ansible_ed25519
interpreter_python = auto_silent
nocows = True
```

**Tu dis** : `roles_path = galaxy:roles` : `ansible-galaxy` installe dans le premier dossier, `galaxy/`.
Ce qu'on télécharge ne se mélange pas à ce qu'on écrit, et ne va pas dans Git. `nocows` : depuis hier,
`cowsay` est sur certaines machines, et Ansible dessinerait une vache par tâche.

```bash
mkdir -p inventaires/preprod/group_vars/all inventaires/prod/group_vars/all
nano inventaires/preprod/hosts.ini     # la ligne de centrale (cat ~/machines.txt)
nano inventaires/prod/hosts.ini        # les 7 autres lignes
```

```ini
# La préproduction : centrale. Les adresses : cat ~/machines.txt sur centrale.
[jenkins]
centrale ansible_host=203.0.113.x ansible_user=root
```

```ini
# La production : les machines des élèves. Les adresses : cat ~/machines.txt sur centrale.
[jenkins]
nora ansible_host=203.0.113.x ansible_user=root
omar ansible_host=203.0.113.x ansible_user=root
diane ansible_host=198.51.100.x ansible_user=ubuntu
bruno ansible_host=198.51.100.x ansible_user=ubuntu
carine ansible_host=198.51.100.x ansible_user=ubuntu
elise ansible_host=198.51.100.x ansible_user=ubuntu
ulysse ansible_host=198.51.100.x ansible_user=ubuntu
```

```bash
echo "env_nom: préproduction" > inventaires/preprod/group_vars/all/env.yml
echo "env_nom: production" > inventaires/prod/group_vars/all/env.yml
```

```bash
printf 'galaxy/\n.ansible/\n' > .gitignore     # les rôles téléchargés ; le cache d'ansible-lint
ansible jenkins -m ping                        # la préproduction : centrale
ansible -i inventaires/prod jenkins -m ping    # la production : leurs 7 machines
```

**Tu dis** : comme hier, deux inventaires : la **préproduction** (centrale) et la **production** (vos
machines). Par défaut, c'est la préproduction (`ansible.cfg`) : la production, il faut la demander
(`-i inventaires/prod`). `env.yml` : le nom de l'environnement, qu'on verra dans le bandeau de Jenkins.
Au déploiement, on choisit l'environnement, puis les machines.

## 0:25 · Galaxy : les collections et le rôle Java (10 min) · à taper

**Je fais**

```bash
nano requirements.yml
```

```yaml
# Ce que le projet prend sur Galaxy : ansible-galaxy install -r requirements.yml
collections:
  - name: community.crypto      # clés, certificats, keystore
    version: 3.6.0
  - name: community.general     # le pare-feu (ufw)
    version: 13.5.2
  - name: community.docker      # Molecule
    version: 5.4.1
  - name: ansible.posix         # Molecule
    version: 2.2.2

roles:
  - name: geerlingguy.java      # Java, par Jeff Geerling
```

```bash
ansible-galaxy install -r requirements.yml
ls galaxy/geerlingguy.java            # defaults  meta  tasks  templates  vars …
cat galaxy/geerlingguy.java/defaults/main.yml
ansible-galaxy role list -p galaxy    # - geerlingguy.java, <version>
```

**Tu dis** : hier, on a *lu* un rôle de Jeff Geerling ; ce soir, on s'en **sert**. Pas besoin
d'écrire « installer Java » : quelqu'un l'a fait, testé sur dix systèmes, et des milliers de gens
l'utilisent. On lui donne juste sa variable, `java_packages`.

Puis on écrit la version installée, comme pour les collections :

```yaml
roles:
  - name: geerlingguy.java      # Java, par Jeff Geerling
    version: <la version de « ansible-galaxy role list »>
```

**Ils retiennent** : `requirements.yml` liste ce qu'on prend dehors, avec les versions ; `galaxy/`
n'est pas dans Git, la CI le réinstalle.

## 0:35 · L'autorité de certification de Mboa Market (15 min) · à taper

**Le but** : créer l'autorité une fois, et ne jamais laisser sa clé en clair.

**Je fais**

```bash
mkdir pki
nano autorite.yml
```

```yaml
# autorite.yml : l'autorité de certification de Mboa Market, créée une fois, sur centrale.
#   ansible-playbook autorite.yml
#   ansible-vault encrypt pki/mboa-ca.key      tout de suite : la clé ne part jamais en clair dans Git
- name: L'autorité de certification de Mboa Market
  hosts: localhost
  connection: local
  gather_facts: false
  tasks:
    - name: L'autorité existe-t-elle déjà ?
      ansible.builtin.stat:
        path: "{{ playbook_dir }}/pki/mboa-ca.key"
      register: autorite_cle

    - name: Elle existe, on n'y touche pas (une nouvelle rendrait tous les certificats faux)
      ansible.builtin.meta: end_play
      when: autorite_cle.stat.exists

    - name: Sa clé privée
      community.crypto.openssl_privatekey:
        path: "{{ playbook_dir }}/pki/mboa-ca.key"
        mode: "0600"

    - name: Sa demande de certificat
      community.crypto.openssl_csr_pipe:
        privatekey_path: "{{ playbook_dir }}/pki/mboa-ca.key"
        common_name: Mboa Market CA
        use_common_name_for_san: false
        basic_constraints:
          - "CA:TRUE"
        basic_constraints_critical: true
        key_usage:
          - keyCertSign
          - cRLSign
        key_usage_critical: true
      register: autorite_csr
      changed_when: false

    - name: Son certificat, signé par elle-même, pour 10 ans
      community.crypto.x509_certificate:
        path: "{{ playbook_dir }}/pki/mboa-ca.crt"
        csr_content: "{{ autorite_csr.csr }}"
        privatekey_path: "{{ playbook_dir }}/pki/mboa-ca.key"
        provider: selfsigned
        selfsigned_not_after: +3650d
```

**Tu dis** : trois modules de la **collection** `community.crypto` : une clé, une **demande** (CSR :
« voici ma clé publique et mon nom, signez-moi »), un certificat. `CA:TRUE` et `keyCertSign` : ce
certificat a le droit d'en signer d'autres. Le playbook tourne sur `localhost` : centrale elle-même.

```bash
ansible-playbook autorite.yml
openssl x509 -in pki/mboa-ca.crt -noout -subject -dates
# subject=CN = Mboa Market CA
# notBefore=Dec  6 …  notAfter=Dec  3 … 2036
ansible-vault encrypt pki/mboa-ca.key       # le mot de passe du coffre, tapé sans s'afficher
head -1 pki/mboa-ca.key                     # $ANSIBLE_VAULT;1.1;AES256
ansible-playbook autorite.yml                      # relancé : « Elle existe, on n'y touche pas »
```

**Tu dis** : `pki/mboa-ca.crt` est **public** : il ira chez chacun de vous. `pki/mboa-ca.key` est le
secret le plus précieux du projet : avec, on fabrique un certificat pour n'importe quel nom. Hier, on
chiffrait une variable ; ce soir, un fichier entier. La garde du début empêche de recréer l'autorité
par erreur.

**Ils retiennent** : une autorité = une clé qui signe ; son certificat se partage, sa clé se chiffre.

## 0:50 · Les variables et le coffre (10 min) · à taper

**Je fais**

```bash
mkdir -p group_vars/all
nano group_vars/all/main.yml
```

```yaml
# Java 25, la dernière LTS de Java : la variable du rôle geerlingguy.java.
java_packages:
  - openjdk-25-jre-headless

# L'adresse de chaque Jenkins : jenkins.<nom>.formationdevops.xyz
jenkins_domaine: "jenkins.{{ inventory_hostname }}.formationdevops.xyz"

# Le bandeau en haut de Jenkins : on voit tout de suite si on est en préproduction.
jenkins_message: "Jenkins de Mboa Market · {{ env_nom }}"

# L'autorité de certification de Mboa Market : son certificat (public) et sa clé (chiffrée par Vault).
jenkins_ca_certificat: "{{ lookup('ansible.builtin.file', playbook_dir ~ '/pki/mboa-ca.crt') }}"
jenkins_ca_cle: "{{ lookup('ansible.builtin.file', playbook_dir ~ '/pki/mboa-ca.key') }}"
```

**Tu dis** : `lookup('file', …)` lit un fichier sur centrale (ou sur le runner GitHub) ; s'il est
chiffré par Vault, il le déchiffre en mémoire. Les deux mots de passe, maintenant, dans le coffre :

```bash
export EDITOR=nano
ansible-vault create group_vars/all/vault.yml       # le même mot de passe du coffre
```

```yaml
jenkins_admin_mot_de_passe: <celui du compte admin>
jenkins_keystore_mot_de_passe: <un autre, pour le keystore>
```

**Ils retiennent** : les variables du projet dans `group_vars/all/` ; les secrets dans `vault.yml`,
chiffré.

## 1:00 · Le rôle jenkins, 1/3 : installer (15 min) · à taper

**Je fais**

```bash
mkdir -p roles/jenkins/{tasks,defaults,handlers,templates}
nano roles/jenkins/defaults/main.yml
```

```yaml
# Le rôle jenkins : les valeurs par défaut, que l'inventaire peut changer.
jenkins_port: 8443
jenkins_admin: admin
jenkins_domaine: "{{ inventory_hostname }}"
jenkins_ouvrir_pare_feu: true
jenkins_message: Jenkins

# À fournir, chiffrés par Vault :
#   jenkins_admin_mot_de_passe       le mot de passe du compte admin
#   jenkins_keystore_mot_de_passe    celui du keystore
#   jenkins_ca_certificat            le certificat de l'autorité (texte PEM)
#   jenkins_ca_cle                   sa clé privée (texte PEM)
```

```bash
nano roles/jenkins/tasks/main.yml       # la première partie
```

```yaml
# Jenkins LTS, avec la méthode officielle (jenkins.io), en HTTPS et avec un compte admin.
- name: Ce dont Jenkins et nos modules ont besoin
  ansible.builtin.apt:
    name:
      - fontconfig
      - python3-cryptography
    state: present
    update_cache: true

- name: La clé du dépôt de Jenkins
  ansible.builtin.get_url:
    url: https://pkg.jenkins.io/debian-stable/jenkins.io-2026.key
    dest: /etc/apt/keyrings/jenkins-keyring.asc
    mode: "0644"

- name: Le dépôt de Jenkins LTS
  ansible.builtin.copy:
    dest: /etc/apt/sources.list.d/jenkins.list
    content: "deb [signed-by=/etc/apt/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/\n"
    mode: "0644"
  register: jenkins_depot

- name: En essai (--check), une machine sans le dépôt de Jenkins s'arrête ici
  ansible.builtin.meta: end_host
  when: ansible_check_mode and jenkins_depot is changed

- name: Jenkins
  ansible.builtin.apt:
    name: jenkins
    state: present
    update_cache: true
```

**Tu dis** : c'est la page d'installation de jenkins.io, en modules : la clé (celle de **2026**), le dépôt
LTS, le paquet. `fontconfig` : Jenkins le demande.
`python3-cryptography` : les modules de `community.crypto` en ont besoin sur la machine. Hier, Molecule
nous a appris `update_cache: true` ; on ne l'oublie plus.

La tâche `end_host` : en essai (`--check`), rien n'est écrit, donc le dépôt n'existe pas encore et
`apt` ne trouverait pas `jenkins`. Plutôt qu'une erreur, la machine s'arrête là, proprement.

## 1:15 · Pause (10 min)

## 1:25 · Le rôle jenkins, 2/3 : le certificat et le keystore (20 min) · à taper

**Je fais**

```bash
nano roles/jenkins/tasks/certificat.yml
```

```yaml
# Le certificat de jenkins.<nom>.formationdevops.xyz, signé par l'autorité de Mboa Market,
# rangé avec sa clé dans un keystore PKCS#12 que Java lit.
- name: Le dossier du certificat
  ansible.builtin.file:
    path: /etc/jenkins
    state: directory
    mode: "0755"

- name: La clé privée de Jenkins (elle ne quitte jamais la machine)
  community.crypto.openssl_privatekey:
    path: /etc/jenkins/jenkins.key
    mode: "0600"

- name: La demande de certificat
  community.crypto.openssl_csr_pipe:
    privatekey_path: /etc/jenkins/jenkins.key
    common_name: "{{ jenkins_domaine }}"
    subject_alt_name:
      - "DNS:{{ jenkins_domaine }}"
    extended_key_usage:
      - serverAuth
  register: jenkins_csr
  changed_when: false

- name: Le certificat en place, s'il y en a un
  ansible.builtin.slurp:
    src: /etc/jenkins/jenkins.crt
  register: jenkins_certificat_actuel
  failed_when: false

- name: Le certificat, signé par l'autorité, sur le contrôleur (sa clé ne voyage pas)
  community.crypto.x509_certificate_pipe:
    content: "{{ jenkins_certificat_actuel.content | default('') | b64decode or omit }}"
    csr_content: "{{ jenkins_csr.csr }}"
    provider: ownca
    ownca_content: "{{ jenkins_ca_certificat }}"
    ownca_privatekey_content: "{{ jenkins_ca_cle }}"
    ownca_not_after: +365d
  delegate_to: localhost
  become: false
  register: jenkins_certificat
  no_log: true

- name: Le certificat, posé sur la machine
  ansible.builtin.copy:
    content: "{{ jenkins_certificat.certificate }}"
    dest: /etc/jenkins/jenkins.crt
    mode: "0644"

- name: Le keystore de Jenkins (PKCS#12)
  community.crypto.openssl_pkcs12:
    path: /var/lib/jenkins/jenkins.p12
    privatekey_path: /etc/jenkins/jenkins.key
    certificate_path: /etc/jenkins/jenkins.crt
    friendly_name: jenkins
    passphrase: "{{ jenkins_keystore_mot_de_passe }}"
    owner: jenkins
    group: jenkins
    mode: "0600"
  no_log: true
  notify: Redémarrer Jenkins
```

**Tu dis**, tâche par tâche :

1. La **clé** de Jenkins naît sur sa machine et n'en sort jamais.
2. La **demande** (CSR) : le nom `jenkins.nora.formationdevops.xyz`, dans le *Subject Alternative
   Name*, là où les navigateurs le cherchent. `_pipe` : le résultat reste en mémoire, pas de fichier.
   `serverAuth` : un certificat de serveur web (macOS refuse un certificat sans).
3. On lit le certificat **déjà là** (`slurp`) : s'il est encore bon, on le garde. C'est ce qui rend la
   tâche suivante idempotente.
4. La **signature** se fait sur le contrôleur (`delegate_to: localhost`) : centrale ce soir, le runner
   GitHub demain. La clé de l'autorité ne part jamais sur les machines. `no_log` : elle ne s'affiche
   pas non plus.
5. Le certificat est posé sur la machine.
6. Le **keystore** : clé + certificat, dans un fichier PKCS#12 protégé par le mot de passe du coffre,
   lisible par l'utilisateur `jenkins` seulement. S'il change, Jenkins redémarre (`notify`).

**Ils retiennent** : la clé reste où elle est née ; on n'envoie que des demandes et des certificats.

## 1:45 · Le rôle jenkins, 3/3 : HTTPS, le compte admin, le pare-feu (15 min) · à taper

**Je fais** : deux modèles (`templates/`), puis la suite de `tasks/main.yml`.

```bash
nano roles/jenkins/templates/override.conf.j2
```

```ini
# Écrit par Ansible (rôle jenkins) : ne pas modifier à la main.
[Service]
# Pas de HTTP : seulement HTTPS, sur le port {{ jenkins_port }}.
Environment="JENKINS_PORT=-1"
Environment="JENKINS_HTTPS_PORT={{ jenkins_port }}"
Environment="JENKINS_HTTPS_KEYSTORE=/var/lib/jenkins/jenkins.p12"
Environment="JENKINS_HTTPS_KEYSTORE_PASSWORD={{ jenkins_keystore_mot_de_passe }}"
# Pas d'assistant de démarrage : le compte admin vient de init.groovy.d/admin.groovy.
Environment="JAVA_OPTS=-Djava.awt.headless=true -Djenkins.install.runSetupWizard=false"
```

**Tu dis** : c'est le « `systemctl edit jenkins` » de la doc, écrit par Ansible : un fichier qui
**complète** le service du paquet sans le remplacer. Le service du paquet parle de « JKS », le vieux
format ; Java lit aussi le PKCS#12, le format standard depuis Java 9.

```bash
nano roles/jenkins/templates/admin.groovy.j2
```

```groovy
// Écrit par Ansible (rôle jenkins) : à chaque démarrage, le compte admin, le bandeau et l'adresse.
import jenkins.model.Jenkins
import jenkins.model.JenkinsLocationConfiguration
import hudson.security.HudsonPrivateSecurityRealm
import hudson.security.FullControlOnceLoggedInAuthorizationStrategy

def jenkins = Jenkins.get()

def comptes = new HudsonPrivateSecurityRealm(false)
comptes.createAccount('{{ jenkins_admin }}', '{{ jenkins_admin_mot_de_passe }}')
jenkins.setSecurityRealm(comptes)

def droits = new FullControlOnceLoggedInAuthorizationStrategy()
droits.setAllowAnonymousRead(false)
jenkins.setAuthorizationStrategy(droits)
jenkins.setSystemMessage('{{ jenkins_message }}')
jenkins.save()

def adresse = JenkinsLocationConfiguration.get()
adresse.setUrl('https://{{ jenkins_domaine }}:{{ jenkins_port }}/')
adresse.save()
```

**Tu dis** : Jenkins lance au démarrage les scripts Groovy de `init.groovy.d/`. Celui-ci crée (ou met
à jour) le compte admin, ferme Jenkins aux anonymes (`false` : personne ne lit sans se connecter), met le
bandeau (« Jenkins de Mboa Market · préproduction »), et lui donne son adresse. Comme le mot de passe est entre apostrophes, il ne doit pas en contenir.

```bash
nano roles/jenkins/handlers/main.yml
```

```yaml
- name: Redémarrer Jenkins
  ansible.builtin.systemd_service:
    name: jenkins
    state: restarted
    daemon_reload: true
```

**Tu dis** : un **handler** : une tâche qui ne tourne que si on l'a appelée (`notify`), une seule fois,
même si trois fichiers ont changé. Hier on n'en avait pas besoin ; ce soir, oui : chaque changement
de configuration demande un redémarrage.

Puis la fin de `roles/jenkins/tasks/main.yml` :

```yaml
- name: Le certificat et le keystore
  ansible.builtin.import_tasks: certificat.yml

- name: Le dossier des scripts de démarrage
  ansible.builtin.file:
    path: /var/lib/jenkins/init.groovy.d
    state: directory
    owner: jenkins
    group: jenkins
    mode: "0750"

- name: Le compte admin, créé à chaque démarrage
  ansible.builtin.template:
    src: admin.groovy.j2
    dest: /var/lib/jenkins/init.groovy.d/admin.groovy
    owner: jenkins
    group: jenkins
    mode: "0600"
  no_log: true
  notify: Redémarrer Jenkins

- name: Le dossier des réglages du service
  ansible.builtin.file:
    path: /etc/systemd/system/jenkins.service.d
    state: directory
    mode: "0755"

- name: HTTPS seulement, avec le keystore, sans l'assistant
  ansible.builtin.template:
    src: override.conf.j2
    dest: /etc/systemd/system/jenkins.service.d/override.conf
    mode: "0600"
  no_log: true
  notify: Redémarrer Jenkins

- name: Le pare-feu est-il là ?
  ansible.builtin.stat:
    path: /usr/sbin/ufw
  register: jenkins_ufw

- name: Le port de Jenkins, ouvert (une règle de plus, rien d'autre)
  community.general.ufw:
    rule: allow
    port: "{{ jenkins_port }}"
    proto: tcp
    comment: Jenkins
  when: jenkins_ouvrir_pare_feu and jenkins_ufw.stat.exists

- name: Jenkins tourne, et démarre avec la machine
  ansible.builtin.systemd_service:
    name: jenkins
    state: started
    enabled: true
    daemon_reload: true

- name: Les redémarrages en attente, maintenant
  ansible.builtin.meta: flush_handlers

- name: Jenkins est prêt
  ansible.builtin.uri:
    url: "https://127.0.0.1:{{ jenkins_port }}/login"
    validate_certs: false
  register: jenkins_pret
  until: jenkins_pret.status == 200
  retries: 30
  delay: 10
```

**Tu dis** :

- `template` : comme `copy`, mais le fichier passe par Jinja (`{{ … }}`) ; les modèles vivent dans
  `templates/`. Les deux fichiers contiennent des secrets : `mode: "0600"` et `no_log`.
- Le **pare-feu** : une seule règle **ajoutée** (`allow 8443/tcp`), avec la collection
  `community.general`. On n'active rien, on ne ferme rien, on ne touche pas au port 22. Une variable
  permet de s'en passer (`jenkins_ouvrir_pare_feu: false`).
- `flush_handlers` : les redémarrages en attente, tout de suite, avant de vérifier que Jenkins répond.
- `uri` + `until` : on attend jusqu'à 5 minutes que la page de connexion réponde 200. Le déploiement ne
  finit que quand Jenkins est vraiment prêt.

**Ils retiennent** : `templates/` + `template`, `handlers/` + `notify`, et une tâche finale qui prouve
que le service marche.

## 2:00 · La préproduction : centrale (10 min)

**Je fais**

```bash
nano site.yml
```

```yaml
# site.yml : un Jenkins par machine, en HTTPS, avec son compte admin.
- name: Jenkins
  hosts: jenkins
  become: true
  pre_tasks:
    - name: La liste des paquets, à jour (le rôle Java ne le fait pas)
      ansible.builtin.apt:
        update_cache: true
        cache_valid_time: 3600
  roles:
    - geerlingguy.java
    - jenkins
```

**Tu dis** : `pre_tasks` tourne avant les rôles. Le rôle de Jeff installe Java sans mettre à jour la
liste des paquets : on le fait juste avant lui (une fois par heure au plus, `cache_valid_time`).

```bash
ansible-playbook site.yml --ask-vault-pass
# TASK [geerlingguy.java : Ensure Java is installed.] → changed
# TASK [jenkins : Jenkins] → changed
# TASK [jenkins : Le certificat, signé par l'autorité, sur le contrôleur …] → changed: [centrale -> localhost]
# RUNNING HANDLER [jenkins : Redémarrer Jenkins] → changed
# TASK [jenkins : Jenkins est prêt] → FAILED - RETRYING … quelques fois (il démarre), puis ok
# centrale : ok=…  changed=…  failed=0
ansible-playbook site.yml --ask-vault-pass     # changed=0
```

**Ils voient**, dans leur navigateur : `https://jenkins.centrale.formationdevops.xyz:8443`.

1. Un **avertissement** : le navigateur ne connaît pas l'autorité de Mboa Market. Normal.
2. On l'ajoute, une fois. Je vous envoie `pki/mboa-ca.crt` dans le groupe (un certificat se partage ;
   le dépôt, lui, sera privé). Sur ton ordinateur : `scp labo-centrale:mboa-jenkins/pki/mboa-ca.crt .` Puis
   - Windows : double-clic → Installer le certificat → Utilisateur actuel → « Autorités de
     certification racines de confiance » ;
   - macOS : Trousseaux d'accès → Système → glisser le fichier → « Toujours approuver » ;
   - Firefox : Paramètres → Certificats → Autorités → Importer → « Confirmer cette AC pour
     identifier des sites web ».
3. On recharge : le **cadenas**. Le certificat dit « Émis par : Mboa Market CA ».
4. Connexion : `admin`, et le mot de passe que je vous donne en privé. En haut, le bandeau :
   « Jenkins de Mboa Market · préproduction ».

**Tu dis** : regardez ce que le navigateur vient de vérifier : le nom (`jenkins.centrale…`) est bien
dans le certificat, et ce certificat est signé par une autorité de confiance. Le keystore que Java lit,
c'est ça.

## 2:10 · ansible-lint, et le test Molecule (10 min) · à copier

**Je fais**

```bash
nano .ansible-lint            # deux lignes : « exclude_paths: », puis « - galaxy/ »
ansible-lint
# Passed: 0 failure(s), 0 warning(s) … 'production'
```

**Tu dis** : `galaxy/` exclu : le code de Jeff Geerling, ce n'est pas à nous de le relire.

Puis le test : quatre fichiers dans `roles/jenkins/molecule/default/`, **copiés du corrigé**, et lus
ensemble :

```bash
cp -r ~/corrige/mboa-jenkins/roles/jenkins/molecule roles/jenkins/
```

| Fichier | Ce qu'il fait |
|---|---|
| `molecule.yml` | une Ubuntu 24.04 **avec systemd** (`geerlingguy/docker-ubuntu2404-ansible`) : Jenkins est un service |
| `prepare.yml` | une autorité **de test**, sans valeur, qui disparaît avec le test |
| `converge.yml` | Java et Jenkins, avec des mots de passe de test |
| `verify.yml` | Java lit le keystore ; HTTPS répond, certificat vérifié ; `admin` se connecte ; un anonyme reçoit 403 |

**Tu dis** : hier, Molecule testait des fichiers. Ce soir, il installe un **vrai Jenkins** dans un
conteneur et s'y connecte comme un navigateur. Ça prend cinq minutes : on le laisse à la CI.

## 2:20 · GitHub Actions : la CI (10 min) · à copier

**Je fais**

```bash
mkdir -p .github/workflows
cp ~/corrige/mboa-jenkins/.github/workflows/ci.yml .github/workflows/
cat .github/workflows/ci.yml
```

**Tu dis**, en lisant le fichier :

- `on: pull_request` et `push` sur `main` : à chaque proposition de changement.
- Job **ansible-lint** : Python 3.12, les versions d'hier, `ansible-galaxy install`, une garde
  (« les secrets sont chiffrés » : si `pki/mboa-ca.key` ou `vault.yml` n'est pas chiffré, la CI
  échoue), puis `ansible-lint`.
- Job **Molecule** (`needs: lint`) : seulement si la relecture passe ; `molecule test` dans le rôle.
- Aucun secret : la CI n'a besoin d'aucun mot de passe.

```bash
git add .
git status                  # galaxy/ n'y est pas ; pki/mboa-ca.key et vault.yml sont chiffrés
git commit -m "mboa-jenkins : un Jenkins par machine"
gh repo create mboa-jenkins --private --source . --push
gh run watch                # la CI : ansible-lint, puis Molecule (5 minutes)
```

**Ils voient**, au projecteur (le dépôt est privé) : le dépôt sur GitHub, l'onglet **Actions**, deux
jobs verts.

## 2:30 · GitHub Actions : le déploiement, sur leurs machines (20 min) · à copier

**Le but** : que GitHub, et plus jamais toi, installe Jenkins chez eux.

**Je fais** : les trois secrets, sans rien afficher.

```bash
gh secret set ANSIBLE_SSH_KEY < ~/.ssh/ansible_ed25519     # la clé d'Ansible d'hier
gh secret set SSH_KNOWN_HOSTS < ~/.ssh/known_hosts        # leurs empreintes, vérifiées par connecter.sh
gh secret set VAULT_PASSWORD                               # le mot de passe du coffre, tapé caché
gh secret list
```

**Tu dis** : un secret GitHub est chiffré ; il n'apparaît jamais dans les journaux (GitHub masque sa
valeur) ; une pull request venue d'un fork n'y a pas accès. Les empreintes évitent le
`StrictHostKeyChecking=no` : le runner refuserait une machine qui n'est pas la bonne.

```bash
cp ~/corrige/mboa-jenkins/.github/workflows/deploiement.yml .github/workflows/
cat .github/workflows/deploiement.yml
```

**Tu dis**, en lisant :

- `workflow_dispatch` : on le lance à la main, avec trois entrées : **l'environnement** (`preprod`
  ou `prod`), **les machines** (noms ou adresses
  IP, séparés par des virgules, ou `all`) et **essai** (`--check --diff`).
- En entreprise, on ajoute souvent une **approbation** avant chaque déploiement (`environment:` dans le
  workflow) ; sur un dépôt privé, GitHub la réserve à son offre Enterprise : ce soir, on s'en passe.
- `concurrency` : jamais deux déploiements en même temps.
- Les secrets passent par `env:`, jamais dans le texte du script.
- **Les machines visées** : chaque nom ou adresse est cherché dans l'inventaire de
  l'environnement ; une inconnue
  arrête tout (`::error::`). Ce qu'on tape ne va jamais tel quel dans une commande : c'est la règle
  contre l'injection.
- À la fin, le **résumé** du job liste les adresses des Jenkins ; et le runner efface la clé.

```bash
git add .github/workflows/deploiement.yml
git commit -m "Le déploiement, à la main, sur les machines choisies"
git push
gh workflow run deploiement.yml -f environnement=preprod        # la préproduction : centrale, changed=0
gh run watch
gh workflow run deploiement.yml -f environnement=prod -f machines=nora,diane -f essai=true   # un essai
gh run watch
gh workflow run deploiement.yml -f environnement=prod -f machines=nora,diane     # pour de vrai
gh run watch
```

(Ou dans le navigateur : Actions → **Déploiement** → **Run workflow** : l'environnement, puis les machines.)

**Ils voient** : `https://jenkins.nora.formationdevops.xyz:8443` (chacun la sienne), le cadenas, la
connexion `admin`. Puis tout le monde :

```bash
gh workflow run deploiement.yml -f environnement=prod -f machines=all
```

On essaie aussi une adresse IP (`-f environnement=prod -f machines=198.51.100.x`) et un nom inconnu
(`-f environnement=prod -f machines=moussa`) : le job s'arrête sur « « moussa » n'est pas dans
inventaires/prod/hosts.ini ».

**Ils retiennent** : la CI relit et teste ; le déploiement se lance exprès, sur des machines choisies,
avec des secrets que personne ne voit.

## 2:50 · À retenir (10 min)

```text
mboa-jenkins/
├── .github/workflows/
│   ├── ci.yml                pull request : ansible-lint, puis Molecule
│   └── deploiement.yml       à la main : les machines, puis ansible-playbook
├── ansible.cfg · .gitignore · .ansible-lint
├── inventaires/              preprod (centrale), prod (leurs machines), avec env.yml
├── requirements.yml          Galaxy : 4 collections, le rôle geerlingguy.java
├── autorite.yml · pki/       l'autorité : mboa-ca.crt (public), mboa-ca.key (chiffrée)
├── group_vars/all/           main.yml ; vault.yml (chiffré)
├── site.yml                  geerlingguy.java, puis jenkins
└── roles/jenkins/            defaults, tasks (+ certificat.yml), templates, handlers, molecule
```

| Ce qu'on a vu hier | Où il est ce soir |
|---|---|
| playbook | `site.yml`, `autorite.yml` |
| rôle | `roles/jenkins`, avec en plus `templates/` et `handlers/` |
| rôle téléchargé | `geerlingguy.java`, rangé dans `galaxy/` |
| collections, Galaxy | `community.crypto`, `community.general`, dans `requirements.yml` |
| Vault | les mots de passe, et un fichier entier : la clé de l'autorité |
| ansible-lint | dans la CI, avant chaque fusion |
| Molecule | un vrai Jenkins testé, dans la CI |
| préproduction, production | `inventaires/preprod` (centrale), puis `inventaires/prod` (leurs machines) |

## Après le cours

- Les Jenkins restent : chacun s'en servira pour ses pipelines.
- Quand GitHub n'a plus besoin d'entrer chez eux : `gh secret delete ANSIBLE_SSH_KEY`, puis, depuis ton
  ordinateur, `bash connecter.sh retirer`.
- Le certificat de chaque Jenkins vaut un an ; relancer le déploiement après onze mois en refait un.

## Si ça coince

| Ce que tu vois | Ce qui se passe | Ce que tu fais |
|---|---|---|
| `nslookup jenkins.<nom>…` ne répond pas | le CNAME manque, ou pas encore propagé | Namecheap ; attendre 5 minutes |
| Le navigateur : « connexion non privée » | l'autorité n'est pas importée | importer `pki/mboa-ca.crt` (2:00) |
| Le navigateur ne charge rien | le port 8443 fermé | `sudo ufw status` sur la machine : la règle `8443/tcp ALLOW` |
| `Jenkins est prêt` : `FAILED - RETRYING` quelques fois | Jenkins démarre (une minute ou deux) | attendre ; au bout de 5 minutes : `journalctl -u jenkins -n 50` sur la machine |
| La signature échoue, sans message | `no_log` cache l'erreur | relancer avec la tâche sans `no_log`, sur centrale, jamais au projecteur |
| `Attempting to decrypt but no vault secrets found` | le coffre sans mot de passe | `--ask-vault-pass` ; dans GitHub, le secret `VAULT_PASSWORD` |
| Le runner : `Host key verification failed` | une empreinte manque dans `SSH_KNOWN_HOSTS` | `bash connecter.sh <prénom>`, puis `gh secret set SSH_KNOWN_HOSTS < ~/.ssh/known_hosts` |
| Le runner : `Permission denied (publickey)` | la clé d'Ansible n'ouvre pas cette machine | `bash connecter.sh <prénom>` |
| La CI : `… n'est pas chiffré` | un secret allait partir en clair | `ansible-vault encrypt <fichier>`, puis commit |
| `ansible-galaxy` : Galaxy ne répond pas | panne de galaxy.ansible.com | relancer plus tard ; la CI aussi |

## Testé avant le cours

Le projet a été joué de bout en bout dans un bac à sable, depuis une centrale (en root) vers des
machines comme les vôtres (root chez Contabo, `ubuntu` chez OVH) : l'autorité créée puis chiffrée,
le certificat signé sur le contrôleur, le keystore lu par Java (`keytool -list`, essayé avec Java 21), HTTPS
vérifié avec l'autorité, la connexion `admin`, le refus des anonymes (403), la règle du pare-feu,
l'idempotence (`changed=0` au deuxième passage), l'essai `--check` sur une machine neuve, ansible-lint
(profil *production*), actionlint sur les deux workflows, le choix des machines par nom, par adresse,
avec une machine inconnue, et le déploiement depuis un « runner » avec la clé et les empreintes de
centrale. `molecule test` passe : converge, idempotence, verify.

Ce qui a été remplacé, parce que le bac à sable ne joint pas ces sites : **Jenkins lui-même**
(pkg.jenkins.io : un faux paquet qui lit la même configuration et sert HTTPS avec le même keystore),
le rôle **geerlingguy.java** (Galaxy : un remplaçant qui installe `java_packages`) et l'image de
Molecule (Docker Hub). Le vrai Jenkins, le vrai rôle et la vraie image ne seront donc joués que par la
CI de GitHub.

Ajouté le jour même, relu mais pas rejoué dans le bac à sable : la mise à jour de la liste des paquets
avant le rôle Java (`pre_tasks`, car le rôle de Jeff ne la fait pas), l'usage `serverAuth` du certificat
(pour macOS), le déploiement sans `environment:` (dépôt privé sur l'offre gratuite), Java 25 (le
paquet `openjdk-25-jre-headless` existe bien pour Ubuntu 24.04), la préproduction et la production,
et le bandeau.
