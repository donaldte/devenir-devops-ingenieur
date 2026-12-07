# Projet 4 · mboa-jenkins : ton Jenkins en HTTPS, avec Ansible et GitHub

Ton dossier : `~/mboa-jenkins`. Au cours, le formateur a installé un Jenkins sur ta machine, depuis
centrale. À toi de refaire tout le projet, seul, sur ta machine : **ta** autorité de certification,
**ton** coffre, **ton** rôle, **ton** dépôt GitHub et **ta** CI/CD. À la fin,
`https://jenkins.<prénom>.formationdevops.xyz:8443` montre ton certificat et ton compte admin.

Déjà là : `ansible.cfg`, les deux inventaires (ta machine), `requirements.yml`, `.gitignore`,
`.ansible-lint`, le test Molecule (`roles/jenkins/molecule/`) et les deux workflows
(`.github/workflows/`). À toi : `autorite.yml`, `group_vars/all/`, le rôle `jenkins` et `site.yml`.

```text
ta machine : Ansible ── SSH, clé d'Ansible ──► ta machine : Java 25 + Jenkins, HTTPS :8443
GitHub     : la CI (ansible-lint, Molecule) ; le déploiement (un runner ── SSH ──► ta machine)
```

Vérifie autant que tu veux : `sudo labo-verifier projet4`.

Les règles :

- Ansible et Git **sans** sudo : le dossier est à toi. Ansible devient root sur ta machine avec
  `become: true` ;
- aucun secret en clair : la clé de l'autorité et `vault.yml` sont chiffrés **avant** le premier commit ;
- les mots de passe : des lettres, des chiffres et des tirets, sans apostrophe ;
- tu n'as qu'une machine : la préproduction et la production, c'est elle.

---

## P4-01 ★ Ansible, et Galaxy

```bash
python3 -m venv ~/ansible-venv
~/ansible-venv/bin/pip install ansible-core==2.21.7 cryptography==50.0.2 ansible-lint==26.11.1
echo 'source ~/ansible-venv/bin/activate' >> ~/.bashrc
source ~/.bashrc
cd ~/mboa-jenkins
ansible-galaxy install -r requirements.yml
ansible-galaxy role list -p galaxy        # - geerlingguy.java, <sa version>
nano requirements.yml                     # sous « - name: geerlingguy.java » : version: <sa version>
```

C'est fait quand : le rôle Java est dans `galaxy/`, et sa version est écrite dans `requirements.yml`.

## P4-02 ★ La clé d'Ansible, et ta machine qui répond

```bash
ssh-keygen -t ed25519 -N "" -C "ansible@$(hostname -s)" -f ~/.ssh/ansible_ed25519
cat ~/.ssh/ansible_ed25519.pub >> ~/.ssh/authorized_keys
cat inventaires/prod/hosts.ini                     # ton nom, ton adresse IP, ton compte
ssh -i ~/.ssh/ansible_ed25519 <ton compte>@<ton IP> true     # « yes » une fois : l'empreinte est notée
ansible jenkins -m ping                            # pong
ansible jenkins -b -m command -a whoami            # root
```

Si `sudo` te demande ton mot de passe, ajoute `-K` à la dernière commande ; à l'étape 4, tu le mettras
dans le coffre.

C'est fait quand : la clé ouvre ton compte, et `ansible jenkins -m ping` répond `pong`.

## P4-03 ★★ L'autorité de certification, sa clé chiffrée

```bash
mkdir -p pki
nano autorite.yml
ansible-playbook autorite.yml
ansible-vault encrypt pki/mboa-ca.key      # choisis le mot de passe du coffre
head -1 pki/mboa-ca.key                    # $ANSIBLE_VAULT;1.1;AES256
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

C'est fait quand : `pki/mboa-ca.crt` est une autorité (`CA:TRUE`) et `pki/mboa-ca.key` est chiffrée.

## P4-04 ★ Les variables, et le coffre

```bash
mkdir -p group_vars/all
nano group_vars/all/main.yml
export EDITOR=nano
ansible-vault create group_vars/all/vault.yml     # le même mot de passe du coffre
```

`group_vars/all/main.yml` :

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

`group_vars/all/vault.yml` (chiffré) :

```yaml
jenkins_admin_mot_de_passe: <le mot de passe de ton compte admin>
jenkins_keystore_mot_de_passe: <n'importe quelle chaîne : Jenkins l'utilise pour ouvrir son keystore>
# Seulement si sudo te demande ton mot de passe :
ansible_become_password: <ton mot de passe sudo>
```

C'est fait quand : `main.yml` est écrit, et `vault.yml` est chiffré.

## P4-05 ★★ Le rôle jenkins, et site.yml

```bash
mkdir -p roles/jenkins/defaults roles/jenkins/tasks roles/jenkins/handlers roles/jenkins/templates
```

`roles/jenkins/defaults/main.yml` :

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

`roles/jenkins/tasks/main.yml` :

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

`roles/jenkins/tasks/certificat.yml` :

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

`roles/jenkins/templates/override.conf.j2` :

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

`roles/jenkins/templates/admin.groovy.j2` :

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

`roles/jenkins/handlers/main.yml` :

```yaml
- name: Redémarrer Jenkins
  ansible.builtin.systemd_service:
    name: jenkins
    state: restarted
    daemon_reload: true
```

`site.yml` :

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

C'est fait quand : les six fichiers du rôle et `site.yml` sont là.

## P4-06 ★★ Ton Jenkins en HTTPS, avec ton compte admin

```bash
ansible-lint                                   # Passed : 0 failure(s)
ansible-playbook site.yml --ask-vault-pass     # 5 minutes la première fois
ansible-playbook site.yml --ask-vault-pass     # encore : changed=0
```

Puis, sur ton ordinateur : récupère ton autorité (`scp <ton compte>@<ton IP>:mboa-jenkins/pki/mboa-ca.crt .`),
importe-la dans ton navigateur comme au cours (et retire celle du formateur), puis ouvre
`https://jenkins.<prénom>.formationdevops.xyz:8443` : le cadenas, « Émis par : Mboa Market CA », le
bandeau « Jenkins de Mboa Market · préproduction », et la connexion `admin`.

C'est fait quand : Jenkins tourne en HTTPS seulement, avec un certificat signé par **ton** autorité
pour `jenkins.<prénom>.formationdevops.xyz`, et refuse les inconnus.

## P4-07 ★★ Sur GitHub : la CI, puis le déploiement

```bash
sudo apt install -y gh                       # s'il n'est pas là
gh auth login                                # GitHub.com, HTTPS, « Login with a web browser »
gh auth setup-git
git init -b main
git add .
git status                                   # pas de galaxy/ ; pki/mboa-ca.key et vault.yml sont chiffrés
git commit -m "mboa-jenkins : mon Jenkins en HTTPS"
gh repo create mboa-jenkins --private --source . --push
gh run watch                                 # la CI : ansible-lint, puis Molecule
gh secret set ANSIBLE_SSH_KEY < ~/.ssh/ansible_ed25519
gh secret set SSH_KNOWN_HOSTS < ~/.ssh/known_hosts
gh secret set VAULT_PASSWORD                 # le mot de passe du coffre, tapé caché
gh workflow run deploiement.yml -f environnement=prod -f machines=all
gh run watch                                 # le déploiement, depuis GitHub : changed=0
```

C'est fait quand : ton dépôt est sur GitHub, avec ton dernier commit, sans `galaxy/`, avec les deux
fichiers chiffrés et les deux workflows. Dans l'onglet **Actions** : la CI et le déploiement en vert.
