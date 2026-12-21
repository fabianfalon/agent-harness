FROM python:3.12-slim

WORKDIR /app

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

COPY requirements.txt .
# BuildKit cache mount: pip cache persists across builds but is NOT included in the image
RUN --mount=type=cache,mode=0755,target=/root/.cache/pip \
    pip install -r requirements.txt

# Non-root user (OWASP A05)
RUN addgroup --system app && adduser --system --ingroup app app

COPY --chown=app:app . .
RUN chmod +x entrypoint.sh

# Bake static files into the image — required for production
# Dummy env vars are enough: collectstatic does not touch the database
RUN SECRET_KEY=dummy DATABASE_URL=sqlite://:memory: \
    python manage.py collectstatic --no-input --verbosity 1

# Pre-compile all .py to .pyc for faster container startup
RUN python -m compileall -q .

USER app

EXPOSE 8000
ENTRYPOINT ["./entrypoint.sh"]
