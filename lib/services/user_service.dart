import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user.dart';
import '../providers/user_session_provider.dart';
import '../config/api_config.dart';
import '../utils/error_utils.dart';
import '../utils/api_error_interceptor.dart';

class UserService {
  
  static Future<String?> getUserType() async {
    return await _storage.read(key: 'userType');
  }
  static Future<String?> getAccessToken() async {
    return await _storage.read(key: 'accessToken');
  }
  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: ApiConfig.getBaseUrl(),
      headers: ApiConfig.defaultHeaders,
      connectTimeout: ApiConfig.defaultTimeout,
      receiveTimeout: ApiConfig.defaultTimeout,
    ),
  );
  static final FlutterSecureStorage _storage = const FlutterSecureStorage();

  static void init() {
    _dio.interceptors.clear();
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _storage.read(key: 'accessToken');
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (DioException e, handler) async {
          // N'applique PAS le refresh sur les endpoints login/register
          final path = e.requestOptions.path;
          if (e.response?.statusCode == 401 &&
              !path.contains('/login') &&
              !path.contains('/register')) {
            final newToken = await _refreshToken();
            if (newToken != null) {
              e.requestOptions.headers['Authorization'] = 'Bearer $newToken';
              return handler.resolve(await _dio.fetch(e.requestOptions));
            }
            // Rediriger vers login si refresh échoue (à gérer côté UI)
            return handler.reject(e);
          }
          return handler.next(e);
        },
      ),
    );
    
    // Ajouter l'intercepteur de gestion d'erreurs
    _dio.interceptors.add(ApiErrorInterceptor());
  }

  static Future<User?> login(String phone, String password, String userType, dynamic ref) async {
    try {
      final endpoint = userType == 'student' ? '/students/login' : '/drivers/login';
      print('DEBUG: Tentative de connexion sur $endpoint');
      
      final response = await _dio.post(endpoint, data: {
        'phone': phone,
        'password': password,
      });
      
      print('DEBUG: Réponse reçue - Status: ${response.statusCode}');
      print('DEBUG: Réponse data: ${response.data}');
      
      // Vérifier que la réponse est un succès
      if (response.data['success'] != true) {
        print('DEBUG: Backend retourne success=false');
        return null;
      }
      
      final data = response.data['data'];
      print('DEBUG: Data extraite: $data');
      
      // Vérifier que les tokens sont présents
      if (data['accessToken'] == null || data['refreshToken'] == null) {
        print('DEBUG: Tokens manquants dans la réponse');
        return null;
      }
      
      // Stocker les tokens JWT, le type d'utilisateur et l'id utilisateur
      await _storage.write(key: 'accessToken', value: data['accessToken']);
      await _storage.write(key: 'refreshToken', value: data['refreshToken']);
      await _storage.write(key: 'userType', value: userType);
      
      if (data['student'] != null) {
        print('DEBUG: Données étudiant trouvées: ${data['student']}');
        await _storage.write(key: 'userId', value: data['student']['id']);
        final fullName = '${data['student']['firstName']} ${data['student']['lastName']}';
        await _storage.write(key: 'userName', value: fullName);
        final user = User(
          id: data['student']['id'],
          name: fullName,
          type: UserType.student,
        );
        UserChangeService.notifyUserChange(ref);
        return user;
      } else if (data['driver'] != null) {
        print('DEBUG: Données chauffeur trouvées: ${data['driver']}');
        await _storage.write(key: 'userId', value: data['driver']['id']);
        final fullName = '${data['driver']['firstName']} ${data['driver']['lastName']}';
        await _storage.write(key: 'userName', value: fullName);
        final user = User(
          id: data['driver']['id'],
          name: fullName,
          type: UserType.driver,
        );
        UserChangeService.notifyUserChange(ref);
        return user;
      } else {
        print('DEBUG: Aucune donnée student/driver trouvée dans la réponse');
        print('DEBUG: Clés disponibles dans data: ${data.keys.toList()}');
      }
      
      UserChangeService.notifyUserChange(ref);
      return null;
    } on DioException catch (e) {
      print('DEBUG: DioException lors du login: ${e.response?.statusCode} - ${e.response?.data}');
      
      if (e.response?.statusCode == 401) {
        // Identifiants invalides - retourner null pour message spécifique
        return null;
      }
      
      if (e.response?.statusCode == 400) {
        // Validation error
        throw Exception(ErrorUtils.parseBackendError(e.response?.data['message']));
      }
      
      if (e.type == DioExceptionType.connectionTimeout || 
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        print('DEBUG: Problème de connectivité réseau');
        throw Exception('Problème de connexion réseau. Vérifiez votre connexion internet.');
      }
      
      throw Exception('Erreur serveur. Veuillez réessayer plus tard.');
    } catch (e) {
      print('DEBUG: Erreur générale lors du login: $e');
      throw Exception('Une erreur inattendue s\'est produite.');
    }
  }

  static Future<dynamic> register({
    required String phone,
    required String password,
    required String firstName,
    required String lastName,
    required String userType,
  }) async {
    try {
      final endpoint = userType == 'student' ? '/students/register' : '/drivers/register';
      final response = await _dio.post(endpoint, data: {
        'phone': phone,
        'password': password,
        'firstName': firstName,
        'lastName': lastName,
      });
      
      // Vérifier la réponse
      if (response.data['success'] == true) {
        final data = response.data['data'];
        await _storage.write(key: 'userType', value: userType);
        if (data['id'] != null) {
          await _storage.write(key: 'userId', value: data['id']);
        }
        // L'inscription renvoie l'utilisateur créé, mais pas de tokens
        return User(
          id: data['id'],
          name: '${data['firstName']} ${data['lastName']}',
          type: userType == 'student' ? UserType.student : UserType.driver,
        );
      } else {
        // Backend retourne une erreur
        final message = response.data['message'] ?? 'Erreur lors de l\'inscription';
        return ErrorUtils.parseBackendError(message);
      }
    } on DioException catch (e) {
      print('DEBUG: DioException lors de l\'inscription: ${e.response?.statusCode} - ${e.response?.data}');
      
      if (e.response?.statusCode == 400) {
        // Erreur de validation ou données déjà existantes
        final message = e.response?.data['message'] ?? 'Données invalides';
        return ErrorUtils.parseBackendError(message);
      }
      
      if (e.response?.statusCode == 409) {
        // Conflit - utilisateur déjà existant
        return 'Ce numéro de téléphone est déjà utilisé. Essayez de vous connecter.';
      }
      
      if (e.type == DioExceptionType.connectionTimeout || 
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        return 'Problème de connexion réseau. Vérifiez votre connexion internet.';
      }
      
      return 'Erreur serveur. Veuillez réessayer plus tard.';
    } catch (e) {
      print('DEBUG: Erreur générale lors de l\'inscription: $e');
      return 'Une erreur inattendue s\'est produite.';
    }
  }

  static Future<String?> _refreshToken() async {
    final refreshToken = await _storage.read(key: 'refreshToken');
    if (refreshToken == null) return null;
    final response = await _dio.post('/auth/refresh', data: {
      'refreshToken': refreshToken,
    });
    final newAccessToken = response.data['data']['accessToken'];
    await _storage.write(key: 'accessToken', value: newAccessToken);
    return newAccessToken;
  }

static Future<User?> getCurrentUser(dynamic ref) async {
    final token = await getAccessToken();
    final userType = await getUserType();
    final userId = await _storage.read(key: 'userId');
    final userName = await _storage.read(key: 'userName');
    
    // Vérifier que toutes les données nécessaires sont présentes
    if (token == null || userType == null || userId == null || userName == null) {
      await logout(ref);
      return null;
    }

    try {
      // Validation optionnelle du token avec un appel léger
      final endpoint = userType == 'student' ? '/students/me' : '/drivers/me';
      await _dio.get(endpoint);

      return User(
        id: userId,
        name: userName,
        type: userType == 'student' ? UserType.student : UserType.driver,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 401 || e.response?.statusCode == 404) {
        // Token expiré, invalide ou utilisateur n'existe plus
        await logout(ref);
        return null;
      }
      // En cas d'erreur réseau, retourner l'utilisateur du cache
      return User(
        id: userId,
        name: userName,
        type: userType == 'student' ? UserType.student : UserType.driver,
      );
    } catch (e) {
      // Erreur inconnue, retourner l'utilisateur du cache
      return User(
        id: userId,
        name: userName,
        type: userType == 'student' ? UserType.student : UserType.driver,
      );
    }
  }

static Future<double> getBalance(String userId, dynamic ref) async {
    final token = await getAccessToken();
    final userType = await getUserType();
    if (token == null || userType == null) return 0.0;
    if (userType == 'student') {
      try {
        final response = await _dio.get('/students/me');
        final data = response.data['data'];
        if (data is Map && data.containsKey('balance')) {
          final balance = data['balance'];
          return balance is num ? balance.toDouble() : 0.0;
        }
        return 0.0;
      } on DioException catch (e) {
        if (e.response?.statusCode == 401) {
          await logout(ref);
          return 0.0;
        }
        return 0.0;
      }
    } else {
      // Pour les chauffeurs, pas de solde, donc retourne 0.0
      return 0.0;
    }
  }
static Future<int> getTickets(String userId, dynamic ref) async {
    final token = await getAccessToken();
    final userType = await getUserType();
    if (token == null || userType == null) return 0;
    if (userType == 'student') {
      try {
        final response = await _dio.get('/students/me');
        final data = response.data['data'];
        if (data is Map && data.containsKey('tickets')) {
          final tickets = data['tickets'];
          return tickets is int ? tickets : (tickets is num ? tickets.toInt() : 0);
        }
        return 0;
      } on DioException catch (e) {
        if (e.response?.statusCode == 401) {
          await logout(ref);
          return 0;
        }
        return 0;
      }
    } else {
      // Pour les chauffeurs, pas de tickets
      return 0;
    }
  }
  /// Teste la connectivité avec le backend
  static Future<bool> testConnection() async {
    try {
      final response = await _dio.get('/health').timeout(
        const Duration(seconds: 5),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('DEBUG: Échec du test de connectivité: $e');
      return false;
    }
  }

static Future<void> logout(dynamic ref) async {
    await _storage.delete(key: 'accessToken');
    await _storage.delete(key: 'refreshToken');
    await _storage.delete(key: 'userType');
    await _storage.delete(key: 'userId');
    await _storage.delete(key: 'userName');
    await _storage.delete(key: 'balance');
    UserChangeService.notifyUserChange(ref); // Notifier le changement (déconnexion)
  }
}