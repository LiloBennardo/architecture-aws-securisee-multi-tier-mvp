FROM python:3.11-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=off \
    PIP_DISABLE_PIP_VERSION_CHECK=on

WORKDIR /app

COPY requirements.txt requirements.txt
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

ENV FLASK_APP=app.py

# Étapes migrations DB (issues du rapport) – requièrent l’accès à la DB définie dans .env
# Vous pouvez commenter ces lignes si la DB n’est pas encore accessible au build.
RUN flask db init || true
RUN flask db migrate || true
RUN flask db upgrade || true

EXPOSE 5000
CMD ["python", "app.py"]


