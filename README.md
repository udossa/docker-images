# Modular Database Project (PostgreSQL & SQL Server)

This project provides a modular Docker setup to run both PostgreSQL and SQL Server databases for development and testing. Each database is automatically initialized with its respective DDL script upon the first startup.

## Project Structure

- `postgres/`: Contains PostgreSQL-specific files.
    - `Dockerfile`: Custom build for PostgreSQL.
    - `init.sql`: The DDL script for initializing the PostgreSQL database.
- `mssql/`: Contains SQL Server-specific files.
    - `Dockerfile`: Custom build for SQL Server to include initialization logic.
    - `init.sql`: The DDL script for initializing the SQL Server database.
    - `entrypoint.sh`: Initialization script that waits for SQL Server to start and then runs `init.sql`.
- `docker-compose.yml`: Orchestrates both databases.
- `.env`: Contains the database credentials and environment variables.
- `README.md`: This file.

## Prerequisites

- [Docker](https://www.docker.com/get-started) installed.
- [Docker Compose](https://docs.docker.com/compose/install/) installed.

## Getting Started

### Start Both Databases

To build and start both PostgreSQL and SQL Server:

```bash
docker compose up -d --build
```

### Start Databases Individually

To start only PostgreSQL:

```bash
docker compose up -d --build postgres
```

To start only SQL Server:

```bash
docker compose up -d --build mssql
```

### Stop Databases Individually

To stop only PostgreSQL:

```bash
docker compose stop postgres
```

To stop only SQL Server:

```bash
docker compose stop mssql
```

### Reinitialize Databases Individually

To reinitialize only PostgreSQL:

```bash
# Stop the specific container and remove its volume
docker compose down postgres -v

# Start it again
docker compose up -d --build postgres
```

To reinitialize only SQL Server:

```bash
# Stop the specific container and remove its volume
docker compose down mssql -v

# Start it again
docker compose up -d --build mssql
```

## Stopping and Removing Containers (All)

### Stop Containers

To stop all running containers (data is preserved in volumes):

```bash
docker compose stop
```

### Remove Containers

To remove all containers:

```bash
docker compose down
```

## Reinitialization (Reset All to Clean State)

To reinitialize the databases (i.e., delete all data and re-run the DDL scripts), you must remove the Docker volumes:

```bash
# Stop containers and remove volumes
docker compose down -v

# Start containers again (DDL scripts will re-run)
docker compose up -d --build
```

## Configuration and Connection Details

Configurations are defined in the `.env` file at the root of the project.

### PostgreSQL
- **Host**: `localhost`
- **Port**: `5433`
- **Database Name**: `auditdb`
- **User**: `admin`
- **Password**: `adminpassword`

**Connection Command:**
```bash
psql -h localhost -p 5433 -U admin -d auditdb
```

### SQL Server
- **Host**: `localhost`
- **Port**: `1433`
- **Database Name**: `auditdb` (defined as `MSSQL_DB` in `.env`)
- **User**: `sa` (defined as `MSSQL_USER` in `.env`)
- **SA Password**: `Password123!` (defined as `MSSQL_SA_PASSWORD` in `.env`)

**Connection Command (using sqlcmd):**
```bash
# Requires sqlcmd installed locally
sqlcmd -S localhost,1433 -U sa -P 'Password123!' -d auditdb -C
```

## Customization

To update the DDL scripts:
1. Edit `postgres/init.sql` for PostgreSQL.
2. Edit `mssql/init.sql` for SQL Server.
3. Reinitialize the databases using the `docker compose down -v` command as described above.
