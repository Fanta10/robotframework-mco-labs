# Fiche de cadrage d'une automatisation (module 2)

| Rubrique | Contenu |
|---|---|
| Nom du robot |Controle espace disque |
| Demandeur / responsable métier |M. MEMEL|
| Propriétaire technique (qui le maintient) |KAMATE |
| Problème résolu (en une phrase) |Nettoyage des logs |
| Gain attendu (temps par semaine, erreurs évitées) | Saturation disque|

## Entrées
Fichiers, applications, API, serveurs lus par le robot ; format ; heure d'arrivée attendue.
Liste des seuils de chaque partition, le serveur, 

## Sorties
Ce que produit le robot : fichiers archivés ou rejetés, compte rendu, alerte, ticket.
alerter le rex en cas de dépassement de seuils

## Règles métier
1. si la partition C atteint 85% alors alerte le rex puis supprime les fichiers logs
2. 

## Exceptions et cas d'erreur
| Situation | Ce que fait le robot | Qui est prévenu |
|---|---|---|
| Fichier absent à l'heure prévue | | |
| Fichier invalide | | |
| Application ou service indisponible | | |
| Identifiants refusés | | |
|connexion impossible au serveur|alerter par mail| le REX

## Accès et sécurité
- Compte de service : rpa Droits : lecture seule / écriture sur ................
- Stockage du secret : variable d'environnement / coffre-fort : ................
- Validation du responsable de l'application : oui / non, date : ................

## Déclenchement
Horaire, fréquence, environnement (recette, production), durée maximale acceptable.
chaque jour à 7h

## Critères d'acceptation
Comment on sait que le robot fonctionne : lorqu'on reçoit par mail le retour du robot après execution

## Structure prévue (conception descendante)
Tâches et mots-clés, **noms seulement** :
```
*** Tasks ***
Connexion au serveur
  renseigne les identifiants
  s'authentifier
verification des partitions
  Verifier si la partition utilisée atteint le seuil de 85%
Alerte
  envoyer par mail le retour du robot lorsque le seuil est atteint
*** Keywords ***
Connexion au serveur
verification des partitions
Alerte
```
