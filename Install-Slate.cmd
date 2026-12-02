@echo off
rem Slate installer launcher: double-click this file. ASCII only, no labels (safe with any line endings).
setlocal
chcp 65001 >nul
title Slate installer
cd /d "%~dp0"
if not exist "%~dp0install.ps1" (
  echo.
  echo [EN] Extract the WHOLE zip first, then double-click Install-Slate.cmd again.
  echo [PT] Extraia o zip INTEIRO primeiro e de dois cliques em Install-Slate.cmd de novo.
  echo [ES] Extrae el zip COMPLETO primero y haz doble clic en Install-Slate.cmd otra vez.
  echo.
  pause
  exit /b 1
)
rem Prefer PowerShell 7; Windows PowerShell 5.1 (built into Windows) is enough to run the wizard.
set "PS=powershell.exe"
where pwsh.exe >nul 2>&1 && set "PS=pwsh.exe"
if exist "%ProgramFiles%\PowerShell\7\pwsh.exe" set "PS=%ProgramFiles%\PowerShell\7\pwsh.exe"
"%PS%" -NoProfile -ExecutionPolicy Bypass -File "%~dp0install.ps1" %*
echo.
pause
