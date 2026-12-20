# mboa-sauvegardes

Les sauvegardes de la base de Mboa Market, **hors de la VM** qui fait tourner la boutique. Ce dépôt ne
contient pas le code de la boutique : seulement deux pipelines, le script qu'ils lancent sur la VM, et,
dans ses **Releases**, les sauvegardes chiffrées.

| Pipeline | Quand | Ce qu'il fait |
|---|---|---|
| **Sauvegarde** | chaque nuit à 2 h (heure de Douala), et avec **Run workflow** | récupère par ssh la dernière sauvegarde de la VM, la chiffre (gpg), la range dans une release `sauvegarde-AAAAMMJJ-HHMM` |
| **Restauration** | à la main seulement | télécharge la release demandée, la déchiffre, et la restaure dans la boutique (il faut taper `RESTAURER`) |

## Ce qu'il y a dedans

| Fichier | Ce que c'est |
|---|---|
| `.github/workflows/sauvegarde.yml` | le pipeline Sauvegarde |
| `.github/workflows/restauration.yml` | le pipeline Restauration |
| `gardien/mboa-gardien` | le script lancé sur la VM : `sauvegarde` ou `restauration`, rien d'autre |
| `gardien/sudoers-gardien` | la règle sudo : `livreur` ne lance `mboa-gardien` qu'avec ces deux mots |

## Les réglages du dépôt

**Settings → Secrets and variables → Actions** :

| Onglet | Nom | Valeur |
|---|---|---|
| Secrets | `CLE_SAUVEGARDE` | la clé privée du gardien (sa clé publique est bridée chez `livreur`, sur la VM) |
| Secrets | `PHRASE_SAUVEGARDE` | la phrase de chiffrement : gardée aussi dans un gestionnaire de mots de passe |
| Variables | `SERVEUR` | le nom de la VM |
| Variables | `HOTE_CONNU` | l'empreinte de la VM (`ssh-keyscan`) |

## Restaurer

**Actions → Restauration → Run workflow**, avec le nom de la release (`sauvegarde-AAAAMMJJ-HHMM`) et
`RESTAURER`. La restauration se fait en une seule transaction : si la sauvegarde est abîmée, la
boutique n'est pas touchée. Sur la VM, chaque sauvegarde sortie et chaque restauration sont notées
dans `/var/log/mboa-gardien.log`.

Sans la phrase de chiffrement, personne ne peut relire ces sauvegardes, toi compris.
