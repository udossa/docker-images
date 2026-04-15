FROM postgres:latest

# Switch to root to install dependencies
USER root

# Install Python and pip
RUN apt-get update && \
    apt-get install -y python3 python3-pip libpq-dev && \
    rm -rf /var/lib/apt/lists/*

# Install database drivers
RUN pip3 install psycopg2-binary pymssql --break-system-packages

# Copy initialization files
COPY scripts/ ./scripts/
COPY postgres/abc_ddl.sql ./scripts/abc_ddl_postgres.sql
COPY postgres/postgres_init.sh .

# Grant permissions
RUN chmod +x postgres_init.sh

# The official postgres image uses /docker-entrypoint-initdb.d/ to run scripts
# We'll put our bash script there so it runs on startup
RUN cp postgres_init.sh /docker-entrypoint-initdb.d/init_db.sh

# Switch back to postgres user
USER postgres

# We'll use our script as the CMD, but it needs to start the original entrypoint too
# To make it easier, we'll keep the script in docker-entrypoint-initdb.d for first-time runs
# But we'll also allow it to be run manually if needed.
# For now, to solve the user's issue, let's make the script more explicit in the logs.
