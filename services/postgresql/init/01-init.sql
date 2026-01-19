-- ================================================================
-- MINI-SI D'ENTREPRISE - Script d'Initialisation PostgreSQL
-- ================================================================

-- Création des tables de base

CREATE TABLE IF NOT EXISTS departments (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    manager_id INTEGER,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS employees (
    id SERIAL PRIMARY KEY,
    firstname VARCHAR(50) NOT NULL,
    lastname VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20),
    department_id INTEGER REFERENCES departments(id),
    position VARCHAR(100),
    hire_date DATE,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS projects (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    start_date DATE,
    end_date DATE,
    status VARCHAR(20) DEFAULT 'pending',
    manager_id INTEGER REFERENCES employees(id),
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS tasks (
    id SERIAL PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    description TEXT,
    project_id INTEGER REFERENCES projects(id),
    assigned_to INTEGER REFERENCES employees(id),
    status VARCHAR(20) DEFAULT 'todo',
    priority VARCHAR(10) DEFAULT 'medium',
    due_date DATE,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS audit_logs (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES employees(id),
    action VARCHAR(50),
    table_name VARCHAR(50),
    record_id INTEGER,
    old_values JSONB,
    new_values JSONB,
    created_at TIMESTAMP DEFAULT NOW()
);

-- Création des index
CREATE INDEX idx_employees_department ON employees(department_id);
CREATE INDEX idx_employees_email ON employees(email);
CREATE INDEX idx_projects_status ON projects(status);
CREATE INDEX idx_tasks_project ON tasks(project_id);
CREATE INDEX idx_tasks_assigned_to ON tasks(assigned_to);
CREATE INDEX idx_tasks_status ON tasks(status);
CREATE INDEX idx_audit_logs_user ON audit_logs(user_id);
CREATE INDEX idx_audit_logs_created ON audit_logs(created_at);

-- Insertion de données de démonstration
INSERT INTO departments (name, description) VALUES
    ('Direction', 'Direction générale de l''entreprise'),
    ('Informatique', 'Département des technologies'),
    ('Ressources Humaines', 'Gestion du personnel'),
    ('Ventes', 'Équipe commerciale'),
    ('Support Client', 'Support technique et commercial')
ON CONFLICT (name) DO NOTHING;

INSERT INTO employees (firstname, lastname, email, department_id, position) VALUES
    ('Jean', 'Dupont', 'jean.dupont@entreprise.local', 1, 'Directeur Général'),
    ('Marie', 'Martin', 'marie.martin@entreprise.local', 2, 'Responsable IT'),
    ('Pierre', 'Bernard', 'pierre.bernard@entreprise.local', 3, 'Responsable RH'),
    ('Sophie', 'Dubois', 'sophie.dubois@entreprise.local', 4, 'Manager Ventes'),
    ('Luc', 'Moreau', 'luc.moreau@entreprise.local', 5, 'Support Tier 2')
ON CONFLICT (email) DO NOTHING;

-- Commit
COMMIT;
