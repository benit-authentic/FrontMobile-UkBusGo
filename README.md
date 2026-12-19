# UK Bus GO - Application Mobile Flutter

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-green.svg?style=for-the-badge)

Application Flutter d'un prototype personnel de billetterie de bus universitaire. J'ai imaginé et développé seul ce projet, puis je l'ai présenté à l'Université de Kara. Il n'a pas été adopté, déployé ni utilisé par l'Université, et je n'ai pas reçu de retour officiel à ce jour.

Le backend est maintenu dans un dépôt séparé. Aucune URL d'API de production n'est actuellement configurée ; l'application utilise une API locale par défaut et accepte une URL personnalisée au lancement.

## Démo

**Voir l'application en action :** [Démo UK Bus GO sur YouTube](https://youtube.com/shorts/kr-WAdwqtSM?feature=share)

## Fonctionnalités

### Pour les Étudiants
- **Inscription et connexion sécurisée**
- **Achat de tickets de bus**
- **Recharge de compte** (FLOOZ/TMONEY)
- **Génération de QR codes** pour validation
- **Suivi du solde en temps réel**
- **Historique des transactions**
- **Interface moderne avec navigation par onglets**

### Pour les Chauffeurs
- **Connexion sécurisée**
- **Scanner QR codes des étudiants**
- **Validation des tickets**
- **Historique des validations**
- **Dashboard de bord avec statistiques**

### Fonctionnalités Communes
- **Thème sombre/clair**
- **Authentification JWT sécurisée**
- **Gestion d'état avec Riverpod**
- **Interface responsive**
- **Configuration centralisée API**
- **Connexion à l'API REST**
- **APK configurable pour la distribution**

## Stack Technique

- **Framework** : Flutter 3.x
- **Langage** : Dart
- **Gestion d'état** : Riverpod 2.0
- **Navigation** : GoRouter
- **HTTP Client** : Dio avec configuration centralisée
- **Stockage sécurisé** : flutter_secure_storage
- **QR Code** : qr_flutter, mobile_scanner
- **Backend** : API Node.js/TypeScript dans [Back-UkBus](https://github.com/benit-authentic/Back-UkBus)
- **API** : REST avec JWT Authentication
- **Architecture** : organisation en écrans, providers, services et widgets

## Structure du Projet

```
lib/
├── config/           # Configuration (thèmes, API)
│   └── api_config.dart  # Configuration centralisée API
├── models/           # Modèles de données (User, Transaction, etc.)
├── providers/        # Providers Riverpod pour gestion d'état
├── screens/          # Écrans étudiants, chauffeurs et authentification
├── services/         # Services API (UserService, TransactionService)
├── utils/            # Utilitaires et helpers
├── widgets/          # Widgets réutilisables
└── main.dart         # Point d'entrée
```

## Installation et Configuration

### Prérequis
- Flutter SDK 3.29+
- Dart SDK 3.7.2+
- Android Studio ou VS Code avec extensions Flutter
- Émulateur Android/iOS ou device physique

### Installation

1. **Cloner le repository**
```bash
git clone https://github.com/benit-authentic/FrontMobile-UkBus.git
cd FrontMobile-UkBus
```

2. **Installer les dépendances**
```bash
flutter pub get
```

3. **Configurer l'API**
Par défaut, l'application cible le backend local sur l'émulateur Android (`http://10.0.2.2:5001/api`). Pour un simulateur iOS, utilisez `http://localhost:5001/api`. Sur un appareil physique, utilisez l'adresse IP locale de l'ordinateur qui exécute le backend.

4. **Lancer l'application**
```bash
# Android emulator
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5001/api

# iOS simulator
flutter run --dart-define=API_BASE_URL=http://localhost:5001/api
```

Pour un build destiné à un backend déployé, fournissez son URL HTTPS :
```bash
flutter build apk --release --dart-define=API_BASE_URL=https://api.example.com/api
```
Remplacez `https://api.example.com/api` par l'URL réelle de votre API. Aucun backend de production n'est actuellement fourni.

## Configuration Backend

L'API Node.js/TypeScript est dans le dépôt [Back-UkBus](https://github.com/benit-authentic/Back-UkBus). Démarrez-la localement pour utiliser l'application. Avec le port `5001`, la documentation Swagger est disponible sur `http://localhost:5001/api/docs` et le health check sur `http://localhost:5001/health`.

**Configuration centralisée** : Tous les services utilisent `lib/config/api_config.dart` pour une gestion centralisée des endpoints.

## Écrans Principaux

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

## Sécurité

- **JWT Authentication** avec access et refresh tokens
- **Stockage sécurisé** des tokens avec flutter_secure_storage
- **Validation côté client** et serveur
- **Refresh automatique** des tokens expirés
- **Protection des routes** sensibles
- **Configuration API centralisée** pour éviter les endpoints hardcodés
- **Communication HTTPS** lorsque l'API est déployée ; HTTP est utilisé pour le développement local

## Thèmes et UI

- **Material Design 3** avec thèmes adaptatifs
- **Mode sombre/clair** avec persistance
- **Interface responsive** pour différentes tailles d'écran
- **Animations fluides** et transitions
- **Icônes cohérentes** et navigation intuitive

## Tests

```bash
# Tests unitaires
flutter test

# Tests d'intégration
flutter test integration_test/

# Coverage
flutter test --coverage
```

## Build et Déploiement

### Android APK
```bash
flutter build apk --release --dart-define=API_BASE_URL=https://api.example.com/api
```
Remplacez l'URL d'exemple par celle du backend déployé. L'APK sera disponible dans `build/app/outputs/flutter-apk/app-release.apk`.

### Android App Bundle
```bash
flutter build appbundle --release --dart-define=API_BASE_URL=https://api.example.com/api
```

### iOS
```bash
flutter build ios --release --dart-define=API_BASE_URL=https://api.example.com/api
```

### Configuration d'environnement
- **Production** : passer l'URL HTTPS du backend avec `--dart-define=API_BASE_URL=...`
- **Développement Android** : l'URL par défaut est `http://10.0.2.2:5001/api`
- **Test** : utiliser l'écran de test API ou le health check du backend (`/health`)

## Contribution

1. Fork le projet
2. Créer une branche feature (`git checkout -b feature/nouvelle-fonctionnalite`)
3. Commit les changements (`git commit -am 'Ajout nouvelle fonctionnalité'`)
4. Push vers la branche (`git push origin feature/nouvelle-fonctionnalite`)
5. Créer une Pull Request

## Conventions de Code

- **Nommage** : camelCase pour variables et fonctions
- **Architecture** : Séparation claire entre UI, logique métier et services
- **Documentation** : Commentaires JSDoc pour les fonctions importantes
- **Commits** : Format Conventional Commits (`feat:`, `fix:`, `docs:`, etc.)

## Débogage

### Logs de débogage
L'application inclut des logs détaillés pour le débogage :
```dart
debugPrint('Initialisation de l\'application...');
```

### Tests de connectivité
Utiliser le bouton "Tester la connexion" dans l'interface étudiant pour vérifier la connexion au backend.

## Licence

Ce projet est sous licence MIT. Voir le fichier [LICENSE](LICENSE) pour plus de détails.

## Support

Pour signaler un problème, ouvrez une [issue GitHub](https://github.com/benit-authentic/FrontMobile-UkBus/issues).

---

**UK Bus GO** - Transport universitaire digitalisé
