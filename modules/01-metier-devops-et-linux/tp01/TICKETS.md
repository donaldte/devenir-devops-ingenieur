# Mboa Market — tes tickets de la semaine 1

Mboa Market est une boutique en ligne de Douala et Montréal (une entreprise fictive : c'est le fil rouge de la formation).
Tu viens de rejoindre son équipe DevOps. Cette machine est son serveur de **pré-production** :

- l'application est dans `/srv/mboamarket` ;
- elle tourne sous l'utilisateur de service `mboa` ;
- ses journaux sont dans `/var/log/mboamarket`.

Ton responsable t'a assigné six tickets. Chacun a un critère d'acceptation : c'est ce que vérifie `sudo labo-verifier tp01`.

**À rendre d'ici dimanche.** L'atelier du dimanche s'ouvre sur vos difficultés : poste tes blocages dans le groupe avant.

**Règle d'équipe.** Note chaque commande que tu tapes, avec ce qu'elle a affiché, dans ton journal (ticket OPS-101). En entreprise, ce qui n'est pas écrit n'a pas été fait.

---

## OPS-101 ★ — Ton journal de bord

**Contexte.** Chez Mboa Market, chaque ingénieur tient un journal de ce qu'il fait sur les serveurs. C'est ce qui permet de reprendre le travail d'un collègue, et de comprendre un incident après coup.

**À faire.**
1. Crée sur GitHub le dépôt `devops-journal`.
2. Donne une clé à cette machine pour qu'elle puisse pousser vers GitHub :
   - crée-la ici avec `ssh-keygen -t ed25519` ;
   - ajoute sa partie publique (`cat ~/.ssh/id_ed25519.pub`) dans GitHub, à *Settings → SSH and GPG keys*.
3. Clone le dépôt dans ton home sur cette machine.
4. Écris-y les commandes de la semaine, avec une phrase pour chacune.
5. Fais un commit, puis pousse-le.

**Critère d'acceptation.** `~/devops-journal` est un dépôt Git relié à GitHub, avec au moins un commit, et rien qui ne soit pas poussé.

## OPS-102 ★ — Onboarding de deux développeurs

**Contexte.** Amina (backend) et Koffi (frontend) arrivent lundi. Chacun a son propre compte : en entreprise, on ne partage jamais un compte.

**À faire.**
1. Crée le groupe `equipe`.
2. Crée les comptes `amina` et `koffi`, chacun avec son dossier personnel et le shell `/bin/bash`.
3. Mets-les tous les deux dans le groupe `equipe`.

**Critère d'acceptation.**
- `amina` et `koffi` existent, avec un UID humain (1000 ou plus), leur dossier personnel et `/bin/bash`.
- Les deux sont membres d'`equipe`.

## OPS-103 ★★ — Le dossier d'équipe

**Contexte.** L'équipe veut un dossier commun pour ses scripts et ses notes : `/srv/mboamarket/partage`. Jules, le stagiaire, ne doit ni le lire ni y écrire.

**À faire.**
1. Crée le dossier.
2. Donne-le au groupe `equipe`, avec tous les droits pour le groupe et aucun pour les autres.
3. Fais en sorte que chaque fichier créé dedans appartienne au groupe `equipe`, quel que soit son auteur.

**Critère d'acceptation.**
- Le dossier appartient au groupe `equipe` ; le groupe a `rwx`, les autres n'ont rien.
- Le bit setgid est posé.
- Un fichier créé par amina appartient au groupe `equipe`.
- Jules ne peut ni lire ni écrire dans le dossier.

**Preuve à noter dans ton journal :** `sudo -u amina touch …` qui marche, et `sudo -u jules touch …` qui est refusé.

## OPS-104 ★★ — Le secret de l'application

**Contexte.** L'audit de sécurité a trouvé que `/srv/mboamarket/config/.env`, qui contient le mot de passe de la base de données, est lisible **et modifiable** par tous les comptes de la machine.

**À faire.** Rends ce fichier lisible par l'application seulement.

**Critère d'acceptation.**
- Le fichier appartient à `root` et au groupe `mboa`, avec les droits `640`.
- L'application (`mboa`) peut le lire ; jules ne le peut pas.

## OPS-105 ★★ — Incident : les photos ne s'envoient plus

**Contexte.** Depuis ce matin, le service client reçoit des plaintes : quand un client joint une photo à sa commande, le site affiche une erreur. Tout le reste marche.

**À faire.**
1. Trouve la cause dans `/var/log/mboamarket/app.log`. Cherche dans le journal (`grep`, `tail`), au lieu de deviner.
2. Corrige-la avec le moins de droits possible.
3. Écris dans ton journal ce que tu as trouvé et ce que tu as changé : c'est le début d'un post-mortem.

**Critère d'acceptation.**
- L'application (`mboa`) peut écrire dans `/srv/mboamarket/uploads`.
- Personne d'autre ne le peut : ni jules, ni « tout le monde ».

## OPS-106 ★★★ — Défi : déployer sans être administrateur

**Contexte.** Koffi doit pouvoir mettre en ligne une nouvelle version avec `/usr/local/bin/mboa-deploy`, qui doit tourner en root. Mais il ne doit pas devenir administrateur de la machine : c'est le principe du **moindre privilège**.

**À faire.**
1. Écris une règle sudo dans `/etc/sudoers.d/`, avec `sudo visudo -f`.
2. Vérifie-la avec `sudo visudo -c`, puis essaie-la en tant que koffi.

**Critère d'acceptation.**
- Koffi lance `sudo /usr/local/bin/mboa-deploy` sans mot de passe.
- Il ne peut lancer aucune autre commande en root.
- Il n'est pas dans le groupe `sudo`.
- Le fichier de règle est en `440`.

---

## Vérifier ton travail

```
sudo labo-verifier tp01
```

Relance-le après chaque correction. Il ne corrige rien à ta place : il te dit ce qui manque.
