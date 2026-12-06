# Planifier la routine du matin

Objectif : la routine tourne seule à 6 h 30, du lundi au samedi, et alerte en cas d'échec.
Le code de sortie du script vaut le nombre de tâches en échec (0 = tout va bien).

## Linux : cron

1. Créer un fichier d'environnement lisible uniquement par le compte du robot (`chmod 600`), par exemple
   `/etc/robot-mco/env` :
   ```
   MCO_UTILISATEUR=...
   MCO_MOT_DE_PASSE=...
   MCO_SMTP_HOTE=...
   MCO_SMTP_PORT=25
   MCO_ALERTE_DEST=exploitation@...
   ```
2. `crontab -e` avec le compte du robot, puis ajouter :
   ```
   30 6 * * 1-6 set -a; . /etc/robot-mco/env; set +a; bash /opt/robot-mco/scripts/lancer_routine.sh production >> /opt/robot-mco/historique/cron.log 2>&1
   ```
3. Vérifier le lendemain : `historique/journal_executions.log` et l'e-mail d'alerte éventuel.

## Windows : Planificateur de tâches

1. Créer les variables d'environnement **du compte de service** du robot (pas du compte personnel du pilote),
   ou les faire lire depuis le coffre-fort de l'entreprise.
2. Créer la tâche (invite de commandes administrateur) :
   ```
   schtasks /Create /TN "Robot MCO - Routine du matin" /SC WEEKLY /D LUN,MAR,MER,JEU,VEN,SAM /ST 06:30 /RU <compte_service> /RP * /TR "powershell -NoProfile -ExecutionPolicy Bypass -File C:\robot-mco\scripts\lancer_routine.ps1 -Env production"
   ```
   Sur un Windows en anglais, les jours s'écrivent `MON,TUE,WED,THU,FRI,SAT`.
3. Tester tout de suite : `schtasks /Run /TN "Robot MCO - Routine du matin"`, puis lire « Dernier résultat » dans le Planificateur.

## Avec un ordonnanceur existant (Jenkins, GitLab CI…)

Lancer la même commande que ci-dessus dans le job, publier le dossier `resultats/<env>/<horodatage>`
comme artefact, et laisser le job échouer si le code de sortie est différent de 0.

## Avant de mettre en production

- Compte de service dédié, droits minimaux, mot de passe ou clé hors du dépôt Git.
- Une exécution réussie en recette avec le même script.
- Destinataire des alertes validé par le responsable d'exploitation.
- Dossier d'exploitation du robot à jour (`modeles/dossier_exploitation.md`).
