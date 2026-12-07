# Image des labs Robot Framework MCO (route B : Docker, sans rien installer sur le serveur).
# Construction, depuis la racine du dépôt :
#   docker build -t rfmco-labs:1 -f docker/Dockerfile .

# Image officielle de la bibliothèque Browser : Playwright, les navigateurs et les bibliothèques système sont déjà dedans.
# La version et l'empreinte (sha256) sont épinglées : la même image partout, toujours.
FROM marketsquare/robotframework-browser:21.1.0@sha256:b3035c35d20287763ab0a6ef0b27d3582aee3b2293cf4128263ef8e3aa0d0191

# Les versions du cours (Robot Framework 7.5.1, RequestsLibrary, SSHLibrary, Robocop...) viennent de requirements.txt.
COPY requirements.txt /tmp/requirements.txt
RUN pip install --no-cache-dir -r /tmp/requirements.txt

# Rendre l'environnement Python de l'image lisible par n'importe quel utilisateur :
# le conteneur est lancé avec votre propre identifiant (--user), pour que les fichiers de résultats vous appartiennent.
USER root
RUN chmod -R a+rX /home/pwuser
USER pwuser

# Dossier personnel inscriptible quel que soit l'identifiant utilisé au lancement.
ENV HOME=/tmp

# Les labs sont montés ici au lancement (-v "$PWD:/labs").
WORKDIR /labs
