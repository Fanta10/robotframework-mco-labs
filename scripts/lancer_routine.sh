#!/usr/bin/env bash
# Lance la routine de vérification du matin (Linux).
# Usage : bash scripts/lancer_routine.sh [recette|production] [options robot supplémentaires]
# Exemple : bash scripts/lancer_routine.sh recette --variable URL_PORTAIL:http://127.0.0.1:8765
# Code de sortie = nombre de tâches en échec (0 = tout va bien), lu par cron ou l'ordonnanceur.
set -uo pipefail
cd "$(dirname "$0")/.."

ENV="${1:-recette}"
CONSERVATION_JOURS=30
HORODATAGE="$(date +%Y%m%d-%H%M%S)"
DOSSIER="resultats/${ENV}/${HORODATAGE}"

if [ ! -f "args/${ENV}.args" ]; then
  echo "Environnement inconnu : ${ENV} (attendu : recette ou production)" >&2
  exit 252
fi
[ -f .venv/bin/activate ] && source .venv/bin/activate

# Les secrets (MCO_UTILISATEUR, MCO_MOT_DE_PASSE, MCO_SMTP_HOTE...) sont fournis par l'environnement
# de la tâche planifiée ou par le coffre-fort : jamais écrits dans ce script.
robot --argumentfile "args/${ENV}.args" --outputdir "${DOSSIER}" "${@:2}" tasks/
CODE=$?

# Historique : base SQLite + tableau de bord HTML mis à jour à chaque exécution.
mkdir -p historique
robotdashboard -o "${DOSSIER}/output.xml:${ENV}" -d historique/resultats.db \
  -n historique/tableau_de_bord.html -l false >/dev/null 2>&1 \
  || echo "Avertissement : tableau de bord non mis à jour" >&2

# Conservation : on supprime les résultats de plus de 30 jours.
find "resultats/${ENV}" -mindepth 1 -maxdepth 1 -type d -mtime +"${CONSERVATION_JOURS}" -exec rm -rf {} +

echo "$(date '+%F %T') ${ENV} code=${CODE} dossier=${DOSSIER}" >> historique/journal_executions.log
exit "${CODE}"
