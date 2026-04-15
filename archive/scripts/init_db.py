import os
import sys

def run_init_mssql():
    import pymssql
    host = os.getenv('MSSQL_HOST')
    user = os.getenv('MSSQL_USER')
    password = os.getenv('MSSQL_SA_PASSWORD')
    db_name = 'auditdb'

    # 1. Ensure the 'auditdb' database exists
    print(f"Connecting to {host} as {user} (MSSQL)...")
    conn = pymssql.connect(server=host, user=user, password=password, database='master')
    conn.autocommit(True)
    cur = conn.cursor()
    cur.execute(f"IF NOT EXISTS (SELECT * FROM sys.databases WHERE name = '{db_name}') CREATE DATABASE {db_name}")
    print(f"Database {db_name} ensured.")
    conn.close()

    # 2. Read DDL file
    ddl_path = 'mssql/abc_ddl.sql'
    if not os.path.exists(ddl_path):
        ddl_path = '/opt/mssql/scripts/abc_ddl_mssql.sql'
    
    if not os.path.exists(ddl_path):
        print(f"Error: DDL file not found at {ddl_path}")
        return

    with open(ddl_path, 'r') as f:
        ddl_content = f.read()

    # 3. Split by GO
    statements = ddl_content.split('GO')

    # 4. Execute DDL in auditdb
    conn = pymssql.connect(server=host, user=user, password=password, database=db_name)
    conn.autocommit(False)
    cur = conn.cursor()

    print(f"Executing DDL from {ddl_path}...")
    try:
        for sql in statements:
            clean_sql = sql.strip()
            if not clean_sql:
                continue
                
            # Simple logic to drop table before creating it
            if clean_sql.upper().startswith("CREATE TABLE"):
                table_parts = clean_sql.split('[')
                if len(table_parts) >= 3:
                    schema_name = table_parts[1].split(']')[0]
                    table_name = table_parts[2].split(']')[0]
                else:
                    parts = clean_sql.split()
                    table_name = parts[2]
                    schema_name = "ABC"
                
                full_table_name = f"[{schema_name}].[{table_name}]"
                try:
                    cur.execute(f"IF OBJECT_ID('{full_table_name}', 'U') IS NOT NULL DROP TABLE {full_table_name}")
                    print(f"Dropped table {full_table_name} (if it existed) to apply updates.")
                except Exception as e:
                    print(f"Warning: Could not drop table {full_table_name}. Error: {e}")

            try:
                cur.execute(clean_sql)
                first_line = clean_sql.split('\n')[0][:100]
                print(f"Executed: {first_line}...")
            except Exception as e:
                if "already exists" in str(e).lower():
                    print(f"Skipped: Object already exists.")
                else:
                    print(f"Error: Statement failed. Rolling back. Error: {e}")
                    conn.rollback()
                    raise

        conn.commit()
        print("Database initialization completed successfully.")
    finally:
        conn.close()

def run_init_postgres():
    import psycopg2
    host = os.getenv('POSTGRES_HOST', 'localhost')
    user = os.getenv('POSTGRES_USER')
    password = os.getenv('POSTGRES_PASSWORD')
    db_name = os.getenv('POSTGRES_DB', 'auditdb')
    port = os.getenv('POSTGRES_PORT', '5432')

    # 1. Ensure the database exists
    print(f"Connecting to {host} as {user} (PostgreSQL)...")
    try:
        conn = psycopg2.connect(host=host, user=user, password=password, dbname='postgres', port=port)
    except Exception as e:
        print(f"Initial connection to 'postgres' database failed: {e}")
        raise
    conn.autocommit = True
    cur = conn.cursor()
    cur.execute(f"SELECT 1 FROM pg_database WHERE datname = '{db_name}'")
    if not cur.fetchone():
        cur.execute(f"CREATE DATABASE {db_name}")
        print(f"Database {db_name} created.")
    else:
        print(f"Database {db_name} already exists.")
    conn.close()

    # 2. Read DDL file
    ddl_path = 'postgres/abc_ddl.sql'
    if not os.path.exists(ddl_path):
        ddl_path = '/scripts/abc_ddl_postgres.sql'
    
    if not os.path.exists(ddl_path):
        print(f"Error: DDL file not found at {ddl_path}")
        return

    with open(ddl_path, 'r') as f:
        ddl_content = f.read()

    # 3. Split by semicolon (crude but usually works for simple PostgreSQL DDL)
    statements = [s.strip() for s in ddl_content.split(';') if s.strip()]

    # 4. Execute DDL in auditdb
    try:
        conn = psycopg2.connect(host=host, user=user, password=password, dbname=db_name, port=port)
    except Exception as e:
        print(f"Connection to '{db_name}' database failed: {e}")
        raise
    conn.autocommit = True # Set to True to avoid transaction issues with semicolon splitting
    cur = conn.cursor()

    print(f"Executing DDL from {ddl_path}...")
    try:
        for sql in statements:
            clean_sql = sql.strip()
            if not clean_sql:
                continue
                
            # Simple logic to drop table before creating it
            if clean_sql.upper().startswith("CREATE TABLE"):
                parts = clean_sql.split()
                # CREATE TABLE schema.table or CREATE TABLE table
                # We expect the table name (potentially schema-qualified) to be at index 2
                if len(parts) > 2:
                    table_name_raw = parts[2]
                    # Strip any trailing parentheses if present (e.g. CREATE TABLE table( )
                    table_name_raw = table_name_raw.split('(')[0].strip()
                    try:
                        cur.execute(f"DROP TABLE IF EXISTS {table_name_raw} CASCADE")
                        print(f"Dropped table {table_name_raw} (if it existed) to apply updates.")
                    except Exception as e:
                        print(f"Warning: Could not drop table {table_name_raw}. Error: {e}")
                else:
                    print(f"Warning: Could not extract table name from: {clean_sql[:50]}...")

            try:
                cur.execute(clean_sql)
                first_line = clean_sql.split('\n')[0][:100]
                print(f"Executed: {first_line}...")
            except Exception as e:
                if "already exists" in str(e).lower():
                    print(f"Skipped: Object already exists.")
                else:
                    print(f"Error: Statement failed. Error: {e}")
                    # In autocommit=True, we don't need to rollback
                    raise

        print("Database initialization completed successfully.")
    finally:
        conn.close()

if __name__ == "__main__":
    db_type = os.getenv('DB_TYPE', 'mssql').lower()
    try:
        if db_type == 'mssql':
            run_init_mssql()
        elif db_type == 'postgres' or db_type == 'postgresql':
            run_init_postgres()
        else:
            print(f"Error: Unknown DB_TYPE '{db_type}'")
            sys.exit(1)
    except Exception as e:
        print(f"Initialization failed: {e}")
        sys.exit(1)

