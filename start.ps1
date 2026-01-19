#!/usr/bin/env powershell

# =========================================
# Mini SI - Script de Démarrage Rapide
# =========================================

Write-Host "╔════════════════════════════════════════╗"
Write-Host "║    Mini SI - Système Entreprise       ║"
Write-Host "║    Docker Multi-Services              ║"
Write-Host "╚════════════════════════════════════════╝"
Write-Host ""

# Vérifier Docker
Write-Host "[*] Vérification de Docker..." -ForegroundColor Cyan
$dockerCheck = docker ps 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host "[✗] Docker n'est pas disponible!" -ForegroundColor Red
    Write-Host "Assurez-vous que Docker Desktop est installé et en cours d'exécution." -ForegroundColor Yellow
    exit 1
}
Write-Host "[✓] Docker est prêt" -ForegroundColor Green
Write-Host ""

# Démarrer les services
Write-Host "[*] Démarrage des services..." -ForegroundColor Cyan
docker-compose -f "docker-compose-basic.yml" down 2>&1 | Out-Null
docker-compose -f "docker-compose-basic.yml" up -d 2>&1

if ($LASTEXITCODE -ne 0) {
    Write-Host "[✗] Erreur lors du démarrage des services!" -ForegroundColor Red
    exit 1
}

Write-Host "[✓] Services démarrés!" -ForegroundColor Green
Write-Host ""

# Attendre que les services soient prêts
Write-Host "[*] Attente de l'initialisation des services..." -ForegroundColor Cyan
Start-Sleep -Seconds 10

# Vérifier le statut
Write-Host ""
Write-Host "[*] Statut des services:" -ForegroundColor Cyan
docker ps --format "table {{.Names}}`t{{.Status}}`t{{.Ports}}"
Write-Host ""

# Afficher les informations d'accès
Write-Host "╔════════════════════════════════════════╗" -ForegroundColor Green
Write-Host "║    SERVICES DISPONIBLES                ║" -ForegroundColor Green
Write-Host "╚════════════════════════════════════════╝" -ForegroundColor Green
Write-Host ""

Write-Host "🌐 Web Intranet (PHP 8.2 Apache)" -ForegroundColor Green
Write-Host "   URL: http://localhost:8080" -ForegroundColor Cyan
Write-Host ""

Write-Host "🗄️  PostgreSQL (Base de Données)" -ForegroundColor Green
Write-Host "   Serveur:  localhost:5432" -ForegroundColor Cyan
Write-Host "   Base:     entreprise_db" -ForegroundColor Cyan
Write-Host "   User:     admin" -ForegroundColor Cyan
Write-Host "   Password: SecurePass123!@" -ForegroundColor Cyan
Write-Host ""

Write-Host "⚡ Redis (Cache)" -ForegroundColor Green
Write-Host "   Serveur:   localhost:6379" -ForegroundColor Cyan
Write-Host "   Password:  RedisPass456!@" -ForegroundColor Cyan
Write-Host ""

Write-Host "╔════════════════════════════════════════╗" -ForegroundColor Magenta
Write-Host "║    COMMANDES UTILES                    ║" -ForegroundColor Magenta
Write-Host "╚════════════════════════════════════════╝" -ForegroundColor Magenta
Write-Host ""

Write-Host "Voir les logs:" -ForegroundColor Yellow
Write-Host "  docker-compose -f docker-compose-basic.yml logs -f" -ForegroundColor Gray
Write-Host ""

Write-Host "Arrêter les services:" -ForegroundColor Yellow
Write-Host "  docker-compose -f docker-compose-basic.yml down" -ForegroundColor Gray
Write-Host ""

Write-Host "Se connecter à PostgreSQL:" -ForegroundColor Yellow
Write-Host "  docker exec -it minisi-postgresql psql -U admin -d entreprise_db" -ForegroundColor Gray
Write-Host ""

Write-Host "Se connecter à Redis:" -ForegroundColor Yellow
Write-Host "  docker exec -it minisi-redis redis-cli -a RedisPass456!@" -ForegroundColor Gray
Write-Host ""

Write-Host "╔════════════════════════════════════════╗" -ForegroundColor Blue
Write-Host "║    FICHIERS IMPORTANTS                 ║" -ForegroundColor Blue
Write-Host "╚════════════════════════════════════════╝" -ForegroundColor Blue
Write-Host ""
Write-Host "  📄 STATUS.md              - Statut complet du projet"
Write-Host "  📄 QUICKSTART.md          - Guide de démarrage rapide"
Write-Host "  📄 DEPLOYMENT_SUCCESS.md  - Infos de déploiement"
Write-Host "  📄 TROUBLESHOOTING.md     - Dépannage"
Write-Host ""

Write-Host "✨ Le projet est prêt à l'emploi!" -ForegroundColor Green
Write-Host ""
Write-Host "Ouvrez: http://localhost:8080 dans votre navigateur!" -ForegroundColor Green
Write-Host ""
