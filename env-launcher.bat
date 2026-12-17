@echo off
setlocal enabledelayedexpansion
title Environment Launcher

rem ======================= SETTINGS =======================
rem true = close the menu after launching, false = keep it open
set "CLOSE_AFTER_LAUNCH=true"

rem Conda folder. Leave empty to find it automatically.
set "CONDA_DIR="
rem ========================================================

rem Saved choices live here, not in this file
set "SAVE_DIR=%LOCALAPPDATA%\env-launcher"
set "LAST_FILE=%SAVE_DIR%\last.txt"
set "PROJECTS_FILE=%SAVE_DIR%\projects-folder.txt"
if not exist "%SAVE_DIR%\" mkdir "%SAVE_DIR%"

rem ---------- Find conda ----------
if not defined CONDA_DIR (
    for %%B in ("%USERPROFILE%" "%LOCALAPPDATA%" "%ProgramData%" "%SystemDrive%") do (
        for %%N in (miniconda3 anaconda3 miniforge3) do (
            if not defined CONDA_DIR if exist "%%~B\%%N\Scripts\activate.bat" set "CONDA_DIR=%%~B\%%N"
        )
    )
)
if not exist "%CONDA_DIR%\Scripts\activate.bat" (
    echo Conda was not found. Set CONDA_DIR at the top of this file.
    pause
    exit /b 1
)
set "ACTIVATE_BAT=%CONDA_DIR%\Scripts\activate.bat"

rem ---------- Find Julia and R (once, because this starts Julia) ----------
set "JULIA_VER="
where julia >nul 2>nul && for /f "tokens=3" %%V in ('julia --version 2^>nul') do set "JULIA_VER=%%V"

rem The R installer does not add R to PATH, so look in Program Files
set "R_EXE="
set "R_VER="
for /d %%D in ("%ProgramFiles%\R\R-*") do (
    if exist "%%D\bin\R.exe" (
        set "R_EXE=%%D\bin\R.exe"
        set "R_VER=%%~nxD"
    )
)
if defined R_VER set "R_VER=!R_VER:~2!"

rem ---------- Load the last launch ----------
for %%K in (app env dir) do set "last_%%K="
if exist "%LAST_FILE%" (
    for /f "usebackq tokens=1,* delims==" %%A in ("%LAST_FILE%") do set "last_%%A=%%B"
)

rem ---------- Load the projects folder, or ask for it on the first run ----------
set "PROJECTS_DIR="
if not exist "%PROJECTS_FILE%" goto set_projects
for /f "usebackq delims=" %%A in ("%PROJECTS_FILE%") do set "PROJECTS_DIR=%%A"
if "!PROJECTS_DIR!"=="none" set "PROJECTS_DIR="
if defined PROJECTS_DIR if not exist "!PROJECTS_DIR!\" (
    echo Your projects folder no longer exists: !PROJECTS_DIR!
    set "PROJECTS_DIR="
    pause
    goto set_projects
)

:menu
cls
echo ======================================================
echo                 Environment Launcher
echo ======================================================

rem Clear the old list so deleted environments cannot be picked
for /f "delims==" %%V in ('set envlist_ 2^>nul') do set "%%V="
set "idx=0"
call :add_env base "%CONDA_DIR%"
for /d %%D in ("%CONDA_DIR%\envs\*") do (
    if exist "%%D\conda-meta\" call :add_env "%%~nxD" "%%D"
)

echo.
echo  P. Python (base)
if defined JULIA_VER echo  J. Julia %JULIA_VER%
if defined R_EXE echo  R. R %R_VER%
echo  F. Change projects folder
echo  Q. Quit
echo ------------------------------------------------------
echo  2 = terminal    2j = JupyterLab    2v = VS Code
call :check_last
if defined last_app echo  Enter = !last_label!
echo ======================================================

rem Reset first: set /p keeps the old value when you only press Enter
set "choice="
set /p "choice=Your choice: "
if defined choice set "choice=!choice: =!"
if not defined choice (
    if not defined last_app goto menu
    set "app=!last_app!"
    set "env=!last_env!"
    set "dir=!last_dir!"
    call :check_app
    if errorlevel 1 goto menu
    goto launch
)

set "app="
set "env="
if /i "!choice!"=="Q" exit /b 0
if /i "!choice!"=="F" goto set_projects
if /i "!choice!"=="P" (
    set "app=python"
    set "env=base"
)
if /i "!choice!"=="J" if defined JULIA_VER set "app=julia"
if /i "!choice!"=="R" if defined R_EXE set "app=r"
if defined app goto project
if /i "!choice!"=="J" goto invalid

set "app=terminal"
set "num=!choice!"
if /i "!choice:~-1!"=="j" set "app=jupyter"
if /i "!choice:~-1!"=="v" set "app=vscode"
if not "!app!"=="terminal" set "num=!choice:~0,-1!"
if not defined num goto invalid
rem Anything other than digits is invalid
for /f "delims=0123456789" %%X in ("!num!") do goto invalid
for /f "delims=" %%C in ("!num!") do set "env=!envlist_%%C!"
if not defined env goto invalid

call :check_app
if errorlevel 1 goto menu

:project
set "dir=%USERPROFILE%"
if not defined PROJECTS_DIR goto launch
set "dir=!PROJECTS_DIR!"

cls
echo ======================================================
echo                   Select a Project
echo ======================================================
for /f "delims==" %%V in ('set projlist_ 2^>nul') do set "%%V="
set "idx=0"
for /d %%D in ("%PROJECTS_DIR%\*") do (
    set "name=%%~nxD"
    rem Skip folders such as _archive and .vscode
    if not "!name:~0,1!"=="_" if not "!name:~0,1!"=="." (
        set /a idx+=1
        set "projlist_!idx!=%%D"
        if !idx! lss 10 (echo   !idx!. !name!) else echo  !idx!. !name!
    )
)
echo.
echo  B. Back
echo ------------------------------------------------------
echo  Enter = !PROJECTS_DIR!
echo ======================================================

:ask_project
set "choice="
set /p "choice=Your choice: "
if defined choice set "choice=!choice: =!"
if not defined choice goto launch
if /i "!choice!"=="B" goto menu
set "dir="
set "bad="
for /f "delims=0123456789" %%X in ("!choice!") do set "bad=true"
if not defined bad for /f "delims=" %%C in ("!choice!") do set "dir=!projlist_%%C!"
if not defined dir (
    echo Invalid selection. Try again.
    goto ask_project
)

:launch
rem start /i keeps this script's variables out of the new window
if "!app!"=="terminal" start "!env!" /i /d "!dir!" cmd /k ""%ACTIVATE_BAT%" !env!"
if "!app!"=="python"   start "Python (base)" /i /d "!dir!" cmd /k ""%ACTIVATE_BAT%" base && python"
if "!app!"=="jupyter"  start "JupyterLab (!env!)" /i /d "!dir!" cmd /k ""%ACTIVATE_BAT%" !env! && jupyter lab"
if "!app!"=="vscode"   start "VS Code (!env!)" /i /min /d "!dir!" cmd /c ""%ACTIVATE_BAT%" !env! && code ."
if "!app!"=="julia"    start "Julia" /i /d "!dir!" julia
if "!app!"=="r"        start "R" /i /d "!dir!" "!R_EXE!"

rem Remember this launch
for %%K in (app env dir) do set "last_%%K=!%%K!"
(
    echo app=!app!
    echo env=!env!
    echo dir=!dir!
) > "%LAST_FILE%"

if /i "%CLOSE_AFTER_LAUNCH%"=="true" exit
goto menu

:invalid
echo Invalid selection. Try again.
timeout /t 2 >nul
goto menu

:set_projects
cls
echo ======================================================
echo                   Projects Folder
echo ======================================================
echo  Which folder holds all your projects?
echo  Paste its path, or drag the folder into this window.
echo.
if defined PROJECTS_DIR (
    echo  Now:   !PROJECTS_DIR!
    echo  Enter = keep it     N = use no projects folder
) else echo  Enter = use no projects folder
echo ======================================================

:ask_folder
set "folder="
set /p "folder=Folder: "
rem Dragged paths arrive in quotes, so remove them
if defined folder for /f "delims=" %%A in ("!folder!") do set "folder=%%~A"
if not defined folder if defined PROJECTS_DIR goto menu
if not defined folder set "folder=N"
if /i "!folder!"=="N" (
    set "PROJECTS_DIR="
    echo none> "%PROJECTS_FILE%"
    goto menu
)
if not exist "!folder!\" (
    echo That folder was not found. Try again.
    goto ask_folder
)
rem The added \. tidies the path, for example a trailing backslash
for %%A in ("!folder!\.") do set "PROJECTS_DIR=%%~fA"
echo !PROJECTS_DIR!> "%PROJECTS_FILE%"
goto menu

rem ===================== SUBROUTINES ======================

rem :add_env name folder - print one menu line with its version
:add_env
set /a idx+=1
set "envlist_%idx%=%~1"
set "ver="
rem conda keeps one file per package, e.g. python-3.11.9-h123.json
for %%F in ("%~2\conda-meta\r-base-*.json") do (
    for /f "tokens=3 delims=-" %%V in ("%%~nF") do set "ver=R %%V"
)
for %%F in ("%~2\conda-meta\python-2.*.json" "%~2\conda-meta\python-3.*.json") do (
    for /f "tokens=2 delims=-" %%V in ("%%~nF") do (
        if defined ver (set "ver=Python %%V, !ver!") else set "ver=Python %%V"
    )
)
set "name=%~1                                "
set "name=!name:~0,32!"
if %idx% lss 10 (echo   %idx%. !name! !ver!) else echo  %idx%. !name! !ver!
exit /b 0

rem :check_app - is the chosen program available? errorlevel 1 if not
:check_app
if "!app!"=="vscode" (
    where code >nul 2>nul
    if errorlevel 1 (
        echo VS Code was not found. Install it from https://code.visualstudio.com
        echo and tick "Add to PATH". If you already have it, run the installer again.
        pause
        exit /b 1
    )
)
if "!app!"=="jupyter" (
    set "target_dir=%CONDA_DIR%"
    if /i not "!env!"=="base" set "target_dir=%CONDA_DIR%\envs\!env!"
    if not exist "!target_dir!\Scripts\jupyter-lab.exe" (
        echo JupyterLab is not installed in !env!. To install it:
        echo   conda install -n !env! -c conda-forge jupyterlab
        pause
        exit /b 1
    )
)
exit /b 0

rem :check_last - build the "last used" label, or clear it if it is no longer valid
:check_last
if not defined last_app exit /b 0
set "ok=true"
if not exist "!last_dir!\" set "ok="
if defined last_env if /i not "!last_env!"=="base" if not exist "%CONDA_DIR%\envs\!last_env!\conda-meta\" set "ok="
if "!last_app!"=="julia" if not defined JULIA_VER set "ok="
if "!last_app!"=="r" if not defined R_EXE set "ok="
if not defined ok (
    set "last_app="
    exit /b 0
)
for %%D in ("!last_dir!") do set "last_label=%%~nxD"
if defined last_env (
    set "last_label=!last_env! + !last_label! (!last_app!)"
) else set "last_label=!last_label! (!last_app!)"
exit /b 0
