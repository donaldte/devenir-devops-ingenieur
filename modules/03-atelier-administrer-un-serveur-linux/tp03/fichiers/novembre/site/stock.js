// Le stock de chaque produit, demandé à l'API du stock, derrière Nginx sur /api/stock.
(function () {
  var produits = document.querySelectorAll("[data-produit]");
  var pied = document.getElementById("api");

  fetch("/api/stock", { cache: "no-store" })
    .then(function (reponse) {
      if (!reponse.ok) throw new Error("erreur " + reponse.status);
      return reponse.json();
    })
    .then(function (donnees) {
      var stock = {};
      donnees.produits.forEach(function (produit) { stock[produit.id] = produit.stock; });
      produits.forEach(function (carte) {
        var ligne = carte.querySelector(".stock");
        var nombre = stock[carte.getAttribute("data-produit")];
        if (nombre === undefined) {
          ligne.textContent = "Stock inconnu";
        } else if (nombre === 0) {
          ligne.textContent = "Épuisé";
          ligne.className = "stock epuise";
        } else {
          ligne.textContent = nombre + " en stock";
          ligne.className = "stock ok";
        }
      });
      pied.textContent = "Stock : API " + donnees.version;
    })
    .catch(function (erreur) {
      produits.forEach(function (carte) {
        var ligne = carte.querySelector(".stock");
        ligne.textContent = "Stock indisponible";
        ligne.className = "stock ko";
      });
      pied.textContent = "Stock : l'API ne répond pas (" + erreur.message + ")";
    });
})();
