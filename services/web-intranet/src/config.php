<?php
/**
 * Configuration de la Mini-SI d'Entreprise
 */

// Base de données PostgreSQL
define('DB_HOST', 'postgresql');
define('DB_NAME', 'entreprise_db');
define('DB_USER', 'admin');
define('DB_PASS', 'SecurePass123!@');

// Services
define('MAIL_HOST', 'postfix-dovecot');
define('MAIL_IMAP_PORT', 143);
define('MAIL_SMTP_PORT', 587);

define('NEXTCLOUD_HOST', 'nextcloud');
define('NEXTCLOUD_URL', 'http://localhost:8082');

define('API_HOST', 'api-metiers');
define('API_PORT', 3000);

// Admin
define('ADMIN_PASSWORD', 'AdminPass789!@');
define('ADMIN_EMAIL', 'kouria.tasko@entreprise.local');

// Locale
define('TIMEZONE', 'Africa/Dakar');
date_default_timezone_set(TIMEZONE);
