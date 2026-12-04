import os

# VULN: mot de passe et clé en dur dans le code
DB_PASSWORD = "P@ssw0rd!"
JWT_SECRET = "jwt-secret-pas-du-tout-secret"

AWS_ACCESS_KEY_ID = os.environ.get("AWS_ACCESS_KEY_ID", "")
AWS_SECRET_ACCESS_KEY = os.environ.get("AWS_SECRET_ACCESS_KEY", "")
