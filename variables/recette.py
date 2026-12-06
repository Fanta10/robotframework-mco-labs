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
