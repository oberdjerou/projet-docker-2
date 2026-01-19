@echo off
REM ============================================================
REM MINI-SI D'ENTREPRISE - QUICK TEST SCRIPT
REM ============================================================
REM Ce script teste rapidement que tous les services fonctionnent

echo.
echo ╔════════════════════════════════════════════════════════════╗
echo ║     MINI-SI D'ENTREPRISE - TEST RAPIDE DES SERVICES       ║
echo ╚════════════════════════════════════════════════════════════╝
echo.

setlocal enabledelayedexpansion

REM ============================================================
REM 1. VERIFIER L'ETAT DES SERVICES
REM ============================================================
echo [1] Verification de l'etat des services...
echo.
docker-compose -f docker-compose-minimal.yml ps
echo.

REM ============================================================
REM 2. TESTER LES PORTS
REM ============================================================
echo.
echo [2] Test de connectivite aux ports...
echo.

REM Web Intranet
echo   - Web Intranet (8080)...
powershell -Command "try { $r = Invoke-WebRequest -Uri 'http://localhost:8080' -TimeoutSec 5 -ErrorAction Stop; Write-Host '     OK' -ForegroundColor Green } catch { Write-Host '     ERROR' -ForegroundColor Red }"

REM API Health
echo   - API Health (3000)...
powershell -Command "try { $r = Invoke-WebRequest -Uri 'http://localhost:3000/health' -TimeoutSec 5 -ErrorAction Stop; Write-Host '     OK' -ForegroundColor Green } catch { Write-Host '     ERROR' -ForegroundColor Red }"

REM PostgreSQL
echo   - PostgreSQL (5432)...
powershell -Command "try { $c = docker-compose -f docker-compose-minimal.yml exec -T postgresql pg_isready -U admin | Out-String; if ($c -contains 'accepting') { Write-Host '     OK' -ForegroundColor Green } else { Write-Host '     ERROR' -ForegroundColor Red } } catch { Write-Host '     ERROR' -ForegroundColor Red }"

REM Redis
echo   - Redis (6379)...
powershell -Command "try { $c = docker-compose -f docker-compose-minimal.yml exec -T redis redis-cli ping | Out-String; if ($c -contains 'PONG') { Write-Host '     OK' -ForegroundColor Green } else { Write-Host '     ERROR' -ForegroundColor Red } } catch { Write-Host '     ERROR' -ForegroundColor Red }"

echo.

REM ============================================================
REM 3. AFFICHER LES INFORMATIONS IMPORTANTES
REM ============================================================
echo [3] Informations de connexion:
echo.
echo   Web Intranet:   http://localhost:8080
echo   API REST:       http://localhost:3000/api
echo   API Health:     http://localhost:3000/health
echo.
echo   PostgreSQL:     localhost:5432
echo   Redis:          localhost:6379
echo.
echo   User/Password:  admin / SecurePass123!@
echo   Redis Password: RedisPass456!@
echo.

REM ============================================================
REM 4. AFFICHER LES LOGS RECENTS
REM ============================================================
echo [4] Logs recents (dernieres 5 lignes par service):
echo.
echo   PostgreSQL:
docker-compose -f docker-compose-minimal.yml logs postgresql | powershell -Command "Get-Content | Select-Object -Last 2" || echo     (no logs yet)
echo.
echo   Redis:
docker-compose -f docker-compose-minimal.yml logs redis | powershell -Command "Get-Content | Select-Object -Last 2" || echo     (no logs yet)
echo.
echo   Web Intranet:
docker-compose -f docker-compose-minimal.yml logs web-intranet | powershell -Command "Get-Content | Select-Object -Last 2" || echo     (no logs yet)
echo.
echo   API Metiers:
docker-compose -f docker-compose-minimal.yml logs api-metiers | powershell -Command "Get-Content | Select-Object -Last 2" || echo     (no logs yet)
echo.

REM ============================================================
REM RESUME
REM ============================================================
echo.
echo ╔════════════════════════════════════════════════════════════╗
echo ║                     TEST COMPLETE                          ║
echo ╚════════════════════════════════════════════════════════════╝
echo.
echo Si tous les tests sont verts (OK), le systeme est operationnel!
echo.
echo Prochaine etape: Ouvrez DEMARRAGE_FINAL.md
echo.
pause
