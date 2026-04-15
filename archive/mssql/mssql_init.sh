#!/bin/bash

# Start SQL Server in the background
/opt/mssql/bin/sqlservr &

# Wait for it to be ready
echo "Waiting for SQL Server to start..."
export STATUS=1
i=0
while [[ $STATUS -ne 0 ]] && [[ $i -lt 60 ]]; do
	i=$i+1
	/opt/mssql-tools18/bin/sqlcmd -S localhost -U "$MSSQL_USER" -P "$MSSQL_SA_PASSWORD" -C -Q "SELECT 1" > /dev/null 2>&1
	STATUS=$?
	sleep 1
done

if [ $STATUS -eq 0 ]; then
	echo "SQL Server is up - executing Python initialization script"
	# Run the initialization script
	export DB_TYPE=mssql
	export MSSQL_HOST=localhost
	python3 scripts/init_db.py
else
	echo "SQL Server took too long to start"
	exit 1
fi

# Bring the background process back to the foreground
wait
