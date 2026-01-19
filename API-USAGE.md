# API REST Métiers - Exemples d'Utilisation

## Configuration

Base URL: `http://localhost:3000`

## Health Check

```bash
curl http://localhost:3000/health
```

Response:
```json
{
  "status": "OK",
  "timestamp": "2024-01-18T10:30:00.000Z",
  "uptime": 125.456,
  "environment": "production"
}
```

## API Documentation

```bash
curl http://localhost:3000/api
```

## Exemples avec cURL

### 1. Récupérer tous les employés

```bash
curl -X GET http://localhost:3000/api/employees \
  -H "Content-Type: application/json"
```

### 2. Récupérer tous les départements

```bash
curl -X GET http://localhost:3000/api/departments \
  -H "Content-Type: application/json"
```

### 3. Récupérer tous les projets

```bash
curl -X GET http://localhost:3000/api/projects \
  -H "Content-Type: application/json"
```

### 4. Récupérer toutes les tâches

```bash
curl -X GET http://localhost:3000/api/tasks \
  -H "Content-Type: application/json"
```

## Exemples avec Node.js

```javascript
const fetch = require('node-fetch');

async function getEmployees() {
  const response = await fetch('http://localhost:3000/api/employees');
  const data = await response.json();
  console.log(data);
}

getEmployees();
```

## Exemples avec Python

```python
import requests
import json

# Récupérer les employés
response = requests.get('http://localhost:3000/api/employees')
employees = response.json()
print(json.dumps(employees, indent=2))

# Récupérer les départements
response = requests.get('http://localhost:3000/api/departments')
departments = response.json()
print(json.dumps(departments, indent=2))
```

## Exemples avec PHP

```php
<?php
// Récupérer les employés
$ch = curl_init('http://localhost:3000/api/employees');
curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
curl_setopt($ch, CURLOPT_HTTPHEADER, ['Content-Type: application/json']);
$response = curl_exec($ch);
curl_close($ch);

$employees = json_decode($response, true);
var_dump($employees);
?>
```

## Gestion des Erreurs

### 404 - Endpoint non trouvé

```bash
curl http://localhost:3000/api/invalid
```

Response:
```json
{
  "success": false,
  "error": "Endpoint non trouvé",
  "path": "/api/invalid"
}
```

### 500 - Erreur serveur

Vérifiez les logs :
```bash
docker-compose logs api-metiers
```

## Integration avec Nextcloud

Pour intégrer l'API avec Nextcloud :

```bash
curl -X POST http://localhost:3000/api/webhooks \
  -H "Content-Type: application/json" \
  -d '{
    "event": "file.uploaded",
    "webhook_url": "http://nextcloud:80/apps/webhook"
  }'
```

## Sécurité

### Ajouter l'authentification JWT

```javascript
// Dans server.js
const jwt = require('jsonwebtoken');

app.use(authenticateToken);

function authenticateToken(req, res, next) {
  const authHeader = req.headers['authorization'];
  const token = authHeader && authHeader.split(' ')[1];
  
  if (!token) return res.sendStatus(401);
  
  jwt.verify(token, process.env.ACCESS_TOKEN_SECRET, (err, user) => {
    if (err) return res.sendStatus(403);
    req.user = user;
    next();
  });
}
```

### Rate Limiting

```javascript
const rateLimit = require('express-rate-limit');

const limiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 100 // limit each IP to 100 requests per windowMs
});

app.use('/api/', limiter);
```

## Monitoring

### Logs API

```bash
docker-compose logs -f api-metiers
```

### Vérifier la connexion PostgreSQL

```bash
docker-compose exec api-metiers npm test
```

### Health Check périodique

```bash
watch -n 5 'curl -s http://localhost:3000/health | jq'
```

## Déploiement en Production

Pour déployer en production :

1. Activer HTTPS
2. Ajouter l'authentification
3. Configurer CORS correctement
4. Ajouter le rate limiting
5. Configurer les logs
6. Mettre en place le monitoring

Voir [README.md](README.md) pour plus de détails.
