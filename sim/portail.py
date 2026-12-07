"""Portail MCO simulé (bibliothèque standard Python) : connexion, tableau de bord, API de santé.

Lancement : python sim/portail.py 8080
Identifiants de recette : pilote / Recette#2026 (fictifs, pour le lab uniquement).
"""

import json
import os
import sys
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import parse_qs

LOGIN = """<html><head><title>Portail MCO</title></head><body>
<form method="post" action="/login">
<input id="utilisateur" name="u"><input id="motdepasse" name="p" type="password">
<button id="connexion" type="submit">Se connecter</button></form></body></html>"""

DASH = """<html><head><title>Tableau de bord</title></head><body>
<h1 id="titre">Tableau de bord MCO</h1>
<table id="jobs">
<tr><td class="job">FACTURATION_J</td><td class="etat">OK</td></tr>
<tr><td class="job">RELEVE_COMPTEURS</td><td class="etat">ECHEC</td></tr>
</table></body></html>"""

SERVICES_EN_PANNE = {"sms"}
PANNES = {p.strip() for p in os.environ.get("PORTAIL_PANNES", "").split(",") if p.strip()}
if "selecteur" in PANNES:
    LOGIN = LOGIN.replace('id="utilisateur"', 'id="login"')
CHAMP_ETAT = "etat" if "champ_api" in PANNES else "status"


class Portail(BaseHTTPRequestHandler):
    def _send(self, code, body, ctype="text/html; charset=utf-8"):
        self.send_response(code)
        self.send_header("Content-Type", ctype)
        self.end_headers()
        self.wfile.write(body.encode("utf-8"))

    def do_GET(self):
        if self.path == "/":
            self._send(200, LOGIN)
        elif self.path.startswith("/api/health/"):
            service = self.path.rsplit("/", 1)[-1]
            etat = "DOWN" if service in SERVICES_EN_PANNE else "UP"
            self._send(200, json.dumps({"service": service, CHAMP_ETAT: etat}), "application/json")
        else:
            self._send(404, "introuvable")

    def do_POST(self):
        longueur = int(self.headers.get("Content-Length", 0))
        donnees = parse_qs(self.rfile.read(longueur).decode("utf-8"))
        ok = donnees.get("u") == ["pilote"] and donnees.get("p") == ["Recette#2026"]
        if ok:
            self._send(200, DASH)
        else:
            self._send(401, "<h1 id='erreur'>Identifiants invalides</h1>")

    def log_message(self, *args):
        pass


if __name__ == "__main__":
    port = int(sys.argv[1]) if len(sys.argv) > 1 else 8080
    ThreadingHTTPServer(("127.0.0.1", port), Portail).serve_forever()
