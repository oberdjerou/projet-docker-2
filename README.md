# MINI-SI D'ENTREPRISE CONTENEURISÉ 🏢

Guide d'implémentation complet d'un système d'information d'entreprise avec Docker Desktop.

## 📋 TABLE DES MATIÈRES

1. [Introduction](#introduction)
2. [Architecture](#architecture)
3. [Prérequis](#prérequis)
4. [Installation Rapide](#installation-rapide)
5. [Configuration Détaillée](#configuration-détaillée)
6. [Services](#services)
7. [Utilisation](#utilisation)
8. [Maintenance](#maintenance)
9. [Dépannage](#dépannage)
10. [Documentation API](#documentation-api)

---

## 🎯 INTRODUCTION

Ce projet fournit une infrastructure complète pour un mini-système d'information d'entreprise entièrement conteneurisé avec Docker.

### Caractéristiques Principales

- ✅ **11 services** intégrés et fonctionnels
- ✅ **Infrastructure complète** : Web, API, Mail, DNS, DHCP, VoIP
- ✅ **Persistance des données** avec PostgreSQL et Redis
- ✅ **Partage de fichiers** avec Nextcloud
- ✅ **Webmail** avec Roundcube
- ✅ **Configuration centralisée** via Docker Compose
- ✅ **Scripts de maintenance** inclus
- ✅ **Totalement conteneurisé** et portable

### Cas d'Utilisation

- 📚 Formation et démonstration Docker
- 🧪 Environnement de développement et test
- 🏢 Infrastructure légère pour PME
- 🎓 Apprentissage architecture microservices

---

## 🏗️ ARCHITECTURE

### Services Inclus

| Service | Technologie | Port | Rôle |
|---------|-----------|------|------|
| **Web Intranet** | PHP 8.2/Apache | 8080 | Portail d'accueil |
| **API Métiers** | Node.js 18 | 3000 | API REST métier |
| **Base de Données** | PostgreSQL 15 | 5432 | Stockage principal |
| **Cache** | Redis 7 | 6379 | Cache distributé |
| **Webmail** | Roundcube | 8081 | Interface mail web |
| **Partage Fichiers** | Nextcloud | 8082 | Cloud privé |
| **Mail** | Postfix/Dovecot | 25,143,587,993 | Serveur de messagerie |
| **Proxy** | Nginx | 80,443 | Reverse proxy |
| **DNS** | Bind9 | 53 | Résolution interne |
| **DHCP** | Kea | 67 | Attribution IP |
| **VoIP** | Asterisk | 5060 | Téléphonie IP |

### Diagramme de Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                     DOCKER DESKTOP                              │
├─────────────────────────────────────────────────────────────────┤
│                                                                   │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐           │
│  │   Nginx      │  │   Intranet   │  │     API      │           │
│  │  (Proxy)     │  │   Web PHP    │  │   Node.js    │           │
│  └──────────────┘  └──────────────┘  └──────────────┘           │
│         │                  │                 │                   │
│  ┌──────────────────────────────────────────────────┐           │
│  │          Frontend Network                        │           │
│  └──────────────────────────────────────────────────┘           │
│         │                  │                 │                   │
│  ┌──────▼──────┐  ┌──────▼──────┐  ┌──────▼──────┐             │
│  │  Roundcube  │  │  Nextcloud  │  │  PostgreSQL │             │
│  │  (Webmail)  │  │   (Files)   │  │   (DB)      │             │
│  └─────────────┘  └─────────────┘  └─────────────┘             │
│                         │                                        │
│                    ┌────▼────┐                                  │
│                    │ Redis    │                                  │
│                    │ (Cache)  │                                  │
│                    └──────────┘                                  │
│                                                                   │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐           │
│  │   Postfix    │  │   Bind9      │  │   Asterisk   │           │
│  │   /Dovecot   │  │    (DNS)     │  │   (VoIP)     │           │
│  │   (Mail)     │  │              │  │              │           │
│  └──────────────┘  └──────────────┘  └──────────────┘           │
│                                                                   │
│  ┌──────────────┐                                               │
│  │   Kea DHCP   │                                               │
│  │   (DHCP)     │                                               │
│  └──────────────┘                                               │
│                                                                   │
└─────────────────────────────────────────────────────────────────┘
```

### Structure des Fichiers

```
minisi-entreprise/
├── .env                              # Configuration globale
├── docker-compose.yml                # Orchestration des services
├── README.md                          # Cette documentation
│
├── services/
│   ├── web-intranet/
│   │   ├── Dockerfile
│   │   └── src/
│   │       └── index.php            # Page d'accueil
│   │
│   ├── api-metiers/
│   │   ├── Dockerfile
│   │   ├── package.json
│   │   └── src/
│   │       └── server.js            # Serveur API
│   │
│   ├── postgresql/
│   │   └── init/
│   │       └── 01-init.sql          # Schéma initial
│   │
│   ├── nginx/
│   │   └── nginx.conf               # Configuration proxy
│   │
│   ├── bind9/
│   │   ├── named.conf               # Configuration DNS
│   │   └── db.entreprise.local      # Zone DNS
│   │
│   ├── kea-dhcp/
│   │   └── kea.conf                 # Configuration DHCP
│   │
│   ├── postfix-dovecot/
│   │   ├── Dockerfile
│   │   ├── init.sh
│   │   └── config/                  # Configuration mail
│   │
│   ├── redis/                       # Cache (image standard)
│   ├── nextcloud/                   # Cloud (image standard)
│   └── asterisk/
│       ├── Dockerfile
│       └── config/                  # Configuration VoIP
│
├── shared/
│   ├── data/
│   │   ├── postgresql/              # Base de données
│   │   ├── redis/                   # Cache
│   │   ├── bind9/                   # Zones DNS
│   │   ├── kea/                     # Baux DHCP
│   │   └── asterisk/                # Configurations VoIP
│   ├── mail/                         # Boîtes mail
│   └── files/                        # Fichiers partagés
│
├── scripts/
│   ├── deploy.sh                    # Déploiement
│   ├── backup.sh                    # Sauvegarde
│   └── maintenance.sh               # Maintenance interactive
│
└── backup/                          # Archives de sauvegarde
```

---

## ⚙️ PRÉREQUIS

### Système

- **Windows 10/11 Pro/Enterprise** OU **macOS 10.14+** OU **Linux**
- **8 Go RAM minimum** (16 Go recommandé pour tous les services)
- **20 Go espace disque** libre
- **CPU moderne** avec virtualisation activée

### Logiciels

- **Docker Desktop 4.0+** ([Télécharger](https://www.docker.com/products/docker-desktop/))
- **Docker Compose v2+** (inclus avec Docker Desktop)
- **Git** (optionnel)

### Vérification

```bash
# Vérifier Docker
docker --version
# Docker version 24.0.5, build 24.0.5

docker-compose --version
# Docker Compose version v2.19.1
```

---

## 🚀 INSTALLATION RAPIDE

### Étape 1 : Télécharger le Projet

```bash
# Cloner ou télécharger
git clone https://github.com/user/minisi-entreprise.git
cd minisi-entreprise
```

### Étape 2 : Lancer le Déploiement

**Sur Windows (PowerShell):**
```powershell
# Rendre le script exécutable et lancer
cd scripts
bash deploy.sh
```

**Sur macOS/Linux:**
```bash
chmod +x scripts/*.sh
./scripts/deploy.sh
```

### Étape 3 : Vérifier l'Installation

```bash
# Voir l'état des services
docker-compose ps

# Vérifier la santé
curl http://localhost:8080
curl http://localhost:3000/health
```

### Étape 4 : Accéder aux Services

| Service | URL | Identifiants |
|---------|-----|--------------|
| **Intranet Web** | http://localhost:8080 | - |
| **API Métiers** | http://localhost:3000/api | - |
| **Webmail** | http://localhost:8081 | user@entreprise.local |
| **Nextcloud** | http://localhost:8082 | nextadmin / NextcloudPass123!@ |

---

## 🔧 CONFIGURATION DÉTAILLÉE

### Fichier .env

Le fichier `.env` contient tous les paramètres de configuration :

```env
# Projet
PROJECT_NAME=minisi
DOMAIN=entreprise.local
TIMEZONE=Europe/Paris

# Ports
WEB_PORT=8080
API_PORT=3000
MAIL_WEB_PORT=8081
NEXTCLOUD_PORT=8082

# Base de données
POSTGRES_USER=admin
POSTGRES_PASSWORD=SecurePass123!@
POSTGRES_DB=entreprise_db

# Redis
REDIS_PASSWORD=RedisPass456!@

# Autres services...
```

**⚠️ SÉCURITÉ:** Changez les mots de passe en production!

### Configuration Docker Compose

Le fichier `docker-compose.yml` définit :

- **Services** : Chaque container et ses paramètres
- **Volumes** : Persistance des données
- **Réseaux** : Communication entre services
- **Santé** : Contrôles d'intégrité
- **Dépendances** : Ordre de démarrage

### Personnalisation

#### Modifier le domaine

```env
DOMAIN=monentreprise.local
```

#### Changer les ports

```env
WEB_PORT=8888      # Intranet accessible sur 8888
API_PORT=3001      # API sur 3001
```

#### Ajuster les ressources

Dans `docker-compose.yml`, ajoutez :

```yaml
services:
  web-intranet:
    deploy:
      resources:
        limits:
          memory: 512M
        reservations:
          memory: 256M
```

---

## 📡 SERVICES

### 1. Web Intranet (PHP/Apache)

**Port:** 8080  
**Endpoint:** http://localhost:8080

Portail d'accueil avec :
- Tableau de bord des services
- État du système
- Liens vers autres services

**Fichiers:**
- `services/web-intranet/src/index.php` - Page principale

### 2. API Métiers (Node.js)

**Port:** 3000  
**Endpoint:** http://localhost:3000/api

API REST avec :
- Gestion des employés
- Gestion des projets
- Gestion des tâches
- Gestion des départements

**Endpoints:**
```
GET /health                    # Vérification santé
GET /api/employees            # Liste employés
GET /api/departments          # Liste départements
GET /api/projects             # Liste projets
GET /api/tasks                # Liste tâches
```

**Fichiers:**
- `services/api-metiers/src/server.js` - Serveur principal
- `services/api-metiers/package.json` - Dépendances

### 3. Base de Données (PostgreSQL)

**Port:** 5432  
**Credentials:** admin / SecurePass123!@

Tables :
- `employees` - Employés
- `departments` - Départements
- `projects` - Projets
- `tasks` - Tâches
- `audit_logs` - Audit

**Fichier:**
- `services/postgresql/init/01-init.sql` - Schéma

### 4. Cache (Redis)

**Port:** 6379  
**Password:** RedisPass456!@

Utilisé par :
- Intranet Web
- API Métiers
- Nextcloud

### 5. Webmail (Roundcube)

**Port:** 8081  
**Endpoint:** http://localhost:8081

Accès à la messagerie :
- IMAP depuis Dovecot
- SMTP via Postfix
- Interface web intuitive

### 6. Cloud (Nextcloud)

**Port:** 8082  
**Endpoint:** http://localhost:8082  
**Credentials:** nextadmin / NextcloudPass123!@

Partage de fichiers :
- Synchronisation client
- Calendrier
- Contacts
- Collaboration

### 7. Mail (Postfix/Dovecot)

**Ports:** 25 (SMTP), 143 (IMAP), 587 (SMTP TLS), 993 (IMAPS)

- Postfix : Envoi et relai
- Dovecot : Accès IMAP

Domaine: `entreprise.local`

### 8. DNS (Bind9)

**Port:** 53 (TCP/UDP)

Résolution interne :
- Zone: `entreprise.local`
- Alias pour tous les services
- Forwarding externe (8.8.8.8)

**Fichier:**
- `services/bind9/named.conf` - Configuration
- `services/bind9/db.entreprise.local` - Zone

### 9. DHCP (Kea)

**Port:** 67 (UDP)

Attribution d'adresses IP :
- Plage: 172.20.0.100 - 172.20.255.254
- Réservations statiques pour les services

**Fichier:**
- `services/kea-dhcp/kea.conf` - Configuration

### 10. Proxy (Nginx)

**Ports:** 80 (HTTP), 443 (HTTPS)

Reverse proxy :
- Redirection HTTP → HTTPS
- Routage vers services
- Cache statique
- Compression gzip

**Fichier:**
- `services/nginx/nginx.conf` - Configuration

### 11. VoIP (Asterisk)

**Ports:** 5060 (SIP), 10000-10100 (RTP)

Téléphonie IP :
- Contextes de communication
- Boîtes vocales
- Configuration IAX2

**Fichiers:**
- `services/asterisk/config/extensions.conf` - Plan de numérotation
- `services/asterisk/config/sip.conf` - Configuration SIP

---

## 📖 UTILISATION

### Démarrer les Services

```bash
# Déploiement complet
./scripts/deploy.sh

# Ou démarrage simple
docker-compose up -d
```

### Arrêter les Services

```bash
docker-compose down
```

### Redémarrer un Service

```bash
docker-compose restart service-name
```

### Voir les Logs

```bash
# Tous les services
docker-compose logs -f

# Un service spécifique
docker-compose logs -f postgresql

# Dernières 100 lignes
docker-compose logs --tail=100
```

### Exécuter une Commande

```bash
# Dans un container
docker-compose exec postgresql psql -U admin -d entreprise_db

# Script shell
docker-compose exec web-intranet bash
```

### Menu de Maintenance

```bash
./scripts/maintenance.sh
```

Menu interactif :
1. État des services
2. Logs en temps réel
3. Redémarrer un service
4. Arrêter/démarrer les services
5. Nettoyage Docker
6. Commandes personnalisées
7. Vérification santé

---

## 🔧 MAINTENANCE

### Sauvegarde

```bash
./scripts/backup.sh
```

Crée une archive compressée contenant :
- Dump PostgreSQL
- Snapshot Redis
- Fichiers partagés
- Configuration

Archive dans `backup/minisi_backup_YYYYMMDD_HHMMSS.tar.gz`

### Restauration

```bash
# Extraire l'archive
tar -xzf backup/minisi_backup_YYYYMMDD_HHMMSS.tar.gz

# Arrêter les services
docker-compose down

# Restaurer les données
cp -r backup/minisi_backup_YYYYMMDD_HHMMSS/postgresql/* shared/data/postgresql/
cp -r backup/minisi_backup_YYYYMMDD_HHMMSS/redis/* shared/data/redis/

# Redémarrer
docker-compose up -d
```

### Vérification Santé

```bash
./scripts/maintenance.sh
# Sélectionner option 8
```

Vérifie :
- PostgreSQL
- Redis
- Web Intranet
- API Métiers
- Serveur Mail
- Serveur DNS

### Mise à Jour

```bash
# Arrêter et supprimer
docker-compose down

# Rebuilder les images
docker-compose build --no-cache

# Redémarrer
docker-compose up -d
```

### Nettoyage

```bash
# Supprimer volumes non utilisés
docker volume prune

# Supprimer images non utilisées
docker image prune

# Nettoyage complet
docker system prune -a
```

---

## 🐛 DÉPANNAGE

### Service ne démarre pas

```bash
# Voir les logs d'erreur
docker-compose logs -f service-name

# Vérifier les ressources disponibles
docker stats
```

**Solutions courantes:**
- Ports déjà utilisés → Changer dans `.env`
- Pas d'espace disque → Libérer de l'espace
- Permissions → `chmod +x scripts/*.sh`

### PostgreSQL refusé de connexion

```bash
# Vérifier le statut
docker-compose exec postgresql pg_isready

# Réinitialiser
docker-compose exec postgresql psql -U admin
```

### Redis ne répond pas

```bash
# Test de connexion
docker-compose exec redis redis-cli ping

# Vérifier le mot de passe
docker-compose exec redis redis-cli -a "$(grep REDIS_PASSWORD .env)"
```

### Problème de réseau

```bash
# Vérifier les connexions
docker network ls
docker network inspect minisi-network

# Ping entre containers
docker-compose exec api-metiers ping postgresql
```

### Base de données corrompue

```bash
# Sauvegarde d'abord
./scripts/backup.sh

# Supprimer et recréer
docker-compose down
rm -rf shared/data/postgresql/*
docker-compose up -d postgresql
```

### Ports en conflit

```bash
# Trouver qui utilise le port
# Windows
netstat -ano | findstr :8080

# Linux/macOS
lsof -i :8080

# Solution : Changer dans .env
WEB_PORT=8888  # Utiliser 8888 au lieu de 8080
```

---

## 📚 DOCUMENTATION API

### Configuration

**Base URL:** `http://localhost:3000`  
**Content-Type:** `application/json`

### Endpoints

#### 1. Health Check

```http
GET /health
```

**Response:**
```json
{
  "status": "OK",
  "timestamp": "2024-01-18T12:00:00Z",
  "uptime": 3600,
  "environment": "production"
}
```

#### 2. API Documentation

```http
GET /api
```

**Response:**
```json
{
  "name": "API Métiers Mini-SI",
  "version": "1.0.0",
  "endpoints": {
    "health": "/health",
    "employees": "/api/employees",
    "departments": "/api/departments",
    "tasks": "/api/tasks",
    "projects": "/api/projects"
  }
}
```

#### 3. Liste Employés

```http
GET /api/employees
```

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "firstname": "Jean",
      "lastname": "Dupont",
      "email": "jean.dupont@entreprise.local",
      "department_id": 1,
      "position": "Directeur Général"
    }
  ],
  "count": 5
}
```

#### 4. Département

```http
GET /api/departments
```

#### 5. Projets

```http
GET /api/projects
```

#### 6. Tâches

```http
GET /api/tasks
```

---

## 📧 GESTION EMAIL

### Configuration Clients

**IMAP:**
- Serveur: `localhost:143` ou `postfix-dovecot`
- SSL: Non (ou STARTTLS)
- Nom d'utilisateur: `user@entreprise.local`

**SMTP:**
- Serveur: `localhost:587`
- SSL: STARTTLS
- Authentification: Oui

### Webmail

Accès via **Roundcube** : http://localhost:8081

### Créer un Utilisateur Mail

```bash
# Dans Dovecot
docker-compose exec postfix-dovecot useradd -m newuser

# Définir le mot de passe
docker-compose exec postfix-dovecot passwd newuser
```

---

## 🔐 SÉCURITÉ

### Recommandations

✅ **À faire:**
- Changer tous les mots de passe en production
- Utiliser HTTPS/SSL en production
- Restreindre les accès réseau
- Sauvegarder régulièrement
- Mettre à jour les images Docker
- Activer l'audit des accès
- Monitorer les logs

❌ **À ne pas faire:**
- Utiliser les credentials par défaut
- Exposer les ports sur Internet
- Désactiver l'authentification
- Partager les fichiers .env
- Garder des données sensibles en texte clair

### HTTPS/SSL

Pour activer HTTPS :

```bash
# Générer un certificat auto-signé
openssl req -x509 -newkey rsa:4096 -nodes \
    -out services/nginx/ssl/cert.pem \
    -keyout services/nginx/ssl/key.pem -days 365

# Redémarrer Nginx
docker-compose restart nginx
```

---

## 📈 MONITORING

### Ressources

```bash
# Statistiques en temps réel
docker stats

# Consultation du système
docker-compose exec postgresql du -sh /var/lib/postgresql/data
```

### Logs Applicatifs

```bash
# Web
docker-compose logs web-intranet

# API
docker-compose logs api-metiers

# DB
docker-compose logs postgresql

# Tous
docker-compose logs --timestamps
```

### Alertes

Mettre en place un monitoring :
```bash
# via Prometheus
# via Grafana
# via alerting tools
```

---

## 🎓 APPRENTISSAGE

### Concepts Couverts

1. **Docker Basics**
   - Images et Containers
   - Dockerfiles
   - Docker Compose

2. **Networking**
   - Réseaux Docker
   - DNS interne
   - Proxy inverse

3. **Persistence**
   - Volumes
   - Bases de données
   - Caches distribués

4. **Microservices**
   - Architecture découplée
   - Communication inter-services
   - Scaling

5. **Infrastructure**
   - DNS, DHCP, Mail
   - VoIP, Partage fichiers
   - Monitoring

### Exercices Proposés

1. **Ajouter un nouveau service** PHP/Laravel
2. **Modifier l'API** pour ajouter les CRUD complets
3. **Configurer SSL/TLS** pour la production
4. **Mettre en place la réplication** PostgreSQL
5. **Créer un dashboard** Grafana de monitoring

---

## 📞 SUPPORT ET CONTRIBUTION

### Resources

- 📖 [Documentation Docker](https://docs.docker.com/)
- 📘 [Docker Compose Reference](https://docs.docker.com/compose/compose-file/)
- 🔧 [PostgreSQL Docs](https://www.postgresql.org/docs/)
- 🚀 [Node.js API Best Practices](https://nodejs.org/en/docs/)

### Signaler un Problème

```
Créer une issue avec :
- Description du problème
- Reproduction steps
- Logs complètes
- Configuration (docker-compose ps)
```

### Contribuer

```bash
# Fork → Clone → Branch → Edit → Push → PR
```

---

## 📄 LICENCE

MIT License - Libre d'utilisation

---

## 🙏 REMERCIEMENTS

Basé sur les meilleures pratiques :
- Docker
- Docker Compose
- Open Source community

---

## 📝 CHANGELOG

### v1.0.0 - 2024-01-18
- ✅ Version initiale
- ✅ 11 services intégrés
- ✅ Documentation complète
- ✅ Scripts de maintenance
- ✅ Exemples de données

---

**Dernière mise à jour:** 2024-01-18  
**Maintaineur:** MINISI Project  
**Contact:** admin@entreprise.local

---

*Happy Dockering! 🐳*
