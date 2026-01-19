@echo off
REM =====================================
REM Mini SI - Démarrage Rapide Final
REM =====================================

color 0A
cls

echo.
echo   ╔════════════════════════════════════════╗
echo   ║     MINI SI - DÉMARRAGE DU SYSTÈME    ║
echo   ╚════════════════════════════════════════╝
echo.

REM Vérifier Docker
echo Vérification de Docker...
docker ps >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo [ERREUR] Docker n'est pas disponible!
    echo Assurez-vous que Docker Desktop est en cours d'exécution.
    pause
    exit /b 1
)
echo [OK] Docker est disponible
echo.

REM Arrêter les services existants
echo Arrêt des services existants...
docker-compose -f docker-compose-basic.yml down >nul 2>&1

REM Démarrer les services
echo.
echo Démarrage des services (veuillez patienter)...
docker-compose -f docker-compose-basic.yml up -d

REM Attendre l'initialisation
echo Initialisation en cours (20 secondes)...
timeout /t 20 /nobreak >nul

REM Afficher les résultats
echo.
echo   ╔════════════════════════════════════════╗
echo   ║         SERVICES EN EXÉCUTION         ║
echo   ╚════════════════════════════════════════╝
echo.
docker ps --format "table {{.Names}}`t{{.Status}}"

echo.
echo   ╔════════════════════════════════════════╗
echo   ║          ACCÈS AUX SERVICES            ║
echo   ╚════════════════════════════════════════╝
echo.
echo   WEB INTRANET:    http://localhost:8080
echo   PostgreSQL:      localhost:5432
echo   Redis:           localhost:6379
echo.
echo   Identifiants PostgreSQL:
echo   - User: admin
echo   - Password: SecurePass123!@
echo   - Database: entreprise_db
echo.

echo Ouvrez http://localhost:8080 dans votre navigateur!
echo.
pause
