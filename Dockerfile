# syntax=docker/dockerfile:1

# ---------- Етап 1: builder — збираємо колеса, тут потрібен gcc ----------
FROM python:3.13-slim AS builder

RUN apt-get update \
    && apt-get install -y --no-install-recommends gcc pkg-config default-libmysqlclient-dev \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /build
# Залежності — окремим шаром ДО коду: зміна views.py не скидає цей кеш
COPY requirements.txt .
RUN pip wheel --no-cache-dir --wheel-dir /wheels -r requirements.txt


# ---------- Етап 2: підсумковий образ — без компілятора ----------
FROM python:3.13-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

# Лише runtime-бібліотека клієнта MySQL (без gcc і заголовків)
RUN apt-get update \
    && apt-get install -y --no-install-recommends libmariadb3 \
    && rm -rf /var/lib/apt/lists/*

RUN useradd --create-home --uid 1000 appuser

WORKDIR /app

COPY requirements.txt .
RUN --mount=type=bind,from=builder,source=/wheels,target=/wheels \
    pip install --no-cache-dir --no-index --find-links=/wheels -r requirements.txt

# Код — останнім, бо він змінюється найчастіше
COPY --chown=appuser:appuser . .

# тека для collectstatic (WORKDIR створено від root, appuser не зміг би писати)
RUN mkdir -p /app/staticfiles && chown appuser:appuser /app/staticfiles

USER appuser

EXPOSE 8000

# Секретів тут немає: усе (SECRET_KEY, параметри БД) приходить із оточення під час запуску
ENTRYPOINT ["sh", "/app/entrypoint.sh"]
CMD ["python", "manage.py", "runserver", "0.0.0.0:8000"]
