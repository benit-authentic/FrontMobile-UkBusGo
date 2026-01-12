# 🚌 UK Bus GO - Application Mobile Flutter

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Railway](https://img.shields.io/badge/Railway-0B0D0E?style=for-the-badge&logo=railway&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-green.svg?style=for-the-badge)

Application mobile de transport universitaire digitalisé pour l'Université de Kara, développée avec Flutter. Cette application permet aux étudiants d'acheter et gérer leurs tickets de bus, et aux chauffeurs de valider les tickets via scan QR.

**🚀 Backend déployé sur Railway :** [`web-production-554b.up.railway.app`](https://web-production-554b.up.railway.app/api/docs)

## 🎥 Démo

📹 **Voir l'application en action :** [Démo UK Bus GO sur YouTube](https://youtube.com/shorts/kr-WAdwqtSM?feature=share)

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
- ✅ **Configuration centralisée API**
- ✅ **Connexion temps réel Railway**
- ✅ **APK prêt pour distribution**

## 🛠️ Stack Technique

- **Framework** : Flutter 3.x
- **Langage** : Dart
- **Gestion d'état** : Riverpod 2.0
- **Navigation** : GoRouter
- **HTTP Client** : Dio avec configuration centralisée
- **Stockage sécurisé** : flutter_secure_storage
- **QR Code** : qr_flutter, mobile_scanner
- **Backend** : Node.js/TypeScript sur Railway
- **API** : REST avec JWT Authentication
- **Architecture** : Clean Architecture avec providers

## 📁 Structure du Projet

```
lib/
├── config/           # Configuration (thèmes, API Railway)
│   └── api_config.dart  # Configuration centralisée API
├── models/           # Modèles de données (User, Transaction, etc.)
├── providers/        # Providers Riverpod pour gestion d'état
├── screens/          # Écrans de l'application
│   ├── student/      # Interface étudiants
│   ├── driver/       # Interface chauffeurs
│   └── auth/         # Authentification
├── services/         # Services API (UserService, TransactionService)
├── utils/            # Utilitaires et helpers
├── widgets/          # Widgets réutilisables
└── main.dart         # Point d'entrée
```

## 🚀 Installation et Configuration

### Prérequis
- Flutter SDK 3.16.0+
- Dart SDK 3.0+
- Android Studio ou VS Code avec extensions Flutter
- Émulateur Android/iOS ou device physique

### Installation

1. **Cloner le repository**
```bash
git clone https://github.com/benitomalo/UK.git
cd UK/frontbus
```

2. **Installer les dépendances**
```bash
flutter pub get
```

3. **Configuration API Railway (Production)**
L'application est configurée par défaut pour se connecter au backend Railway via `lib/config/api_config.dart` :
```dart
class ApiConfig {
  static const String baseUrl = 'https://web-production-554b.up.railway.app/api';
}
```

4. **Configuration pour développement local (optionnel)**
Pour utiliser un backend local, modifier `lib/config/api_config.dart` :
```dart
// Pour émulateur Android
static const String baseUrl = 'http://10.0.2.2:5000/api';

// Pour device physique (remplacez par votre IP)
static const String baseUrl = 'http://192.168.1.100:5000/api';
```

5. **Lancer l'application**
```bash
flutter run
```

6. **Build APK de production**
```bash
flutter build apk --release
```
L'APK sera générée dans `build/app/outputs/flutter-apk/app-release.apk`

## 🔧 Configuration Backend

Cette application consomme l'API REST déployée sur Railway. 

**🚀 Backend Production** : [https://web-production-554b.up.railway.app](https://web-production-554b.up.railway.app)

**Endpoints disponibles :**
- `POST /api/students/login` - Connexion étudiant
- `POST /api/drivers/login` - Connexion chauffeur  
- `GET /api/students/me` - Profil étudiant
- `GET /api/drivers/me` - Profil chauffeur
- `POST /api/students/buy-ticket` - Achat de tickets
- `POST /api/students/recharge` - Recharge de compte
- `POST /api/validations` - Validation QR codes
- `GET /api/health` - Health check

**Configuration centralisée** : Tous les services utilisent `lib/config/api_config.dart` pour une gestion centralisée des endpoints.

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
- **Configuration API centralisée** pour éviter les endpoints hardcodés
- **Communication HTTPS** avec le backend Railway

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

### Android APK (Production avec Railway)
```bash
# S'assurer que ApiConfig pointe vers Railway (par défaut)
flutter build apk --release
```
L'APK sera disponible dans `build/app/outputs/flutter-apk/app-release.apk`

### Android App Bundle
```bash
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

### Configuration d'environnement
- **Production** : Backend Railway configuré par défaut
- **Développement** : Modifier `lib/config/api_config.dart` pour backend local
- **Test** : Utiliser l'endpoint `/api/health` pour vérifier la connectivité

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
