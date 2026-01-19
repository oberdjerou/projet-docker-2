#!/bin/bash

# ================================================================
# MINI-SI D'ENTREPRISE - Script de Maintenance
# ================================================================

set -e

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR/.."

# Couleurs
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

show_menu() {
    echo -e "${BLUE}╔════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║    MINI-SI D'ENTREPRISE - Maintenance                      ║${NC}"
    echo -e "${BLUE}╚════════════════════════════════════════════════════════════╝${NC}"
    echo
    echo "1) Afficher le statut des services"
    echo "2) Voir les logs en temps réel"
    echo "3) Redémarrer un service"
    echo "4) Arrêter tous les services"
    echo "5) Démarrer tous les services"
    echo "6) Nettoyer les volumes non utilisés"
    echo "7) Exécuter une commande personnalisée"
    echo "8) Vérifier la santé des services"
    echo "9) Quitter"
    echo
}

check_health() {
    echo -e "${YELLOW}[*] Vérification de la santé des services...${NC}"
    echo
    
    # PostgreSQL
    echo -n "PostgreSQL: "
    if docker-compose exec -T postgresql pg_isready -U admin -d entreprise_db &> /dev/null; then
        echo -e "${GREEN}✓ OK${NC}"
    else
        echo -e "${RED}✗ ERREUR${NC}"
    fi
    
    # Redis
    echo -n "Redis: "
    if docker-compose exec -T redis redis-cli ping > /dev/null 2>&1; then
        echo -e "${GREEN}✓ OK${NC}"
    else
        echo -e "${RED}✗ ERREUR${NC}"
    fi
    
    # Web Intranet
    echo -n "Web Intranet: "
    if curl -s http://localhost:8080 > /dev/null 2>&1; then
        echo -e "${GREEN}✓ OK${NC}"
    else
        echo -e "${RED}✗ ERREUR${NC}"
    fi
    
    # API Métiers
    echo -n "API Métiers: "
    if curl -s http://localhost:3000/health > /dev/null 2>&1; then
        echo -e "${GREEN}✓ OK${NC}"
    else
        echo -e "${RED}✗ ERREUR${NC}"
    fi
    
    echo
}

while true; do
    show_menu
    read -p "Sélectionnez une option (1-9): " choice
    
    case $choice in
        1)
            echo
            docker-compose ps
            echo
            ;;
        2)
            echo
            read -p "Nom du service (ou Entrée pour tous): " service
            if [ -z "$service" ]; then
                docker-compose logs -f
            else
                docker-compose logs -f "$service"
            fi
            ;;
        3)
            echo
            read -p "Nom du service à redémarrer: " service
            if [ -z "$service" ]; then
                echo -e "${YELLOW}Service non spécifié${NC}"
            else
                echo -e "${YELLOW}[*] Redémarrage de $service...${NC}"
                docker-compose restart "$service"
                echo -e "${GREEN}[✓] Redémarrage terminé${NC}"
            fi
            echo
            ;;
        4)
            echo
            read -p "Êtes-vous sûr d'arrêter tous les services? (y/N): " confirm
            if [ "$confirm" = "y" ] || [ "$confirm" = "Y" ]; then
                docker-compose down
                echo -e "${GREEN}[✓] Services arrêtés${NC}"
            fi
            echo
            ;;
        5)
            echo
            echo -e "${YELLOW}[*] Démarrage des services...${NC}"
            docker-compose up -d
            echo -e "${GREEN}[✓] Services démarrés${NC}"
            echo
            ;;
        6)
            echo
            read -p "Êtes-vous sûr de nettoyer les volumes non utilisés? (y/N): " confirm
            if [ "$confirm" = "y" ] || [ "$confirm" = "Y" ]; then
                docker system prune -f
                docker volume prune -f
                echo -e "${GREEN}[✓] Nettoyage terminé${NC}"
            fi
            echo
            ;;
        7)
            echo
            read -p "Service: " service
            read -p "Commande: " command
            docker-compose exec -T "$service" bash -c "$command"
            echo
            ;;
        8)
            echo
            check_health
            read -p "Appuyez sur Entrée pour continuer..."
            ;;
        9)
            echo -e "${GREEN}Au revoir!${NC}"
            exit 0
            ;;
        *)
            echo -e "${RED}Option invalide${NC}"
            echo
            ;;
    esac
done
