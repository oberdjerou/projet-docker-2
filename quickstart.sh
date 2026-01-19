#!/bin/bash

# ================================================================
# Quick Start Script for MINISI Enterprise System
# ================================================================

set -e

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${BLUE}"
echo "╔════════════════════════════════════════════════════════════╗"
echo "║    MINI-SI D'ENTREPRISE - Quick Start                      ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo -e "${NC}"

# Check Docker
if ! command -v docker &> /dev/null; then
    echo -e "${RED}✗ Docker is not installed${NC}"
    echo "Please install Docker Desktop from https://www.docker.com/products/docker-desktop/"
    exit 1
fi

echo -e "${GREEN}✓ Docker found${NC}"
docker --version

# Check Docker Compose
if ! docker compose version &> /dev/null 2>&1 && ! command -v docker-compose &> /dev/null; then
    echo -e "${RED}✗ Docker Compose is not installed${NC}"
    exit 1
fi

echo -e "${GREEN}✓ Docker Compose found${NC}"

echo
echo -e "${YELLOW}Starting services...${NC}"
docker-compose up -d

echo -e "${GREEN}Services started!${NC}"

echo
echo "Waiting for services to be ready..."
sleep 10

echo
echo -e "${BLUE}╔════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║              DEPLOYMENT SUCCESSFUL! ✓                      ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════════════════════╝${NC}"
echo

echo -e "${YELLOW}Access URLs:${NC}"
echo "  • Intranet Web    : http://localhost:8080"
echo "  • API Métiers     : http://localhost:3000"
echo "  • Webmail         : http://localhost:8081"
echo "  • Nextcloud       : http://localhost:8082"
echo

echo -e "${YELLOW}Default Credentials:${NC}"
echo "  • Nextcloud       : nextadmin / NextcloudPass123!@"
echo "  • Database        : admin / SecurePass123!@"
echo

echo -e "${YELLOW}Useful Commands:${NC}"
echo "  • View services   : docker-compose ps"
echo "  • View logs       : docker-compose logs -f"
echo "  • Stop services   : docker-compose down"
echo "  • Maintenance     : ./scripts/maintenance.sh"
echo "  • Backup          : ./scripts/backup.sh"
echo
