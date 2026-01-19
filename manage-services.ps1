#!/usr/bin/env pwsh

<#
.SYNOPSIS
    Script de gestion du projet Mini SI - Docker
.DESCRIPTION
    Facilite le démarrage, arrêt et monitoring des services Docker
.EXAMPLE
    .\manage-services.ps1 -Action start
    .\manage-services.ps1 -Action status
    .\manage-services.ps1 -Action logs
#>

param(
    [ValidateSet('start', 'stop', 'restart', 'status', 'logs', 'clean')]
    [string]$Action = 'status'
)

# Configuration
$dockerComposeFile = "docker-compose-basic.yml"
$projectName = "minisi"

# Couleurs
$Green = "`e[32m"
$Red = "`e[31m"
$Yellow = "`e[33m"
$Blue = "`e[34m"
$Reset = "`e[0m"

function Show-Header {
    Write-Host "$Blue" -NoNewline
    Write-Host "╔════════════════════════════════════════╗"
    Write-Host "║  Mini SI - Gestionnaire de Services   ║"
    Write-Host "╚════════════════════════════════════════╝"
    Write-Host "$Reset"
}

function Show-Status {
    Write-Host "`n$Blue[INFO]$Reset État des services`n"
    
    docker ps --filter "label=com.docker.compose.project=$projectName" `
        --format "table {{.Names}}`t{{.Status}}`t{{.Ports}}" 2>$null
    
    if ($LASTEXITCODE -ne 0) {
        Write-Host "$Yellow⚠ Aucun service actif$Reset"
        return $false
    }
    
    Write-Host "`n$Green✓ Services opérationnels$Reset"
    return $true
}

function Start-Services {
    Write-Host "`n$Blue[INFO]$Reset Démarrage des services..."
    docker-compose -f $dockerComposeFile up -d
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "$Green✓ Services démarrés avec succès$Reset`n"
        Start-Sleep -Seconds 5
        Show-Status
    } else {
        Write-Host "$Red✗ Erreur lors du démarrage$Reset"
        exit 1
    }
}

function Stop-Services {
    Write-Host "`n$Blue[INFO]$Reset Arrêt des services..."
    docker-compose -f $dockerComposeFile down
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "$Green✓ Services arrêtés$Reset"
    } else {
        Write-Host "$Red✗ Erreur lors de l'arrêt$Reset"
    }
}

function Restart-Services {
    Stop-Services
    Start-Sleep -Seconds 2
    Start-Services
}

function Show-Logs {
    Write-Host "`n$Blue[INFO]$Reset Affichage des logs (Ctrl+C pour quitter)...`n"
    docker-compose -f $dockerComposeFile logs -f
}

function Clean-Services {
    Write-Host "`n$Yellow⚠ ATTENTION: Cette action supprimera tous les conteneurs et données!$Reset"
    Write-Host "Êtes-vous sûr? (y/N): " -NoNewline
    $confirm = Read-Host
    
    if ($confirm -eq 'y') {
        Write-Host "$Blue[INFO]$Reset Suppression des services et données..."
        docker-compose -f $dockerComposeFile down -v
        Write-Host "$Green✓ Services nettoyés$Reset"
    } else {
        Write-Host "Opération annulée"
    }
}

function Show-Help {
    Write-Host @"
$Blue╔═══════════════════════════════════════════════╗$Reset
$Blue║  Commandes disponibles:                        ║$Reset
$Blue╚═══════════════════════════════════════════════╝$Reset

  $Green./manage-services.ps1 -Action start$Reset
    → Démarre tous les services

  $Green./manage-services.ps1 -Action stop$Reset
    → Arrête tous les services (données conservées)

  $Green./manage-services.ps1 -Action restart$Reset
    → Redémarre tous les services

  $Green./manage-services.ps1 -Action status$Reset
    → Affiche l'état des services

  $Green./manage-services.ps1 -Action logs$Reset
    → Affiche les logs en direct

  $Green./manage-services.ps1 -Action clean$Reset
    → Supprime tous les services et données

$Blue╔═══════════════════════════════════════════════╗$Reset
$Blue║  URLs d'accès:                                ║$Reset
$Blue╚═══════════════════════════════════════════════╝$Reset

  • Web Intranet: $Green http://localhost:8080 $Reset
  • PostgreSQL: $Green localhost:5432 $Reset
  • Redis: $Green localhost:6379 $Reset

"@
}

# Main
Show-Header

switch ($Action) {
    'start' { Start-Services }
    'stop' { Stop-Services }
    'restart' { Restart-Services }
    'status' { Show-Status | Out-Null }
    'logs' { Show-Logs }
    'clean' { Clean-Services }
    default { Show-Help }
}

Write-Host "`n"
