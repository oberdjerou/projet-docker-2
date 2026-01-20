# 📝 GUIDE D'UTILISATION - SYSTÈME EMAIL

## 🎯 Objectif
Tous les employés de Mini-SI doivent pouvoir:
1. ✉️ Accéder à leur webmail (Roundcube)
2. 📤 Envoyer des emails entre collègues
3. 📥 Recevoir les emails
4. 📁 Partager des fichiers (Nextcloud)

---

## ✅ État Actuel du Système

### Services Opérationnels
- ✅ PostgreSQL: 7 employés en BD
- ✅ Postfix/Dovecot: Tous les comptes mail créés
- ✅ Roundcube Webmail: Configuration corrigée
- ✅ Nextcloud: Partage fichiers
- ⚠️ Envoi d'emails: À investiguer

---

## 🔐 Accès Webmail (Roundcube)

### URL
```
http://localhost:8081
```

### Comptes Disponibles
```
1. kouria.tasko@entreprise.local        / Kouria123!@
2. begeura.tasko@entreprise.local       / Begeura123!@
3. oumar.berdjerou@entreprise.local     / Oumar123!@
4. sokhna.khadija@entreprise.local      / Sokhna123!@
5. ndeye.bineta@entreprise.local        / Ndeye123!@
6. khadim.gueye@entreprise.local        / Khadim123!@
7. mada.faye@entreprise.local           / Mada123!@
```

### 📋 Comment Se Connecter
1. Ouvrez: http://localhost:8081
2. Email: `kouria.tasko@entreprise.local`
3. Password: `Kouria123!@`
4. Cliquez "Login"

### 📧 Comment Envoyer un Email
1. Connectez-vous à Roundcube
2. Cliquez sur "Compose" (en haut à gauche)
3. Remplissez:
   - **To:** begeura.tasko@entreprise.local
   - **Subject:** Mon premier email de test
   - **Body:** Bonjour, c'est un test!
4. Cliquez "Send"

### ✓ Recevoir les Emails
1. La boîte de réception affiche les emails reçus
2. Cliquez sur un email pour le lire
3. Répondez si désiré

---

## 🔐 Accès Nextcloud (Partage Fichiers)

### URL
```
http://localhost:8082
```

### Admin Account (pour configuration)
```
Username: kouria_tasko
Password: NextcloudPass123!@
```

### Comptes Employés
```
1. kouria_tasko          / Kouria123!@
2. begeura_tasko         / Begeura123!@
3. oumar_berdjerou       / Oumar123!@
4. sokhna_khadija        / Sokhna123!@
5. ndeye_bineta          / Ndeye123!@
6. khadim_gueye          / Khadim123!@
7. mada_faye             / Mada123!@
```

---

## 🆘 Dépannage

### Problème: "Impossible d'envoyer d'emails"

**État Connu:**
- L'image Postfix/Dovecot utilisée (`mailserver/docker-mailserver`) a un problème d'écriture dans sa queue

**Solutions à Essayer:**

#### Solution 1: Redémarrer le service (Rapide)
```bash
cd c:\Users\HP\Desktop\projet-docker-2
docker-compose restart postfix-dovecot
```

**Attendez 30 secondes, puis testez.**

#### Solution 2: Vérifier les Logs
```bash
docker-compose logs postfix-dovecot
```

Cherchez des messages d'erreur.

#### Solution 3: Alternative Mail Server (Recommandé)
Remplacer l'image dans `docker-compose.yml`:

**Avant (Problématique):**
```yaml
postfix-dovecot:
  image: mailserver/docker-mailserver:latest
```

**Après (Alternative):**
```yaml
postfix-dovecot:
  image: boky/postfix:latest
  # ou
  # image: analogic/poste.io:latest
```

Puis:
```bash
docker-compose down
docker-compose up -d postfix-dovecot
```

### Problème: "Pas d'accès à Roundcube"

**Vérification:**
```bash
# Vérifier que le service fonctionne
docker-compose ps roundcube

# Vérifier le port
curl http://localhost:8081
```

Si ne répond pas:
```bash
docker-compose restart roundcube
```

### Problème: "Accès Nextcloud impossible"

**Vérification:**
```bash
curl http://localhost:8082
```

Si ne répond pas:
```bash
docker-compose restart nextcloud
```

---

## 🧪 TEST COMPLET

### Procédure de Validation

#### Étape 1: Vérifier les Services (2 min)
```bash
docker-compose ps
```
Tous les services doivent être "Up"

#### Étape 2: Tester Roundcube (5 min)
1. Allez à http://localhost:8081
2. Login avec kouria.tasko@entreprise.local / Kouria123!@
3. Vérifiez la boîte de réception

#### Étape 3: Tester Nextcloud (5 min)
1. Allez à http://localhost:8082
2. Login avec kouria_tasko / NextcloudPass123!@
3. Uploadez un fichier de test

#### Étape 4: Tester l'Email (10 min)
1. Allez à http://localhost:8081
2. Login avec kouria.tasko@entreprise.local
3. Composez un email vers begeura.tasko@entreprise.local
4. Envoyez
5. Connectez-vous avec begeura.tasko@entreprise.local
6. Vérifiez que l'email est reçu

---

## 📊 Résumé des Services

| Service | URL | Port | Username | Password |
|---------|-----|------|----------|----------|
| **Webmail** | http://localhost:8081 | 8081 | kouria.tasko@entreprise.local | Kouria123!@ |
| **Nextcloud** | http://localhost:8082 | 8082 | kouria_tasko | NextcloudPass123!@ |
| **Intranet** | http://localhost:8080 | 8080 | - | - |
| **API** | http://localhost:3000/api | 3000 | - | - |
| **PostgreSQL** | localhost | 5432 | admin | SecurePass123!@ |
| **Redis** | localhost | 6379 | (password) | RedisPass456!@ |

---

## 📞 Support

### Commandes Utiles

**Voir l'état des services:**
```bash
docker-compose ps
```

**Voir les logs:**
```bash
docker-compose logs postfix-dovecot
docker-compose logs roundcube
```

**Redémarrer tous les services:**
```bash
docker-compose restart
```

**Redémarrer un service spécifique:**
```bash
docker-compose restart postfix-dovecot
docker-compose restart roundcube
docker-compose restart nextcloud
```

---

## 📝 Notes

- ✅ Tous les 7 employés ont des comptes mailaux
- ✅ Roundcube configuration corrigée pour Docker DNS
- ✅ Nextcloud prêt pour partage de fichiers
- ⚠️ Envoi d'emails: Image Postfix à investiguer
- 🔄 Solution de remplacement d'image disponible

---

**Guide Mis à Jour:** 2024  
**Système:** Mini-SI Conteneurisé  
**Statut:** Opérationnel (avec attention requise sur mail)

