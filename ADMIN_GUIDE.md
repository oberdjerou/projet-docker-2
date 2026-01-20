# 🎯 Mini-SI d'Entreprise - Guide Complet

**Version:** 2.0 (Réorganisée et optimisée)  
**Date:** Janvier 2026  
**Status:** ✅ Opérationnel

---

## 📋 Sommaire

1. [🚀 Démarrage](#démarrage)
2. [📊 Services](#services)
3. [👥 Gestion des Utilisateurs](#gestion-des-utilisateurs)
4. [💻 Accès Admin](#accès-admin)
5. [🔧 Dépannage](#dépannage)

---

## 🚀 Démarrage

### Installation Rapide

#### Windows (PowerShell)
```powershell
# 1. Démarrer tous les services
docker-compose up -d

# 2. Attendre 30 secondes
Start-Sleep -Seconds 30

# 3. Initialiser le système (crée tous les utilisateurs et données)
.\scripts\init.ps1
```

#### Linux/Mac (Bash)
```bash
# 1. Démarrer tous les services
docker-compose up -d

# 2. Attendre 30 secondes
sleep 30

# 3. Initialiser le système
bash scripts/init.sh
```

---

## 📊 Services Disponibles

### 1. **Panel d'Administration** 🎛️
- **URL:** `http://localhost:8080/admin.php`
- **Mot de passe:** `AdminPass789!@`
- **Fonctionnalités:**
  - Créer/modifier/supprimer les employés
  - Gérer les départements
  - Créer les projets
  - Assigner les tâches
  - Voir l'état des services

### 2. **Webmail Roundcube** 📧
- **URL:** `http://localhost:8081`
- **Fonctionnalités:**
  - Lire/Envoyer des emails
  - Gestion des contacts
  - Carnet d'adresses
  - Calendrier

### 3. **Nextcloud** ☁️
- **URL:** `http://localhost:8082`
- **Fonctionnalités:**
  - Partage de fichiers
  - Collaboration
  - Synchronisation
  - Calendrier & Contacts

### 4. **API REST** 📡
- **URL:** `http://localhost:3000/api`
- **Documentation:** http://localhost:3000/api/docs

### 5. **Intranet Web** 🏢
- **URL:** `http://localhost:8080`
- **Tableau de bord:** Vue d'ensemble des services

---

## 👥 Gestion des Utilisateurs

### Employés Créés par Défaut (7)

| Nom | Email | Mot de passe | Poste |
|-----|-------|--------------|-------|
| Kouria Tasko | kouria.tasko@entreprise.local | Kouria123!@ | Directeur Général |
| Begeura Tasko | begeura.tasko@entreprise.local | Begeura123!@ | Chef Informatique |
| Oumar Berdjerou | oumar.berdjerou@entreprise.local | Oumar123!@ | Ingénieur Systèmes |
| Sokhna Khadija | sokhna.khadija@entreprise.local | Sokhna123!@ | Manager RH |
| Ndeye Bineta | ndeye.bineta@entreprise.local | Ndeye123!@ | Comptable |
| Khadim Guèye | khadim.gueye@entreprise.local | Khadim123!@ | Responsable Opérations |
| Mada Faye | mada.faye@entreprise.local | Mada123!@ | Responsable Communication |

### Ajouter un Nouvel Employé

**Via le Panel Admin:**
1. Allez sur `http://localhost:8080/admin.php`
2. Authentifiez-vous: `AdminPass789!@`
3. Menu **"Employés"** → **"Ajouter un employé"**
4. Remplissez le formulaire
5. ✅ Email et compte Nextcloud créés automatiquement!

---

## 💻 Accès Admin

### Authentification

**Panel d'Administration:**
```
URL: http://localhost:8080/admin.php
Mot de passe: AdminPass789!@
```

### Fonctionnalités Principales

#### 📊 Tableau de Bord
- Voir les statistiques globales
- Nombre d'employés, projets, tâches

#### 👥 Gestion des Employés
- Créer/modifier/supprimer des employés
- Créer automatiquement mail + Nextcloud
- Assigner aux départements

#### 🏢 Départements
- Créer des nouveaux départements
- Voir les employés par département

#### 📁 Projets
- Créer des projets
- Assigner des managers
- Définir budget et dates

#### ✓ Tâches
- Créer des tâches
- Assigner aux employés
- Définir priorité et dates limites

#### ⚙️ Services
- Voir l'état de tous les services
- Accès rapide aux URLs

---

## 🔧 Dépannage

### Problème: Services ne démarrent pas
```bash
# Vérifier l'état
docker-compose ps

# Voir les logs
docker-compose logs -f postgres-sql
docker-compose logs -f postfix-dovecot
docker-compose logs -f nextcloud
```

### Problème: Impossible de se connecter au Webmail
```bash
# Vérifier que les comptes mail existent
docker-compose exec -T postfix-dovecot doveadm user "*"

# Recréer les comptes
docker-compose exec -T postfix-dovecot setup email add email@entreprise.local password
```

### Problème: Nextcloud ne répond pas
```bash
# Redémarrer Nextcloud
docker-compose restart nextcloud

# Vérifier les logs
docker-compose logs -f nextcloud
```

### Problème: Base de données inaccessible
```bash
# Vérifier PostgreSQL
docker-compose exec -T postgresql psql -U admin -d entreprise_db -c "SELECT 1"

# Réinitialiser les données
docker-compose down
docker-compose up -d
./scripts/init.ps1  # ou ./scripts/init.sh
```

---

## 📁 Structure du Projet

```
projet-docker-2/
├── docker-compose.yml       # Orchestration Docker
├── .env                     # Variables d'environnement
├── README.md               # Ce fichier
├── QUICK_REFERENCE.md      # Commandes rapides
├── TROUBLESHOOTING.md      # Aide au dépannage
│
├── scripts/
│   ├── init.ps1            # Initialisation (Windows)
│   ├── init.sh             # Initialisation (Linux)
│   ├── deploy.sh           # Déploiement
│   └── backup.sh           # Sauvegarde
│
├── services/
│   ├── web-intranet/       # PHP + Apache
│   │   └── src/
│   │       ├── index.php
│   │       ├── admin.php   # Panel d'administration
│   │       └── config.php
│   ├── api-metiers/        # Node.js + Express
│   ├── postgresql/         # Base de données
│   ├── redis/              # Cache
│   ├── postfix-dovecot/    # Serveur mail
│   ├── roundcube/          # Webmail
│   └── nextcloud/          # Cloud
│
├── shared/
│   ├── data/               # Données persistantes
│   ├── mail/               # Boîtes mail
│   └── files/              # Fichiers partagés
│
└── backup/                 # Sauvegardes
```

---

## 🎯 Cas d'Utilisation

### Scénario 1: Ajouter un nouvel employé
1. Aller sur Admin Panel
2. Ajouter l'employé
3. Email créé automatiquement
4. Compte Nextcloud créé
5. Peut envoyer des emails immédiatement

### Scénario 2: Créer un projet avec équipe
1. Admin Panel → Projets
2. Créer le projet
3. Assigner un manager
4. Créer les tâches liées
5. Les employés reçoivent les notifications

### Scénario 3: Partager des fichiers entre employés
1. Se connecter à Nextcloud
2. Uploader un fichier
3. Partager avec des collègues
4. Collaboration en temps réel

---

## 📞 Support

Pour toute question ou problème:
1. Consultez `TROUBLESHOOTING.md`
2. Vérifiez les logs: `docker-compose logs service-name`
3. Redémarrez le service: `docker-compose restart service-name`

---

**✨ Le système est prêt à l'emploi!**
