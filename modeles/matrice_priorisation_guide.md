# Matrice de priorisation des tâches automatisables (Lab 1)

Fichier à remplir : `matrice_priorisation.csv` (s'ouvre dans Excel ; séparateur point-virgule).

## Les critères (note de 1 à 5)

| Critère | 1 | 5 |
|---|---|---|
| Fréquence | Moins d'une fois par mois | Plusieurs fois par jour |
| Durée (pour une exécution manuelle) | Moins de 2 minutes | Plus d'une heure |
| Risque d'erreur manuelle | Très faible | Erreurs fréquentes ou coûteuses |
| Stabilité (écran, format, règles) | Change souvent | Ne change presque jamais |

**Accès autorisé pour un robot** (oui / non / à vérifier) : un compte de service est possible, l'application est autorisée,
il n'y a ni CAPTCHA ni double authentification à contourner, et le responsable de l'application est d'accord.

## Le calcul

`score = fréquence × durée × risque d'erreur × stabilité` (de 1 à 625).

- Accès « non » : **écartée**, quel que soit le score.
- Accès « à vérifier » : en attente de la réponse du responsable de l'application.
- Score ≥ 150 : candidate prioritaire. Entre 50 et 150 : à étudier. Moins de 50 : le gain ne vaut pas l'effort de maintenance.

## La décision

Choisir **une** tâche fil rouge : score élevé, accès autorisé, et résultat visible rapidement.
Écrire dans `justification` pourquoi une tâche bien notée a quand même été écartée, le cas échéant.
