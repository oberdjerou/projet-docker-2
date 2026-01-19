# 📖 Guide Complet du Projet Mini SI

## Table des Matières

### 🚀 Démarrage Rapide
1. [**QUICKSTART.md**](QUICKSTART.md) - Lancez-vous en 5 minutes
2. [**DEPLOYMENT_SUCCESS.md**](DEPLOYMENT_SUCCESS.md) - Informations de déploiement

### 📚 Documentation
1. [**STATUS.md**](STATUS.md) - État complet et tous les détails
2. [**README.md**](README.md) - Documentation générale
3. [**TROUBLESHOOTING.md**](TROUBLESHOOTING.md) - Résolution de problèmes
4. [**API-USAGE.md**](API-USAGE.md) - Utilisation des APIs

### 🛠️ Configuration
- `docker-compose-basic.yml` - Configuration recommandée (3 services)
- `docker-compose-min.yml` - Configuration minimale (6 services)
- `docker-compose.yml` - Configuration complète (11 services)

### 🔧 Scripts de Gestion
- `manage-services.ps1` - Script PowerShell (recommandé)
- `manage-services.bat` - Script Windows Batch
- `start.ps1` - Script de démarrage avec vérifications

---

## ✅ Situation Actuelle

### Services en Exécution
- ✅ PostgreSQL 15 (localhost:5432)
- ✅ Redis 7 (localhost:6379)  
- ✅ PHP 8.2 Apache (localhost:8080)

### Configuration Active
- **Fichier**: `docker-compose-basic.yml`
- **Services**: 3 (PostgreSQL, Redis, Web)
- **Données**: Persistantes dans `./shared/`
- **Statut**: OPÉRATIONNEL

---

## 📖 Guide par Cas d'Usage

### Je veux juste développer une application web
1. Ouvrez: http://localhost:8080
2. Créez des fichiers PHP dans: `./services/web-intranet/src/`
3. C'est prêt! → Lire [QUICKSTART.md](QUICKSTART.md)

### Je veux utiliser une base de données PostgreSQL
1. Connectez-vous avec les identifiants:
   - Host: `minisi-postgresql`
   - User: `admin`
   - Password: `SecurePass123!@`
2. Base: `entreprise_db`
3. → Lire la section "PostgreSQL" dans [QUICKSTART.md](QUICKSTART.md)

### Je veux un cache Redis
1. Connectez-vous à: `localhost:6379`
2. Password: `RedisPass456!@`
3. Utilisable depuis PHP, Node.js, etc.
4. → Lire la section "Redis" dans [QUICKSTART.md](QUICKSTART.md)

### Je veux ajouter d'autres services
1. Utilisez: `docker-compose-min.yml` (6 services)
2. Ou éditez `docker-compose.yml` pour les 11 services
3. → Lire [STATUS.md](STATUS.md) pour les détails

### Je rencontre un problème
1. Vérifiez les logs: `docker-compose logs -f`
2. Consultez [TROUBLESHOOTING.md](TROUBLESHOOTING.md)
3. Redémarrez: `docker-compose down && docker-compose up -d`

---

## 🔑 Identifiants Rapides

### PostgreSQL
```
localhost:5432
admin / SecurePass123!@
entreprise_db
```

### Redis
```
localhost:6379
RedisPass456!@
```

### Web
```
http://localhost:8080
Accès libre
```

---

## 📁 Structure du Projet

```
projet-docker-2/
├── docker-compose*.yml         # Configurations Docker
├── manage-services.*           # Scripts de gestion
├── start.ps1                   # Démarrage automatique
├── *.md                        # Documentation
│
├── services/
│   ├── web-intranet/src/       # Fichiers web (développement)
│   ├── api-metiers/src/        # API Node.js (optionnel)
│   └── ...                     # Autres services
│
└── shared/
    ├── data/
    │   ├── postgresql/         # Base de données
    │   └── redis/              # Cache
    └── files/                  # Fichiers partagés
```

---

## 🎯 Flux de Travail Standard

### Jour 1: Démarrer le projet
```powershell
.\start.ps1
# ou
docker-compose -f docker-compose-basic.yml up -d
```

### Jour 2+: Développer l'application
```
1. Modifiez: ./services/web-intranet/src/
2. Actualisez: http://localhost:8080
3. Les changements sont instantanés!
```

### Besoin de plus de services?
```powershell
docker-compose -f docker-compose-min.yml down
docker-compose -f docker-compose-min.yml up -d
```

### Arrêter sans perdre les données
```powershell
docker-compose -f docker-compose-basic.yml down
# Les données restent dans ./shared/
```

---

## 💡 Conseils et Bonnes Pratiques

### Sauvegarder les données
```bash
# Copier le dossier shared
cp -r ./shared ./shared.backup
```

### Améliorer les performances
- Utiliser Redis pour le cache
- Utiliser des index PostgreSQL
- Configurer les logs correctement

### Développement efficace
- Modifier les fichiers en temps réel
- Utiliser les logs pour le debugging
- Tester avec curl/Postman

### Production (à adapter)
- Augmenter les ressources
- Configurer les sauvegardes
- Ajouter un reverse proxy (nginx)
- Ajouter le monitoring

---

## 🔗 Liens Utiles

### Documentation Officielle
- [Docker Compose](https://docs.docker.com/compose/)
- [PostgreSQL](https://www.postgresql.org/docs/)
- [Redis](https://redis.io/documentation)
- [PHP](https://www.php.net/docs.php)

### Images Docker
- [PostgreSQL](https://hub.docker.com/_/postgres)
- [Redis](https://hub.docker.com/_/redis)
- [PHP](https://hub.docker.com/_/php)

---

## 📞 Besoin d'aide?

### Problèmes courants
1. **Port déjà utilisé** → [TROUBLESHOOTING.md](TROUBLESHOOTING.md)
2. **Service ne démarre pas** → Vérifier les logs
3. **Pas de connectivité** → Vérifier `docker ps`

### Prochaines étapes
- Consultez [QUICKSTART.md](QUICKSTART.md) pour les tutoriels
- Lisez [STATUS.md](STATUS.md) pour les spécifications
- Explorez les exemples dans `./services/`

---

## 📊 Résumé Technique

| Aspect | Détail |
|--------|--------|
| **Plate-forme** | Docker / Docker Compose |
| **Base de données** | PostgreSQL 15 Alpine |
| **Cache** | Redis 7 Alpine |
| **Web** | PHP 8.2 Apache |
| **Réseau** | Bridge (minisi-network) |
| **Persistance** | Volumes ./shared/ |
| **Espace disque** | ~700 MB |
| **RAM requis** | ~600 MB |

---

## 🎉 Prêt à Commencer?

1. **Première fois?** → Lire [QUICKSTART.md](QUICKSTART.md)
2. **Besoin de détails?** → Consulter [STATUS.md](STATUS.md)
3. **Problèmes?** → Vérifier [TROUBLESHOOTING.md](TROUBLESHOOTING.md)
4. **Développer maintenant** → Modifiez `./services/web-intranet/src/`

**✨ C'est prêt, lancez-vous!** 🚀

---

*Créé le 18 Janvier 2026*  
*Version 1.0 - Production Ready*  
*Support complet inclus*
