@echo off
cd /d "%~dp0"
title Sunshine Privacy Screen Console

echo ========================================================
echo   Sunshine Privacy Screen - Console Mode
echo ========================================================
net session >nul 2>&1
if %errorlevel% equ 0 (
    echo [Status] Running as Administrator
) else (
    echo [Status] Running as Standard User
)
echo Config File: %~dp0config\sunshine.conf
echo Wallpaper:   %~dp0privacy_wallpaper.png
echo Web UI:      https://localhost:47990
echo.
echo Launching Sunshine with console output...
echo Press Ctrl+C in this window to stop Sunshine.
echo ========================================================
echo.
"%~dp0sunshine.exe" "%~dp0config\sunshine.conf"
pause
