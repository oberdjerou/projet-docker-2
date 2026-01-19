const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const morgan = require('morgan');
const compression = require('compression');
const { Pool } = require('pg');
const redis = require('redis');
require('dotenv').config();

const app = express();
const port = process.env.PORT || 3000;

// Middleware
app.use(helmet());
app.use(compression());
app.use(morgan('combined'));
app.use(cors());
app.use(express.json());

// Configuration PostgreSQL
const pool = new Pool({
    user: process.env.DB_USER,
    password: process.env.DB_PASSWORD,
    host: process.env.DB_HOST,
    port: 5432,
    database: process.env.DB_NAME,
});

// Configuration Redis
const redisClient = redis.createClient({
    host: process.env.REDIS_HOST,
    port: 6379,
    password: process.env.REDIS_PASSWORD,
});

// Gestion des connexions
pool.on('error', (err) => {
    console.error('Erreur PostgreSQL non attendue:', err);
});

redisClient.on('error', (err) => {
    console.error('Erreur Redis:', err);
});

// Template HTML commun
function generateHTML(title, icon, data, columns) {
    const jsonData = JSON.stringify(data, null, 2);
    let tableHTML = '';
    
    if (data.data && Array.isArray(data.data) && data.data.length > 0) {
        const headers = columns || Object.keys(data.data[0]);
        tableHTML = `
            <table>
                <thead><tr>${headers.map(h => `<th>${h}</th>`).join('')}</tr></thead>
                <tbody>${data.data.map(row => 
                    `<tr>${headers.map(h => `<td>${row[h] !== null ? row[h] : '-'}</td>`).join('')}</tr>`
                ).join('')}</tbody>
            </table>`;
    }
    
    return `
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>${title} - API Mini-SI</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
            background: linear-gradient(135deg, #1a1a2e 0%, #16213e 100%);
            min-height: 100vh;
            padding: 20px;
            color: #e0e0e0;
        }
        .container { max-width: 1200px; margin: 0 auto; }
        header {
            background: rgba(255,255,255,0.05);
            border-radius: 16px;
            padding: 30px;
            margin-bottom: 30px;
            border: 1px solid rgba(255,255,255,0.1);
        }
        h1 { color: #00d4ff; font-size: 28px; margin-bottom: 10px; }
        .back-link { color: #00d4ff; text-decoration: none; display: inline-block; margin-bottom: 20px; }
        .back-link:hover { text-decoration: underline; }
        .stats { display: flex; gap: 20px; margin-top: 15px; flex-wrap: wrap; }
        .stat-card {
            background: rgba(0,212,255,0.1);
            padding: 15px 25px;
            border-radius: 10px;
            border: 1px solid rgba(0,212,255,0.3);
        }
        .stat-card .label { color: #888; font-size: 12px; }
        .stat-card .value { color: #00d4ff; font-size: 24px; font-weight: bold; }
        .data-section {
            background: rgba(255,255,255,0.05);
            border-radius: 12px;
            padding: 20px;
            border: 1px solid rgba(255,255,255,0.1);
            margin-bottom: 20px;
        }
        .data-section h2 { color: #00d4ff; margin-bottom: 15px; font-size: 18px; }
        table { width: 100%; border-collapse: collapse; margin-top: 10px; }
        th, td { padding: 12px; text-align: left; border-bottom: 1px solid rgba(255,255,255,0.1); }
        th { color: #00d4ff; background: rgba(0,0,0,0.3); font-size: 12px; text-transform: uppercase; }
        td { font-size: 14px; }
        tr:hover { background: rgba(255,255,255,0.05); }
        pre {
            background: rgba(0,0,0,0.3);
            padding: 15px;
            border-radius: 8px;
            overflow-x: auto;
            font-size: 12px;
            max-height: 300px;
            overflow-y: auto;
        }
        .toggle-btn {
            background: rgba(0,212,255,0.2);
            color: #00d4ff;
            border: 1px solid #00d4ff;
            padding: 8px 16px;
            border-radius: 6px;
            cursor: pointer;
            margin-bottom: 15px;
        }
        .toggle-btn:hover { background: rgba(0,212,255,0.3); }
        .success { color: #51cf66; }
        .nav-links { display: flex; gap: 15px; flex-wrap: wrap; margin-top: 20px; }
        .nav-links a {
            background: rgba(255,255,255,0.1);
            color: #e0e0e0;
            padding: 8px 16px;
            border-radius: 6px;
            text-decoration: none;
            font-size: 14px;
        }
        .nav-links a:hover { background: rgba(0,212,255,0.2); color: #00d4ff; }
        .nav-links a.active { background: #00d4ff; color: #1a1a2e; }
    </style>
</head>
<body>
    <div class="container">
        <a href="/api" class="back-link">← Retour à l'API</a>
        <header>
            <h1>${icon} ${title}</h1>
            <p style="color:#888;">Endpoint: ${data.endpoint || 'N/A'}</p>
            <div class="stats">
                <div class="stat-card">
                    <div class="label">Status</div>
                    <div class="value success">✓ OK</div>
                </div>
                ${data.count !== undefined ? `<div class="stat-card"><div class="label">Total</div><div class="value">${data.count}</div></div>` : ''}
                ${data.uptime !== undefined ? `<div class="stat-card"><div class="label">Uptime</div><div class="value">${Math.floor(data.uptime)}s</div></div>` : ''}
            </div>
            <div class="nav-links">
                <a href="/health">🏥 Health</a>
                <a href="/api/employees">👥 Employés</a>
                <a href="/api/departments">🏢 Départements</a>
                <a href="/api/projects">📁 Projets</a>
                <a href="/api/tasks">✅ Tâches</a>
            </div>
        </header>
        
        ${tableHTML ? `<div class="data-section"><h2>📋 Données (${data.count} résultats)</h2>${tableHTML}</div>` : ''}
        
        <div class="data-section">
            <h2>📦 Réponse JSON</h2>
            <button class="toggle-btn" onclick="document.getElementById('json-data').style.display = document.getElementById('json-data').style.display === 'none' ? 'block' : 'none'">Afficher/Masquer JSON</button>
            <pre id="json-data" style="display:none;">${jsonData}</pre>
        </div>
    </div>
</body>
</html>`;
}

// Routes de santé
app.get('/health', (req, res) => {
    const healthData = {
        status: 'OK',
        timestamp: new Date().toISOString(),
        uptime: process.uptime(),
        environment: process.env.NODE_ENV || 'development',
        endpoint: '/health'
    };
    
    if (req.headers.accept && req.headers.accept.includes('application/json')) {
        return res.status(200).json(healthData);
    }
    
    res.send(generateHTML('Health Check', '🏥', healthData));
});

// Routes API
app.get('/', (req, res) => {
    res.status(301).redirect('/api');
});

app.get('/api', (req, res) => {
    // Si le client demande du JSON (ex: curl, fetch), retourner JSON
    if (req.headers.accept && req.headers.accept.includes('application/json')) {
        return res.status(200).json({
            name: 'API Métiers Mini-SI',
            version: '1.0.0',
            endpoints: {
                health: '/health',
                employees: '/api/employees',
                departments: '/api/departments',
                tasks: '/api/tasks',
                projects: '/api/projects'
            }
        });
    }
    
    // Sinon retourner une interface HTML
    res.send(`
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>API Métiers Mini-SI</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
            background: linear-gradient(135deg, #1a1a2e 0%, #16213e 100%);
            min-height: 100vh;
            padding: 20px;
            color: #e0e0e0;
        }
        .container { max-width: 1200px; margin: 0 auto; }
        header {
            background: rgba(255,255,255,0.05);
            border-radius: 16px;
            padding: 30px;
            margin-bottom: 30px;
            border: 1px solid rgba(255,255,255,0.1);
        }
        h1 { color: #00d4ff; font-size: 32px; margin-bottom: 10px; }
        .version { color: #888; font-size: 14px; }
        .endpoints-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
            gap: 20px;
            margin-bottom: 30px;
        }
        .endpoint-card {
            background: rgba(255,255,255,0.05);
            border-radius: 12px;
            padding: 20px;
            border: 1px solid rgba(255,255,255,0.1);
            transition: all 0.3s;
        }
        .endpoint-card:hover {
            transform: translateY(-5px);
            border-color: #00d4ff;
            box-shadow: 0 10px 40px rgba(0,212,255,0.2);
        }
        .endpoint-card h3 { color: #00d4ff; margin-bottom: 10px; }
        .endpoint-card .method {
            display: inline-block;
            background: #28a745;
            color: white;
            padding: 4px 12px;
            border-radius: 4px;
            font-size: 12px;
            font-weight: bold;
            margin-bottom: 10px;
        }
        .endpoint-card .path {
            font-family: 'Courier New', monospace;
            background: rgba(0,0,0,0.3);
            padding: 8px 12px;
            border-radius: 6px;
            margin-bottom: 15px;
            color: #ffd700;
        }
        .endpoint-card a {
            display: inline-block;
            background: linear-gradient(135deg, #00d4ff, #0099cc);
            color: white;
            padding: 10px 20px;
            border-radius: 6px;
            text-decoration: none;
            font-weight: 600;
            transition: all 0.3s;
        }
        .endpoint-card a:hover { transform: scale(1.05); }
        .data-section {
            background: rgba(255,255,255,0.05);
            border-radius: 12px;
            padding: 20px;
            border: 1px solid rgba(255,255,255,0.1);
            margin-bottom: 20px;
        }
        .data-section h2 { color: #00d4ff; margin-bottom: 15px; }
        #data-container {
            background: rgba(0,0,0,0.3);
            border-radius: 8px;
            padding: 15px;
            max-height: 400px;
            overflow-y: auto;
        }
        pre { color: #e0e0e0; font-size: 13px; white-space: pre-wrap; }
        .loading { color: #888; font-style: italic; }
        .error { color: #ff6b6b; }
        .success { color: #51cf66; }
        table { width: 100%; border-collapse: collapse; margin-top: 10px; }
        th, td { padding: 10px; text-align: left; border-bottom: 1px solid rgba(255,255,255,0.1); }
        th { color: #00d4ff; background: rgba(0,0,0,0.2); }
        .status-badge {
            padding: 4px 8px;
            border-radius: 4px;
            font-size: 12px;
            font-weight: bold;
        }
        .status-ok { background: #28a745; color: white; }
        .back-link { color: #00d4ff; text-decoration: none; margin-bottom: 20px; display: inline-block; }
    </style>
</head>
<body>
    <div class="container">
        <header>
            <h1>🔌 API Métiers Mini-SI</h1>
            <p class="version">Version 1.0.0 | Node.js Express</p>
            <p style="margin-top:10px; color:#888;">Interface de documentation et test de l'API REST</p>
        </header>
        
        <div class="endpoints-grid">
            <div class="endpoint-card">
                <h3>🏥 Health Check</h3>
                <span class="method">GET</span>
                <div class="path">/health</div>
                <p style="color:#888; margin-bottom:15px;">Vérifier l'état de l'API</p>
                <a href="/health">Accéder →</a>
            </div>
            
            <div class="endpoint-card">
                <h3>👥 Employés</h3>
                <span class="method">GET</span>
                <div class="path">/api/employees</div>
                <p style="color:#888; margin-bottom:15px;">Liste de tous les employés</p>
                <a href="/api/employees">Accéder →</a>
            </div>
            
            <div class="endpoint-card">
                <h3>🏢 Départements</h3>
                <span class="method">GET</span>
                <div class="path">/api/departments</div>
                <p style="color:#888; margin-bottom:15px;">Liste des départements</p>
                <a href="/api/departments">Accéder →</a>
            </div>
            
            <div class="endpoint-card">
                <h3>📁 Projets</h3>
                <span class="method">GET</span>
                <div class="path">/api/projects</div>
                <p style="color:#888; margin-bottom:15px;">Liste des projets</p>
                <a href="/api/projects">Accéder →</a>
            </div>
            
            <div class="endpoint-card">
                <h3>✅ Tâches</h3>
                <span class="method">GET</span>
                <div class="path">/api/tasks</div>
                <p style="color:#888; margin-bottom:15px;">Liste des tâches</p>
                <a href="/api/tasks">Accéder →</a>
            </div>
        </div>
        
        <div class="data-section">
            <h2 id="data-title">📊 Résultat de la requête</h2>
            <div id="data-container">
                <p class="loading">Cliquez sur un endpoint pour voir les données...</p>
            </div>
        </div>
        
        <footer style="text-align:center; color:#666; padding:20px;">
            <p>Mini-SI d'Entreprise Conteneurisé | <a href="http://localhost:8080" style="color:#00d4ff;">← Retour au Dashboard</a></p>
        </footer>
    </div>
    
    <script>
        async function loadData(endpoint, title) {
            const container = document.getElementById('data-container');
            const titleEl = document.getElementById('data-title');
            
            titleEl.textContent = '📊 ' + title;
            container.innerHTML = '<p class="loading">Chargement...</p>';
            
            try {
                const response = await fetch(endpoint, {
                    headers: { 'Accept': 'application/json' }
                });
                const data = await response.json();
                
                if (response.ok) {
                    container.innerHTML = '<p class="success">✅ Succès (Status: ' + response.status + ')</p>' +
                        '<pre>' + JSON.stringify(data, null, 2) + '</pre>';
                } else {
                    container.innerHTML = '<p class="error">❌ Erreur: ' + (data.error || 'Inconnue') + '</p>' +
                        '<pre>' + JSON.stringify(data, null, 2) + '</pre>';
                }
            } catch (err) {
                container.innerHTML = '<p class="error">❌ Erreur de connexion: ' + err.message + '</p>';
            }
        }
        
        // Charger le health check par défaut
        loadData('/health', 'Health Check');
    </script>
</body>
</html>
    `);
});

// Endpoint Employés
app.get('/api/employees', async (req, res) => {
    try {
        const result = await pool.query('SELECT * FROM employees LIMIT 100');
        const responseData = {
            success: true,
            data: result.rows,
            count: result.rows.length,
            endpoint: '/api/employees'
        };
        
        if (req.headers.accept && req.headers.accept.includes('application/json')) {
            return res.json(responseData);
        }
        
        res.send(generateHTML('Employés', '👥', responseData, ['id', 'firstname', 'lastname', 'email', 'position', 'department_id']));
    } catch (err) {
        console.error('Erreur DB:', err);
        res.status(500).json({
            success: false,
            error: 'Erreur lors de la récupération des employés'
        });
    }
});

// Endpoint Départements
app.get('/api/departments', async (req, res) => {
    try {
        const result = await pool.query('SELECT * FROM departments');
        const responseData = {
            success: true,
            data: result.rows,
            count: result.rows.length,
            endpoint: '/api/departments'
        };
        
        if (req.headers.accept && req.headers.accept.includes('application/json')) {
            return res.json(responseData);
        }
        
        res.send(generateHTML('Départements', '🏢', responseData, ['id', 'name', 'description', 'created_at']));
    } catch (err) {
        console.error('Erreur DB:', err);
        res.status(500).json({
            success: false,
            error: 'Erreur lors de la récupération des départements'
        });
    }
});

// Endpoint Tâches
app.get('/api/tasks', async (req, res) => {
    try {
        const result = await pool.query('SELECT * FROM tasks LIMIT 50');
        const responseData = {
            success: true,
            data: result.rows,
            count: result.rows.length,
            endpoint: '/api/tasks'
        };
        
        if (req.headers.accept && req.headers.accept.includes('application/json')) {
            return res.json(responseData);
        }
        
        res.send(generateHTML('Tâches', '✅', responseData, ['id', 'title', 'status', 'priority', 'project_id', 'assigned_to']));
    } catch (err) {
        res.status(500).json({
            success: false,
            error: 'Erreur lors de la récupération des tâches'
        });
    }
});

// Endpoint Projets
app.get('/api/projects', async (req, res) => {
    try {
        const result = await pool.query('SELECT * FROM projects');
        const responseData = {
            success: true,
            data: result.rows,
            count: result.rows.length,
            endpoint: '/api/projects'
        };
        
        if (req.headers.accept && req.headers.accept.includes('application/json')) {
            return res.json(responseData);
        }
        
        res.send(generateHTML('Projets', '📁', responseData, ['id', 'name', 'description', 'status', 'start_date', 'end_date']));
    } catch (err) {
        res.status(500).json({
            success: false,
            error: 'Erreur lors de la récupération des projets'
        });
    }
});

// Gestion 404
app.use((req, res) => {
    res.status(404).json({
        success: false,
        error: 'Endpoint non trouvé',
        path: req.path,
        method: req.method,
        hint: 'Consultez /api pour la liste des endpoints disponibles'
    });
});

// Gestion des erreurs
app.use((err, req, res, next) => {
    console.error('Erreur:', err);
    res.status(500).json({
        success: false,
        error: 'Erreur serveur interne'
    });
});

// Démarrage du serveur
app.listen(port, '0.0.0.0', () => {
    console.log(`🚀 API Métiers démarrée sur le port ${port}`);
    console.log(`📚 Documentation: http://localhost:${port}/api`);
});

// Gestion graceful shutdown
process.on('SIGINT', async () => {
    console.log('\nArrêt graceful du serveur...');
    await pool.end();
    redisClient.quit();
    process.exit(0);
});
