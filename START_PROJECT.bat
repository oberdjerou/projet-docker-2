@echo off
REM Script de démarrage du Mini-SI d'Entreprise

echo ============================================================
echo MINI-SI D'ENTREPRISE - Démarrage Automatique
echo ============================================================
echo.

REM Arrêter et nettoyer
echo [1/4] Arrêt et nettoyage des services...
docker-compose -f docker-compose-basic.yml down -v
timeout /t 2 /nobreak

REM Reconstruire l'image
echo [2/4] Reconstruction de l'image web-intranet...
docker-compose -f docker-compose-basic.yml build --no-cache web-intranet
timeout /t 3 /nobreak

REM Démarrer les services
echo [3/4] Démarrage des services...
docker-compose -f docker-compose-basic.yml up -d
timeout /t 5 /nobreak

REM Vérifier le statut
echo [4/4] Vérification du statut des services...
docker-compose -f docker-compose-basic.yml ps
echo.

REM Vérifier les logs
echo ============================================================
echo Vérification de la santé des services...
echo ============================================================
echo.

docker-compose -f docker-compose-basic.yml logs web-intranet --tail=20
echo.

REM Tester la connectivité
echo ============================================================
echo Test de connectivité HTTP...
echo ============================================================
echo.

timeout /t 3 /nobreak
powershell -Command "try { $response = Invoke-WebRequest -Uri 'http://localhost:8080/' -UseBasicParsing; Write-Host 'Status: ' $response.StatusCode 'OK' -ForegroundColor Green } catch { Write-Host 'Erreur: ' $_.Exception.Message -ForegroundColor Red }"

echo.
echo ============================================================
echo Démarrage terminé!
echo ============================================================
echo.
echo Accès aux services:
echo   Web Intranet: http://localhost:8080
echo   PostgreSQL:   localhost:5432
echo   Redis:        localhost:6379
echo.
pause
