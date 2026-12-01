@echo off
setlocal EnableExtensions
title Minecraft Bedrock Unlocker

set "MBU_BOOTSTRAP_PATH=%~f0"
set "MBU_INSTALL_PS1=%~dp0install.ps1"

powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -Command "$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent()); if ($principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { exit 0 }; try { $bat = $env:MBU_BOOTSTRAP_PATH; $arg = '/c ""' + $bat + '""'; Start-Process -FilePath $env:ComSpec -ArgumentList $arg -Verb RunAs -ErrorAction Stop | Out-Null; exit 100 } catch { Write-Host $_.Exception.Message -ForegroundColor Red; exit 5 }"
set "ELEVATE_CODE=%ERRORLEVEL%"
if "%ELEVATE_CODE%"=="100" exit /b 0
if not "%ELEVATE_CODE%"=="0" (
    echo Administrator elevation failed. Code: %ELEVATE_CODE%.
    pause
    exit /b %ELEVATE_CODE%
)

if not exist "%MBU_INSTALL_PS1%" (
    echo [ERROR] Local install.ps1 not found at "%MBU_INSTALL_PS1%".
    pause
    exit /b 1
)

powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%MBU_INSTALL_PS1%"
set "EXIT_CODE=%ERRORLEVEL%"
if not "%EXIT_CODE%"=="0" pause
exit /b %EXIT_CODE%
