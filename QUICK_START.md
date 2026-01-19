# 🚀 DÉMARRAGE RAPIDE - Mini-SI d'Entreprise

## Option 1: Script Batch (Windows - Plus simple)
```cmd
START_PROJECT.bat
```

## Option 2: Script PowerShell (Plus d'infos)
```powershell
.\START_PROJECT.ps1
```

## Option 3: Commandes Manuelles
```bash
# 1. Arrêter et nettoyer
docker-compose -f docker-compose-basic.yml down -v

# 2. Reconstruire
docker-compose -f docker-compose-basic.yml build --no-cache web-intranet

# 3. Démarrer
docker-compose -f docker-compose-basic.yml up -d

# 4. Vérifier
docker-compose -f docker-compose-basic.yml ps

# 5. Tester
curl http://localhost:8080
```

---

## 📊 Services Disponibles

| Service | URL | Port | Status |
|---------|-----|------|--------|
| **Web Intranet** | http://localhost:8080 | 8080 | ✅ |
| **PostgreSQL** | localhost | 5432 | ✅ |
| **Redis** | localhost | 6379 | ✅ |

---

## 🔐 Credentials

```
PostgreSQL:
  User: admin
  Password: SecurePass123!@
  DB: entreprise_db

Redis:
  Password: RedisPass456!@
```

---

## 📝 Commandes Utiles

```bash
# Logs en temps réel
docker-compose -f docker-compose-basic.yml logs -f

# Logs d'un service spécifique
docker-compose -f docker-compose-basic.yml logs -f web-intranet

# Arrêter les services
docker-compose -f docker-compose-basic.yml down

# Redémarrer un service
docker-compose -f docker-compose-basic.yml restart web-intranet

# Accéder à PostgreSQL
docker-compose -f docker-compose-basic.yml exec postgresql psql -U admin -d entreprise_db

# Accéder à Redis
docker-compose -f docker-compose-basic.yml exec redis redis-cli -a RedisPass456!@

# Bash dans le conteneur web
docker-compose -f docker-compose-basic.yml exec web-intranet bash
```

---

**Créé le:** 2026-01-19  
**Status:** ✅ Opérationnel
