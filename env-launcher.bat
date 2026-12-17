@echo off
setlocal enabledelayedexpansion
title Miniconda Environment Launcher

rem ===== SETTINGS =====
rem true  = close this menu after launching something
rem false = keep the menu open
set "CLOSE_AFTER_LAUNCH=true"
rem ====================

set "ROOT=%USERPROFILE%\miniconda3"
set "ACTIVATE_BAT=%ROOT%\Scripts\activate.bat"

if not exist "%ACTIVATE_BAT%" (
    echo Miniconda not found at "%ROOT%". Edit ROOT in this file.
    pause
    exit /b 1
)

:menu
cls
echo ======================================================
echo           Select an Environment to Launch
echo ======================================================

rem Clear the previous list so deleted environments do not stay selectable
for /f "delims==" %%V in ('set env_ 2^>nul') do set "%%V="

set "env_1=base"
set "idx=1"
echo  1. base

rem Read the envs folder directly: much faster than starting conda each time
for /d %%D in ("%ROOT%\envs\*") do (
    if exist "%%D\conda-meta\" (
        set /a idx+=1
        set "env_!idx!=%%~nxD"
        echo  !idx!. %%~nxD
    )
)

echo.
echo  P. Python (base)
echo  J. Julia
echo  R. R
echo  Q. Quit
echo ======================================================

rem Reset first: set /p keeps the old value when you only press Enter
set "choice="
set /p "choice=Pick a number (1-%idx%) or P, J, R, Q: "
if not defined choice goto menu

if /i "!choice!"=="Q" exit /b 0

if /i "!choice!"=="P" (
    start "Python (base)" cmd /k ""%ACTIVATE_BAT%" base && python"
    goto launched
)

if /i "!choice!"=="J" (
    start "" julia
    goto launched
)

if /i "!choice!"=="R" (
    start "" R
    goto launched
)

set "selected="
for /f "delims=" %%C in ("!choice!") do set "selected=!env_%%C!"
if not defined selected (
    echo Invalid selection. Try again.
    timeout /t 2 >nul
    goto menu
)

start "!selected!" cmd /k ""%ACTIVATE_BAT%" !selected!"

:launched
if /i "%CLOSE_AFTER_LAUNCH%"=="true" exit
goto menu
