# Guide des labs

Chaque lab suit la même structure : **objectif → étapes → preuve de maîtrise**.
Un lab est validé quand vous expliquez ce que vous avez écrit et refaites une variante sans aide.
Le fil rouge des trois jours : la **routine de vérification du matin** d'un pilote d'exploitation.

Règle de conduite pour tous les labs : on n'automatise que des applications autorisées, avec un compte prévu pour le robot.
On ne contourne jamais un CAPTCHA, une double authentification ou un contrôle interne.

---

## Jour 1 — Comprendre, choisir, installer, écrire

### Lab 0 — Carte d'identité de votre instance Robot Framework

**Objectif :** savoir exactement ce qui tourne dans votre entreprise avant de toucher quoi que ce soit.

1. Sur la machine d'exécution (avec l'administrateur si besoin), relevez : `robot --version`, `python --version`, `pip freeze`.
2. Trouvez où sont les scripts : fichiers `.robot`, `.resource`, bibliothèques Python, fichiers de variables.
3. Trouvez comment ils sont lancés : à la main, Planificateur de tâches, cron, Jenkins, GitLab… Relevez la commande exacte.
4. Trouvez où partent les résultats (`output.xml`, `log.html`, `report.html`) et combien de temps ils sont gardés.
5. Trouvez d'où viennent les identifiants : en clair dans un fichier, variable d'environnement, coffre-fort ?
6. Remplissez `modeles/fiche_identite_instance.md`.

**Preuve de maîtrise :** racontez en 5 minutes la chaîne complète « script → lancement → résultats → alerte », et nommez au moins un risque.

### Lab 1 — Prioriser et choisir le fil rouge

1. Listez 8 à 10 de vos tâches répétitives dans `modeles/matrice_priorisation.csv` (guide : `modeles/matrice_priorisation_guide.md`).
2. Notez chacune de 1 à 5 : fréquence, durée, risque d'erreur, stabilité.
3. Vérifiez l'accès : compte de service possible, application autorisée, rien à contourner.
4. Calculez `fréquence × durée × risque d'erreur × stabilité` ; écartez tout accès non autorisé.
5. Choisissez votre cas fil rouge.

**Preuve de maîtrise :** justifiez votre choix, et expliquez pourquoi une tâche bien notée a quand même été écartée.

### Lab 2 — Installer votre environnement de zéro

1. Suivez la section « Installation » du [README](README.md) : environnement virtuel, `pip install -r requirements.txt`, `rfbrowser init chromium` (ou, sans Node.js, `pip install "robotframework-browser[bb]==21.1.0"` puis `rfbrowser install chromium`).
2. Ouvrez le dossier dans VS Code avec RobotCode. Le fichier `robot.toml` à la racine lui indique le fichier de variables (`variables/recette.py`)
   et le dossier de résultats (`resultats`) : l'éditeur et `robotcode analyze code tasks/` (commande installée au Lab 11 ; facultatif ici) résolvent ainsi vos variables sans configuration.
3. Créez `tasks/00_bonjour.robot` avec une section `*** Tasks ***`, une tâche, un `Log` et un `Log To Console`.
4. Lancez `robot --rpa --outputdir resultats tasks/00_bonjour.robot`. Ouvrez `log.html`, `report.html`, regardez `output.xml`.
5. Cassez volontairement : un seul espace au lieu de deux entre un mot-clé et son argument, un nom de bibliothèque mal écrit,
   un mot-clé qui n'existe pas. Lisez chaque message d'erreur, corrigez.

**Preuve de maîtrise :** dans un nouveau dossier, recréez l'environnement seul en moins de 15 minutes.

### Lab 3 — Les fondamentaux du langage

Pour chaque notion, un petit exercice : sections ; variables `${scalaire}`, `@{liste}`, `&{dictionnaire}` ; `VAR` ;
variables d'environnement `%{NOM}` ; mots-clés avec `[Arguments]`, `[Documentation]`, `RETURN` ; `IF / ELSE`, `FOR`,
`TRY / EXCEPT`, `GROUP` ; fichiers de ressources `.resource`.

**Exercice :** à partir d'une liste de seuils (disque C : 85 %, disque D : 90 %) et d'occupations relevées,
écrivez un mot-clé qui signale en `WARN` tout dépassement.

**Preuve de maîtrise :** expliquez ligne par ligne un script inconnu de 20 lignes donné par le formateur.

### Atelier — Cadrer avant d'écrire

1. Remplissez `modeles/fiche_cadrage.md` pour votre fil rouge.
2. Écrivez les noms des tâches et des mots-clés **avant** leur contenu.

---

## Jour 2 — Automatiser les vraies tâches d'exploitation

Démarrez le portail : `python sim/portail.py 8080` (dans l'environnement virtuel activé ; hors de l'environnement, `python3`). Toutes les variables utiles sont dans `variables/recette.py`.
Lancement d'une suite : `robot --argumentfile args/recette.args tasks/<fichier>.robot`
(la ligne `--listener` de `args/recette.args` est en commentaire : vous l'activerez au Lab 9).

### Lab 4 — Contrôler les fichiers d'extraction

**Situation :** chaque matin, des extractions arrivent dans `data/entree/`. Il faut vérifier qu'elles sont là et complètes,
puis les archiver (`data/archive/`) ou les rejeter (`data/rejets/`).

1. Copiez `data/modeles/*.csv` dans `data/entree/`.
2. Listez les fichiers `*.csv` du dossier d'entrée (bibliothèque `OperatingSystem`) ; échouez clairement si rien n'est arrivé.
3. Robot Framework ne lit pas le CSV : écrivez `libraries/CsvTools.py` avec deux mots-clés :
   `Read Csv Rows    ${chemin}` (retourne une liste de dictionnaires, séparateur `;`) et
   `Find Invalid Rows    ${lignes}    ${champs_obligatoires}` (retourne les numéros de ligne invalides :
   champ obligatoire vide ou montant non numérique).
4. Écrivez le mot-clé partagé `Contrôler Le Fichier D'extraction` dans `resources/commun.resource`.
5. Avec `TRY / EXCEPT`, un fichier invalide est rejeté et signalé en `WARN` **sans arrêter** le contrôle des autres.

**Résultat attendu :** `factures_ok.csv` archivé ; `factures_ko.csv` rejeté avec les lignes 2 et 3.
**Preuve de maîtrise :** ajoutez seul la règle « la date ne doit pas être dans le futur ».

### Lab 5 — Vérifier les services par leurs API

**Situation :** avant l'ouverture, vérifier que facturation, paiement et passerelle SMS répondent.
L'API du portail : `GET ${URL_PORTAIL}/api/health/<service>` renvoie `{"service": ..., "status": "UP" ou "DOWN"}`.

1. `RequestsLibrary` : `GET` avec `expected_status=200` et `timeout=5`.
2. Lisez le champ `status` de la réponse JSON et comparez-le à `UP`.
3. Rendez la suite pilotée par les données avec `Task Template` : un service = une ligne.

**Résultat attendu :** facturation et paiement passent, la passerelle SMS échoue (panne simulée).
**Preuve de maîtrise :** ajoutez un quatrième service et un contrôle du temps de réponse.

### Configurer Playwright (bibliothèque Browser)

À lire avant le Lab 6. La bibliothèque Browser pilote le navigateur par Playwright ; voici comment l'installer et la régler.

**Deux routes d'installation (ne jamais les mélanger)**

| Route | Commandes | Quand |
|---|---|---|
| Node.js | Node.js 22, 24 ou 26, puis `rfbrowser init chromium` | Poste avec Node.js |
| Sans Node.js (« batteries ») | `pip install "robotframework-browser[bb]==21.1.0"` puis `rfbrowser install chromium` | Poste ou serveur sans Node.js |

Sur un serveur nu, Chromium échoue avec `error while loading shared libraries: libatk-1.0.so.0` : utilisez
`rfbrowser install --with-deps chromium` (navigateur et bibliothèques système ; demande le mot de passe `sudo`).
Détails et route Docker : [SERVEUR_LINUX.md](SERVEUR_LINUX.md).

**Les réglages, tous dans `variables/recette.py`** : `NAVIGATEUR`, `HEADLESS`, `DELAI_NAVIGATEUR`, `TRACE_PLAYWRIGHT`.
Ils s'utilisent ainsi dans votre suite :

```robotframework
New Browser    ${NAVIGATEUR}    headless=${HEADLESS}
New Context    locale=fr-FR    timezoneId=Africa/Abidjan
...    viewport={'width': 1280, 'height': 720}    tracing=${TRACE_PLAYWRIGHT}
Set Browser Timeout    ${DELAI_NAVIGATEUR}
```

- **Mode invisible** : un serveur est toujours en `headless=True`. Le mode visible (`--variable HEADLESS:False`) n'existe que sur un poste avec écran.
- **Capture sur échec** : Browser prend une capture d'écran quand un mot-clé échoue. Pour la personnaliser :
  `Register Keyword To Run On Failure    Take Screenshot    echec-{index}    fullPage=True`.
- **Trace** : avec `--variable TRACE_PLAYWRIGHT:True` (ou la variable d'environnement `ROBOT_FRAMEWORK_BROWSER_TRACING=True`),
  une archive est écrite dans `resultats/browser/traces/trace_<id>.zip`. Ouvrez-la avec
  `rfbrowser show-trace resultats/browser/traces/trace_<id>.zip` (il faut un écran : sur un serveur, copiez l'archive sur votre ordinateur,
  ou ouvrez https://trace.playwright.dev).
- **Journal côté Node** : `resultats/playwright-log.txt`.
- **Secrets** : les journaux de débogage de Playwright peuvent contenir les valeurs saisies **en clair**.
  N'activez jamais le débogage avec de vrais identifiants.

### Lab 6 — Piloter le portail web

**Situation :** se connecter au portail et relever les traitements de nuit en échec.

1. Bibliothèque `Browser` : `New Browser`, `New Page`, `Fill Text`, `Click`, `Get Text`.
2. Trouvez les sélecteurs avec les outils de développement du navigateur (touche F12) : préférez `id=`.
3. Identifiants lus dans l'environnement : `export MCO_UTILISATEUR=pilote` et `export MCO_MOT_DE_PASSE='Recette#2026'`
   (PowerShell : `$env:MCO_UTILISATEUR="pilote"`). Mot de passe en variable secrète `${mot_de_passe: Secret}`, saisi avec `Fill Secret`.
4. Relevez chaque traitement à l'état `ECHEC` du tableau de bord en `WARN`, avec une capture d'écran dans le journal.
5. Utilisez la variable `${HEADLESS}` de `variables/recette.py` : lancez en mode visible (`--variable HEADLESS:False`, sur un poste avec écran) puis invisible
   (valeur par défaut, seule possible sur un serveur). Voir la section « Configurer Playwright » ci-dessus.

**Résultat attendu :** `RELEVE_COMPTEURS` signalé en échec ; le mot de passe n'apparaît nulle part dans `log.html`
(vérifiez-le par une recherche).
**Preuve de maîtrise :** le formateur change le portail ; retrouvez et corrigez le sélecteur.

### Lab 7 — Inspecter un serveur par SSH

1. `bash scripts/preparer_labs.sh` démarre le serveur simulé (port 2222, utilisateur `robot`, clé `sim/cles/robot_lab`).
2. `SSHLibrary` : `Open Connection`, `Login With Public Key` (aucun mot de passe), `Execute Command`.
3. Contrôlez l'occupation de la partition racine (`df`) contre le seuil de 85 %.
4. Signalez en `WARN` chaque ligne `ERROR` des 500 dernières lignes de `/data/app/app.log`.
5. `Close All Connections` en fin de suite.

**Résultat attendu :** occupation affichée sous le seuil, trois erreurs d'envoi SMS relevées.

### Assemblage — La routine du matin

Lancez toutes vos suites en une seule exécution : `robot --argumentfile args/recette.args tasks/`.
Chronométrez le temps passé à écrire votre Lab 5 : il servira de référence au Lab 11.

---

## Jour 3 — Industrialiser, superviser, maintenir, puis accélérer

### Lab 8 — Configurations, environnements, secrets

1. Créez `variables/production.py` (mêmes noms que `recette.py`, valeurs de production fictives, **aucun secret**).
2. Créez `args/production.args` sur le modèle de `args/recette.args`.
3. Vérifiez que `--variable` en ligne de commande l'emporte sur le fichier de variables.
4. Ajoutez des `[Tags]` et testez `--include` et `--exclude`.
5. Vérifiez le code de sortie de `robot` (`echo $?`) : c'est le nombre de tâches en échec.

**Preuve de maîtrise :** la routine se lance sur l'environnement « production » sans modifier une ligne de code.

### Lab 9 — Planifier, alerter, suivre dans le temps

1. Écrivez `listeners/alerte.py` (listener version 3, fonction `end_test`) : pour chaque tâche en échec, une ligne dans
   `alertes.txt` et, si `MCO_SMTP_HOTE` **et** `MCO_ALERTE_DEST` sont définis, un e-mail (bibliothèque Python `smtplib`).
   Activez-le en retirant le `#` devant `--listener` dans `args/recette.args`.
2. Testez avec la messagerie de lab : `MCO_SMTP_HOTE=127.0.0.1`, `MCO_SMTP_PORT=1025`, `MCO_ALERTE_DEST=exploitation@lab.local`,
   puis ouvrez http://127.0.0.1:8025.
3. Lancez la routine avec `bash scripts/lancer_routine.sh recette` : dossier horodaté, historique,
   tableau de bord `historique/tableau_de_bord.html`.
4. Planifiez-la en suivant `scripts/planification.md`.
5. Remplissez `modeles/checklist_supervision.md` et une ligne de `modeles/journal_execution.csv`.

**Preuve de maîtrise :** la routine se lance seule à l'heure prévue et l'alerte arrive au bon destinataire.

### Lab 10 — Maintenir et faire évoluer

1. `robot --dryrun --argumentfile args/recette.args tasks/`, `robocop check tasks resources`, `robocop format tasks resources`.
2. Versionnez votre travail avec Git : un commit par changement, avec un message clair.
3. Le formateur modifie le portail : lisez le journal et la capture, corrigez **un seul** mot-clé partagé, relancez.
4. Rédigez `modeles/dossier_exploitation.md` pour votre robot.

**Preuve de maîtrise :** `robocop` sans erreur et un dossier d'exploitation par robot.

### Exercice final

Une heure, seul, sans IA : la routine a échoué « cette nuit ». Trouvez les causes dans les journaux, réparez, relancez, expliquez.

### Lab 11 — L'IA comme accélérateur

Référence : https://robotframework.org/ai/ (page officielle de la communauté Robot Framework, consultée le 7 décembre 2026).
Elle recommande comme base **RobotCode en ligne de commande + des « skills »** ; un serveur MCP est un complément facultatif.

> **Garde-fous.** Les extensions (plugins), les skills et les serveurs MCP permettent à l'agent d'exécuter des commandes sur votre machine :
> examinez ce que vous installez comme n'importe quelle dépendance (c'est l'avertissement de robotframework.org/ai).
> En plus : rien de sensible de GS2E dans une IA externe ; mêmes contrôles qu'avant (`--dryrun`, `robocop`, exécution en recette, relecture Git) ;
> c'est vous qui validez et qui mettez en production ; le fichier de règles ci-dessous s'applique toujours.

**Alternative interne de GS2E :** si l'IA externe n'est pas autorisée, utilisez l'IA interne de GS2E (API compatible OpenAI) avec un agent open source
configuré sur cette adresse ; le fichier de règles (étape 1) et les contrôles (étape 4) restent identiques.

1. **Le fichier de règles.** Adaptez `modeles/AGENTS.md` aux conventions de votre équipe, puis copiez **les deux** fichiers à la racine du dépôt :
   `cp modeles/AGENTS.md AGENTS.md && cp modeles/CLAUDE.md CLAUDE.md`. Claude Code lit `CLAUDE.md` au démarrage, qui importe `AGENTS.md` (`@AGENTS.md`) ;
   Codex et les agents compatibles lisent `AGENTS.md`.
2. **RobotCode en ligne de commande, plugins et skills.** Dans l'environnement virtuel :

   ```bash
   pip install "robotcode[all]==2.8.0"
   robotcode --version
   ```

   Résultat attendu : `robotcode, version 2.8.0`. Puis, avec Claude Code installé :

   ```bash
   claude plugin marketplace add robotcodedev/robotframework-agent-plugins
   claude plugin install robotcode@robotframework-agent-plugins
   claude plugin marketplace add MarketSquare/robotframework-plugins
   claude plugin install rf-core@robotframework-plugins
   claude plugin install rf-web@robotframework-plugins
   claude plugin install rf-api@robotframework-plugins
   claude plugin list
   ```

   `claude plugin list` affiche les plugins installés et activés ; tous sont sous licence Apache-2.0. D'autres existent (`rf-mobile`, `rf-desktop`), inutiles ici.
3. **Le serveur MCP rf-mcp (facultatif).** Il permet à l'agent d'**exécuter les mots-clés en direct** (navigateur, API) avant d'écrire la suite.
   Il nécessite `uv` (https://docs.astral.sh/uv/). Version stable : 0.36.0. Enregistrez-le pour ce projet :

   ```bash
   claude mcp add --scope project rf-mcp -- uvx "rf-mcp[all]==0.36.0"
   ```

   Cela écrit `.mcp.json` à la racine (modèle : `modeles/mcp.json.exemple`) :

   ```json
   {
     "mcpServers": {
       "rf-mcp": {
         "type": "stdio",
         "command": "uvx",
         "args": ["rf-mcp[all]==0.36.0"],
         "env": {}
       }
     }
   }
   ```

   `claude mcp list` affiche alors `rf-mcp` en « Pending approval » : c'est une **sécurité**, un serveur de projet doit être approuvé explicitement.
   Lancez `claude` dans le dossier et approuvez-le. Le serveur se présente comme « Robot Framework MCP Server » et expose 19 outils
   (dont `find_keywords`, `get_keyword_info`, `execute_step`, `build_test_suite`, `run_test_suite`, `get_locator_guidance`, `analyze_scenario`).
   Premiers essais, en recette uniquement :
   - demandez à l'agent de trouver le mot-clé Browser qui remplit un champ de texte ;
   - demandez-lui la documentation de `New Context` ;
   - demandez-lui d'exécuter **une seule** étape sur le portail simulé (`http://127.0.0.1:8080`).
4. **Mesurer.** Refaites avec l'assistant la partie API chronométrée au jour 2 (Lab 5), en respectant les garde-fous.
   Comparez à votre temps de référence : **temps**, **corrections nécessaires**, **résultat des contrôles**
   (`robot --dryrun`, `robocop check`, exécution en recette).
