# Docker Images Project

This project allows you to run different Docker images using Docker Compose.

## Available Services

### MSSQL Server
A custom Microsoft SQL Server 2022 instance that automatically runs a Python initialization script (`scripts/init_db.py`) on startup.

#### Customization
- **`scripts/init_db.py`**: The Python script used for database initialization. It supports both MSSQL and PostgreSQL via the `DB_TYPE` environment variable.
- **`mssql/abc_ddl.sql`**: Contains the SQL DDL statements for creating the MSSQL database schema.
- **`mssql/docker-compose.yml`**: Docker Compose file to run the MSSQL service.
- **`mssql/run_mssql.sh`**: Helper script to start the MSSQL container.
- **`mssql/Dockerfile`**: Builds the custom image, installs Python/pymssql, and copies the necessary scripts.
- **`mssql/mssql_init.sh`**: Manages the server startup and triggers the Python initialization script.

### PostgreSQL Server
A custom PostgreSQL instance that automatically runs the Python initialization script (`scripts/init_db.py`) on startup, similar to the MSSQL service.

#### Customization
- **`postgres/abc_ddl.sql`**: Contains the SQL DDL statements for creating the PostgreSQL database schema.
- **`postgres/docker-compose.yml`**: Docker Compose file to run the PostgreSQL service.
- **`postgres/run_postgres.sh`**: Helper script to start the PostgreSQL container.
- **`postgres/Dockerfile`**: Builds the custom image for PostgreSQL, including Python and necessary drivers.
- **`postgres/postgres_init.sh`**: Helper script used inside the container to trigger `init_db.py`.

## How to use

### MSSQL
1.  **Configure environment variables**:
    Update the `mssql/.env` file with your desired settings (especially `MSSQL_SA_PASSWORD`).

2.  **Start the service**:
    You can use the helper script:
    ```bash
    ./mssql/run_mssql.sh
    ```
    Or run docker-compose directly from the project root:
    ```bash
    docker-compose -f mssql/docker-compose.yml --env-file mssql/.env up --build -d
    ```

3.  **Stop the service**:
    ```bash
    docker-compose -f mssql/docker-compose.yml down
    ```

### PostgreSQL
1.  **Configure environment variables**:
    Update the `postgres/.env` file with your desired settings.

2.  **Start the service**:
    You can use the helper script:
    ```bash
    ./postgres/run_postgres.sh
    ```
    Or run docker-compose directly from the project root:
    ```bash
    docker-compose -f postgres/docker-compose.yml --env-file postgres/.env up --build -d
    ```

3.  **Stop the service**:
    ```bash
    docker-compose -f postgres/docker-compose.yml down
    ```

4.  **Verify the tables**:
    Connect to the PostgreSQL database (`auditdb`) and check the `abc` schema.
    ```bash
    docker exec -it postgres-server psql -U admin -d auditdb -c "\dt abc.*"
    ```
    *Note: The tables are created in the `abc` schema, not the default `public` schema.*

### Common tasks
1.  **Reinitialize the database**:
    To completely wipe the database and start fresh with a clean schema:

    -   **MSSQL**:
        ```bash
        docker-compose -f mssql/docker-compose.yml down -v
        ./mssql/run_mssql.sh
        ```
    -   **PostgreSQL**:
        ```bash
        docker-compose -f postgres/docker-compose.yml down -v
        ./postgres/run_postgres.sh
        ```
    *Note: The `-v` flag removes the Docker volumes where the data is persisted.*

## Adding more images
To add more images, create a new folder for the service, place its `Dockerfile`, `docker-compose.yml`, and `run_<service>.sh` script inside.
