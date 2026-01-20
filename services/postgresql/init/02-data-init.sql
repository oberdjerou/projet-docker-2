-- ===================================================================
-- MINI-SI D'ENTREPRISE - Initialisation Base de Données v2.0
-- ===================================================================
-- Admin: Kouria Tasko
-- Employés: Begeura Tasko, Oumar Berdjerou, Sokhna Khadija,
--           Ndeye Bineta Niang, Khadim Guèye, Mada Faye
-- ===================================================================

-- Créer les extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ===================================================================
-- TABLE: Départements
-- ===================================================================
CREATE TABLE IF NOT EXISTS departments (
  id SERIAL PRIMARY KEY,
  code VARCHAR(50) UNIQUE NOT NULL,
  name VARCHAR(255) NOT NULL,
  description TEXT,
  manager_id INTEGER,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ===================================================================
-- TABLE: Rôles/Postes
-- ===================================================================
CREATE TABLE IF NOT EXISTS roles (
  id SERIAL PRIMARY KEY,
  code VARCHAR(50) UNIQUE NOT NULL,
  name VARCHAR(255) NOT NULL,
  description TEXT,
  permissions JSONB DEFAULT '{}',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ===================================================================
-- TABLE: Employés
-- ===================================================================
CREATE TABLE IF NOT EXISTS employees (
  id SERIAL PRIMARY KEY,
  uuid UUID DEFAULT uuid_generate_v4() UNIQUE,
  firstname VARCHAR(100) NOT NULL,
  lastname VARCHAR(100) NOT NULL,
  email VARCHAR(255) UNIQUE NOT NULL,
  phone VARCHAR(20),
  position VARCHAR(255),
  department_id INTEGER REFERENCES departments(id),
  role_id INTEGER REFERENCES roles(id),
  is_admin BOOLEAN DEFAULT FALSE,
  is_active BOOLEAN DEFAULT TRUE,
  hire_date DATE,
  birth_date DATE,
  address TEXT,
  city VARCHAR(100),
  postal_code VARCHAR(10),
  country VARCHAR(100) DEFAULT 'Sénégal',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ===================================================================
-- TABLE: Projets
-- ===================================================================
CREATE TABLE IF NOT EXISTS projects (
  id SERIAL PRIMARY KEY,
  uuid UUID DEFAULT uuid_generate_v4() UNIQUE,
  name VARCHAR(255) NOT NULL,
  description TEXT,
  start_date DATE,
  end_date DATE,
  status VARCHAR(50) DEFAULT 'planning', -- planning, active, completed, cancelled
  manager_id INTEGER REFERENCES employees(id),
  department_id INTEGER REFERENCES departments(id),
  budget DECIMAL(12,2),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ===================================================================
-- TABLE: Tâches
-- ===================================================================
CREATE TABLE IF NOT EXISTS tasks (
  id SERIAL PRIMARY KEY,
  uuid UUID DEFAULT uuid_generate_v4() UNIQUE,
  title VARCHAR(255) NOT NULL,
  description TEXT,
  project_id INTEGER REFERENCES projects(id),
  assigned_to INTEGER REFERENCES employees(id),
  status VARCHAR(50) DEFAULT 'todo', -- todo, in_progress, review, completed, cancelled
  priority VARCHAR(20) DEFAULT 'normal', -- low, normal, high, critical
  due_date DATE,
  start_date DATE,
  completed_at TIMESTAMP,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ===================================================================
-- TABLE: Utilisateurs (pour authentification)
-- ===================================================================
CREATE TABLE IF NOT EXISTS users (
  id SERIAL PRIMARY KEY,
  uuid UUID DEFAULT uuid_generate_v4() UNIQUE,
  employee_id INTEGER UNIQUE REFERENCES employees(id),
  username VARCHAR(100) UNIQUE NOT NULL,
  email VARCHAR(255) UNIQUE NOT NULL,
  password_hash VARCHAR(255),
  is_admin BOOLEAN DEFAULT FALSE,
  is_active BOOLEAN DEFAULT TRUE,
  last_login TIMESTAMP,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ===================================================================
-- TABLE: Logs d'audit
-- ===================================================================
CREATE TABLE IF NOT EXISTS audit_logs (
  id SERIAL PRIMARY KEY,
  uuid UUID DEFAULT uuid_generate_v4() UNIQUE,
  user_id INTEGER REFERENCES users(id),
  action VARCHAR(100),
  table_name VARCHAR(100),
  record_id INTEGER,
  old_values JSONB,
  new_values JSONB,
  ip_address VARCHAR(50),
  user_agent TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ===================================================================
-- Insérer les données initiales
-- ===================================================================

-- 1. DÉPARTEMENTS
INSERT INTO departments (code, name, description) VALUES
('DIR', 'Direction', 'Direction générale'),
('IT', 'Informatique', 'Département Informatique et Systèmes'),
('HR', 'Ressources Humaines', 'Gestion des ressources humaines'),
('FIN', 'Finance', 'Département Finance et Comptabilité'),
('OP', 'Opérations', 'Département Opérations'),
('COMM', 'Communication', 'Département Communication et Marketing');

-- 2. RÔLES
INSERT INTO roles (code, name, description, permissions) VALUES
('ADMIN', 'Administrateur', 'Accès complet au système', '{"all": true}'),
('MGR', 'Manager', 'Gestion des employés et projets du département', '{"manage_employees": true, "manage_projects": true, "view_reports": true}'),
('EMPLOYEE', 'Employé', 'Accès aux tâches et documents', '{"view_own_tasks": true, "view_documents": true}'),
('GUEST', 'Invité', 'Accès limité en lecture', '{"view_public": true}');

-- 3. EMPLOYÉS

-- KOURIA TASKO - ADMIN
INSERT INTO employees (firstname, lastname, email, phone, position, department_id, role_id, is_admin, hire_date, birth_date, city, country)
VALUES ('Kouria', 'Tasko', 'kouria.tasko@entreprise.local', '+221771234567', 'Directeur Général', 1, 1, TRUE, '2020-01-15', '1980-03-22', 'Dakar', 'Sénégal');

-- BEGEURA TASKO - CHEF IT
INSERT INTO employees (firstname, lastname, email, phone, position, department_id, role_id, is_admin, hire_date, birth_date, city, country)
VALUES ('Begeura', 'Tasko', 'begeura.tasko@entreprise.local', '+221771234568', 'Chef Informatique', 2, 2, FALSE, '2019-06-01', '1985-07-15', 'Dakar', 'Sénégal');

-- OUMAR BERDJEROU - INGÉNIEUR SYSTEMS
INSERT INTO employees (firstname, lastname, email, phone, position, department_id, role_id, is_admin, hire_date, birth_date, city, country)
VALUES ('Oumar', 'Berdjerou', 'oumar.berdjerou@entreprise.local', '+221771234569', 'Ingénieur Systèmes', 2, 3, FALSE, '2021-02-10', '1990-11-28', 'Dakar', 'Sénégal');

-- SOKHNA KHADIJA - MANAGER RH
INSERT INTO employees (firstname, lastname, email, phone, position, department_id, role_id, is_admin, hire_date, birth_date, city, country)
VALUES ('Sokhna', 'Khadija', 'sokhna.khadija@entreprise.local', '+221771234570', 'Manager RH', 3, 2, FALSE, '2020-09-01', '1987-05-12', 'Dakar', 'Sénégal');

-- NDEYE BINETA NIANG - COMPTABLE
INSERT INTO employees (firstname, lastname, email, phone, position, department_id, role_id, is_admin, hire_date, birth_date, city, country)
VALUES ('Ndeye Bineta', 'Niang', 'ndeye.bineta.niang@entreprise.local', '+221771234571', 'Comptable', 4, 3, FALSE, '2021-03-15', '1988-09-20', 'Dakar', 'Sénégal');

-- KHADIM GUÈYE - RESPONSABLE OPÉRATIONS
INSERT INTO employees (firstname, lastname, email, phone, position, department_id, role_id, is_admin, hire_date, birth_date, city, country)
VALUES ('Khadim', 'Guèye', 'khadim.gueye@entreprise.local', '+221771234572', 'Responsable Opérations', 5, 2, FALSE, '2020-01-10', '1986-04-08', 'Dakar', 'Sénégal');

-- MADA FAYE - RESPONSABLE COMMUNICATION
INSERT INTO employees (firstname, lastname, email, phone, position, department_id, role_id, is_admin, hire_date, birth_date, city, country)
VALUES ('Mada', 'Faye', 'mada.faye@entreprise.local', '+221771234573', 'Responsable Communication', 6, 3, FALSE, '2021-05-20', '1992-12-03', 'Dakar', 'Sénégal');

-- 4. UTILISATEURS (pour authentification)
INSERT INTO users (employee_id, username, email, password_hash, is_admin) VALUES
(1, 'kouria_tasko', 'kouria.tasko@entreprise.local', crypt('AdminPass789!@', gen_salt('bf')), TRUE),
(2, 'begeura_tasko', 'begeura.tasko@entreprise.local', crypt('Pass123456!@', gen_salt('bf')), FALSE),
(3, 'oumar_berdjerou', 'oumar.berdjerou@entreprise.local', crypt('Pass123456!@', gen_salt('bf')), FALSE),
(4, 'sokhna_khadija', 'sokhna.khadija@entreprise.local', crypt('Pass123456!@', gen_salt('bf')), FALSE),
(5, 'ndeye_bineta', 'ndeye.bineta.niang@entreprise.local', crypt('Pass123456!@', gen_salt('bf')), FALSE),
(6, 'khadim_gueye', 'khadim.gueye@entreprise.local', crypt('Pass123456!@', gen_salt('bf')), FALSE),
(7, 'mada_faye', 'mada.faye@entreprise.local', crypt('Pass123456!@', gen_salt('bf')), FALSE);

-- 5. PROJETS
INSERT INTO projects (name, description, start_date, end_date, status, manager_id, department_id, budget) VALUES
('Transformation Digitale', 'Modernisation des systèmes informatiques', '2024-01-15', '2024-12-31', 'active', 2, 2, 50000.00),
('Restructuration RH', 'Reorganisation du département RH', '2024-02-01', '2024-06-30', 'active', 4, 3, 25000.00),
('Audit Financier 2024', 'Audit annuel des comptes', '2024-03-01', '2024-04-30', 'in_progress', 5, 4, 15000.00),
('Optimisation Opérationnelle', 'Amélioration des processus', '2024-01-20', '2024-09-30', 'active', 6, 5, 35000.00),
('Campagne Communication', 'Nouvelle identité visuelle', '2024-02-15', '2024-05-31', 'active', 7, 6, 20000.00);

-- 6. TÂCHES
INSERT INTO tasks (title, description, project_id, assigned_to, status, priority, due_date) VALUES
('Installation Serveurs', 'Installer les nouveaux serveurs Proxmox', 1, 3, 'in_progress', 'high', '2024-02-28'),
('Formation Docker', 'Former l''équipe IT à Docker', 1, 2, 'todo', 'high', '2024-03-15'),
('Recrutement', 'Embaucher 2 nouveaux développeurs', 2, 4, 'in_progress', 'high', '2024-03-31'),
('Vérification Comptes', 'Contrôler les écritures comptables', 3, 5, 'in_progress', 'normal', '2024-04-15'),
('Analyse Processus', 'Analyser les processus opérationnels', 4, 6, 'todo', 'normal', '2024-03-20'),
('Conception Logo', 'Créer le nouveau logo', 5, 7, 'in_progress', 'normal', '2024-03-10');

-- ===================================================================
-- Créer les indices pour améliorer les performances
-- ===================================================================
CREATE INDEX idx_employees_email ON employees(email);
CREATE INDEX idx_employees_department_id ON employees(department_id);
CREATE INDEX idx_employees_is_active ON employees(is_active);
CREATE INDEX idx_users_username ON users(username);
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_projects_status ON projects(status);
CREATE INDEX idx_tasks_assigned_to ON tasks(assigned_to);
CREATE INDEX idx_tasks_status ON tasks(status);
CREATE INDEX idx_tasks_project_id ON tasks(project_id);
CREATE INDEX idx_audit_logs_user_id ON audit_logs(user_id);
CREATE INDEX idx_audit_logs_created_at ON audit_logs(created_at);

-- ===================================================================
-- Créer les vues utiles
-- ===================================================================

-- Vue: Employés avec leurs départements
CREATE OR REPLACE VIEW v_employees_with_dept AS
SELECT 
  e.id,
  e.uuid,
  e.firstname,
  e.lastname,
  e.email,
  e.phone,
  e.position,
  e.is_admin,
  d.code as dept_code,
  d.name as dept_name
FROM employees e
LEFT JOIN departments d ON e.department_id = d.id
WHERE e.is_active = TRUE
ORDER BY e.lastname, e.firstname;

-- Vue: Projets actifs
CREATE OR REPLACE VIEW v_active_projects AS
SELECT 
  p.id,
  p.uuid,
  p.name,
  p.status,
  p.start_date,
  p.end_date,
  e.firstname || ' ' || e.lastname as manager_name,
  d.name as department_name
FROM projects p
LEFT JOIN employees e ON p.manager_id = e.id
LEFT JOIN departments d ON p.department_id = d.id
WHERE p.status IN ('planning', 'active');

-- Vue: Tâches avec assignations
CREATE OR REPLACE VIEW v_tasks_assigned AS
SELECT 
  t.id,
  t.uuid,
  t.title,
  t.status,
  t.priority,
  t.due_date,
  e.firstname || ' ' || e.lastname as assigned_to,
  p.name as project_name
FROM tasks t
LEFT JOIN employees e ON t.assigned_to = e.id
LEFT JOIN projects p ON t.project_id = p.id
ORDER BY t.priority DESC, t.due_date ASC;

-- ===================================================================
-- Fin de l'initialisation
-- ===================================================================
COMMIT;
