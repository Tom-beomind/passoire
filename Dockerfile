# VULN: image de base obsolète (Debian Buster EOL, Python 3.6 EOL)
FROM python:3.6-slim-buster

# VULN: secret dans une variable d'environnement de l'image
ENV DB_PASSWORD=P@ssw0rd!

# VULN: apt-get update seul, sans --no-install-recommends, sans nettoyage, + sudo/ssh
RUN apt-get update
RUN apt-get install -y curl sudo openssh-server

WORKDIR /app
# VULN: ADD au lieu de COPY, copie tout (dont .env et id_rsa)
ADD . /app

RUN pip install -r requirements.txt

# VULN: port SSH exposé
EXPOSE 22 5000

# VULN: pas d'instruction USER (tourne en root), pas de HEALTHCHECK
CMD ["python", "app.py"]
