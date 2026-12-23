# Montées de version : préparer, répéter, basculer, revenir

<sub>[Sommaire](../../../README.md#programme) › [Module 6 · Données, sauvegardes et montées de version](../) › Séance 4 sur 6</sub>

Une montée de version arrive rarement parce qu'on en a envie : le plus souvent, c'est une **CVE**, une faille connue et publique, dans quelque chose qu'on exécute. Cette séance en fait deux savoir-faire. **Le savoir tout seul** : un pipeline qui cherche chaque matin les CVE de l'image de l'API avec Trivy et ouvre une issue, et Dependabot qui propose les mises à jour. **Monter de version sans casser** : préparer, répéter, basculer, revenir, pour l'API et surtout pour la base, où les données ne reviennent pas en arrière toutes seules.

## Objectifs

À la fin de la séance, tu sais :

- définir une CVE, une note CVSS, un scanner de vulnérabilités, une SBOM, et dire pourquoi on épingle ses outils ;
- ajouter à un dépôt un pipeline qui cherche les CVE d'une image et ouvre une issue, et configurer Dependabot ;
- dire les quatre temps d'une montée de version, et ce qui se passe à chacun ;
- choisir une stratégie de bascule (en place, progressive, bleu/vert, canari) et dire comment on revient ;
- comparer `pg_dump`, `pg_upgrade` et la réplication logique pour une version majeure de PostgreSQL ;
- placer le point de non-retour, et changer un schéma en deux temps (*expand/contract*).

## Support de cours

[Le support de la séance](cours/support.pdf) (4 pages) : l'essentiel du cours, à garder à côté du replay.

## Travaux pratiques

### Les CVE, chaque matin, dans une issue

Deux fichiers à ajouter à ton dépôt `mboa-market` : [`securite.yml`](mboa-market/.github/workflows/securite.yml), le pipeline **Sécurité**, et [`dependabot.yml`](mboa-market/.github/dependabot.yml).

```bash
cd ~/mboa-market && git pull
C17=https://raw.githubusercontent.com/donaldte/devenir-devops-ingenieur/main/modules/06-donnees-sauvegardes-et-montees-de-version/04-montees-de-version/mboa-market
mkdir -p .github/workflows
curl -fsSLo .github/workflows/securite.yml "$C17/.github/workflows/securite.yml"
curl -fsSLo .github/dependabot.yml "$C17/.github/dependabot.yml"
git add .github && git commit -m "Sécurité : les CVE chaque matin, et Dependabot" && git push
```

Puis, sur GitHub : **Actions → Sécurité → Run workflow** (avec `MEDIUM,HIGH,CRITICAL` pour être sûr d'en voir), et **Issues** : « Des CVE dans l'image de l'API », étiquette `cve`. Active aussi **Settings → Code security → Dependabot alerts** et **Dependabot security updates**.

### Exercice : le plan d'une montée de version

En groupes, une page en quatre parties (préparer, répéter, basculer, revenir, avec le critère d'échec et le point de non-retour), pour l'une des deux montées :

- **A.** PostgreSQL 18 → 19 de la boutique ;
- **B.** l'API v2, qui renomme la colonne `prix` en `prix_fcfa`.

## Bon à savoir

- Le pipeline construit l'image de l'API depuis `./backend` : si ton dossier s'appelle autrement, change cette ligne.
- Trivy tourne dans un conteneur, à une version fixée (`aquasec/trivy:0.77.0`) : en mars 2026, une fausse version de Trivy et les tags de son action GitHub ont été piégés. Jamais `latest`.
- Une seule issue `cve` reste ouverte : les jours suivants, le pipeline y ajoute un commentaire.
- Si ta branche `main` est protégée, passe par une branche et une pull request.

---

<sub>[← Séance 3 · Atelier — Projet 6 : des sauvegardes prouvées par la restauration](../03-projet-6-des-sauvegardes-prouvees-par-la-restauration) · [Module 6](../) · [Sommaire](../../../README.md#programme)</sub>
