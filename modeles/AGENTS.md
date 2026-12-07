# Règles pour les assistants IA — projet Robots MCO

Ce fichier est lu par les assistants de code (Codex et les agents compatibles lisent `AGENTS.md` ;
Claude Code lit `CLAUDE.md`, qui importe ce fichier avec `@AGENTS.md`). Il s'applique à toute modification proposée par une IA.

## Le projet
Robots Robot Framework (mode RPA) de l'exploitation MCO.
Versions épinglées dans `requirements.txt` : ne jamais en ajouter ni en changer sans le demander.

## Arborescence (à respecter)
- `tasks/` : une suite par robot, uniquement des tâches de haut niveau.
- `resources/` : mots-clés partagés. Un mot-clé existe à **un seul** endroit ; chercher avant d'en créer un.
- `libraries/` : bibliothèques Python maison, avec `@keyword` et une docstring.
- `variables/` : un fichier par environnement (`recette.py`, `production.py`). Aucun secret.
- `args/` : un fichier d'arguments par environnement.
- `listeners/`, `scripts/` : alertes, lancement, planification.

## Conventions
- Noms des tâches et mots-clés en français, en mots capitalisés (`Contrôler Le Fichier D'extraction`).
- Chaque tâche et chaque mot-clé a une `[Documentation]`.
- Syntaxe actuelle : `VAR`, `IF`, `FOR`, `TRY / EXCEPT`, `RETURN`. Jamais `Run Keyword If`, `Set Variable`, `Exit For Loop`.
- Web : bibliothèque Browser, sélecteurs `id=` de préférence, jamais de `Sleep` fixe (attente automatique ou `Wait For Elements State`).
- Données en entrée : préférer le pilotage par les données (`Task Template`) à la copie de tâches.

## Sécurité (non négociable)
- Aucun mot de passe, jeton, clé ou adresse de production en clair dans le code, les exemples ou les messages de commit.
- Identifiants lus dans l'environnement (`%{NOM}`) ; mots de passe en variable secrète (`${nom: Secret}`) et saisis avec `Fill Secret`.
- Ne jamais contourner un CAPTCHA, une double authentification ou un contrôle interne.
- Ne jamais exécuter un robot contre la production : uniquement `args/recette.args`.
- Ne jamais copier dans une conversation des données clients ou des journaux de production non anonymisés.

## Avant de dire « terminé »
Lancer et montrer le résultat de :
```
robot --dryrun --argumentfile args/recette.args tasks/
robocop check tasks resources
robocop format --check tasks resources
robot --argumentfile args/recette.args tasks/
```
Un changement non vérifié n'est pas terminé. La décision de mise en production revient toujours au pilote d'exploitation.
