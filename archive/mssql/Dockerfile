FROM mcr.microsoft.com/mssql/server:2022-latest

# Switch to root to change permissions and install dependencies
USER root

# Install Python and pip
RUN apt-get update && \
    apt-get install -y python3 python3-pip libpq-dev && \
    rm -rf /var/lib/apt/lists/*

# Install database drivers
RUN pip3 install pymssql psycopg2-binary --break-system-packages

# Copy initialization files
COPY scripts/ ./scripts/
COPY mssql/abc_ddl.sql ./scripts/abc_ddl_mssql.sql
COPY mssql/mssql_init.sh .

# Grant permissions for the script to be executable
RUN chmod +x mssql_init.sh

# Switch back to mssql user
USER mssql

# Set the entrypoint
ENTRYPOINT ["./mssql_init.sh"]
