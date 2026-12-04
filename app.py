import sqlite3
import yaml
import requests
from flask import Flask, request, render_template_string

from config import DB_PASSWORD  # noqa: F401  (mot de passe en dur, volontaire)

app = Flask(__name__)
app.config["SECRET_KEY"] = "super-secret-key-123"  # VULN: clé de session en dur


def get_db():
    conn = sqlite3.connect("passoire.db")
    conn.execute("CREATE TABLE IF NOT EXISTS users (id INTEGER PRIMARY KEY, name TEXT)")
    return conn


@app.route("/")
def index():
    return render_template_string(open("templates/index.html").read())


@app.route("/hello")
def hello():
    # VULN: SSTI (le paramètre est injecté dans le template)
    name = request.args.get("name", "inconnu")
    return render_template_string("<h1>Bonjour " + name + " !</h1>")


@app.route("/user")
def user():
    # VULN: injection SQL
    uid = request.args.get("id", "1")
    rows = get_db().execute("SELECT * FROM users WHERE id = " + uid).fetchall()
    return {"rows": rows}


@app.route("/import", methods=["POST"])
def import_yaml():
    # VULN: yaml.load non sûr (PyYAML 5.3 -> CVE-2020-14343)
    data = yaml.load(request.data, Loader=yaml.FullLoader)
    return {"imported": str(data)}


@app.route("/fetch")
def fetch():
    # VULN: SSRF
    return requests.get(request.args.get("url", "http://example.com")).text


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=True)  # VULN: debug actif + exposé
