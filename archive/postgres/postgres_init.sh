#!/bin/bash

# Wait for PostgreSQL to be ready
echo "Waiting for PostgreSQL to start..."
export STATUS=1
i=0
while [[ $STATUS -ne 0 ]] && [[ $i -lt 60 ]]; do
	i=$i+1
	pg_isready -h /var/run/postgresql -p 5432 > /dev/null 2>&1
	STATUS=$?
	sleep 1
done

if [ $STATUS -eq 0 ]; then
	echo "PostgreSQL is up - executing Python initialization script"
	# Run the initialization script
	export DB_TYPE=postgres
	export POSTGRES_HOST=/var/run/postgresql
	# POSTGRES_USER and POSTGRES_PASSWORD should already be set from the container environment
	python3 scripts/init_db.py
else
	echo "PostgreSQL took too long to start"
	exit 1
fi
