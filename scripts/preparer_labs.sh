#!/usr/bin/env bash
# Prépare l'infrastructure des labs : clé SSH du robot, conteneurs, fichiers d'exemple.
set -euo pipefail
cd "$(dirname "$0")/.."

mkdir -p sim/cles
if [ ! -f sim/cles/robot_lab ]; then
  ssh-keygen -t ed25519 -N "" -C "robot-lab-mco" -f sim/cles/robot_lab
fi
docker compose up -d
mkdir -p data/entree data/archive data/rejets
cp data/modeles/*.csv data/entree/
echo "Labs prêts. Portail simulé : python3 sim/portail.py 8080"
