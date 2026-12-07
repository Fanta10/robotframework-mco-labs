#!/usr/bin/env bash
# Installe l'environnement des labs sur un serveur Ubuntu 24.04 (route A : Python + Browser « batteries »).
# Voir SERVEUR_LINUX.md. Peut être relancé sans risque : chaque étape vérifie d'abord ce qui existe déjà.
set -euo pipefail
cd "$(dirname "$0")/.."

OK() { echo "✔ $*"; }
ERREUR() { echo "✘ $*" >&2; }

if [ "$(id -u)" -eq 0 ]; then
  ERREUR "Ne lancez pas ce script en root. Utilisez votre compte habituel (il demandera sudo au besoin)."
  exit 1
fi

# 1. Système et version de Python
if ! grep -qi '^ID=ubuntu' /etc/os-release 2>/dev/null; then
  ERREUR "Ce script est prévu pour Ubuntu. Utilisez la route B (Docker) de SERVEUR_LINUX.md."
  exit 1
fi
if ! command -v python3 >/dev/null 2>&1; then
  ERREUR "Python 3 est absent. Installez-le (SERVEUR_LINUX.md, section 1) : sudo apt install -y python3 python3-venv python3-pip"
  exit 1
fi
if ! python3 -c 'import sys; sys.exit(0 if sys.version_info >= (3, 11) else 1)'; then
  ERREUR "Python 3.11 ou plus récent est nécessaire (Browser 21.1.0). Trouvé : $(python3 --version 2>&1 || echo 'aucun')."
  ERREUR "Sur Ubuntu 22.04 (Python 3.10), utilisez la route B (image Docker) de SERVEUR_LINUX.md, section 6."
  exit 1
fi
OK "Système et Python : $(python3 --version)"

# 2. Docker utilisable (serveur SSH et messagerie de test)
if ! docker info >/dev/null 2>&1; then
  ERREUR "Docker n'est pas installé ou pas utilisable par votre compte. Installez-le puis reconnectez-vous :"
  cat >&2 <<'AIDE'
    curl -fsSL https://get.docker.com -o get-docker.sh && sudo sh get-docker.sh
    sudo usermod -aG docker $USER
    (déconnectez-vous puis reconnectez-vous en SSH, ou tapez : newgrp docker)
    docker run --rm hello-world
AIDE
  exit 1
fi
OK "Docker utilisable"

# 3. Environnement virtuel et dépendances
if ! command -v curl >/dev/null 2>&1; then
  ERREUR "curl est absent. Installez-le : sudo apt install -y curl"
  exit 1
fi
if [ ! -f .venv/bin/activate ]; then
  if ! python3 -c 'import ensurepip' >/dev/null 2>&1; then
    ERREUR "Le module venv de Python est absent. Installez-le : sudo apt install -y python3-venv"
    exit 1
  fi
  rm -rf .venv
  python3 -m venv .venv
fi
# shellcheck disable=SC1091
source .venv/bin/activate
pip install --quiet --upgrade pip
pip install --quiet -r requirements.txt
pip install --quiet "robotframework-browser[bb]==21.1.0"
OK "Dépendances Python : $(robot --version)"

# 4. Chromium et ses bibliothèques système (demande votre mot de passe sudo)
rfbrowser install --with-deps chromium
OK "Chromium installé (bibliothèque Browser $(python -c 'import importlib.metadata as m; print(m.version("robotframework-browser"))'))"

# 5. Simulateurs : clé SSH, serveur SSH, messagerie, fichiers d'exemple
bash scripts/preparer_labs.sh
OK "Serveur SSH (127.0.0.1:2222) et messagerie de test (127.0.0.1:1025, web 8025) démarrés"

# 6. Portail simulé
PID=""
if pgrep -f "sim/portail.py 8080" >/dev/null 2>&1; then
  OK "Portail simulé déjà démarré"
else
  nohup python3 sim/portail.py 8080 > portail.log 2>&1 &
  PID=$!
  OK "Portail simulé démarré (journal : portail.log)"
fi
SANTE=""
for _ in 1 2 3 4 5 6 7 8 9 10; do
  SANTE="$(curl -s http://127.0.0.1:8080/api/health/sms || true)"
  if printf '%s' "$SANTE" | grep -q '"status"'; then
    break
  fi
  SANTE=""
  sleep 1
done
if [ -z "$SANTE" ] || { [ -n "$PID" ] && ! kill -0 "$PID" 2>/dev/null; }; then
  ERREUR "Le portail ne répond pas correctement sur 127.0.0.1:8080. Voir portail.log et la ligne « port 8080 occupé » du tableau Dépannage de SERVEUR_LINUX.md."
  exit 1
fi
OK "Portail : $SANTE (DOWN est normal : c'est la panne simulée)"

cat <<FIN

Tout est prêt. Étapes suivantes :
  1. À chaque nouvelle connexion SSH : cd "$(pwd)" && source .venv/bin/activate
  2. Définir les variables d'environnement (elles ne durent que le temps de la session SSH), puis suivre
     SERVEUR_LINUX.md, section 4 (avant vos suites des labs 4 à 9 : robot --rpa tasks/00_bonjour.robot).
  3. Voir les résultats depuis votre ordinateur par tunnel SSH (SERVEUR_LINUX.md, section 5).
FIN
