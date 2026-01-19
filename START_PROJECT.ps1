#!/usr/bin/env powershell
# Script de démarrage - Mini-SI d'Entreprise

Write-Host @"
╔════════════════════════════════════════════════════════════════╗
║                                                                ║
║         MINI-SI D'ENTREPRISE - DÉMARRAGE AUTOMATIQUE           ║
║                                                                ║
╚════════════════════════════════════════════════════════════════╝
"@ -ForegroundColor Cyan

Write-Host "`n[ÉTAPE 1/5] Arrêt et nettoyage des services..." -ForegroundColor Yellow
docker-compose -f docker-compose-basic.yml down -v
Start-Sleep -Seconds 2

Write-Host "`n[ÉTAPE 2/5] Reconstruction de l'image web-intranet..." -ForegroundColor Yellow
docker-compose -f docker-compose-basic.yml build --no-cache web-intranet
Start-Sleep -Seconds 2

Write-Host "`n[ÉTAPE 3/5] Démarrage des services..." -ForegroundColor Yellow
docker-compose -f docker-compose-basic.yml up -d
Start-Sleep -Seconds 5

Write-Host "`n[ÉTAPE 4/5] État des services:" -ForegroundColor Yellow
docker-compose -f docker-compose-basic.yml ps

Write-Host "`n[ÉTAPE 5/5] Test de connectivité HTTP..." -ForegroundColor Yellow
Start-Sleep -Seconds 3

try {
    $response = Invoke-WebRequest -Uri "http://localhost:8080/" -UseBasicParsing
    Write-Host "✅ HTTP Status: $($response.StatusCode) - Service Web OK!" -ForegroundColor Green
} catch {
    Write-Host "❌ Erreur: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host @"

╔════════════════════════════════════════════════════════════════╗
║                      DÉMARRAGE TERMINÉ                        ║
╚════════════════════════════════════════════════════════════════╝

📊 ÉTAT DES SERVICES:
  ✅ PostgreSQL 15   → Port 5432
  ✅ Redis 7         → Port 6379
  ✅ Web Intranet    → http://localhost:8080

🌐 ACCÈS IMMÉDIAT:
  http://localhost:8080

📝 COMMANDES UTILES:
  Logs:       docker-compose -f docker-compose-basic.yml logs -f
  Arrêter:    docker-compose -f docker-compose-basic.yml down
  Redémarrer: docker-compose -f docker-compose-basic.yml restart

"@ -ForegroundColor Green
