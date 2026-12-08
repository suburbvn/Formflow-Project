
#!/usr/bin/env bash

set -euo pipefail

cd "$HOME/formflow"

COMPOSE_FILE="docker-compose.prod.yml"
NEW_VERSION="${1:-}"

if [[ ! "$NEW_VERSION" =~ ^[A-Za-z0-9_][A-Za-z0-9_.-]{0,127}$ ]]; then
    echo "Usage: bash deploy.sh <valid-image-tag>"
    exit 1
fi

if [[ ! -f .env || ! -f "$COMPOSE_FILE" ]]; then
    echo "Required deployment files are missing."
    exit 1
fi

CURRENT_VERSION=$(grep '^APP_VERSION=' .env | cut -d= -f2-)

if [[ -z "$CURRENT_VERSION" ]]; then
    echo "Current application version not found."
    exit 1
fi

if [[ "$NEW_VERSION" == "$CURRENT_VERSION" ]]; then
    echo "Version $NEW_VERSION is already configured."
    docker compose -f "$COMPOSE_FILE" ps
    exit 0
fi

compose() {
    docker compose -f "$COMPOSE_FILE" "$@"
}

set_version() {
    sed -i "s/^APP_VERSION=.*/APP_VERSION=$1/" .env
    chmod 600 .env
}

check_health() {
    for attempt in {1..30}; do
        if curl -fsS --max-time 5 http://localhost/ > /dev/null &&
           compose exec -T database pg_isready -U formflow -d formflow > /dev/null &&
           compose exec -T backend python -c \
           'import socket; socket.create_connection(("127.0.0.1", 5000), 3).close()'; then
            return 0
        fi

        echo "Waiting for application: attempt $attempt"
        sleep 5
    done

    return 1
}

echo "Current version: $CURRENT_VERSION"
echo "Requested version: $NEW_VERSION"

echo "Downloading new application images..."

APP_VERSION="$NEW_VERSION" compose pull frontend backend

set_version "$NEW_VERSION"

echo "Deploying new version..."

if compose up -d --no-build && check_health; then

    printf '%s\n' "$CURRENT_VERSION" > .previous-version

    echo "$(date -u +%FT%TZ) DEPLOY $CURRENT_VERSION -> $NEW_VERSION" \
        >> deployment-history.log

    compose images

    echo "Deployment successful: $NEW_VERSION"

else

    echo "Deployment failed. Restoring $CURRENT_VERSION"

    set_version "$CURRENT_VERSION"

    if compose up -d --no-build && check_health; then

        echo "$(date -u +%FT%TZ) FAILED $NEW_VERSION RESTORED $CURRENT_VERSION" \
            >> deployment-history.log

        echo "Previous version restored."

    else

        echo "Automatic recovery failed. Manual investigation required."

    fi

    exit 1

fi
