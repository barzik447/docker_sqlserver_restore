# docker_sqlserver_restore

Run a local SQL Server instance in Docker and automatically restore a `.bak` database backup during container creationDesigned for local development and testing.

## Requirements
- Docker Desktop
- A `backup/` directory
- A SQL Server backup file named `DB_backup.bak` inside `backup/`

### Build image
```
docker build -t local_sql_server .
```

### Run container
```
docker run -e "ACCEPT_EULA=Y" -e "MSSQL_SA_PASSWORD=VERY_secure12_password" `
    -p 14333:1433  local_sql_server
```


### Database connection
```
Server:    localhost,14333
User:      SA
Password:  {{password defined in run container command}} 
Database:  {{DB name defined in entrypoint.sh}} 
```


### Get database logical file names

```bash
docker run --rm `
  -e ACCEPT_EULA=Y -e SA_PASSWORD=strong_PASSWORD3% `
  -v "C:\Trabajo\Proyectos\APIs\Amazon\sql_server_local\backup\DB_backup.bak:/tmp/DB_backup.bak" `
   mcr.microsoft.com/mssql/server:2022-latest `
   /bin/bash -c "/opt/mssql/bin/sqlservr & sleep 20 && /opt/mssql-tools18/bin/sqlcmd -S localhost -U SA -P 'strong_PASSWORD3%' -No -Q 'RESTORE FILELISTONLY FROM DISK='\''/tmp/DB_backup.bak'\'''"
```


