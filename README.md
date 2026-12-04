# Passoire

Appli Flask **volontairement vulnérable**, faite pour tester Trivy. Ne jamais déployer.

## Ce qui est piégé

| Scanner Trivy | Où | Quoi |
|---|---|---|
| `vuln` | `requirements.txt` | Flask 0.12.2, Jinja2 2.10, PyYAML 5.3, requests 2.19.1, urllib3 1.24.1, Pillow 8.0.0, cryptography 2.3, paramiko 2.4.1… |
| `vuln` (image) | `Dockerfile` | `python:3.6-slim-buster` (Debian 10 + Python 3.6, tous deux EOL) |
| `secret` | `id_rsa` (+ mots de passe en dur dans `config.py`, `.env`, `docker-compose.yml`, `Dockerfile`, `k8s/`, `terraform/`) | Clé privée RSA (fausse). Les tokens de fournisseurs (AWS, GitHub, Stripe, Slack) ont été retirés car la push protection de GitHub les bloque |
| `misconfig` | `Dockerfile` | root, pas de HEALTHCHECK, `ADD`, `apt-get update` seul, port 22 exposé |
| `misconfig` | `k8s/deployment.yaml` | privileged, root, hostNetwork/PID/IPC, socket Docker monté, capabilities, pas de limits, `latest`, cluster-admin |
| `misconfig` | `terraform/main.tf` | S3 public non chiffré, SG 0.0.0.0/0 sur 22/5432, RDS public non chiffré, EC2 IMDSv1 |

Bonus (non détecté par Trivy, c'est du SAST) : SSTI, injection SQL, SSRF, `yaml.load`, `debug=True` dans `app.py`.

## Commandes

```bash
# Scan du dépôt : dépendances + secrets + misconfigs
trivy fs --scanners vuln,secret,misconfig .

# Uniquement les misconfigs (IaC)
trivy config .

# Scan de l'image Docker
docker build -t passoire:latest .
trivy image passoire:latest

# Rapport HTML (avec le template html.tpl)
trivy fs --scanners vuln,secret,misconfig --format template --template "@../Trivy/html.tpl" -o rapport.html .
```
