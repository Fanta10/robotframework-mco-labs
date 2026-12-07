# Installer l'environnement des labs sur votre propre serveur Linux (VPS)

Ce guide installe tout ce qu'il faut pour les labs sur un serveur Ubuntu que vous administrez (un VPS, une machine virtuelle).
Chaque étape donne la commande exacte et le résultat attendu. Deux routes sont possibles :

- **Route A** : Python + Browser « batteries » (sections 2 à 4). Rapide, mais demande Ubuntu 24.04 et `sudo`.
- **Route B** : image Docker officielle (section 6). Aucune bibliothèque système à installer, fonctionne aussi sur Ubuntu 22.04.

Tout reste sur `127.0.0.1` : le serveur n'expose rien sur Internet. Vous consultez les résultats par un tunnel SSH (section 5).

## 0. Ce qu'il vous faut

- **Ubuntu 24.04 LTS** (Python 3.12). La bibliothèque Browser 21.1.0 exige **Python 3.11 ou plus récent** :
  Ubuntu 22.04 fournit Python 3.10, donc la route A n'y est **pas** possible. Sur 22.04, utilisez la route B (section 6).
- 2 vCPU, 4 Go de mémoire, 10 Go de disque libres.
- Un compte avec `sudo` et un accès SSH.

## 1. Préparer le serveur

1. Connectez-vous : `ssh utilisateur@IP_DU_VPS`.
2. Installez les outils de base :

   ```bash
   sudo apt update && sudo apt install -y python3-venv python3-pip git curl
   ```

   Résultat attendu : la commande se termine sans erreur (code de sortie 0).
3. Installez Docker (méthode du script officiel de docs.docker.com, adaptée à un VPS de formation) :

   ```bash
   curl -fsSL https://get.docker.com -o get-docker.sh && sudo sh get-docker.sh
   sudo usermod -aG docker $USER
   ```

   Pour un serveur de production, suivez plutôt la méthode du dépôt `apt` décrite sur docs.docker.com.
4. **Déconnectez-vous puis reconnectez-vous** en SSH (ou tapez `newgrp docker`) pour que le groupe `docker` soit pris en compte.
5. Vérifiez : `docker run --rm hello-world`. Résultat attendu : un message « Hello from Docker! ».

## 2. Route A : l'environnement Python

1. Récupérez le dépôt :

   ```bash
   git clone https://github.com/Yolea-Hub/robotframework-mco-labs.git
   cd robotframework-mco-labs
   ```

   **Raccourci :** `bash scripts/installer_serveur.sh` enchaîne les sections 2 et 3 (vérifications, installation, simulateurs, portail)
   et affiche une ligne « ✔ » par contrôle réussi. Vous pouvez le relancer sans risque. Ensuite, `source .venv/bin/activate` et passez à la section 4.
2. Créez et activez l'environnement virtuel :

   ```bash
   python3 -m venv .venv
   source .venv/bin/activate
   ```

   Résultat attendu : l'invite de commande commence par `(.venv)`.
3. Installez les dépendances épinglées :

   ```bash
   pip install -r requirements.txt
   pip install "robotframework-browser[bb]==21.1.0"
   ```

   L'option `[bb]` (« batteries ») embarque ce qu'il faut pour piloter le navigateur **sans installer Node.js**.
   Ne mélangez jamais les deux routes : soit `[bb]` + `rfbrowser install`, soit Node.js 22, 24 ou 26 + `rfbrowser init`.
4. Installez Chromium **avec** ses bibliothèques système :

   ```bash
   rfbrowser install --with-deps chromium
   ```

   La commande demande votre mot de passe `sudo`. Sans `--with-deps`, Chromium échoue sur un serveur nu avec
   `error while loading shared libraries: libatk-1.0.so.0`.
5. Vérifiez :

   ```bash
   robot --version
   rfbrowser --version
   ```

   Résultat attendu pour la première : `Robot Framework 7.5.1 (Python 3.12.3 on linux)`. La seconde affiche la version de Browser (21.1.0).

## 3. Démarrer les simulateurs

1. Préparez la clé SSH du robot, les conteneurs et les fichiers d'exemple :

   ```bash
   bash scripts/preparer_labs.sh
   ```

   Résultat attendu : le serveur SSH (`127.0.0.1:2222`) et la messagerie de test (`127.0.0.1:1025` et `127.0.0.1:8025`) démarrent,
   puis la ligne « Labs prêts. ».
2. Démarrez le portail simulé en arrière-plan :

   ```bash
   nohup python3 sim/portail.py 8080 > portail.log 2>&1 &
   ```
3. Contrôlez-le :

   ```bash
   curl -s 127.0.0.1:8080/api/health/sms
   ```

   Résultat attendu : `{"service": "sms", "status": "DOWN"}`. « DOWN » est normal : c'est la panne simulée du Lab 5.

## 4. Lancer la routine complète

La routine complète suppose que vos suites des labs 4 à 9 existent. Avant, testez l'installation avec la tâche du Lab 2 :
`robot --rpa tasks/00_bonjour.robot`.

0. **À chaque nouvelle connexion SSH**, retournez dans le dépôt et réactivez l'environnement virtuel (adaptez le chemin si vous avez cloné ailleurs) :

   ```bash
   cd ~/robotframework-mco-labs && source .venv/bin/activate
   ```

   Les variables définies avec `export` ne durent que le temps de la session SSH : il faut les redéfinir à chaque connexion.
1. Définissez l'environnement (identifiants fictifs de recette, messagerie de test) :

   ```bash
   export MCO_UTILISATEUR=pilote MCO_MOT_DE_PASSE='Recette#2026' MCO_SMTP_HOTE=127.0.0.1 MCO_SMTP_PORT=1025 MCO_ALERTE_DEST=exploitation@lab.local
   ```

   L'e-mail et `alertes.txt` viennent du listener du Lab 9 : la ligne `--listener listeners/alerte.py` doit être **décommentée**
   dans `args/recette.args`. Le listener n'envoie l'e-mail que si `MCO_SMTP_HOTE` **et** `MCO_ALERTE_DEST` sont définis ;
   sans `MCO_ALERTE_DEST`, aucun e-mail n'est envoyé.
2. Lancez toutes les suites (navigateur invisible, `HEADLESS = True` dans `variables/recette.py`) :

   ```bash
   robot --argumentfile args/recette.args tasks/
   ```
3. Résultats attendus, une fois vos suites des labs 4 à 9 écrites :
   - `factures_ko.csv` rejeté avec « lignes invalides : [2, 3] » ;
   - contrôles Facturation et Paiement en PASS, Passerelle SMS en FAIL ;
   - WARN « Traitement en échec : RELEVE_COMPTEURS » ;
   - trois lignes `ERROR` relevées en WARN dans la tâche SSH ;
   - `alertes.txt` contient `[ALERTE] 02 Api / Passerelle SMS : sms est DOWN` ;
   - un e-mail « [ROBOT MCO] Échec : Passerelle SMS » dans la messagerie de test ;
   - le mot de passe n'apparaît pas dans `resultats/log.html`.
4. Le code de sortie vaut `1` : `echo $?` affiche `1`. C'est **normal**, il égale le nombre de tâches en échec (ici, la Passerelle SMS).

## 5. Voir les résultats depuis votre ordinateur

Les services n'écoutent que sur `127.0.0.1` du serveur. On les atteint par un **tunnel SSH**.

1. Sur le serveur, servez le dossier des résultats (laissez ce terminal ouvert, ou ajoutez `&` à la fin) :

   ```bash
   python3 -m http.server 8000 --bind 127.0.0.1 --directory resultats
   ```
2. Sur **votre ordinateur**, dans un autre terminal (Windows PowerShell convient : OpenSSH y est intégré) :

   ```bash
   ssh -L 8025:127.0.0.1:8025 -L 8000:127.0.0.1:8000 utilisateur@IP_DU_VPS
   ```
3. Toujours sur votre ordinateur, ouvrez dans le navigateur :
   - http://127.0.0.1:8000/log.html : le journal du robot ;
   - http://127.0.0.1:8025 : la messagerie de test (l'e-mail d'alerte).

N'ouvrez jamais ces ports au public (pare-feu, `0.0.0.0`) : le tunnel suffit.

## 6. Route B : l'image Docker officielle

**Pourquoi.** Il n'existe pas d'image Docker officielle de Robot Framework lui-même. L'image officielle est celle de la bibliothèque Browser,
`marketsquare/robotframework-browser:21.1.0` : elle contient Playwright, les navigateurs et les bibliothèques système.
Notre `docker/Dockerfile` y ajoute les versions du cours (`requirements.txt`). Aucun `sudo`, aucune bibliothèque système à installer,
et cela fonctionne aussi sur Ubuntu 22.04.

1. Après la section 1 (Docker installé) et le clonage du dépôt, construisez l'image **depuis la racine du dépôt** :

   ```bash
   docker build -t rfmco-labs:1 -f docker/Dockerfile .
   ```

   Résultat attendu : la construction se termine sans erreur ; `docker image ls rfmco-labs` affiche l'étiquette `1`.
2. Démarrez les simulateurs et le portail comme à la section 3. La route B n'a pas besoin de `.venv` pour le navigateur,
   mais le portail (`python3 sim/portail.py`) se lance avec le `python3` du serveur.
3. Définissez l'environnement comme à la section 4, puis lancez, **depuis la racine du dépôt** :

   ```bash
   docker run --rm --network host --ipc=host --user "$(id -u):$(id -g)" \
     -e MCO_UTILISATEUR -e MCO_MOT_DE_PASSE -e MCO_SMTP_HOTE -e MCO_SMTP_PORT -e MCO_ALERTE_DEST \
     -v "$PWD:/labs" rfmco-labs:1 robot --argumentfile args/recette.args tasks/
   ```

   - `-e NOM` (sans valeur) copie la variable exportée sur le serveur : le mot de passe n'est pas écrit dans la commande.
   - `--network host` permet au conteneur d'atteindre le portail et les simulateurs sur `127.0.0.1`.
   - `--user` fait appartenir les fichiers de résultats à votre compte.
4. Résultats attendus : les mêmes qu'à la section 4 (code de sortie `1` compris). Consultez-les comme à la section 5.

N'utilisez pas l'image brute avec `--user` : elle donne `Permission denied: /home/pwuser/.venv/bin/robot`. Notre Dockerfile corrige cela.

## 7. Arrêter

Depuis la racine du dépôt (comme le `docker run` de la section 6) :

```bash
docker compose down
pkill -f "http.server 8000"
pkill -f "sim/portail.py"
```

## 8. Dépannage

| Symptôme | Cause | Remède |
|---|---|---|
| `error while loading shared libraries: libatk-1.0.so.0` | Chromium installé sans ses bibliothèques système | `rfbrowser install --with-deps chromium` |
| `rfbrowser: command not found` | Environnement virtuel non activé | `source .venv/bin/activate` depuis le dossier du dépôt |
| `Permission denied: /home/pwuser/.venv/bin/robot` | Image brute lancée avec `--user` | Construire et utiliser `rfmco-labs:1` (section 6) |
| Le portail ne démarre pas, port 8080 occupé | Un autre programme écoute déjà sur 8080 | `ss -tlnp \| grep 8080` ; lancer sur un autre port : `python3 sim/portail.py 8765`, puis ajouter `--variable URL_PORTAIL:http://127.0.0.1:8765` à la commande `robot` |
| `port is already allocated` (2222) au démarrage | Une autre pile Docker utilise déjà le port 2222 | `docker compose ls` ; arrêter l'autre pile avec `docker compose down` dans son dossier |
| Aucun e-mail dans la messagerie de test | Listener du Lab 9 non activé, ou `MCO_SMTP_HOTE` / `MCO_ALERTE_DEST` non définis | Décommenter `--listener listeners/alerte.py` dans `args/recette.args`, exporter `MCO_SMTP_HOTE=127.0.0.1` et `MCO_ALERTE_DEST=exploitation@lab.local`, puis relancer |
| `permission denied ... docker.sock` | Le groupe `docker` n'est pas encore pris en compte | Se déconnecter puis se reconnecter en SSH (ou `newgrp docker`) |

## 9. Sécurité

- Tout écoute sur `127.0.0.1` uniquement : n'ouvrez aucun de ces ports sur Internet. Utilisez le tunnel SSH.
- Les identifiants `pilote / Recette#2026` sont fictifs. Ne mettez **aucun identifiant réel de GS2E** sur un serveur personnel.
- Le dossier `sim/cles/` contient la clé privée du robot de lab : il n'est jamais versionné ni publié.
- N'activez jamais les journaux de débogage de Playwright avec de vrais identifiants : ils peuvent contenir les valeurs saisies en clair.
