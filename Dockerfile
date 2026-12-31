# The app with everything it needs, including LibreOffice for Word files. Works on any host that runs containers.
ARG BASE=python:3.13-slim-trixie
FROM ${BASE}
RUN apt-get update \
 && (apt-get install -y --no-install-recommends libreoffice-writer-nogui libreoffice-calc-nogui libreoffice-impress-nogui \
     || apt-get install -y --no-install-recommends libreoffice-writer libreoffice-calc libreoffice-impress) \
 && apt-get install -y --no-install-recommends fonts-liberation fonts-dejavu-core fonts-crosextra-carlito fonts-crosextra-caladea fonts-noto-core \
 && rm -rf /var/lib/apt/lists/*
WORKDIR /srv
COPY app.zip /tmp/app.zip
RUN python -m zipfile -e /tmp/app.zip . && pip install --no-cache-dir -r app/requirements.lock.txt
ENV PYTHONUNBUFFERED=1 PYTHONDONTWRITEBYTECODE=1 LANG=C.UTF-8 DATA_DIR=/data PORT=8000 CONVERT_AT_ONCE=1 MALLOC_ARENA_MAX=2
CMD ["python", "app/server.py"]
