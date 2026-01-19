#!/bin/bash

# ================================================================
# MINI-SI D'ENTREPRISE - Script de Sauvegarde
# ================================================================

set -e

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR/.."

BACKUP_DIR="./backup"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
BACKUP_NAME="minisi_backup_${TIMESTAMP}"

# Couleurs
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}╔════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║    MINI-SI D'ENTREPRISE - Script de Sauvegarde             ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════════════════════╝${NC}"
echo

# Création du répertoire de sauvegarde
mkdir -p "$BACKUP_DIR/$BACKUP_NAME"

echo -e "${YELLOW}[*] Sauvegarde en cours: $BACKUP_NAME${NC}"
echo

# Sauvegarde PostgreSQL
echo -e "${YELLOW}[*] Sauvegarde PostgreSQL...${NC}"
docker-compose exec -T postgresql pg_dump \
    -U admin \
    entreprise_db > "$BACKUP_DIR/$BACKUP_NAME/postgresql_dump.sql" 2>/dev/null && \
    echo -e "${GREEN}[✓] PostgreSQL sauvegardé${NC}" || \
    echo -e "${RED}[!] Erreur lors de la sauvegarde PostgreSQL${NC}"

# Sauvegarde Redis
echo -e "${YELLOW}[*] Sauvegarde Redis...${NC}"
docker-compose exec -T redis redis-cli \
    -a "$(grep REDIS_PASSWORD .env | cut -d '=' -f 2)" \
    BGSAVE > /dev/null 2>&1 && \
    docker cp minisi-redis:/data/dump.rdb "$BACKUP_DIR/$BACKUP_NAME/redis_dump.rdb" 2>/dev/null && \
    echo -e "${GREEN}[✓] Redis sauvegardé${NC}" || \
    echo -e "${RED}[!] Erreur lors de la sauvegarde Redis${NC}"

# Sauvegarde des fichiers partagés
echo -e "${YELLOW}[*] Sauvegarde des fichiers partagés...${NC}"
cp -r ./shared/files "$BACKUP_DIR/$BACKUP_NAME/" 2>/dev/null && \
    echo -e "${GREEN}[✓] Fichiers sauvegardés${NC}" || \
    echo -e "${RED}[!] Erreur lors de la sauvegarde des fichiers${NC}"

# Sauvegarde des emails
echo -e "${YELLOW}[*] Sauvegarde des emails...${NC}"
cp -r ./shared/mail "$BACKUP_DIR/$BACKUP_NAME/" 2>/dev/null && \
    echo -e "${GREEN}[✓] Emails sauvegardés${NC}" || \
    echo -e "${RED}[!] Erreur lors de la sauvegarde des emails${NC}"

# Sauvegarde de la configuration
echo -e "${YELLOW}[*] Sauvegarde de la configuration...${NC}"
cp .env "$BACKUP_DIR/$BACKUP_NAME/.env.backup"
cp docker-compose.yml "$BACKUP_DIR/$BACKUP_NAME/"
echo -e "${GREEN}[✓] Configuration sauvegardée${NC}"

# Compression
echo -e "${YELLOW}[*] Compression de la sauvegarde...${NC}"
tar -czf "$BACKUP_DIR/${BACKUP_NAME}.tar.gz" -C "$BACKUP_DIR" "$BACKUP_NAME" 2>/dev/null && \
    rm -rf "$BACKUP_DIR/$BACKUP_NAME" && \
    echo -e "${GREEN}[✓] Sauvegarde compressée${NC}" || \
    echo -e "${RED}[!] Erreur lors de la compression${NC}"

echo
echo -e "${GREEN}╔════════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║          SAUVEGARDE COMPLÉTÉE !                            ║${NC}"
echo -e "${GREEN}╚════════════════════════════════════════════════════════════╝${NC}"
echo
echo -e "${BLUE}Fichier: ${BACKUP_NAME}.tar.gz${NC}"
echo -e "${BLUE}Taille: $(du -h "$BACKUP_DIR/${BACKUP_NAME}.tar.gz" | cut -f1)${NC}"
echo -e "${BLUE}Emplacement: $BACKUP_DIR/${BACKUP_NAME}.tar.gz${NC}"
echo

# Nettoyage des anciennes sauvegardes
echo -e "${YELLOW}[*] Nettoyage des anciennes sauvegardes...${NC}"
find "$BACKUP_DIR" -name "minisi_backup_*.tar.gz" -mtime +7 -delete
echo -e "${GREEN}[✓] Sauvegardes plus anciennes que 7 jours supprimées${NC}"
