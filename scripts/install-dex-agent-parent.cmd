@echo off
setlocal
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0bootstrap-dex-agent-parent.ps1" -Start -RunTelegramLiveCheck
pause
