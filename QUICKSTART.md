# 🎯 Guide de Démarrage Rapide - Mini SI

## ⚡ Démarrage Ultra Rapide (30 secondes)

### Avec le script batch (Windows)
```batch
manage-services.bat
# Puis sélectionnez l'option 1 pour démarrer
```

### Avec le script PowerShell
```powershell
.\manage-services.ps1 -Action start
```

### Avec Docker Compose directement
```bash
docker-compose -f docker-compose-basic.yml up -d
```

## ✅ Vérifier que tout fonctionne

```bash
docker ps
```

Vous devriez voir:
- ✓ minisi-postgresql (PostgreSQL)
- ✓ minisi-redis (Redis)
- ✓ minisi-web (Web Intranet PHP)

## 🌐 Accéder aux Services

### 1️⃣ Web Intranet
Ouvrez votre navigateur et allez à:
```
http://localhost:8080
```

### 2️⃣ PostgreSQL (Connexion depuis PowerShell)
```powershell
docker exec -it minisi-postgresql psql -U admin -d entreprise_db
```

Vous verrez le prompt PostgreSQL:
```sql
entreprise_db=# 
```

Commandes de test:
```sql
-- Voir les bases de données
\l

-- Se connecter à la base
\c entreprise_db

-- Créer une table test
CREATE TABLE test (id SERIAL PRIMARY KEY, nom VARCHAR(100));

-- Vérifier
\dt

-- Quitter
\q
```

### 3️⃣ Redis (Connexion depuis PowerShell)
```powershell
docker exec -it minisi-redis redis-cli
```

Vous verrez le prompt Redis:
```
127.0.0.1:6379>
```

Commandes de test:
```redis
# Définir une valeur
SET ma_clé "Hello Redis"

# Récupérer une valeur
GET ma_clé

# Voir toutes les clés
KEYS *

# Quitter
quit
```

## 📊 Vérifier les Logs

Pour voir ce qui se passe dans les conteneurs:

```bash
# Tous les logs
docker-compose -f docker-compose-basic.yml logs

# Logs en direct (suivi)
docker-compose -f docker-compose-basic.yml logs -f

# Logs d'un service spécifique
docker-compose -f docker-compose-basic.yml logs minisi-postgresql
```

## 🛑 Arrêter les Services

### Option 1: Garder les données
```bash
docker-compose -f docker-compose-basic.yml down
```
Les données restent dans `./shared/`

### Option 2: Supprimer tout (réinitialiser)
```bash
docker-compose -f docker-compose-basic.yml down -v
```
⚠️ Cela supprime également les données!

## 🔄 Redémarrer un Service

```bash
# Redémarrer PostgreSQL
docker-compose -f docker-compose-basic.yml restart minisi-postgresql

# Redémarrer tous
docker-compose -f docker-compose-basic.yml restart
```

## 🆘 Dépannage Rapide

### Le port 8080 est déjà utilisé
```powershell
# Trouver quel processus utilise le port
netstat -ano | findstr :8080

# Modifier le docker-compose-basic.yml
# Ligne: - "8080:80" 
# Changez à: - "8090:80"

# Puis redémarrez
docker-compose -f docker-compose-basic.yml down
docker-compose -f docker-compose-basic.yml up -d
```

### Les services ne démarrent pas
```bash
# Vérifier les erreurs
docker-compose -f docker-compose-basic.yml logs

# Parfois, réessayer suffit
docker-compose -f docker-compose-basic.yml down
docker-compose -f docker-compose-basic.yml up -d
```

### Vérifier la santé du système Docker
```bash
# Informations système
docker system df

# Nettoyer les ressources inutilisées
docker system prune
```

## 📝 Créer une Page Web

1. Ouvrez un éditeur de texte
2. Créez le fichier `services/web-intranet/src/hello.php`:

```php
<?php
// hello.php
echo "<h1>Bienvenue dans Mini SI!</h1>";
echo "<p>Vous utilisez PHP 8.2 sur Apache</p>";
echo "<p>Timestamp: " . date('Y-m-d H:i:s') . "</p>";
?>
```

3. Accédez à: `http://localhost:8080/hello.php`

## 🔗 Intégrer avec PostgreSQL

Créez `services/web-intranet/src/db-test.php`:

```php
<?php
try {
    // Connexion PostgreSQL
    $conn = new PDO(
        "pgsql:host=minisi-postgresql;dbname=entreprise_db",
        "admin",
        "SecurePass123!@"
    );
    
    // Test requête
    $result = $conn->query("SELECT version()");
    $version = $result->fetch();
    
    echo "<h2>Connexion PostgreSQL OK!</h2>";
    echo "<p>Version: " . htmlspecialchars($version[0]) . "</p>";
} catch (Exception $e) {
    echo "<h2>Erreur:</h2>";
    echo "<p>" . htmlspecialchars($e->getMessage()) . "</p>";
}
?>
```

Accédez à: `http://localhost:8080/db-test.php`

## 🚀 Étapes Suivantes

1. **Développer l'application**
   - Modifiez les fichiers dans `services/web-intranet/src/`
   - Les changements sont instantanés!

2. **Ajouter une base de données**
   - Utilisez PostgreSQL depuis PHP
   - Ou installez PhpMyAdmin

3. **Ajouter Node.js API**
   - Utilisez `docker-compose-min.yml`
   - API accessible sur port 3000

4. **Monitoring**
   - Installez Portainer pour interface graphique
   - `docker run -d -p 9000:9000 portainer/portainer-ce`

## 📚 Commandes Utiles

```bash
# Voir tous les conteneurs
docker ps -a

# Entrer dans un conteneur
docker exec -it minisi-web bash

# Voir les logs d'un conteneur
docker logs minisi-postgresql

# Inspecter un service
docker inspect minisi-postgresql

# Voir le réseau
docker network inspect minisi-network

# Voir l'utilisation des ressources
docker stats

# Copier un fichier depuis le conteneur
docker cp minisi-postgresql:/var/lib/postgresql/data ./backup/

# Copier un fichier vers le conteneur
docker cp ./fichier.sql minisi-postgresql:/tmp/
```

## 🎓 Points Importants à Retenir

1. **Persistence**: Les données sont dans `./shared/` - backupez-les!
2. **Réseau**: Les conteneurs se parlent avec les noms: `minisi-postgresql`, `minisi-redis`, etc.
3. **Logs**: Toujours vérifier les logs en cas de problème
4. **Ports**: Par défaut 5432 (PostgreSQL), 6379 (Redis), 8080 (Web)
5. **Volumes**: Les fichiers dans `services/web-intranet/src/` se reflètent automatiquement

## 💡 Astuces

- **Développement rapide**: Modifiez les fichiers PHP directement, pas besoin de redémarrer!
- **Debugging**: Utilisez `docker logs -f` pour voir en direct
- **Performance**: Redis en cache = application plus rapide
- **Backup**: Créez régulièrement des copies de `./shared/`

---

**C'est prêt! Commencez à développer!** 🎉
