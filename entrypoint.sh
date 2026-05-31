#!/bin/bash

/opt/mssql/bin/sqlservr &
SERVER_PID=$!

echo "Waiting for SQL Server..."
for i in $(seq 1 60); do
    if /opt/mssql-tools18/bin/sqlcmd \
        -S localhost -U SA -P "$MSSQL_SA_PASSWORD" -C \
        -Q "SELECT 1" > /dev/null 2>&1; then
        echo "SQL Server ready (${i})"
        break
    fi
    sleep 2
done

DB_EXISTS=$(/opt/mssql-tools18/bin/sqlcmd \
    -S localhost -U SA -P "$MSSQL_SA_PASSWORD" -C \
    -Q "SET NOCOUNT ON; SELECT COUNT(*) FROM sys.databases WHERE name='NoferLocalTest'" \
    -h -1 2>/dev/null | tr -d ' \r\n')

if [ "$DB_EXISTS" = "0" ]; then
    echo "Restoring DB"
    /opt/mssql-tools18/bin/sqlcmd -S localhost -U SA -P "$MSSQL_SA_PASSWORD" -C \
        -Q "RESTORE DATABASE NoferLocalTest
            FROM DISK='/var/opt/mssql/backup/DB_backup.bak'
            WITH MOVE 'VERSION_0160' TO '/var/opt/mssql/data/NoferLocalTest.mdf',
                 MOVE 'VERSION_0160_log' TO '/var/opt/mssql/data/NoferLocalTest_log.ldf',
                 RECOVERY, STATS=10"
    echo "Restore complete."
else
    echo "NoferLocalTest already exists, skipping restore."
fi

wait $SERVER_PID