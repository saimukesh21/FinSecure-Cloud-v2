# Stage 1: Build dependency wheels
FROM python:3.14-slim AS builder

ENV PIP_DISABLE_PIP_VERSION_CHECK=1 \
    PYTHONDONTWRITEBYTECODE=1

WORKDIR /build

COPY requirements-runtime.txt .

RUN python -m pip wheel \
    --no-cache-dir \
    --wheel-dir /wheels \
    -r requirements-runtime.txt


# Stage 2: Minimal non-root runtime
FROM python:3.14-slim AS runtime

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1

WORKDIR /app

# Apply available Debian security updates
RUN apt-get update \
    && apt-get upgrade -y \
    && (apt-get purge -y python3-setuptools || true) \
    && apt-get autoremove -y \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Create an unprivileged application account
RUN groupadd --system --gid 10001 appgroup \
    && useradd --system --uid 10001 --gid appgroup \
       --home-dir /nonexistent \
       --shell /usr/sbin/nologin appuser

COPY --from=builder /wheels /wheels
COPY requirements-runtime.txt .

RUN python -m pip install \
    --no-cache-dir \
    --no-index \
    --find-links=/wheels \
    -r requirements-runtime.txt \
    && python -m pip uninstall -y setuptools \
    && find /usr/local /usr/lib /opt -iname '*setuptools*' -exec rm -rf {} + \
    && find /usr/local/lib/python3.14/ensurepip -type f -name 'setuptools-*.whl' -delete \
    && rm -rf /usr/local/lib/python3.14/site-packages/_distutils_hack /wheels \
    && ! python -c "import importlib.metadata as m; m.distribution('setuptools')" \
    && test -z "$(find /usr/local/lib/python3.14/ensurepip -type f -name 'setuptools-*.whl' -print -quit)"

COPY --chown=10001:10001 app/ ./app/

USER 10001:10001

EXPOSE 8000

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD python -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8000/health', timeout=3).read()" || exit 1

CMD ["opentelemetry-instrument", "uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
