@echo off
setlocal enabledelayedexpansion
title Sunshine Service Installer

:: Check for Administrator privileges
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo [!] Administrator privileges required. Requesting UAC elevation...
    powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process cmd.exe -ArgumentList '/k \"\"%~f0\"\"' -Verb RunAs"
    exit /b
)

cd /d "%~dp0"
set "ROOT_DIR=%~dp0"
set "SVC_EXE=%ROOT_DIR%tools\sunshinesvc.exe"
set "SUNSHINE_EXE=%ROOT_DIR%sunshine.exe"
set "SERVICE_NAME=SunshineService"

echo ====================================================
echo        Sunshine Windows Service Installation
echo ====================================================
echo.

if not exist "%SVC_EXE%" (
    echo [-] Error: Cannot find sunshinesvc.exe at:
    echo     "%SVC_EXE%"
    pause
    exit /b 1
)

if not exist "%SUNSHINE_EXE%" (
    echo [-] Error: Cannot find sunshine.exe at:
    echo     "%SUNSHINE_EXE%"
    pause
    exit /b 1
)

:: Stop existing service if running
echo [*] Checking existing service status...
sc.exe query %SERVICE_NAME% >nul 2>&1
if %errorlevel% equ 0 (
    echo [*] Stopping existing %SERVICE_NAME%...
    net stop %SERVICE_NAME% >nul 2>&1
    echo [*] Removing existing %SERVICE_NAME%...
    sc.exe delete %SERVICE_NAME% >nul 2>&1
    timeout /t 2 /nobreak >nul
)

if exist "%ROOT_DIR%tools\sunshinesvc.exe.new" (
    echo [*] Applying updated sunshinesvc.exe...
    copy /y "%ROOT_DIR%tools\sunshinesvc.exe.new" "%SVC_EXE%" >nul 2>&1
    del /f /q "%ROOT_DIR%tools\sunshinesvc.exe.new" >nul 2>&1
)

if exist "%ROOT_DIR%sunshine.exe.new" (
    echo [*] Applying updated sunshine.exe...
    copy /y "%ROOT_DIR%sunshine.exe.new" "%SUNSHINE_EXE%" >nul 2>&1
    del /f /q "%ROOT_DIR%sunshine.exe.new" >nul 2>&1
)

:: Kill any lingering standalone sunshine.exe processes
taskkill /f /im sunshine.exe >nul 2>&1

:: Register service
echo [*] Registering %SERVICE_NAME% with binPath:
echo     "%SVC_EXE%"
sc.exe create %SERVICE_NAME% binPath= "\"%SVC_EXE%\"" start= auto DisplayName= "Sunshine Service"
if %errorlevel% neq 0 (
    echo [-] Failed to create service!
    pause
    exit /b 1
)

:: Set service description and recovery actions
sc.exe description %SERVICE_NAME% "Sunshine GameStream host service with lock screen and privacy screen support."
sc.exe failure %SERVICE_NAME% reset= 60 actions= restart/3000/restart/5000/restart/10000

:: Start service
echo [*] Starting %SERVICE_NAME%...
net start %SERVICE_NAME%
if %errorlevel% neq 0 (
    echo [-] Failed to start service. Please check Windows Event Viewer or logs.
    pause
    exit /b 1
)

echo.
echo ====================================================
echo  [+] Sunshine Service installed and started successfully!
echo  [+] Running under NT AUTHORITY\SYSTEM.
echo  [+] Lock screen and UAC desktop capture are now ACTIVE.
echo ====================================================
echo.
timeout /t 5
