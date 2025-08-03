FROM python:3.12-slim-bookworm AS base

COPY --from=ghcr.io/astral-sh/uv:latest /uv /uvx /bin/

WORKDIR /app

ENV PATH="/app/.venv/bin:$PATH"
ENV PYTHONPATH="/app/src:$PYTHONPATH"

ADD pyproject.toml uv.lock ./

RUN uv sync --no-dev

ADD src ./src/

FROM base AS debug

FROM base AS base-dev

RUN uv sync

FROM base AS fastapi-dev

CMD [ "fastapi", "dev","--host", "0.0.0.0", "src/fastapi_app.py"]

FROM base AS fastapi-prod

CMD [ "fastapi", "run", "--host", "0.0.0.0", "src/fastapi_app.py" ]

FROM base AS celery-dev

CMD [ "watchmedo", "auto-restart", "-d", "/app/src", "--", "celery", "-A", "src.celery_app", "worker", "--loglevel=info" ]


FROM base AS celery-prod

CMD [ "celery", "-A", "src.celery_app.celery_app", "worker", "--loglevel=info" ]