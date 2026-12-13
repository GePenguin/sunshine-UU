@echo off
setlocal enabledelayedexpansion
title Sunshine Service Uninstaller

:: Check for Administrator privileges
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo [!] Administrator privileges required. Requesting UAC elevation...
    powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process cmd.exe -ArgumentList '/k \"\"%~f0\"\"' -Verb RunAs"
    exit /b
)

set "SERVICE_NAME=SunshineService"

echo ====================================================
echo        Sunshine Windows Service Removal
echo ====================================================
echo.

echo [*] Stopping %SERVICE_NAME%...
net stop %SERVICE_NAME% >nul 2>&1

echo [*] Stopping legacy sunshinesvc...
net stop sunshinesvc >nul 2>&1

echo [*] Terminating any remaining sunshine processes...
taskkill /f /im sunshine.exe >nul 2>&1
taskkill /f /im sunshinesvc.exe >nul 2>&1

echo [*] Deleting Windows Service %SERVICE_NAME%...
sc.exe delete %SERVICE_NAME% >nul 2>&1
sc.exe delete sunshinesvc >nul 2>&1

echo.
echo ====================================================
echo  [+] Sunshine Service has been completely removed.
echo ====================================================
echo.
timeout /t 3
