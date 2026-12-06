# Check-list de supervision d'un robot (module 4)

## Avant la mise en service
- [ ] Exécution complète réussie en recette avec le script de lancement (`scripts/lancer_routine`).
- [ ] Compte de service dédié, droits minimaux, secret hors du dépôt Git.
- [ ] Mot de passe absent de `log.html` et `output.xml` (recherche faite).
- [ ] `robot --dryrun` et `robocop check` sans erreur.
- [ ] Destinataire des alertes validé ; une alerte de test bien reçue.
- [ ] Dossier d'exploitation rempli.

## Chaque jour (2 minutes)
- [ ] Le robot a tourné à l'heure prévue (`historique/journal_executions.log`).
- [ ] Code de sortie = 0, ou chaque échec a une alerte et une action.
- [ ] Ligne ajoutée au journal d'exécution (`journal_execution.csv`) en cas d'échec.

## Chaque semaine
- [ ] Tableau de bord historique (`historique/tableau_de_bord.html`) : taux de succès, durées en hausse ?
- [ ] Échecs récurrents traités à la source (pas seulement relancés).
- [ ] Espace disque des résultats : la conservation de 30 jours fonctionne.

## À chaque changement (application, format, règle métier)
- [ ] Modification dans un mot-clé partagé, pas recopiée dans chaque robot.
- [ ] Test en recette avant la production ; commit Git avec un message clair.
- [ ] Dossier d'exploitation mis à jour.
