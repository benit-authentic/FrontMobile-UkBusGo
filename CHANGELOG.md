# Changelog

Toutes les modifications notables de ce projet seront documentées dans ce fichier.

Le format est basé sur [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
et ce projet adhère au [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2025-01-18

### Ajouté
- 🎉 **Version initiale de UK Bus GO**
- ✨ Interface complète pour étudiants avec navigation par onglets
- ✨ Interface complète pour chauffeurs avec scanner QR
- 🔐 Authentification JWT sécurisée avec refresh tokens
- 💳 Système d'achat de tickets et recharge mobile money
- 📱 Support des thèmes sombre/clair
- 🏗️ Architecture Clean avec Riverpod pour la gestion d'état
- 📊 Tableaux de bord avec statistiques en temps réel
- 📱 Scanner QR codes pour validation des tickets
- 📈 Historique complet des transactions et validations
- 🔒 Stockage sécurisé des tokens et données utilisateur
- 🌐 Gestion hors ligne et synchronisation
- 🎨 Interface Material Design 3 responsive
- 🧪 Tests unitaires et d'intégration
- 📝 Documentation complète avec README détaillé

### Fonctionnalités Étudiants
- Inscription et connexion sécurisée
- Achat de tickets de bus
- Recharge de compte via FLOOZ/TMONEY
- Génération de QR codes pour validation
- Suivi du solde en temps réel
- Historique des transactions

### Fonctionnalités Chauffeurs
- Connexion sécurisée
- Scanner QR codes des étudiants
- Validation des tickets
- Historique des validations
- Dashboard avec statistiques

### Technique
- Flutter 3.x avec Dart
- Riverpod 2.0 pour la gestion d'état
- Dio pour les appels API
- flutter_secure_storage pour la sécurité
- qr_flutter et mobile_scanner pour les QR codes
- GoRouter pour la navigation
- Architecture modulaire et maintenable

## [Unreleased]

### À venir
- 🔔 Notifications push
- 🗺️ Géolocalisation des bus en temps réel
- 📊 Analytics et rapports avancés
- 🌍 Support multilingue
- 💼 Interface administrateur
- 🔄 Synchronisation offline avancée
