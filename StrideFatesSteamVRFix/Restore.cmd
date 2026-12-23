@echo off
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File "%~dp0FatesXR.ps1" -Mode Restore
pause
