@echo off
cd /d "%~dp0"
docker compose up -d
if errorlevel 1 (
  echo Docker Desktop must be running. See README.md.
  pause
  exit /b 1
)
echo Startup submitted. First image download can take several minutes.
pause
