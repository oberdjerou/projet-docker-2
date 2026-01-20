@echo off
REM Mini-SI d'Entreprise - Script de Démarrage Rapide
echo.
echo ==========================================
echo  Mini-SI d'Entreprise - Démarrage
echo ==========================================
echo.

REM Vérifier que Docker est installé
docker -v >nul 2>&1
if errorlevel 1 (
    echo Erreur: Docker n'est pas installé
    pause
    exit /b 1
)

echo 1. Démarrage des services Docker...
docker-compose up -d

echo.
echo 2. Attente de l'initialisation (30 secondes)...
timeout /t 30

echo.
echo 3. Initialisation du système...
powershell -NoProfile -ExecutionPolicy Bypass -File ".\scripts\init.ps1"

echo.
echo ==========================================
echo  Démarrage terminé!
echo ==========================================
echo.
echo Services actifs:
docker-compose ps
echo.
echo 🌐 Accès:
echo    Panel Admin:   http://localhost:8080/admin.php (AdminPass789!@)
echo    Webmail:       http://localhost:8081
echo    Nextcloud:     http://localhost:8082
echo    API REST:      http://localhost:3000/api
echo.
echo ║  Web Intranet:    http://localhost:8080                  ║
echo ║  API Métiers:     http://localhost:3000/api              ║
echo ║  Health Check:    http://localhost:3000/health           ║
echo ║                                                            ║
echo ║  Employés:        7 pré-chargés ✅                        ║
echo ║  Admin:           Kouria Tasko                            ║
echo ║  DB:              PostgreSQL 15                           ║
echo ║  Cache:           Redis 7                                 ║
echo ║                                                            ║
echo ║  Configuration:   .env                                    ║
echo ║  Documentation:   README.md, DEPLOYMENT_STATUS.md         ║
echo ║                                                            ║
echo ╚════════════════════════════════════════════════════════════╝
echo.
echo 🎉 Projet prêt pour DÉMONSTRATION!
echo.
echo Commandes utiles:
echo   - Voir les logs:      docker-compose -f docker-compose-essential.yml logs -f
echo   - Arrêter:            docker-compose -f docker-compose-essential.yml down
echo   - Redémarrer:         docker-compose -f docker-compose-essential.yml restart
echo   - Psql:               docker-compose -f docker-compose-essential.yml exec postgresql psql -U admin -d entreprise_db
echo.
pause
