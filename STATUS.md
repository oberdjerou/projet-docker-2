## 🚀 Mini SI - Système Informatique Entreprise

### ✅ Statut - PROJET LANCÉ

Le projet est maintenant opérationnel avec les services de base en cours d'exécution.

---

## 📋 Services Actifs

| Service | Statut | Port | URL | Credentials |
|---------|--------|------|-----|-------------|
| **PostgreSQL** | ✅ Actif | 5432 | localhost:5432 | user: `admin` / pwd: `SecurePass123!@` |
| **Redis** | ✅ Actif | 6379 | localhost:6379 | password: `RedisPass456!@` |
| **Web Intranet** | ✅ Actif | 8080 | [http://localhost:8080](http://localhost:8080) | Index PHP |

---

## 🔗 Accès aux Services

### 1. **Web Intranet (PHP Apache)**
```
http://localhost:8080
```
- Serveur web basé sur PHP 8.2
- Répertoire racine: `./services/web-intranet/src/`
- Fichiers publics: `index.php`, `index.html`

### 2. **PostgreSQL**
```
Connection String: postgresql://admin:SecurePass123!@localhost:5432/entreprise_db
```
Exemple avec psql:
```bash
psql -h localhost -U admin -d entreprise_db
```

### 3. **Redis**
```
redis-cli -h localhost -p 6379 --pass RedisPass456!@
```

---

## 🛠️ Commandes Utiles

### Démarrer les services
```bash
docker-compose -f docker-compose-basic.yml up -d
```

### Arrêter les services
```bash
docker-compose -f docker-compose-basic.yml down
```

### Voir les logs
```bash
docker-compose -f docker-compose-basic.yml logs -f
```

### Vérifier l'état
```bash
docker ps
```

---

## 📁 Structure du Projet

```
projet-docker-2/
├── docker-compose-basic.yml       # Configuration basique (3 services)
├── docker-compose-min.yml         # Configuration minimale
├── docker-compose.yml             # Configuration complète (11 services)
├── shared/
│   ├── data/
│   │   ├── postgresql/            # Données PostgreSQL (persistantes)
│   │   └── redis/                 # Données Redis (persistantes)
│   └── files/
│       └── nextcloud/             # Stockage Nextcloud
└── services/
    ├── web-intranet/
    │   └── src/                   # Fichiers PHP/HTML
    ├── api-metiers/
    │   └── src/                   # Code Node.js
    ├── postfix-dovecot/
    │   └── config/                # Configuration email
    ├── nginx/                     # Configuration proxy
    └── ...
```

---

## ⚙️ Configurations Disponibles

### `docker-compose-basic.yml` (Recommandé)
**3 services essentiels:**
- PostgreSQL 15 (base de données)
- Redis 7 (cache)
- PHP 8.2 Apache (web intranet)

### `docker-compose-min.yml`
**6 services:**
- Les 3 services basiques +
- Node.js 18 (API métiers)
- Roundcube (Webmail)
- Nextcloud (Partage fichiers)

### `docker-compose.yml` (Complet)
**11 services:**
- Tous les services précédents +
- Nginx (Reverse Proxy)
- Postfix + Dovecot (Email)
- Samba (Partage fichiers SMB)
- Asterisk (VoIP)
- Kea-DHCP (Serveur DHCP)

---

## 🔐 Identifiants par Défaut

| Service | Utilisateur | Mot de passe |
|---------|------------|--------------|
| PostgreSQL | admin | SecurePass123!@ |
| Redis | (password only) | RedisPass456!@ |
| Nextcloud | nextadmin | NextcloudPass123!@ |
| Web Intranet | N/A | N/A |

---

## 📊 Spécifications des Services

### PostgreSQL
- **Image**: postgres:15-alpine
- **Hauteur de base**: 173 MB
- **Port**: 5432
- **Base de données**: entreprise_db
- **Volumes**: ./shared/data/postgresql

### Redis
- **Image**: redis:7-alpine
- **Taille**: 43 MB
- **Port**: 6379
- **Mode**: Avec authentification par mot de passe
- **Volumes**: ./shared/data/redis

### PHP Apache
- **Image**: php:8.2-apache
- **Taille**: 500 MB+
- **Port**: 8080
- **Volumes**: ./services/web-intranet/src:/var/www/html

---

## 🔧 Dépannage

### Les services ne démarrent pas
```bash
# Vérifier les logs
docker-compose -f docker-compose-basic.yml logs

# Vérifier l'espace disque
docker system df
```

### Réinitialiser les données
```bash
# Supprimer tous les volumes
docker-compose -f docker-compose-basic.yml down -v

# Redémarrer
docker-compose -f docker-compose-basic.yml up -d
```

### Connecter à un conteneur
```bash
# PostgreSQL
docker exec -it minisi-postgresql psql -U admin -d entreprise_db

# Redis
docker exec -it minisi-redis redis-cli

# Web
docker exec -it minisi-web bash
```

---

## 📝 Notes

- **Persistance des données**: Les données sont conservées dans `./shared/` même après redémarrage
- **Réseau**: Tous les conteneurs sont connectés via `minisi-network`
- **Configuration**: Modifiez `docker-compose-basic.yml` pour adapter les ports ou paramètres
- **Performance**: Redis améliore considérablement les performances de cache
- **Sauvegarde**: Backupez régulièrement le dossier `./shared/`

---

## 📞 Support

Pour plus d'aide:
1. Vérifiez les logs: `docker-compose logs service-name`
2. Consultez la documentation officielle des images Docker
3. Vérifiez la connectivité réseau: `docker network inspect minisi-network`

---

**Créé le**: 18 Janvier 2026  
**Version**: 1.0 - Configuration Basique Active
