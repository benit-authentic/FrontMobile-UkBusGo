# 🚌 UK Bus GO - Application Mobile Flutter

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-green.svg?style=for-the-badge)

Application mobile de transport universitaire digitalisé pour l'Université de Kara, développée avec Flutter. Cette application permet aux étudiants d'acheter et gérer leurs tickets de bus, et aux chauffeurs de valider les tickets via scan QR.

## 📱 Fonctionnalités

### Pour les Étudiants 🎓
- ✅ **Inscription et connexion sécurisée**
- ✅ **Achat de tickets de bus**
- ✅ **Recharge de compte** (FLOOZ/TMONEY)
- ✅ **Génération de QR codes** pour validation
- ✅ **Suivi du solde en temps réel**
- ✅ **Historique des transactions**
- ✅ **Interface moderne avec navigation par onglets**

### Pour les Chauffeurs 🚗
- ✅ **Connexion sécurisée**
- ✅ **Scanner QR codes des étudiants**
- ✅ **Validation des tickets**
- ✅ **Historique des validations**
- ✅ **Dashboard de bord avec statistiques**

### Fonctionnalités Communes 🔧
- ✅ **Thème sombre/clair**
- ✅ **Authentification JWT sécurisée**
- ✅ **Gestion d'état avec Riverpod**
- ✅ **Interface responsive**
- ✅ **Gestion hors ligne**

## 🛠️ Stack Technique

- **Framework** : Flutter 3.x
- **Langage** : Dart
- **Gestion d'état** : Riverpod 2.0
- **Navigation** : GoRouter
- **HTTP Client** : Dio
- **Stockage sécurisé** : flutter_secure_storage
- **QR Code** : qr_flutter, mobile_scanner
- **Architecture** : Clean Architecture avec providers

## 📁 Structure du Projet

```
lib/
├── config/           # Configuration (thèmes, API)
├── models/           # Modèles de données
├── providers/        # Providers Riverpod
├── screens/          # Écrans de l'application
├── services/         # Services (API, authentification)
├── utils/            # Utilitaires et helpers
├── widgets/          # Widgets réutilisables
└── main.dart         # Point d'entrée
```

## 🚀 Installation et Configuration

### Prérequis
- Flutter SDK 3.0+
- Dart SDK 3.0+
- Android Studio ou VS Code
- Émulateur Android/iOS ou device physique

### Installation

1. **Cloner le repository**
```bash
git clone https://github.com/[votre-username]/frontbus.git
cd frontbus
```

2. **Installer les dépendances**
```bash
flutter pub get
```

3. **Configuration de l'API**
Modifier l'URL de l'API dans `lib/services/user_service.dart` :
```dart
// Pour émulateur Android
static const String baseUrl = 'http://10.0.2.2:5000/api';

// Pour device physique (remplacez par votre IP)
static const String baseUrl = 'http://192.168.1.100:5000/api';
```

4. **Lancer l'application**
```bash
flutter run
```

## 🔧 Configuration Backend

Cette application nécessite le backend Node.js/TypeScript compagnon. Assurez-vous que le serveur backend est démarré sur le port 5000.

**Endpoints requis :**
- `POST /api/students/login` - Connexion étudiant
- `POST /api/drivers/login` - Connexion chauffeur
- `GET /api/students/me` - Profil étudiant
- `GET /api/drivers/me` - Profil chauffeur
- `POST /api/students/buy-ticket` - Achat de tickets
- `POST /api/students/recharge` - Recharge de compte
- `GET /api/health` - Health check

## 📱 Écrans Principaux

### Interface Étudiant
- **MainStudentScreen** : Navigation principale avec 4 onglets
- **StudentDashboard** : Tableau de bord avec solde et tickets
- **StudentBuyTicketsPage** : Achat de tickets
- **StudentRechargePage** : Recharge via mobile money
- **StudentHistoryPage** : Historique des transactions

### Interface Chauffeur
- **DriverMainPage** : Navigation principale avec 3 onglets
- **DriverDashboard** : Statistiques et tableau de bord
- **DriverScanPage** : Scanner QR codes
- **DriverHistoryPage** : Historique des validations

## 🔐 Sécurité

- **JWT Authentication** avec access et refresh tokens
- **Stockage sécurisé** des tokens avec flutter_secure_storage
- **Validation côté client** et serveur
- **Refresh automatique** des tokens expirés
- **Protection des routes** sensibles

## 🎨 Thèmes et UI

- **Material Design 3** avec thèmes adaptatifs
- **Mode sombre/clair** avec persistance
- **Interface responsive** pour différentes tailles d'écran
- **Animations fluides** et transitions
- **Icônes cohérentes** et navigation intuitive

## 🧪 Tests

```bash
# Tests unitaires
flutter test

# Tests d'intégration
flutter test integration_test/

# Coverage
flutter test --coverage
```

## 📦 Build et Déploiement

### Android APK
```bash
flutter build apk --release
```

### Android App Bundle
```bash
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

## 🤝 Contribution

1. Fork le projet
2. Créer une branche feature (`git checkout -b feature/nouvelle-fonctionnalite`)
3. Commit les changements (`git commit -am 'Ajout nouvelle fonctionnalité'`)
4. Push vers la branche (`git push origin feature/nouvelle-fonctionnalite`)
5. Créer une Pull Request

## 📝 Conventions de Code

- **Nommage** : camelCase pour variables et fonctions
- **Architecture** : Séparation claire entre UI, logique métier et services
- **Documentation** : Commentaires JSDoc pour les fonctions importantes
- **Commits** : Format Conventional Commits (`feat:`, `fix:`, `docs:`, etc.)

## 🐛 Débogage

### Logs de débogage
L'application inclut des logs détaillés pour le débogage :
```dart
debugPrint('🚀 Initialisation de l\'application...');
```

### Tests de connectivité
Utiliser le bouton "Tester la connexion" dans l'interface étudiant pour vérifier la connexion au backend.

## 📄 Licence

Ce projet est sous licence MIT. Voir le fichier [LICENSE](LICENSE) pour plus de détails.

## 👥 Équipe

- **Développement** : Bénit EDOUH-SEWA
- **Institution** : Université de Kara
- **Année** : 2025

## 📞 Support

Pour toute question ou problème :
- Créer une issue sur GitHub
- Email : [votre-email@example.com]

---

**UK Bus GO** - Transport universitaire digitalisé 🚌✨
