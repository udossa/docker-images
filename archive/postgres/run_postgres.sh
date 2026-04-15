#!/bin/bash

# Determine the directory of the script
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

# Load environment variables if .env exists in the same directory as the script
if [ -f "$SCRIPT_DIR/.env" ]; then
    export $(grep -v '^#' "$SCRIPT_DIR/.env" | sed 's/ *= */=/g' | xargs)
fi

# Run Docker Compose from the project root using the script's directory as context
docker-compose -f "$SCRIPT_DIR/docker-compose.yml" --env-file "$SCRIPT_DIR/.env" up --build -d

echo "PostgreSQL container is starting..."
echo "Database: $POSTGRES_DB"
echo "Port: $POSTGRES_PORT"
echo "Initializing with: postgres/abc_ddl.sql"
