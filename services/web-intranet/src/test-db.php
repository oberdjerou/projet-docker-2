<?php
/**
 * Script de test de connexion à PostgreSQL
 */

echo "=== Test de Connexion PostgreSQL ===\n";
echo "Date: " . date('Y-m-d H:i:s') . "\n\n";

// Configuration
$db_config = [
    'host' => getenv('DB_HOST') ?: 'postgresql',
    'port' => '5432',
    'user' => getenv('DB_USER') ?: 'admin',
    'password' => getenv('DB_PASSWORD') ?: 'SecurePass123!@',
    'dbname' => getenv('DB_NAME') ?: 'entreprise_db',
];

echo "Configuration:\n";
echo "  Host: " . $db_config['host'] . "\n";
echo "  Port: " . $db_config['port'] . "\n";
echo "  User: " . $db_config['user'] . "\n";
echo "  Database: " . $db_config['dbname'] . "\n\n";

// Test PDO disponible
echo "Vérification des extensions:\n";
echo "  PDO: " . (extension_loaded('pdo') ? "✓ Chargé" : "✗ Non chargé") . "\n";
echo "  pdo_pgsql: " . (extension_loaded('pdo_pgsql') ? "✓ Chargé" : "✗ Non chargé") . "\n";
echo "  curl: " . (function_exists('curl_init') ? "✓ Disponible" : "✗ Non disponible") . "\n\n";

// Test de connexion
echo "Test de connexion:\n";

try {
    $dsn = "pgsql:host={$db_config['host']};port={$db_config['port']};dbname={$db_config['dbname']}";
    echo "  DSN: $dsn\n";
    
    $pdo = new PDO(
        $dsn,
        $db_config['user'],
        $db_config['password'],
        [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_TIMEOUT => 10,
        ]
    );
    
    echo "  ✓ Connexion réussie!\n\n";
    
    // Récupérer la version
    $stmt = $pdo->query('SELECT version()');
    $version = $stmt->fetchColumn();
    echo "Version PostgreSQL:\n  $version\n";
    
} catch (PDOException $e) {
    echo "  ✗ Erreur de connexion:\n";
    echo "    Code: " . $e->getCode() . "\n";
    echo "    Message: " . $e->getMessage() . "\n\n";
    
    // Analyser l'erreur
    if (strpos($e->getMessage(), 'SQLSTATE[08006]') !== false) {
        echo "  → Erreur SQLSTATE[08006]: Impossible de se connecter au serveur\n";
        echo "  Possibles solutions:\n";
        echo "    1. Vérifier que le serveur PostgreSQL écoute sur le port 5432\n";
        echo "    2. Vérifier la résolution DNS du hostname '{$db_config['host']}'\n";
        echo "    3. Vérifier les credentials (user/password)\n";
        echo "    4. Vérifier les logs PostgreSQL\n";
    }
}

echo "\n=== Fin du test ===\n";
?>
