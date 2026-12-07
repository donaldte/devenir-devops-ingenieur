// La page parle à l'API par Traefik. Les adresses sont relatives (« api/… », sans / devant) :
// la page marche donc à n'importe quelle adresse, sous n'importe quel nom.
// Elle ne fait que lire (et compter les visites) : ajouter un produit demande le jeton de l'API.
// Les données s'affichent avec textContent, jamais innerHTML : un nom de produit ne devient pas du code.

const prixFCFA = new Intl.NumberFormat("fr-FR");
const date = new Intl.DateTimeFormat("fr-FR", { dateStyle: "medium", timeStyle: "short" });

function element(balise, classe, texte) {
  const e = document.createElement(balise);
  if (classe) e.className = classe;
  if (texte !== undefined) e.textContent = texte;
  return e;
}

function carte(produit) {
  const li = element("li", "produit");
  li.append(
    element("span", "produit-nom", produit.nom),
    element("span", "produit-prix", `${prixFCFA.format(produit.prix)} FCFA`),
    element("span", "produit-date", `ajouté le ${date.format(new Date(produit.cree_le))}`),
  );
  return li;
}

async function chargerProduits() {
  const liste = document.getElementById("produits");
  const source = document.getElementById("source");
  try {
    const reponse = await fetch("api/produits");
    if (!reponse.ok) throw new Error(`l'API répond ${reponse.status}`);
    const produits = await reponse.json();
    liste.replaceChildren(...produits.map(carte));
    const cache = reponse.headers.get("X-Cache") === "HIT" ? "depuis le cache Redis (HIT)" : "depuis PostgreSQL (MISS)";
    source.textContent = `${produits.length} produits, ${cache} · servi par ${reponse.headers.get("X-Servi-Par") ?? "?"}`;
  } catch (erreur) {
    liste.replaceChildren();
    source.textContent = `Impossible de lire les produits : ${erreur.message}`;
  }
}

async function compterVisite() {
  const visites = document.getElementById("visites");
  try {
    const reponse = await fetch("api/visites", { method: "POST" });
    const corps = await reponse.json();
    const pluriel = corps.visites > 1 ? "s" : "";
    visites.textContent = reponse.ok ? `${prixFCFA.format(corps.visites)} visite${pluriel}` : "compteur indisponible";
  } catch {
    visites.textContent = "compteur indisponible";
  }
}

async function chargerEtat() {
  const voyants = document.getElementById("voyants");
  let etat = { etat: "ko", base: "?", cache: "?" };
  try {
    etat = await (await fetch("api/sante")).json();
  } catch {
    // l'API ne répond pas du tout : les voyants restent au rouge
  }
  const voyant = (nom, valeur) => element("li", valeur === "ok" ? "voyant ok" : "voyant ko", `${nom} : ${valeur}`);
  voyants.replaceChildren(voyant("API", etat.etat), voyant("base", etat.base), voyant("cache", etat.cache));
}

document.getElementById("recharger").addEventListener("click", chargerProduits);
compterVisite();
chargerProduits();
chargerEtat();
setInterval(chargerEtat, 15000);
