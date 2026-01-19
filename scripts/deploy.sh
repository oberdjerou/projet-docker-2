#!/bin/bash

# ================================================================
# MINI-SI D'ENTREPRISE - Script de Déploiement
# ================================================================

set -e

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"

# Couleurs
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}╔════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║    MINI-SI D'ENTREPRISE - Script de Déploiement            ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════════════════════╝${NC}"
echo

# Vérification de Docker
echo -e "${YELLOW}[*] Vérification de Docker...${NC}"
if ! command -v docker &> /dev/null; then
    echo -e "${RED}[!] Docker n'est pas installé${NC}"
    exit 1
fi
echo -e "${GREEN}[✓] Docker trouvé: $(docker --version)${NC}"

if ! command -v docker-compose &> /dev/null && ! docker compose version &> /dev/null; then
    echo -e "${RED}[!] Docker Compose n'est pas installé${NC}"
    exit 1
fi
echo -e "${GREEN}[✓] Docker Compose trouvé${NC}"
echo

# Vérification des fichiers de configuration
echo -e "${YELLOW}[*] Vérification des fichiers de configuration...${NC}"
if [ ! -f .env ]; then
    echo -e "${RED}[!] Fichier .env manquant${NC}"
    exit 1
fi
echo -e "${GREEN}[✓] Fichier .env trouvé${NC}"

if [ ! -f docker-compose.yml ]; then
    echo -e "${RED}[!] Fichier docker-compose.yml manquant${NC}"
    exit 1
fi
echo -e "${GREEN}[✓] Fichier docker-compose.yml trouvé${NC}"
echo

# Arrêt des conteneurs existants
echo -e "${YELLOW}[*] Arrêt des conteneurs existants...${NC}"
docker-compose down 2>/dev/null || true
echo -e "${GREEN}[✓] Conteneurs arrêtés${NC}"
echo

# Build des images
echo -e "${YELLOW}[*] Construction des images Docker...${NC}"
docker-compose build --no-cache
echo -e "${GREEN}[✓] Images construites${NC}"
echo

# Démarrage des services
echo -e "${YELLOW}[*] Démarrage des services...${NC}"
docker-compose up -d
echo -e "${GREEN}[✓] Services démarrés${NC}"
echo

# Attendre que les services soient prêts
echo -e "${YELLOW}[*] Attente du démarrage complet des services...${NC}"
sleep 10

# Vérification de la santé
echo -e "${YELLOW}[*] Vérification de la santé des services...${NC}"
echo

echo -e "${BLUE}État des services:${NC}"
docker-compose ps

echo
echo -e "${GREEN}╔════════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║              DÉPLOIEMENT RÉUSSI !                          ║${NC}"
echo -e "${GREEN}╚════════════════════════════════════════════════════════════╝${NC}"
echo
echo -e "${BLUE}Services accessibles:${NC}"
echo "  • Intranet Web    : http://localhost:8080"
echo "  • API Métiers     : http://localhost:3000"
echo "  • Webmail         : http://localhost:8081"
echo "  • Nextcloud       : http://localhost:8082"
echo "  • PostgreSQL      : localhost:5432"
echo "  • Redis           : localhost:6379"
echo
echo -e "${BLUE}Credentials par défaut:${NC}"
echo "  • Admin Email     : admin@entreprise.local"
echo "  • DB User         : admin"
echo "  • Nextcloud User  : nextadmin"
echo
echo -e "${YELLOW}Commandes utiles:${NC}"
echo "  • Voir les logs   : docker-compose logs -f [service]"
echo "  • Arrêter         : docker-compose down"
echo "  • Restart         : docker-compose restart"
echo
