# Fiche de cadrage d'une automatisation (module 2)

| Rubrique | Contenu |
|---|---|
| Nom du robot | |
| Demandeur / responsable métier | |
| Propriétaire technique (qui le maintient) | |
| Problème résolu (en une phrase) | |
| Gain attendu (temps par semaine, erreurs évitées) | |

## Entrées
Fichiers, applications, API, serveurs lus par le robot ; format ; heure d'arrivée attendue.

## Sorties
Ce que produit le robot : fichiers archivés ou rejetés, compte rendu, alerte, ticket.

## Règles métier
1. ............................................................
2. ............................................................

## Exceptions et cas d'erreur
| Situation | Ce que fait le robot | Qui est prévenu |
|---|---|---|
| Fichier absent à l'heure prévue | | |
| Fichier invalide | | |
| Application ou service indisponible | | |
| Identifiants refusés | | |

## Accès et sécurité
- Compte de service : ................ Droits : lecture seule / écriture sur ................
- Stockage du secret : variable d'environnement / coffre-fort : ................
- Validation du responsable de l'application : oui / non, date : ................

## Déclenchement
Horaire, fréquence, environnement (recette, production), durée maximale acceptable.

## Critères d'acceptation
Comment on sait que le robot fonctionne : ................................................

## Structure prévue (conception descendante)
Tâches et mots-clés, **noms seulement** :
```
*** Tasks ***
...
*** Keywords ***
...
```
