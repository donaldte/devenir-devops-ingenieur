# Contribuer

Merci de vouloir améliorer la formation ! Une coquille, une commande qui ne marche plus, un TP qui casse
sur une nouvelle version d'Ubuntu ou de Docker : tout signalement aide les suivants.

## Signaler un problème

[Ouvre une issue](https://github.com/donaldte/devenir-devops-ingenieur/issues/new/choose) et choisis le bon
modèle :

- **Un TP ou un projet ne marche pas** : le module et la séance, le TP, la commande lancée, et **ce qu'elle affiche**
  (copie le texte, pas une photo de l'écran). Ajoute la sortie de `sudo labo-verifier <tp>`.
- **Une question sur le cours** : le module et la séance, le passage (minute du replay, page du support), ta question.

> Ne colle jamais un mot de passe, une clé privée, un jeton ou le contenu d'un fichier `.env` dans une issue.

## Proposer une correction

1. *Fork* le dépôt, puis crée une branche : `git switch -c corrige-tp05-ops503`.
2. Fais ta modification. Garde le style : en français, au tutoiement, des phrases courtes, chaque commande
   expliquée.
3. Si tu touches un script : `bash -n` et [ShellCheck](https://www.shellcheck.net/) doivent passer, et le TP
   doit s'installer et se vérifier sur une Ubuntu 24.04 neuve :
   ```bash
   sudo ./labo.sh installer tp05 && sudo labo-verifier tp05
   ```
4. Ouvre une pull request : ce qui ne marchait pas, ce que tu as changé, comment tu l'as vérifié.

## Ce qui ne change pas

- Les **corrections** restent dans le dossier `correction/` de chaque séance, jamais dans l'énoncé.
- Les **vérificateurs** ne corrigent jamais à la place de l'élève : ils disent ce qui manque.
- Un TP ne touche jamais au SSH principal de la machine (port 22) ni ne l'enferme dehors.
