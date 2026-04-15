#!/bin/bash

# Function to run the initialization script
run_init() {
    echo "Waiting for SQL Server to start..."
    for i in {1..120}; do
        /opt/mssql-tools18/bin/sqlcmd -S localhost -U "${MSSQL_USER}" -P "${MSSQL_SA_PASSWORD}" -C -Q "SELECT 1" > /dev/null 2>&1
        if [ $? -eq 0 ]; then
            echo "SQL Server is up. Running initialization script..."
            /opt/mssql-tools18/bin/sqlcmd -S localhost -U "${MSSQL_USER}" -P "${MSSQL_SA_PASSWORD}" -d master -i /usr/src/app/init.sql -C
            echo "Initialization completed."
            return 0
        fi
        sleep 1
    done
    echo "SQL Server did not start in time."
    return 1
}

# Run the initialization in the background
run_init &

# Start SQL Server
/opt/mssql/bin/sqlservr
