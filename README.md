# Labs Robot Framework pour l'exploitation MCO

Dépôt du participant de la formation « Automatisation des tâches et processus par scripts avec Robot Framework »
animée par Yolea, Abidjan.

Tout tourne en local, sur un **portail MCO simulé**, un **serveur Linux simulé** et une **messagerie de test** :
aucune donnée ni aucun système de production n'est utilisé pendant les labs.
Les identifiants `pilote / Recette#2026` sont fictifs et n'existent que dans le portail simulé.

Le guide pas à pas des labs est dans **[LABS.md](LABS.md)**. Vous écrivez vous-même les robots dans `tasks/`,
`resources/`, `libraries/` et `listeners/` : ces dossiers sont vides au départ, c'est voulu.

## Ce qu'il faut sur votre poste

- Python 3.11 ou plus récent (3.12 conseillé), Git, Visual Studio Code avec l'extension **RobotCode**.
- **Node.js 22, 24 ou 26 LTS** (ou la route sans Node.js ci-dessous) : la bibliothèque Browser en a besoin pour `rfbrowser init` et pour piloter le navigateur (Lab 6).
- Docker (Docker Desktop sous Windows) pour le serveur et la messagerie de test, à partir du Lab 7.
- Un accès Internet pour la première installation.

## Installation

```bash
git clone https://github.com/Yolea-Hub/robotframework-mco-labs.git
cd robotframework-mco-labs
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
rfbrowser init chromium
```

Sous Windows (PowerShell) : `py -m venv .venv`, puis `.venv\Scripts\Activate.ps1`, puis les mêmes commandes `pip` et `rfbrowser`.

**Sans Node.js** (poste où vous ne pouvez pas l'installer) : utilisez la variante officielle « batteries » à la place de `rfbrowser init chromium` :

```bash
pip install "robotframework-browser[bb]==21.1.0"
rfbrowser install chromium
```

Ne mélangez pas les deux routes : soit `[bb]` + `rfbrowser install`, soit Node.js + `rfbrowser init`.

### Sur un serveur Linux (VPS)

Pour tout installer sur votre propre serveur Ubuntu (Python, Chromium, simulateurs, ou image Docker), suivez **[SERVEUR_LINUX.md](SERVEUR_LINUX.md)**.

Versions épinglées dans `requirements.txt` : Robot Framework 7.5.1, Browser 21.1.0, RequestsLibrary 0.9.7,
SSHLibrary 3.8.0, Robocop 9.5.0, robotframework-dashboard 2.5.0.

## Démarrer les services de lab

Portail simulé (dans un terminal qui reste ouvert) :

```bash
python sim/portail.py 8080
```

Serveur SSH et messagerie de test (Lab 7 et Lab 9) :

```bash
bash scripts/preparer_labs.sh
```

Ce script crée la clé SSH du robot dans `sim/cles/` (jamais versionnée), démarre les conteneurs et copie les fichiers
d'exemple dans `data/entree/`. Sous Windows sans Bash : `ssh-keygen -t ed25519 -N "" -f sim\cles\robot_lab`,
puis `docker compose up -d`, puis copier `data\modeles\*.csv` dans `data\entree\`.

Messagerie de test : http://127.0.0.1:8025

Si le port 8080 est déjà occupé, lancez le portail sur un autre port (par exemple 8765) et ajoutez
`--variable URL_PORTAIL:http://127.0.0.1:8765` à la commande `robot`.

## Arborescence

| Dossier | Rôle |
|---|---|
| `sim/` | Portail simulé et journal applicatif du serveur de lab |
| `docker-compose.yml` | Serveur SSH (port 2222) et messagerie de test (SMTP 1025, web 8025) |
| `tasks/` | **Vos** robots |
| `resources/` | **Vos** mots-clés partagés |
| `libraries/` | **Vos** bibliothèques Python |
| `listeners/` | **Votre** listener d'alerte |
| `robot.toml` | Configuration lue par RobotCode (variables de recette, dossier de résultats) |
| `docker/` | Dockerfile de l'image des labs (route Docker de `SERVEUR_LINUX.md`) |
| `variables/` | Variables de l'environnement de recette (vous créerez celles de production au Lab 8) |
| `args/` | Fichier d'arguments de recette |
| `scripts/` | Préparation des labs, lancement de la routine, guide de planification |
| `data/modeles/` | Fichiers d'extraction d'exemple : un conforme, un invalide |
| `modeles/` | Fiches à remplir pendant la formation et règles pour les assistants IA (`AGENTS.md`) |

## Arrêt

```bash
docker compose down
```
