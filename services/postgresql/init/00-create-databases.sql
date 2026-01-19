-- ================================================================
-- MINI-SI D'ENTREPRISE - Création des bases de données
-- Ce script s'exécute en premier (00-)
-- ================================================================

-- Base de données pour Nextcloud
SELECT 'CREATE DATABASE nextcloud_db'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'nextcloud_db')\gexec

-- Base de données pour Roundcube (si nécessaire)
SELECT 'CREATE DATABASE roundcube_db'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'roundcube_db')\gexec

-- Accorder les privilèges
GRANT ALL PRIVILEGES ON DATABASE nextcloud_db TO admin;
GRANT ALL PRIVILEGES ON DATABASE roundcube_db TO admin;
