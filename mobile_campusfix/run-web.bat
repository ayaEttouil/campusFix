@echo off
setlocal
cd /d "%~dp0"

echo ============================================
echo  CampusFix - lancement Flutter Web (Edge)
echo ============================================
echo.

powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0run-web.ps1" %*

echo.
pause
