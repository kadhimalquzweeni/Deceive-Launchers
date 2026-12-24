@echo off
setlocal
powershell.exe -NoProfile -ExecutionPolicy Bypass -NoExit -File "%~dp0Create-Desktop-Shortcuts.ps1"
