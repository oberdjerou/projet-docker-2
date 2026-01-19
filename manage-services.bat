@echo off
setlocal enabledelayedexpansion

REM =====================================
REM Mini SI - Script de Gestion Services
REM =====================================

set "COMPOSE_FILE=docker-compose-basic.yml"

:MENU
cls
echo.
echo   ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
echo   ^  Mini SI - Gestionnaire de Services     ^
echo   ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
echo.
echo   1. Demarrer les services
echo   2. Arreter les services
echo   3. Redemarrer les services
echo   4. Afficher l'etat
echo   5. Afficher les logs
echo   6. Nettoyer (supprime tout)
echo   7. Quitter
echo.
set /p CHOICE=Choisissez une option (1-7): 

if "%CHOICE%"=="1" goto START
if "%CHOICE%"=="2" goto STOP
if "%CHOICE%"=="3" goto RESTART
if "%CHOICE%"=="4" goto STATUS
if "%CHOICE%"=="5" goto LOGS
if "%CHOICE%"=="6" goto CLEAN
if "%CHOICE%"=="7" exit /b 0

echo Option invalide!
timeout /t 2 /nobreak
goto MENU

:START
echo.
echo Demarrage des services...
docker-compose -f "%COMPOSE_FILE%" up -d
if %ERRORLEVEL% EQU 0 (
    echo Services demarres avec succes!
    timeout /t 3 /nobreak
    goto STATUS
) else (
    echo Erreur lors du demarrage!
    pause
    goto MENU
)

:STOP
echo.
echo Arret des services...
docker-compose -f "%COMPOSE_FILE%" down
if %ERRORLEVEL% EQU 0 (
    echo Services arretes!
) else (
    echo Erreur lors de l'arret!
)
pause
goto MENU

:RESTART
echo.
echo Redemarrage des services...
docker-compose -f "%COMPOSE_FILE%" restart
if %ERRORLEVEL% EQU 0 (
    echo Services redemarres!
    timeout /t 3 /nobreak
    goto STATUS
) else (
    echo Erreur lors du redemarrage!
    pause
    goto MENU
)

:STATUS
echo.
echo Etat des services:
echo.
docker ps --filter "name=minisi" --format "table {{.Names}}   {{.Status}}   {{.Ports}}"
echo.
echo URLs d'acces:
echo   - Web Intranet: http://localhost:8080
echo   - PostgreSQL:   localhost:5432
echo   - Redis:        localhost:6379
echo.
pause
goto MENU

:LOGS
echo.
echo Affichage des logs (Ctrl+C pour quitter)...
echo.
docker-compose -f "%COMPOSE_FILE%" logs -f
goto MENU

:CLEAN
echo.
echo ATTENTION: Cette action supprimera tous les conteneurs et donnees!
set /p CONFIRM=Etes-vous sur? (oui/non): 
if /i "%CONFIRM%"=="oui" (
    docker-compose -f "%COMPOSE_FILE%" down -v
    echo Nettoyage termine!
) else (
    echo Operation annulee.
)
pause
goto MENU
