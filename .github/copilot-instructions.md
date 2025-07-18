Instructions pour le Front-End Flutter – Application Bus Tickets 
Ce document décrit les directives pour le développement de l’application mobile Flutter dans le dossier frontbus, destinée aux étudiants (achat/recharge de tickets, QR code) et aux chauffeurs (validation des tickets). L’objectif est de consommer l’API REST backend tout en offrant une UX fluide, sécurisée, et responsive. Ces instructions respectent les conventions générales du projet tout en adoptant les meilleures pratiques Flutter.
le dossier backuk contient le backend (Node.js/TypeScript, Express, etc.) et frontbus est le front-end Flutter.
🛠️ Stack Technique

Flutter : Framework UI multiplateforme (iOS/Android)
Dart : Langage avec typage fort
Riverpod 2.0 : Gestion d’état (préférée pour sa simplicité et son typage)
Dio : Client HTTP pour consommer l’API REST
flutter_secure_storage : Stockage sécurisé des tokens JWT
GoRouter : Navigation typée et sécurisée
Dart Analyzer + Prettier : Formatage et linting automatiques
Flutter Test : Tests unitaires et d’intégration (80 % de couverture minimum)


🧠 Règles Générales

Typage strict : Utiliser des classes Dart typées, éviter dynamic.
Architecture modulaire : Séparer la logique métier, les widgets, et les services.
Nommage : camelCase pour variables, fonctions, fichiers (ex. : studentService.dart, buyTicketScreen.dart).
Tests : Viser 80 % de couverture avec Flutter Test (widgets, services, providers).
Environnement : Gérer les variables d’environnement avec .env via flutter_dotenv.
Commits : Suivre Conventional Commits (feat:, fix:, chore:, etc.).
Responsive UI : Utiliser MediaQuery et widgets adaptatifs (LayoutBuilder, Flexible).
Internationalisation : Prévoir flutter_localizations pour traductions futures.


📁 Structure du Projet
lib/
├── screens/           // Écrans principaux (ex. : login, home, buyTicket)
├── widgets/           // Widgets réutilisables (ex. : customButton, qrScanner)
├── services/          // Logique de communication API (ex. : authService, ticketService)
├── models/            // Classes Dart correspondant aux modèles backend
├── providers/         // Providers Riverpod pour la gestion d’état
├── utils/             // Fonctions utilitaires, constantes, extensions
├── config/            // Configuration (Dio, env, etc.)
├── routes/            // Configuration GoRouter
└── main.dart          // Point d’entrée


🔐 Gestion de l’Authentification

JWT : Stocker accessToken (15 min) et refreshToken (1 an) avec flutter_secure_storage.
Intercepteur Dio : Ajouter Authorization: Bearer <token> aux requêtes et gérer les erreurs 401 (redirection vers login).
Refresh Token : Implémenter une logique pour renouveler l’access token automatiquement via /api/auth/refresh.

Exemple : Service d’Authentification
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:bus_tickets/models/auth_model.dart';

class AuthService {
  final Dio _dio = Dio(BaseOptions(baseUrl: 'http://localhost:5000/api'));
  final _storage = FlutterSecureStorage();

  AuthService() {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _storage.read(key: 'accessToken');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (DioError e, handler) async {
        if (e.response?.statusCode == 401) {
          // Tenter de rafraîchir le token
          final newToken = await _refreshToken();
          if (newToken != null) {
            e.requestOptions.headers['Authorization'] = 'Bearer $newToken';
            return handler.resolve(await _dio.fetch(e.requestOptions));
          }
          // Rediriger vers login si refresh échoue
          return handler.reject(e);
        }
        return handler.next(e);
      },
    ));
  }

  Future<AuthResponse?> login(String phone, String password, String role) async {
    final response = await _dio.post('/$role/login', data: {
      'phone': phone,
      'password': password,
    });
    final authResponse = AuthResponse.fromJson(response.data['data']);
    await _storage.write(key: 'accessToken', value: authResponse.accessToken);
    await _storage.write(key: 'refreshToken', value: authResponse.refreshToken);
    return authResponse;
  }

  Future<String?> _refreshToken() async {
    final refreshToken = await _storage.read(key: 'refreshToken');
    if (refreshToken == null) return null;
    final response = await _dio.post('/auth/refresh', data: {
      'refreshToken': refreshToken,
    });
    final newAccessToken = response.data['data']['accessToken'];
    await _storage.write(key: 'accessToken', value: newAccessToken);
    return newAccessToken;
  }
}


🗂️ Modèles de Données
Créer des classes Dart pour chaque modèle backend (Student, Driver, Transaction, Validation). Utiliser json_serializable pour la sérialisation JSON.
Exemple : Modèle Student
import 'package:json_annotation/json_annotation.dart';

part 'student.g.dart';

@JsonSerializable()
class Student {
  final String id;
  final String firstName;
  final String lastName;
  final String phone;
  final double balance;
  final List<TransactionHistory> history;

  Student({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.balance,
    required this.history,
  });

  factory Student.fromJson(Map<String, dynamic> json) => _$StudentFromJson(json);
  Map<String, dynamic> toJson() => _$StudentToJson(this);
}

@JsonSerializable()
class TransactionHistory {
  final String type;
  final double amount;
  final DateTime date;

  TransactionHistory({
    required this.type,
    required this.amount,
    required this.date,
  });

  factory TransactionHistory.fromJson(Map<String, dynamic> json) => _$TransactionHistoryFromJson(json);
  Map<String, dynamic> toJson() => _$TransactionHistoryToJson(this);
}

Générer les fichiers .g.dart avec :
flutter pub run build_runner build


📱 Écrans Principaux
Étudiants

LoginScreen : Formulaire de connexion (phone, password).
RegisterScreen : Inscription (firstName, lastName, phone, password).
HomeScreen : Affiche solde, historique, boutons pour acheter/recharger.
BuyTicketScreen : Formulaire pour acheter des tickets (quantité, QR généré).
RechargeScreen : Formulaire pour recharger (montant, réseau FLOOZ/TMONEY).
HistoryScreen : Liste de l’historique des transactions.

Chauffeurs

LoginScreen : Formulaire de connexion (phone, password).
RegisterScreen : Inscription (firstName, lastName, phone, password).
HomeScreen : Bouton pour scanner QR et liste des validations du jour.
ValidationScreen : Interface pour scanner et valider un QR code.


🧩 Gestion d’État avec Riverpod
Utiliser Riverpod pour gérer :

État d’authentification : StateProvider pour suivre l’utilisateur connecté.
Données API : FutureProvider pour les appels API (ex. : historique, solde).
État local : StateNotifierProvider pour les formulaires ou interactions complexes.

Exemple : Provider pour l’Utilisateur Connecté
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bus_tickets/models/student.dart';

final authProvider = StateProvider<Student?>((ref) => null);

class TicketService extends StateNotifier<AsyncValue<List<TransactionHistory>>> {
  TicketService() : super(const AsyncValue.loading()) {
    fetchHistory();
  }

  Future<void> fetchHistory() async {
    state = const AsyncValue.loading();
    try {
      final response = await Dio().get('http://localhost:5000/api/students/history');
      final history = (response.data['data'] as List)
          .map((json) => TransactionHistory.fromJson(json))
          .toList();
      state = AsyncValue.data(history);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}

final ticketHistoryProvider = StateNotifierProvider<TicketService, AsyncValue<List<TransactionHistory>>>((ref) => TicketService());


🚪 Navigation avec GoRouter
Configurer des routes typées avec redirection basée sur l’état d’authentification.
Exemple : Configuration GoRouter
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:bus_tickets/screens/login_screen.dart';
import 'package:bus_tickets/screens/home_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final storage = FlutterSecureStorage();

  return GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => HomeScreen(),
        redirect: (context, state) async {
          final token = await storage.read(key: 'accessToken');
          return token == null ? '/login' : null;
        },
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => RegisterScreen(),
      ),
      GoRoute(
        path: '/buy-ticket',
        builder: (context, state) => BuyTicketScreen(),
      ),
      GoRoute(
        path: '/recharge',
        builder: (context, state) => RechargeScreen(),
      ),
      GoRoute(
        path: '/history',
        builder: (context, state) => HistoryScreen(),
      ),
      GoRoute(
        path: '/validation',
        builder: (context, state) => ValidationScreen(),
      ),
    ],
  );
});

Utiliser dans main.dart :
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bus_tickets/routes/router.dart';

void main() {
  runApp(ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.routerProvider;
    return MaterialApp.router(
      routerConfig: router,
      theme: ThemeData(primarySwatch: Colors.blue),
    );
  }
}


🔒 Sécurité

Validation des entrées : Valider les formulaires côté client avec des packages comme form_field_validator.
Stockage sécurisé : Utiliser flutter_secure_storage pour les tokens.
Protection des routes : Rediriger vers /login si l’utilisateur n’est pas authentifié.
Gestion des erreurs : Afficher des toasts (ex. : fluttertoast) pour les erreurs API.


📱 UX/UI

Design : Utiliser Material 3 pour une interface moderne et cohérente.
Responsive : Adapter les layouts avec MediaQuery et LayoutBuilder.
QR Code : Utiliser qr_code_scanner pour la validation des tickets (chauffeurs).
Toasts : Utiliser fluttertoast pour les notifications (succès, erreurs).
Loading : Afficher des CircularProgressIndicator pendant les appels API.
Infinite Scroll : Implémenter ListView.builder pour l’historique.


🧪 Tests

Unitaires : Tester les services (AuthService, TicketService) avec flutter_test.
Widgets : Tester les composants UI clés (ex. : formulaires, boutons).
Intégration : Simuler les appels API avec mocktail ou http_mock_adapter.
Viser 80 % de couverture avec flutter test --coverage.


🚀 Lancement Local
flutter pub get
flutter run


Variables d’environnement dans .env :API_URL=http://localhost:5000/api




🐳 Docker (Optionnel)
Si le backend est dockerisé, s’assurer que l’URL API est accessible depuis le device/emulator.

📝 Bonus & Suggestions

Amélioration 1 : Utiliser json_serializable pour tous les modèles (gain de temps, fiabilité).
Amélioration 2 : Implémenter flutter_localizations pour supporter plusieurs langues.
Amélioration 3 : Ajouter un mode hors ligne (cache des données avec hive ou shared_preferences).
Amélioration 4 : Configurer Sentry pour le monitoring des erreurs en prod.
CI/CD : Configurer GitHub Actions pour lint, tests, et build APK.


📄 Licence
MIT