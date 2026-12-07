"""Variables de l'environnement de recette. Aucun secret ici : les secrets viennent de l'environnement."""

URL_PORTAIL = "http://127.0.0.1:8080"
DOSSIER_ENTREE = "data/entree"
DOSSIER_ARCHIVE = "data/archive"
DOSSIER_REJETS = "data/rejets"
CHAMPS_OBLIGATOIRES = ["reference_client", "montant", "date"]

# Lab 7 : serveur applicatif simulé (conteneur), connexion par clé
SSH_HOTE = "127.0.0.1"
SSH_PORT = 2222
SSH_UTILISATEUR = "robot"
SSH_CLE = "sim/cles/robot_lab"
SEUIL_DISQUE_PCT = 85
JOURNAL_APP = "/data/app/app.log"

# Lab 6 : bibliothèque Browser (Playwright). Voir « Configurer Playwright » dans LABS.md.
NAVIGATEUR = "chromium"      # chromium, firefox ou webkit (pour firefox ou webkit, installez-le d'abord : `rfbrowser install firefox` ou `webkit` ; route Node.js : `rfbrowser init firefox`)
HEADLESS = True              # True = navigateur invisible (obligatoire sur un serveur) ; False = visible, sur un poste avec écran
DELAI_NAVIGATEUR = "10s"     # délai maximal d'attente d'un élément ou d'une page
TRACE_PLAYWRIGHT = False     # True = enregistre une trace rejouable de la session (resultats/browser/traces/)
