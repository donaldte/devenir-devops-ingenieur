# Atelier de lancement : ton poste DevOps, GitHub et le labo

<sub>[Sommaire](../../../README.md#programme) › [Module 1 · Linux, réseau et ton premier serveur](../) › Séance 1 sur 7</sub>

La séance d'ouverture : ton poste de travail, ton compte GitHub, et la machine de labo sur laquelle tu feras
chaque TP. C'est un atelier, sans diapositives : pour le refaire chez toi, suis le guide
[DEMARRER.md](../../../DEMARRER.md), qui reprend la mise en place étape par étape.

## Objectifs

À la fin de la séance, tu as :

- un terminal sur ton ordinateur : PowerShell ou Git Bash sous Windows, Terminal sous macOS et Linux ;
- une machine de labo Ubuntu 24.04 (une VM Multipass ou un serveur chez un hébergeur), et une clé SSH pour t'y
  connecter ;
- un compte GitHub, et la clé SSH de ta machine de labo enregistrée dessus ;
- le dépôt de la formation sur ta machine, ton compte de labo prêt, et ton premier TP installé.

## Pratique

| Étape | Où |
|---|---|
| Créer ta machine de labo | [DEMARRER.md · 1. Ta machine de labo](../../../DEMARRER.md#1-ta-machine-de-labo) |
| Préparer la machine : ton compte, son nom | [DEMARRER.md · 2. Préparer la machine](../../../DEMARRER.md#2-préparer-la-machine) |
| Relier ta machine de labo à GitHub | ci-dessous |
| Installer ton premier TP | [DEMARRER.md · 3. Ton premier TP](../../../DEMARRER.md#3-ton-premier-tp) |

### Relier ta machine de labo à GitHub

Les TP te font pousser ton travail sur GitHub depuis la machine de labo. Sur la machine, avec ton compte :

```bash
ssh-keygen -t ed25519 -C "alice@labo"      # Entrée trois fois
cat ~/.ssh/id_ed25519.pub                  # à coller dans GitHub : Settings → SSH and GPG keys → New SSH key
ssh -T git@github.com                      # « Hi alice! You've successfully authenticated »
git config --global user.name "Alice"
git config --global user.email "alice@exemple.com"
```

Clone toujours tes dépôts en SSH (`git@github.com:…`) : GitHub refuse les mots de passe pour pousser en HTTPS.

---

<sub>[Module 1](../) · [Sommaire](../../../README.md#programme) · [Séance 2 · Le métier DevOps et Linux : terminal, fichiers, utilisateurs et droits →](../02-metier-devops-et-linux)</sub>
