# ⚡ QUICK REFERENCE - Commandes Essentielles

## 🚀 DÉMARRAGE

```bash
# Accédez au dossier
cd c:\Users\HP\Desktop\projet-docker-2

# Démarrage rapide
bash quickstart.sh

# Ou démarrage complet
bash scripts/deploy.sh

# Ou manuel
docker-compose up -d
```

## 🛑 ARRÊT

```bash
docker-compose down
```

## 📊 ÉTAT

```bash
# Voir les services
docker-compose ps

# Voir les ressources
docker stats

# Voir les logs
docker-compose logs -f
```

## 🔍 ACCÈS RAPIDE

| Service | Command | URL |
|---------|---------|-----|
| Web | http://localhost:8080 | http://localhost:8080 |
| API | http://localhost:3000 | http://localhost:3000/api |
| Webmail | http://localhost:8081 | http://localhost:8081 |
| Cloud | http://localhost:8082 | http://localhost:8082 |

## 💻 ACCÈS AUX SERVICES

```bash
# PostgreSQL
docker-compose exec postgresql psql -U admin -d entreprise_db

# Redis
docker-compose exec redis redis-cli -a RedisPass456!@

# Bash dans API
docker-compose exec api-metiers bash

# Logs API
docker-compose logs -f api-metiers
```

## 🔐 CREDENTIALS PAR DÉFAUT

```
Database:
  user: admin
  password: SecurePass123!@

Redis:
  password: RedisPass456!@

Nextcloud:
  user: nextadmin
  password: NextcloudPass123!@

Domain: entreprise.local
Email: admin@entreprise.local
```

## 💾 SAUVEGARDE

```bash
# Sauvegarde automatique
bash scripts/backup.sh

# Fichier créé: backup/minisi_backup_YYYYMMDD_HHMMSS.tar.gz
```

## 🔧 MAINTENANCE

```bash
# Menu interactif
bash scripts/maintenance.sh

# Options:
# 1) État des services
# 2) Logs en temps réel
# 3) Redémarrer un service
# 4) Arrêter tous les services
# 5) Démarrer tous les services
# 6) Nettoyer les volumes
# 7) Commande personnalisée
# 8) Vérifier santé
# 9) Quitter
```

## 🔄 REDÉMARRAGE

```bash
# Redémarrer tous les services
docker-compose restart

# Redémarrer un service spécifique
docker-compose restart postgresql
```

## 🧹 NETTOYAGE

```bash
# Supprimer volumes non utilisés
docker volume prune

# Supprimer images non utilisées
docker image prune

# Nettoyage complet
docker system prune -a
```

## 🐛 DÉPANNAGE

```bash
# Voir les erreurs d'un service
docker-compose logs postgresql

# Test de connectivité
docker-compose exec api-metiers ping postgresql

# Vérifier les ports
# Windows: netstat -ano | findstr :8080
# Linux/Mac: lsof -i :8080
```

## 📝 FICHIERS IMPORTANTS

```
.env                      # Configuration globale
docker-compose.yml        # Services et configuration
README.md                # Documentation complète
TROUBLESHOOTING.md       # Résolution de problèmes
API-USAGE.md             # Utilisation de l'API
```

## 🌐 URLs DE RÉFÉRENCE

```
Intranet:     http://localhost:8080
API:          http://localhost:3000
API Docs:     http://localhost:3000/api
Webmail:      http://localhost:8081
Nextcloud:    http://localhost:8082
PostgreSQL:   localhost:5432
Redis:        localhost:6379
```

## 📚 DOCUMENTATION

- **README.md** - Guide complet (1500+ lignes)
- **IMPLEMENTATION_GUIDE.md** - Guide d'implémentation
- **TROUBLESHOOTING.md** - Résolution de problèmes
- **API-USAGE.md** - Utilisation API
- **FILES_CHECKLIST.md** - Checklist complète

## 🎯 WORKFLOW TYPIQUE

```bash
# 1. Démarrer
bash quickstart.sh

# 2. Vérifier
docker-compose ps

# 3. Accéder
# Ouvrir http://localhost:8080

# 4. Tester l'API
curl http://localhost:3000/api

# 5. Sauvegarder
bash scripts/backup.sh

# 6. Arrêter
docker-compose down
```

---

**⏱️ Temps de démarrage:** ~30-60 secondes  
**💾 Espace disque:** ~2-3 GB pour les images  
**🔗 RAM suggérée:** 8-16 GB  
**🌐 Services:** 11 (tous intégrés)

---

*Pour plus d'informations, consultez [README.md](README.md)*
