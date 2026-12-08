
#!/usr/bin/env bash

set -euo pipefail

cd "$HOME/formflow"

TARGET_VERSION="${1:-}"

if [[ -z "$TARGET_VERSION" ]]; then

    if [[ ! -s .previous-version ]]; then
        echo "No previous release recorded."
        echo "Usage: bash rollback.sh <version>"
        exit 1
    fi

    TARGET_VERSION=$(cat .previous-version)

fi

echo "Starting rollback to: $TARGET_VERSION"

bash scripts/deploy.sh "$TARGET_VERSION"

echo "Rollback completed."

docker compose -f docker-compose.prod.yml ps
