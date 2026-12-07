# Mboa Market — tes tickets de la semaine 2

Lundi matin, le serveur de **pré-production** de Mboa Market va mal : le site rame, l'API ne répond plus, une sauvegarde manque, le service client parle d'un paiement bizarre, et le disque se remplit. Ton responsable t'a assigné six tickets.

- l'application est dans `/srv/mboamarket` et tourne sous l'utilisateur de service `mboa` ;
- chaque ticket a un critère d'acceptation : c'est ce que vérifie `sudo labo-verifier tp02`.

**À rendre d'ici mercredi 11 novembre, 18 h à Montréal (minuit à Douala).** Le cours de mercredi commence par vos blocages : poste-les dans le groupe avant.

**Règle d'équipe.** Comme la semaine dernière, note chaque commande et ce qu'elle t'a appris dans ton `devops-journal`. Pour un incident, écris aussi la cause et la correction : c'est ton post-mortem.

Les tickets de la semaine 1 sont toujours là : `cat /srv/mboamarket/tickets/tp01.md`, et `sudo labo-verifier tp01` les vérifie.

---

## OPS-201 ★ — Le serveur rame

**Contexte.** Depuis vendredi, tout est lent sur la pré-production. Quelqu'un a lancé un programme à la main avant de partir en week-end.

**À faire.**
1. Trouve le processus qui mange le processeur : `top`, ou `ps aux --sort=-%cpu | head`.
2. Note dans ton journal son PID, son utilisateur et depuis combien de temps il tourne.
3. Arrête-le **proprement** : un signal SIGTERM d'abord. SIGKILL seulement s'il refuse.
4. Vérifie avec `uptime` que la charge redescend (sur 1 minute, puis sur 5).

**Critère d'acceptation.** Le programme en boucle ne tourne plus.

## OPS-202 ★ — Les outils de l'équipe

**Contexte.** L'équipe veut les mêmes outils d'observation sur tous les serveurs : `htop` pour les processus, `ncdu` pour l'espace disque.

**À faire.**
1. Mets à jour la liste des paquets.
2. Installe les deux outils.
3. Retrouve avec `dpkg -L` où le binaire de `ncdu` a été posé.

**Critère d'acceptation.** Les paquets `htop` et `ncdu` sont installés.

## OPS-203 ★★ — L'API ne démarre plus

**Contexte.** L'API de la boutique (`/srv/mboamarket/app/api.py`) tourne comme un service systemd : `mboa-api`. Elle est tombée, et elle ne repart pas. Le fichier du service, `/etc/systemd/system/mboa-api.service`, a été modifié à la main vendredi : il contient **deux** erreurs.

**À faire.**
1. Regarde l'état du service : `systemctl status mboa-api`.
2. Lis son journal, avec `sudo` : `sudo journalctl -u mboa-api`. Corrige une erreur à la fois.
3. Après chaque modification : `systemctl daemon-reload`, puis relance le service. S'il refuse de redémarrer (« start request repeated too quickly »), `systemctl reset-failed mboa-api` remet son compteur à zéro.
4. Fais en sorte qu'il redémarre avec la machine.
5. Vérifie qu'il répond : `curl http://127.0.0.1:8080/sante`.

**Critère d'acceptation.**
- `mboa-api` est actif, et activé au démarrage.
- Il tourne sous l'utilisateur `mboa`, pas en root.
- `http://127.0.0.1:8080/sante` répond `OK`.

## OPS-204 ★★ — La sauvegarde toutes les 5 minutes

**Contexte.** Les commandes du jour sont dans `/srv/mboamarket/data/commandes.csv`, et rien ne les sauvegarde. L'équipe veut une copie toutes les 5 minutes, avec des traces dans le journal.

**À faire.**
1. Écris le script `/usr/local/bin/mboa-sauvegarde`. Il :
   - crée `/var/backups/mboamarket` s'il n'existe pas ;
   - y copie le fichier sous le nom `commandes-AAAAMMJJ-HHMM.csv` (avec `date +%Y%m%d-%H%M`) ;
   - affiche une ligne qui dit ce qu'il a sauvegardé.
2. Écris le service `mboa-sauvegarde.service`, qui lance le script (`Type=oneshot`).
3. Écris le timer `mboa-sauvegarde.timer`, qui déclenche le service toutes les 5 minutes. Teste ta date avec `systemd-analyze calendar` avant.
4. Active le timer, puis lance le service une fois à la main pour vérifier tout de suite.
5. Retrouve les traces : `systemctl list-timers` et `sudo journalctl -u mboa-sauvegarde.service`.

**Critère d'acceptation.**
- Le timer est actif et activé, et il repasse dans les 5 minutes.
- Le service a tourné sans erreur, et son message est dans le journal.
- `/var/backups/mboamarket` contient une copie identique de `commandes.csv`.

## OPS-205 ★★ — Incident : la transaction en échec

**Contexte.** Le service client a reçu l'appel d'un client : il a été débité, mais sa commande n'existe pas. Le module de paiement écrit ses messages dans le journal du serveur, sous le nom `mboa-paiement`. Une seule transaction a vraiment échoué : c'est une **erreur**, pas un simple avertissement.

**À faire.**
1. Retrouve les messages du module de paiement dans le journal (`journalctl -t`), avec `sudo` : le journal du système n'est pas lisible par tous.
2. Filtre-les par priorité pour ne garder que l'erreur.
3. Écris le numéro de cette transaction (`TX-…`), et lui seul, dans le fichier `~/incident-paiement.txt` de ton home.
4. Dans ton journal : la commande qui t'a permis de la trouver, et à quelle heure l'erreur s'est produite.

**Critère d'acceptation.** `~/incident-paiement.txt` contient le numéro de la transaction en échec, et aucun autre.

## OPS-206 ★★★ — Défi : le disque se remplit

**Contexte.** L'alerte « disque » sonne. Les exports des clients, dans `/srv/mboamarket/exports`, ont grossi d'un coup, alors que chaque export pèse quelques kilo-octets. Les exports, l'application en a besoin : on n'efface pas tout.

**À faire.**
1. Mesure : `df -h`, puis `du` (ou `ncdu`) pour trouver ce qui prend la place dans `exports/`. Attention aux fichiers cachés.
2. Supprime le seul coupable. Son nom contient des espaces et des parenthèses : guillemets !
3. Vérifie avec `df -h` que la place est vraiment revenue. Si ce n'est pas le cas, trouve pourquoi (`sudo lsof +L1`), et règle-le sans arrêter définitivement le service qui en est la cause.
4. Dans ton journal : pourquoi `df` et `du` ne disaient pas la même chose.

**Critère d'acceptation.**
- Plus aucun fichier énorme dans `exports/`, et la place est rendue au disque.
- Les 1500 exports sont toujours là.
- L'indexeur des exports, `mboa-indexeur`, tourne toujours.

---

## Vérifier ton travail

```
sudo labo-verifier tp02
```

Relance-le après chaque correction. Il ne corrige rien à ta place : il te dit ce qui manque.
