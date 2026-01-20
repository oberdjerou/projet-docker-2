#!/bin/bash

# ===================================================================
# MINI-SI DÉMARRAGE RAPIDE
# ===================================================================

echo "🚀 Démarrage Mini-SI d'Entreprise..."
echo ""

# Vérifier Docker
if ! command -v docker &> /dev/null; then
    echo "❌ Docker n'est pas installé!"
    exit 1
fi

echo "✅ Docker détecté"
echo ""

# Aller au répertoire
cd "$(dirname "$0")" || exit

# Arrêter les anciens services
echo "🛑 Arrêt des services existants..."
docker-compose -f docker-compose-essential.yml down 2>/dev/null

# Démarrer
echo "🚀 Démarrage des services..."
docker-compose -f docker-compose-essential.yml up -d

# Attendre
echo "⏳ Attente de l'initialisation (30 secondes)..."
sleep 30

# Vérifier
echo ""
echo "📊 État des services:"
docker-compose -f docker-compose-essential.yml ps

# Afficher les URLs
echo ""
echo "✅ Services démarrés!"
echo ""
echo "🌐 Accès aux services:"
echo "   Web Intranet:   http://localhost:8080"
echo "   API Métiers:    http://localhost:3000/api"
echo "   Health Check:   http://localhost:3000/health"
echo ""
echo "📊 Données:"
echo "   Employés: 7 pré-chargés"
echo "   Admin: Kouria Tasko"
echo "   DB: PostgreSQL"
echo "   Cache: Redis"
echo ""
echo "✅ Prêt pour démonstration! 🎉"
