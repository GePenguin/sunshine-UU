@echo off
setlocal enabledelayedexpansion
title Restart Sunshine Service

:: Check for Administrator privileges
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo [!] Administrator privileges required. Requesting UAC elevation...
    powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process cmd.exe -ArgumentList '/k \"\"%~f0\"\"' -Verb RunAs"
    exit /b
)

set "SERVICE_NAME=SunshineService"
set "PORTABLE_DIR=%~dp0"
set "TOOLS_DIR=%PORTABLE_DIR%tools"

echo [*] Stopping %SERVICE_NAME%...
net stop %SERVICE_NAME%
timeout /t 2 /nobreak >nul

if exist "%PORTABLE_DIR%sunshine.exe.new" (
    echo [*] Upgrading sunshine.exe...
    copy /y "%PORTABLE_DIR%sunshine.exe.new" "%PORTABLE_DIR%sunshine.exe" >nul 2>&1
    if !errorlevel! equ 0 (
        del /f /q "%PORTABLE_DIR%sunshine.exe.new" >nul 2>&1
        echo [+] sunshine.exe upgraded successfully!
    ) else (
        echo [!] Warning: Failed to overwrite sunshine.exe
    )
)

if exist "%TOOLS_DIR%\sunshinesvc.exe.new" (
    echo [*] Upgrading sunshinesvc.exe...
    copy /y "%TOOLS_DIR%\sunshinesvc.exe.new" "%TOOLS_DIR%\sunshinesvc.exe" >nul 2>&1
    if !errorlevel! equ 0 (
        del /f /q "%TOOLS_DIR%\sunshinesvc.exe.new" >nul 2>&1
        echo [+] sunshinesvc.exe upgraded successfully!
    ) else (
        echo [!] Warning: Failed to overwrite sunshinesvc.exe
    )
)

echo [*] Starting %SERVICE_NAME%...
net start %SERVICE_NAME%

echo.
if %errorlevel% equ 0 (
    echo [+] %SERVICE_NAME% started successfully!
    echo [+] Sunshine is now running with privacy screen and input fixes active!
) else (
    echo [-] Failed to start %SERVICE_NAME%.
)
echo.
timeout /t 4
