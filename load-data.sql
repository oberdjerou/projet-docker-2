-- ===================================================================
-- INSERTION DES DONNÉES PROJET KOURIA
-- ===================================================================

-- Insérer les départements
INSERT INTO departments (code, name, description) VALUES
  ('DIR', 'Direction', 'Direction generale'),
  ('IT', 'Informatique', 'Département Informatique'),
  ('RH', 'Ressources Humaines', 'Département RH'),
  ('FIN', 'Finance', 'Département Finance'),
  ('OPE', 'Operations', 'Département Operations'),
  ('COM', 'Communication', 'Département Communication')
ON CONFLICT (code) DO NOTHING;

-- Insérer les rôles
INSERT INTO roles (code, name, description, permissions) VALUES
  ('ADMIN', 'Administrateur', 'Accès complet', '{"all": true}'::jsonb),
  ('MGR', 'Manager', 'Gestion équipe', '{"manage_employees": true}'::jsonb),
  ('EMPLOYEE', 'Employé', 'Employé standard', '{"view_own": true}'::jsonb),
  ('GUEST', 'Visiteur', 'Accès limité', '{"view": true}'::jsonb)
ON CONFLICT (code) DO NOTHING;

-- Supprimer les employés existants (pour éviter les doublons)
DELETE FROM employees WHERE lastname IN ('Tasko', 'Berdjerou', 'Khadija', 'Niang', 'Guèye', 'Faye');

-- Insérer les employés avec les prénoms et noms corrects
INSERT INTO employees (firstname, lastname, email, phone, position, department_id, role_id, is_admin, hire_date, city, country) VALUES
  ('Kouria', 'Tasko', 'kouria.tasko@entreprise.local', '+221771234567', 'Directeur Général', 1, 1, TRUE, '2020-01-15', 'Dakar', 'Sénégal'),
  ('Begeura', 'Tasko', 'begeura.tasko@entreprise.local', '+221771234568', 'Chef Informatique', 2, 2, FALSE, '2021-03-01', 'Dakar', 'Sénégal'),
  ('Oumar', 'Berdjerou', 'oumar.berdjerou@entreprise.local', '+221771234569', 'Ingénieur Systèmes', 2, 3, FALSE, '2021-06-15', 'Dakar', 'Sénégal'),
  ('Sokhna', 'Khadija', 'sokhna.khadija@entreprise.local', '+221771234570', 'Manager RH', 3, 2, FALSE, '2020-09-01', 'Dakar', 'Sénégal'),
  ('Ndeye Bineta', 'Niang', 'ndeye.bineta@entreprise.local', '+221771234571', 'Comptable', 4, 3, FALSE, '2022-01-10', 'Dakar', 'Sénégal'),
  ('Khadim', 'Guèye', 'khadim.gueye@entreprise.local', '+221771234572', 'Responsable Opérations', 5, 2, FALSE, '2021-11-01', 'Dakar', 'Sénégal'),
  ('Mada', 'Faye', 'mada.faye@entreprise.local', '+221771234573', 'Responsable Communication', 6, 3, FALSE, '2022-02-15', 'Dakar', 'Sénégal')
ON CONFLICT (email) DO NOTHING;

-- Insérer les projets
INSERT INTO projects (name, description, start_date, end_date, status, manager_id, department_id, budget) VALUES
  ('Plateforme e-commerce', 'De veloppement d''une plateforme de vente en ligne', '2025-01-01', '2025-06-30', 'active', 2, 2, 50000),
  ('Migration Cloud', 'Migration de l''infrastructure vers AWS', '2025-02-01', '2025-08-31', 'active', 2, 2, 75000),
  ('Projet RH', 'Gestion des ressources humaines', '2025-01-15', '2025-12-31', 'active', 4, 3, 25000),
  ('Audit Financier', 'Audit complet des finances', '2025-03-01', '2025-05-31', 'planning', 5, 4, 30000),
  ('Campagne Marketing', 'Nouvelle campagne de communication', '2025-02-15', '2025-04-30', 'active', 7, 6, 20000)
ON CONFLICT DO NOTHING;

-- Insérer les tâches
INSERT INTO tasks (title, description, project_id, assigned_to, status, priority, due_date) VALUES
  ('Developper API REST', 'Creer les endpoints API', 1, 3, 'in_progress', 'high', '2025-02-28'),
  ('Tests unitaires', 'Ecrire et valider les tests', 1, 3, 'pending', 'high', '2025-03-15'),
  ('Configuration AWS', 'Configurer l''infrastructure cloud', 2, 2, 'in_progress', 'high', '2025-03-31'),
  ('Documentation', 'Rediger la documentation du projet', 3, 4, 'pending', 'medium', '2025-03-31'),
  ('Audit comptes', 'Auditer les comptes principaux', 4, 5, 'pending', 'high', '2025-04-30'),
  ('Design campagne', 'Concevoir le design de la campagne', 5, 7, 'in_progress', 'medium', '2025-03-15');

-- Vérifier les données chargées
SELECT 'Employés chargés:' as info, COUNT(*) as count FROM employees;
SELECT 'Projets chargés:' as info, COUNT(*) as count FROM projects;
SELECT 'Tâches chargées:' as info, COUNT(*) as count FROM tasks;
