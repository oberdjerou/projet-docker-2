<?php
/**
 * MINI-SI D'ENTREPRISE
 * Portail Intranet Principal
 * 
 * Page d'accueil du système d'information
 */

// Headers de réponse
header('Content-Type: text/html; charset=UTF-8');
header('Cache-Control: no-cache, no-store, must-revalidate');
header('Pragma: no-cache');
header('Expires: 0');
header('X-Content-Type-Options: nosniff');

$page_title = "Intranet Entreprise - Portail Principal";
$company_name = getenv('DOMAIN') ?: 'MINISI ENTREPRISE';

// Configuration de la base de données
$db_config = [
    'host' => getenv('DB_HOST') ?: 'postgresql',
    'user' => getenv('DB_USER') ?: 'admin',
    'password' => getenv('DB_PASSWORD') ?: 'SecurePass123!@',
    'dbname' => getenv('DB_NAME') ?: 'entreprise_db',
];

// Connexion à la base de données
$db_connected = false;
$db_status = "Extension non disponible";
$db_error = "";

// Vérifier PDO PostgreSQL
if (extension_loaded('pdo')) {
    $db_status = "PDO chargé (PostgreSQL non connecté)";
    try {
        if (extension_loaded('pdo_pgsql')) {
            $pdo = new PDO(
                "pgsql:host={$db_config['host']};dbname={$db_config['dbname']}",
                $db_config['user'],
                $db_config['password'],
                [
                    PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION, 
                    PDO::ATTR_TIMEOUT => 30,  // Augmenté de 5 à 30 secondes pour démarrage lent
                    PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
                ]
            );
            $db_status = "Connecté";
            $db_connected = true;
        } else {
            $db_status = "PDO disponible mais pas pdo_pgsql";
        }
    } catch (PDOException $e) {
        $db_error = $e->getMessage();
        $db_status = "Erreur de connexion: " . substr($e->getMessage(), 0, 50) . "...";
        $db_connected = false;
    }
} else {
    $db_status = "PDO non disponible";
}

// Vérification Redis
$redis_host = getenv('REDIS_HOST') ?: 'redis';
$redis_password = getenv('REDIS_PASSWORD') ?: 'RedisPass456!@';
$redis_connected = false;
$redis_status = "Extension non disponible";

if (extension_loaded('redis')) {
    try {
        $redis = new Redis();
        $redis->connect($redis_host, 6379, 5);
        if (!empty($redis_password)) {
            $redis->auth($redis_password);
        }
        $redis_status = "Connecté";
        $redis_connected = true;
    } catch (Exception $e) {
        $redis_status = "Erreur: " . substr($e->getMessage(), 0, 40) . "...";
        $redis_connected = false;
    }
} else {
    $redis_status = "Extension Redis non installée";
}

// Vérification API
$api_host = getenv('API_HOST') ?: 'api-metiers';
$api_port = getenv('API_PORT') ?: '3000';
$api_url = "http://{$api_host}:{$api_port}";
$api_connected = false;
$api_status = "Inactif";

// Utiliser cURL pour une meilleure fiabilité
if (function_exists('curl_init')) {
    $ch = curl_init("{$api_url}/health");
    curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
    curl_setopt($ch, CURLOPT_TIMEOUT, 3);
    curl_setopt($ch, CURLOPT_CONNECTTIMEOUT, 2);
    $response = curl_exec($ch);
    $http_code = curl_getinfo($ch, CURLINFO_HTTP_CODE);
    curl_close($ch);
    
    if ($response !== false && $http_code == 200) {
        $api_status = "Actif";
        $api_connected = true;
    }
} else {
    // Fallback to file_get_contents
    try {
        $context = stream_context_create(['http' => ['timeout' => 3]]);
        $response = @file_get_contents("{$api_url}/health", false, $context);
        if ($response !== false) {
            $api_status = "Actif";
            $api_connected = true;
        }
    } catch (Exception $e) {
        $api_status = "Inactif";
        $api_connected = false;
    }
}

// Date actuelle
$current_date = date('l d F Y', time());
$current_time = date('H:i:s', time());
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta http-equiv="X-UA-Compatible" content="ie=edge">
    <title><?php echo htmlspecialchars($page_title); ?></title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        html, body {
            width: 100%;
            height: 100%;
        }
        
        body {
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', 'Roboto', 'Oxygen', 'Ubuntu', 'Cantarell', sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            padding: 20px;
            color: #333;
        }
        
        .container {
            max-width: 1200px;
            margin: 0 auto;
        }
        
        header {
            background: white;
            border-radius: 12px;
            padding: 40px;
            margin-bottom: 30px;
            box-shadow: 0 8px 32px rgba(0, 0, 0, 0.1);
        }
        
        header h1 {
            color: #667eea;
            margin-bottom: 10px;
            font-size: 36px;
            font-weight: 700;
        }
        
        header .subtitle {
            color: #666;
            font-size: 16px;
            margin-bottom: 15px;
        }
        
        header .datetime {
            color: #999;
            font-size: 13px;
            font-family: monospace;
        }
        
        .services-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
            gap: 24px;
            margin-bottom: 30px;
        }
        
        .service-card {
            background: white;
            border-radius: 12px;
            padding: 24px;
            box-shadow: 0 8px 32px rgba(0, 0, 0, 0.1);
            transition: all 0.3s cubic-bezier(0.34, 1.56, 0.64, 1);
            cursor: pointer;
            border: 2px solid transparent;
        }
        
        .service-card:hover {
            transform: translateY(-8px);
            box-shadow: 0 16px 48px rgba(102, 126, 234, 0.25);
            border-color: #667eea;
        }
        
        .service-card h3 {
            color: #667eea;
            margin-bottom: 12px;
            font-size: 22px;
            font-weight: 600;
        }
        
        .service-card p {
            color: #666;
            font-size: 14px;
            margin-bottom: 18px;
            line-height: 1.5;
        }
        
        .service-card a {
            display: inline-block;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 10px 20px;
            border-radius: 6px;
            text-decoration: none;
            font-size: 14px;
            font-weight: 600;
            transition: all 0.3s;
            border: none;
            cursor: pointer;
        }
        
        .service-card a:hover {
            transform: scale(1.05);
            box-shadow: 0 4px 12px rgba(102, 126, 234, 0.4);
        }
        
        .status-section {
            background: white;
            border-radius: 12px;
            padding: 30px;
            box-shadow: 0 8px 32px rgba(0, 0, 0, 0.1);
            margin-bottom: 30px;
        }
        
        .status-section h2 {
            color: #333;
            margin-bottom: 24px;
            font-size: 24px;
            font-weight: 700;
            border-bottom: 2px solid #f0f0f0;
            padding-bottom: 15px;
        }
        
        .status-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 20px;
        }
        
        .status-item {
            display: flex;
            flex-direction: column;
            padding: 16px;
            border-radius: 8px;
            background: #f9f9f9;
            border-left: 4px solid #ccc;
        }
        
        .status-item.connected {
            border-left-color: #28a745;
            background: #f0fdf4;
        }
        
        .status-item.disconnected {
            border-left-color: #dc3545;
            background: #fef2f2;
        }
        
        .status-label {
            color: #333;
            font-weight: 600;
            margin-bottom: 8px;
            font-size: 14px;
        }
        
        .status-badge {
            padding: 8px 12px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 600;
            display: inline-block;
            width: fit-content;
        }
        
        .status-badge.active {
            background: #d4edda;
            color: #155724;
        }
        
        .status-badge.inactive {
            background: #f8d7da;
            color: #721c24;
        }
        
        .status-detail {
            color: #666;
            font-size: 12px;
            margin-top: 6px;
            font-family: monospace;
        }
        
        footer {
            text-align: center;
            color: rgba(255, 255, 255, 0.9);
            margin-top: 40px;
            font-size: 14px;
        }
        
        footer p {
            margin: 5px 0;
        }
        
        .info-section {
            background: rgba(255, 255, 255, 0.1);
            border-radius: 8px;
            padding: 16px;
            color: white;
            margin-top: 20px;
            font-size: 13px;
        }
        
        @media (max-width: 768px) {
            header {
                padding: 20px;
            }
            
            header h1 {
                font-size: 24px;
            }
            
            .services-grid {
                grid-template-columns: 1fr;
            }
        }
    </style>
</head>
<body>
    <div class="container">
        <header>
            <h1>📊 Portail Intranet</h1>
            <div class="subtitle"><?php echo htmlspecialchars($company_name); ?> - Système d'Information Entièrement Conteneurisé</div>
            <div class="datetime">📅 <?php echo htmlspecialchars($current_date); ?> | 🕐 <?php echo htmlspecialchars($current_time); ?></div>
        </header>
        
        <div class="services-grid">
            <div class="service-card">
                <h3>� Administration</h3>
                <p>Panel admin: employés, projets, tâches</p>
                <a href="/admin.php">Accéder →</a>
            </div>
            
            <div class="service-card">
                <h3>�📧 Webmail</h3>
                <p>Interface Roundcube pour messagerie interne</p>
                <a href="http://localhost:8081" target="_blank" rel="noopener">Accéder →</a>
            </div>
            
            <div class="service-card">
                <h3>☁️ Nextcloud</h3>
                <p>Cloud privé pour partage de fichiers</p>
                <a href="http://localhost:8082" target="_blank" rel="noopener">Accéder →</a>
            </div>
            
            <div class="service-card">
                <h3>🔌 API Métiers</h3>
                <p>Interface API REST avec tous les endpoints</p>
                <a href="http://localhost:3000/api" target="_blank" rel="noopener">Accéder →</a>
            </div>
        </div>
        
        <div class="status-section">
            <h2>📊 Etat des Services</h2>
            <div class="status-grid">
                <div class="status-item <?php echo $db_connected ? 'connected' : 'disconnected'; ?>">
                    <span class="status-label">Base de Donnees PostgreSQL</span>
                    <span class="status-badge <?php echo $db_connected ? 'active' : 'inactive'; ?>">
                        <?php echo $db_connected ? 'CONNECTEE' : 'DECONNECTEE'; ?>
                    </span>
                    <div class="status-detail"><?php echo htmlspecialchars($db_status); ?></div>
                </div>
                
                <div class="status-item <?php echo $redis_connected ? 'connected' : 'disconnected'; ?>">
                    <span class="status-label">Cache Redis</span>
                    <span class="status-badge <?php echo $redis_connected ? 'active' : 'inactive'; ?>">
                        <?php echo $redis_connected ? 'CONNECTE' : 'INACTIF'; ?>
                    </span>
                    <div class="status-detail"><?php echo htmlspecialchars($redis_status); ?></div>
                </div>
                
                <div class="status-item connected">
                    <span class="status-label">Serveur Web Apache</span>
                    <span class="status-badge active">ACTIF</span>
                    <div class="status-detail">PHP 8.2.30 | Apache 2.4.66</div>
                </div>
                
                <div class="status-item <?php echo $api_connected ? 'connected' : 'disconnected'; ?>">
                    <span class="status-label">API Metiers Node.js</span>
                    <span class="status-badge <?php echo $api_connected ? 'active' : 'inactive'; ?>">
                        <?php echo $api_connected ? 'ACTIF' : 'INACTIF'; ?>
                    </span>
                    <div class="status-detail"><?php echo htmlspecialchars($api_status); ?> - Port 3000</div>
                </div>
            </div>
        </div>
        
        <footer>
            <div class="info-section">
                <p>✅ Services actifs et accessibles</p>
                <p>Mini-SI d'Entreprise Conteneurise | Version 1.0 | 2026</p>
            </div>
        </footer>
    </div>
</body>
</html>
