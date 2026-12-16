#!/bin/sh
# Виконується під час СТАРТУ контейнера (а не під час збірки образу):
# тільки тоді база вже доступна (compose чекає на її healthcheck).
set -e

echo "Застосовую міграції..."
python manage.py migrate --noinput

if [ "${SEED_ON_START:-0}" = "1" ]; then
    echo "Наповнюю каталог демо-даними (команда ідемпотентна)..."
    python manage.py seed_data
fi

if [ "${COLLECTSTATIC:-0}" = "1" ]; then
    echo "Збираю статику (collectstatic)..."
    python manage.py collectstatic --noinput
fi

exec "$@"
