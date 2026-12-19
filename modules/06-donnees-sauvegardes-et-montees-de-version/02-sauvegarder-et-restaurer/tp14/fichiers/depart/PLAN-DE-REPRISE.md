# Plan de reprise · la base de Mboa Market

Ce plan dit quoi faire quand la base de la boutique est perdue ou abîmée. Il est court exprès : on
le lit pendant la panne, quand on est stressé. Remplace chaque « À REMPLIR », et garde-le à jour
après chaque exercice.

## 1. Les objectifs (décidés avec le directeur)

- RPO visé (les données qu'on accepte de perdre, au plus) : À REMPLIR
- RTO visé (le temps qu'on accepte d'être fermés, au plus) : À REMPLIR

## 2. Ce qu'on a aujourd'hui

- Fréquence des sauvegardes : À REMPLIR
- Durée de conservation : À REMPLIR
- Emplacement : À REMPLIR
- Copie hors de la machine : À REMPLIR
- Archives : À REMPLIR
- Dernier essai de restauration réussi : À REMPLIR

## 3. Que faire, dans l'ordre

1. **Arrêter les dégâts** : couper ce qui abîme la base (le script fautif, la mise à jour en cours).
2. **Prévenir** : le directeur, et l'équipe. Dire l'heure de l'incident.
3. **Choisir la sauvegarde** : la plus récente d'AVANT l'incident. L'heure est dans son nom (heure de
   Douala) : `cd ~/mboa-market && sudo ./restaurer.sh` les liste.
4. **L'essayer d'abord à côté** : `~/tp14/essai-restauration.sh <fichier>` (le serveur d'essai).
5. **Restaurer la boutique** : `cd ~/mboa-market && sudo ./restaurer.sh <fichier>`.
6. **Vérifier** : la boutique répond, les produits et leurs prix sont là.
7. **Dire ce qui est perdu** : tout ce qui a été écrit entre la sauvegarde et l'incident.

## 4. Le dernier exercice

- Date : À REMPLIR
- Incident : À REMPLIR
- RTO mesuré (de l'incident à la boutique réparée) : À REMPLIR
- Données perdues : À REMPLIR
- Ce qui a manqué dans ce plan : À REMPLIR
