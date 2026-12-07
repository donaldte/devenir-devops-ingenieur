"""
Mboa Market — l'application web (version de démonstration du labo).

Elle tourne sous l'utilisateur de service « mboa » et lit sa configuration
dans /srv/mboamarket/config/.env. Les photos jointes aux commandes sont
écrites dans /srv/mboamarket/uploads.
"""

from pathlib import Path

UPLOADS = Path("/srv/mboamarket/uploads")


def joindre_photo(commande: int, contenu: bytes) -> Path:
    """Enregistre la photo d'une commande. Lève PermissionError si mboa ne peut pas écrire."""
    chemin = UPLOADS / f"commande-{commande}-photo.jpg"
    chemin.write_bytes(contenu)
    return chemin
