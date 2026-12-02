@echo off
REM PLG n8n backup (Windows) — backs up the n8n data volume to .\backups\
REM Run by double-clicking. Requires Docker Desktop running and n8n already started once.
setlocal
cd /d "%~dp0"
if not exist backups mkdir backups
for /f %%a in ('powershell -NoProfile -Command "Get-Date -Format yyyy-MM-dd-HHmm"') do set STAMP=%%a
echo Backing up n8n data volume to backups\n8n-backup-%STAMP%.tar.gz ...
docker run --rm -v plg_n8n_data:/data -v "%cd%\backups":/backup alpine tar czf /backup/n8n-backup-%STAMP%.tar.gz -C /data .
if %errorlevel% neq 0 (
  echo BACKUP FAILED. Make sure Docker Desktop is running and n8n has been started at least once.
  pause
  exit /b 1
)
echo Backup saved: backups\n8n-backup-%STAMP%.tar.gz
echo Keep a copy of the newest backup somewhere off this computer.
pause
