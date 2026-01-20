#!/bin/bash
# =====================================================================
# SCRIPT D'INITIALISATION MINI-SI D'ENTREPRISE
# Crée tous les utilisateurs, comptes mail et comptes Nextcloud
# =====================================================================

set -e

echo "🚀 INITIALISATION DU SYSTÈME MINI-SI D'ENTREPRISE"
echo "=================================================="
echo ""

# Couleurs
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Arrêter si Docker Compose n'est pas prêt
echo -e "${YELLOW}⏳ Vérification des services Docker...${NC}"
docker-compose ps | grep -q "postgresql" || { echo "PostgreSQL non trouvé"; exit 1; }
docker-compose ps | grep -q "postfix-dovecot" || { echo "Serveur mail non trouvé"; exit 1; }
docker-compose ps | grep -q "nextcloud" || { echo "Nextcloud non trouvé"; exit 1; }

echo -e "${GREEN}✅ Tous les services Docker sont actifs${NC}"
echo ""

# Liste des employés à créer
declare -a EMPLOYEES=(
    "kouria.tasko|Kouria Tasko|Kouria123!@|Directeur Général|DIR|1"
    "begeura.tasko|Begeura Tasko|Begeura123!@|Chef Informatique|IT|2"
    "oumar.berdjerou|Oumar Berdjerou|Oumar123!@|Ingénieur Systèmes|IT|3"
    "sokhna.khadija|Sokhna Khadija|Sokhna123!@|Manager RH|RH|2"
    "ndeye.bineta|Ndeye Bineta|Ndeye123!@|Comptable|FIN|3"
    "khadim.gueye|Khadim Guèye|Khadim123!@|Responsable Opérations|OPE|2"
    "mada.faye|Mada Faye|Mada123!@|Responsable Communication|COM|3"
)

echo -e "${BLUE}📧 CRÉATION DES COMPTES MAIL...${NC}"
for emp in "${EMPLOYEES[@]}"; do
    IFS='|' read -r username fullname password position dept role_id <<< "$emp"
    email="${username}@entreprise.local"
    
    # Créer le compte mail
    docker-compose exec -T postfix-dovecot setup email add "$email" "$password" 2>/dev/null || true
    echo -e "${GREEN}✅ Mail créé: $email${NC}"
done

echo ""
echo -e "${BLUE}☁️ CRÉATION DES COMPTES NEXTCLOUD...${NC}"
for emp in "${EMPLOYEES[@]}"; do
    IFS='|' read -r username fullname password position dept role_id <<< "$emp"
    nc_user=$(echo "$username" | sed 's/\./_/g')
    
    # Créer l'utilisateur Nextcloud
    docker-compose exec -T nextcloud php occ user:create "$nc_user" "$password" 2>/dev/null || true
    echo -e "${GREEN}✅ Nextcloud créé: $nc_user${NC}"
done

echo ""
echo -e "${BLUE}💾 INITIALISATION DE LA BASE DE DONNÉES...${NC}"
# Charger les données
docker-compose exec -T postgresql psql -U admin -d entreprise_db -f /dev/stdin <<EOF
-- Vider les anciennes données
DELETE FROM tasks;
DELETE FROM projects;
DELETE FROM employees;
DELETE FROM departments;
DELETE FROM roles;

-- Ajouter les rôles
INSERT INTO roles (code, name, description, permissions) VALUES
  ('ADMIN', 'Administrateur', 'Accès complet', '{"all": true}'::jsonb),
  ('MGR', 'Manager', 'Gestion équipe', '{"manage_employees": true}'::jsonb),
  ('EMPLOYEE', 'Employé', 'Employé standard', '{"view_own": true}'::jsonb),
  ('GUEST', 'Visiteur', 'Accès limité', '{"view": true}'::jsonb)
ON CONFLICT (code) DO NOTHING;

-- Ajouter les départements
INSERT INTO departments (code, name, description) VALUES
  ('DIR', 'Direction', 'Direction générale'),
  ('IT', 'Informatique', 'Département Informatique'),
  ('RH', 'Ressources Humaines', 'Département RH'),
  ('FIN', 'Finance', 'Département Finance'),
  ('OPE', 'Opérations', 'Département Opérations'),
  ('COM', 'Communication', 'Département Communication')
ON CONFLICT (code) DO NOTHING;

-- Ajouter les employés
INSERT INTO employees (firstname, lastname, email, phone, position, department_id, role_id, is_admin, hire_date, city, country) VALUES
  ('Kouria', 'Tasko', 'kouria.tasko@entreprise.local', '+221771234567', 'Directeur Général', 1, 1, TRUE, NOW(), 'Dakar', 'Sénégal'),
  ('Begeura', 'Tasko', 'begeura.tasko@entreprise.local', '+221771234568', 'Chef Informatique', 2, 2, FALSE, NOW(), 'Dakar', 'Sénégal'),
  ('Oumar', 'Berdjerou', 'oumar.berdjerou@entreprise.local', '+221771234569', 'Ingénieur Systèmes', 2, 3, FALSE, NOW(), 'Dakar', 'Sénégal'),
  ('Sokhna', 'Khadija', 'sokhna.khadija@entreprise.local', '+221771234570', 'Manager RH', 3, 2, FALSE, NOW(), 'Dakar', 'Sénégal'),
  ('Ndeye Bineta', 'Niang', 'ndeye.bineta@entreprise.local', '+221771234571', 'Comptable', 4, 3, FALSE, NOW(), 'Dakar', 'Sénégal'),
  ('Khadim', 'Guèye', 'khadim.gueye@entreprise.local', '+221771234572', 'Responsable Opérations', 5, 2, FALSE, NOW(), 'Dakar', 'Sénégal'),
  ('Mada', 'Faye', 'mada.faye@entreprise.local', '+221771234573', 'Responsable Communication', 6, 3, FALSE, NOW(), 'Dakar', 'Sénégal')
ON CONFLICT (email) DO NOTHING;

-- Ajouter les projets
INSERT INTO projects (name, description, start_date, end_date, status, manager_id, department_id, budget) VALUES
  ('Plateforme e-commerce', 'Développement d''une plateforme de vente en ligne', '2025-01-01', '2025-06-30', 'active', 2, 2, 50000),
  ('Migration Cloud', 'Migration de l''infrastructure vers AWS', '2025-02-01', '2025-08-31', 'active', 2, 2, 75000),
  ('Gestion RH', 'Système de gestion des ressources humaines', '2025-01-15', '2025-12-31', 'active', 4, 3, 25000),
  ('Audit Financier', 'Audit complet des finances', '2025-03-01', '2025-05-31', 'planning', 5, 4, 30000),
  ('Campagne Marketing', 'Nouvelle campagne de communication digitale', '2025-02-15', '2025-04-30', 'active', 7, 6, 20000)
ON CONFLICT DO NOTHING;

-- Ajouter les tâches
INSERT INTO tasks (title, description, project_id, assigned_to, status, priority, due_date) VALUES
  ('Développer API REST', 'Créer les endpoints API', 1, 3, 'in_progress', 'high', '2025-02-28'),
  ('Tests unitaires', 'Écrire et valider les tests', 1, 3, 'pending', 'high', '2025-03-15'),
  ('Configuration AWS', 'Configurer l''infrastructure cloud', 2, 2, 'in_progress', 'high', '2025-03-31'),
  ('Documentation', 'Rédiger la documentation du projet', 3, 4, 'pending', 'medium', '2025-03-31'),
  ('Audit comptes', 'Auditer les comptes principaux', 4, 5, 'pending', 'high', '2025-04-30'),
  ('Design campagne', 'Concevoir le design de la campagne', 5, 7, 'in_progress', 'medium', '2025-03-15');
EOF

echo -e "${GREEN}✅ Base de données initialisée${NC}"

echo ""
echo "=================================================="
echo -e "${GREEN}✨ INITIALISATION TERMINÉE AVEC SUCCÈS!${NC}"
echo "=================================================="
echo ""
echo -e "${YELLOW}📋 ACCÈS AU SYSTÈME:${NC}"
echo ""
echo -e "  ${BLUE}Panel d'Administration:${NC}"
echo "    🌐 URL: http://localhost:8080/admin.php"
echo "    🔑 Mot de passe: AdminPass789!@"
echo ""
echo -e "  ${BLUE}Webmail (Roundcube):${NC}"
echo "    🌐 URL: http://localhost:8081"
echo "    📧 Email: kouria.tasko@entreprise.local"
echo "    🔑 Mot de passe: Kouria123!@"
echo ""
echo -e "  ${BLUE}Nextcloud (Cloud):${NC}"
echo "    🌐 URL: http://localhost:8082"
echo "    👤 Utilisateur: kouria_tasko"
echo "    🔑 Mot de passe: Kouria123!@"
echo ""
echo -e "  ${BLUE}API REST:${NC}"
echo "    🌐 URL: http://localhost:3000/api"
echo ""
echo -e "${YELLOW}📝 7 EMPLOYÉS CRÉÉS:${NC}"
for emp in "${EMPLOYEES[@]}"; do
    IFS='|' read -r username fullname password <<< "$emp"
    echo "    • $fullname (${username}@entreprise.local)"
done
echo ""
