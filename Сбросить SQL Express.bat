@echo off
cd /d "%~dp0"
echo WARNING: all SQL Server databases in the active volume will be deleted.
choice /C YN /M "Continue"
if errorlevel 2 exit /b 0
docker compose stop mssql
docker compose rm -f mssql
docker volume rm demo-mssql-data
if errorlevel 1 (
  echo Could not remove the SQL Server volume. Check Docker Desktop.
  pause
  exit /b 1
)
docker compose up -d mssql
if errorlevel 1 (
  echo Could not start SQL Server. Check Docker Desktop.
  pause
  exit /b 1
)
echo SQL Server was recreated. Wait for startup in Docker Desktop.
pause
