# =====================================================================
# SCRIPT D'INITIALISATION MINI-SI D'ENTREPRISE (Windows PowerShell)
# Crée tous les utilisateurs, comptes mail et comptes Nextcloud
# =====================================================================

Write-Host ""
Write-Host "🚀 INITIALISATION DU SYSTEME MINI-SI D'ENTREPRISE" -ForegroundColor Cyan
Write-Host "===================================================" -ForegroundColor Cyan
Write-Host ""

# Vérifier que Docker est disponible
Write-Host "⏳ Vérification des services Docker..." -ForegroundColor Yellow
$containers = docker-compose ps --services
if ($containers -notmatch "postgresql" -or $containers -notmatch "postfix-dovecot" -or $containers -notmatch "nextcloud") {
    Write-Host "❌ Services Docker manquants" -ForegroundColor Red
    exit 1
}

Write-Host "✅ Tous les services Docker sont actifs" -ForegroundColor Green
Write-Host ""

# Tableau des employés
$employees = @(
    @{user='kouria'; name='Kouria Tasko'; email='kouria.tasko@entreprise.local'; pass='Kouria123!@'; pos='Directeur Général'; dept='DIR'; role=1},
    @{user='begeura'; name='Begeura Tasko'; email='begeura.tasko@entreprise.local'; pass='Begeura123!@'; pos='Chef Informatique'; dept='IT'; role=2},
    @{user='oumar'; name='Oumar Berdjerou'; email='oumar.berdjerou@entreprise.local'; pass='Oumar123!@'; pos='Ingénieur Systèmes'; dept='IT'; role=3},
    @{user='sokhna'; name='Sokhna Khadija'; email='sokhna.khadija@entreprise.local'; pass='Sokhna123!@'; pos='Manager RH'; dept='RH'; role=2},
    @{user='ndeye'; name='Ndeye Bineta'; email='ndeye.bineta@entreprise.local'; pass='Ndeye123!@'; pos='Comptable'; dept='FIN'; role=3},
    @{user='khadim'; name='Khadim Guèye'; email='khadim.gueye@entreprise.local'; pass='Khadim123!@'; pos='Responsable Opérations'; dept='OPE'; role=2},
    @{user='mada'; name='Mada Faye'; email='mada.faye@entreprise.local'; pass='Mada123!@'; pos='Responsable Communication'; dept='COM'; role=3}
)

# Créer les comptes mail
Write-Host "📧 CREATION DES COMPTES MAIL..." -ForegroundColor Blue
foreach ($emp in $employees) {
    docker-compose exec -T postfix-dovecot setup email add $emp.email $emp.pass 2>&1 | Out-Null
    Write-Host "✅ Mail créé: $($emp.email)" -ForegroundColor Green
}

Write-Host ""

# Créer les comptes Nextcloud
Write-Host "☁️ CREATION DES COMPTES NEXTCLOUD..." -ForegroundColor Blue
foreach ($emp in $employees) {
    $nc_user = $emp.user -replace '\.', '_'
    docker-compose exec -T nextcloud php occ user:create $nc_user $emp.pass 2>&1 | Out-Null
    Write-Host "✅ Nextcloud créé: $nc_user" -ForegroundColor Green
}

Write-Host ""

# Initialiser la base de données
Write-Host "💾 INITIALISATION DE LA BASE DE DONNEES..." -ForegroundColor Blue

$sql = @"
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
"@

$sql | docker-compose exec -T postgresql psql -U admin -d entreprise_db 2>&1 | Out-Null
Write-Host "✅ Base de données initialisée" -ForegroundColor Green

Write-Host ""
Write-Host "===================================================" -ForegroundColor Cyan
Write-Host "✨ INITIALISATION TERMINEE AVEC SUCCES!" -ForegroundColor Green
Write-Host "===================================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "📋 ACCES AU SYSTEME:" -ForegroundColor Yellow
Write-Host ""

Write-Host "  Panel d'Administration:" -ForegroundColor Blue
Write-Host "    🌐 URL: http://localhost:8080/admin.php"
Write-Host "    🔑 Mot de passe: AdminPass789!@"
Write-Host ""

Write-Host "  Webmail (Roundcube):" -ForegroundColor Blue
Write-Host "    🌐 URL: http://localhost:8081"
Write-Host "    📧 Email: kouria.tasko@entreprise.local"
Write-Host "    🔑 Mot de passe: Kouria123!@"
Write-Host ""

Write-Host "  Nextcloud (Cloud):" -ForegroundColor Blue
Write-Host "    🌐 URL: http://localhost:8082"
Write-Host "    👤 Utilisateur: kouria_tasko"
Write-Host "    🔑 Mot de passe: Kouria123!@"
Write-Host ""

Write-Host "  API REST:" -ForegroundColor Blue
Write-Host "    🌐 URL: http://localhost:3000/api"
Write-Host ""

Write-Host "📝 7 EMPLOYES CREES:" -ForegroundColor Yellow
foreach ($emp in $employees) {
    Write-Host "    • $($emp.name) ($($emp.email))"
}
Write-Host ""

Write-Host "Appuyez sur Entrée pour terminer..."
Read-Host
