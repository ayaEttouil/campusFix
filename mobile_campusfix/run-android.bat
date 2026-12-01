@echo off
setlocal
cd /d "%~dp0"

echo ============================================
echo  CampusFix Mobile - lancement Android
echo ============================================
echo.

powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0run-android.ps1" %*

echo.
pause
