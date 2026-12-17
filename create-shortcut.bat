@echo off
setlocal
title Create Env Launcher Shortcut

rem Creates a desktop shortcut to env-launcher.bat with its icon.
rem Run it again if you move this folder.

set "HERE=%~dp0"
if not exist "%HERE%env-launcher.bat" (
    echo env-launcher.bat was not found next to this file.
    echo If you opened this from a ZIP, extract the ZIP first.
    pause
    exit /b 1
)

powershell -NoProfile -Command "$ErrorActionPreference = 'Stop'; $desktop = [Environment]::GetFolderPath('Desktop'); $link = (New-Object -ComObject WScript.Shell).CreateShortcut((Join-Path $desktop 'Env Launcher.lnk')); $link.TargetPath = $env:HERE + 'env-launcher.bat'; $link.WorkingDirectory = $env:HERE; $link.IconLocation = $env:HERE + 'ico\env_launcher.ico,0'; $link.Save()"
if errorlevel 1 (
    echo The shortcut could not be created.
) else (
    echo Done. "Env Launcher" is on your desktop.
)
pause
