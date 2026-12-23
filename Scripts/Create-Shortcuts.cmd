@echo off
setlocal
title Deceive Launcher - Desktop Shortcuts
powershell.exe -NoProfile -ExecutionPolicy Bypass -NoExit -File "%~dp0Create-Shortcuts.ps1"
