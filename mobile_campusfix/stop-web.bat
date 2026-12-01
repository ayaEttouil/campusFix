@echo off
setlocal
echo Arret du serveur web CampusFix sur le port 4200...

for /f "tokens=5" %%a in ('netstat -ano ^| findstr ":4200" ^| findstr "LISTENING"') do (
    taskkill /PID %%a /T /F >nul 2>&1
)

echo Serveur web arrete.
pause
