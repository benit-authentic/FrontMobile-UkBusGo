import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/validation.dart';
import '../config/api_config.dart';

class ValidationService {
  /// Récupère les validations du chauffeur pour une date donnée
  /// Si aucune date n'est fournie, récupère celles d'aujourd'hui
  static Future<List<Validation>> getValidationsByDate(DateTime date) async {
    try {
      init();
      // Format de date: YYYY-MM-DD (ISO standard)
      final dateString = date.toIso8601String().substring(0, 10);
      print('🔍 Récupération validations pour: $dateString');
      print('🌐 URL appelée: ${ApiConfig.getBaseUrl()}/drivers/history?date=$dateString');
      
      final response = await _dio.get('/drivers/history', queryParameters: {
        'date': dateString,
      });
      
      print('📡 Réponse reçue: ${response.statusCode}');
      print('📄 Data reçue: ${response.data}');
      
      if (response.data['success'] == true) {
        final validationsData = response.data['data'] as List;
        final validations = validationsData.map((json) => Validation.fromJson(json)).toList();
        print('✅ ${validations.length} validations trouvées pour $dateString');
        return validations;
      }
      
      print('⚠️ Aucune validation trouvée pour $dateString (success=${response.data['success']})');
      return [];
    } catch (e) {
      print('❌ Erreur getValidationsByDate: $e');
      if (e is DioException) {
        print('❌ DioException details: ${e.response?.data}');
        print('❌ DioException URL: ${e.requestOptions.uri}');
      }
      return [];
    }
  }

  /// Récupère les validations d'aujourd'hui (méthode de convenance)
  static Future<List<Validation>> getTodayValidations() async {
    final today = DateTime.now();
    final todayNormalized = DateTime(today.year, today.month, today.day);
    return getValidationsByDate(todayNormalized);
  }
  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: ApiConfig.getBaseUrl(),
      headers: ApiConfig.defaultHeaders,
      connectTimeout: ApiConfig.defaultTimeout,
      receiveTimeout: ApiConfig.defaultTimeout,
    ),
  );
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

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
      ),
    );
  }

  /// Récupère l'historique complet des validations du chauffeur (toutes dates confondues)
  static Future<List<Validation>> getValidationHistory() async {
    try {
      init(); // Assurer que les intercepteurs sont configurés
      final response = await _dio.get('/drivers/history/all');
      if (response.data['success'] == true) {
        final validationsData = response.data['data'] as List;
        return validationsData.map((json) => Validation.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// Valide un ticket via scan QR
  static Future<Map<String, dynamic>> validateTicket(String qrPayload) async {
    try {
      init(); // Assurer que les intercepteurs sont configurés
      final response = await _dio.post('/validations', data: {
        'qrPayload': qrPayload,
      });
      return {
        'success': response.data['success'] ?? false,
        'isValid': response.data['isValid'] ?? false,
        'message': response.data['message'] ?? '',
        'balance': response.data['balance'] ?? 0,
        'tickets': response.data['tickets'] ?? 0,
      };
    } catch (e) {
      if (e is DioException && e.response != null) {
        return {
          'success': false,
          'isValid': false,
          'message': e.response!.data['message'] ?? 'Erreur lors de la validation',
          'balance': 0,
          'tickets': 0,
        };
      }
      return {
        'success': false,
        'isValid': false,
        'message': 'Erreur de connexion',
        'balance': 0,
        'tickets': 0,
      };
    }
  }

  /// Prix d'un ticket (constante)
  static const double ticketPrice = 150.0;

  /// Méthode utilitaire pour tester le filtrage par date
  static Future<void> testDateFiltering() async {
    print('🧪 Test du filtrage par date...');
    
    // Test avec aujourd'hui
    final today = DateTime.now();
    final todayValidations = await getTodayValidations();
    print('📅 Aujourd\'hui (${today.toIso8601String().substring(0, 10)}): ${todayValidations.length} validations');
    
    // Test avec hier
    final yesterday = today.subtract(const Duration(days: 1));
    final yesterdayValidations = await getValidationsByDate(yesterday);
    print('📅 Hier (${yesterday.toIso8601String().substring(0, 10)}): ${yesterdayValidations.length} validations');
    
    // Test avec une date spécifique
    final specificDate = DateTime(2025, 7, 20);
    final specificValidations = await getValidationsByDate(specificDate);
    print('📅 Date spécifique (${specificDate.toIso8601String().substring(0, 10)}): ${specificValidations.length} validations');
    
    print('✅ Test du filtrage terminé');
  }

  /// Méthode pour forcer un test avec une date spécifique (debug)
  static Future<void> debugDateCall(String dateString) async {
    try {
      init();
      print('🔧 DEBUG: Test direct avec date: $dateString');
      print('🔧 DEBUG: URL complète: ${ApiConfig.getBaseUrl()}/drivers/history?date=$dateString');
      
      final response = await _dio.get('/drivers/history', queryParameters: {
        'date': dateString,
      });
      
      print('🔧 DEBUG: Status: ${response.statusCode}');
      print('🔧 DEBUG: Headers: ${response.headers}');
      print('🔧 DEBUG: Data: ${response.data}');
      
    } catch (e) {
      print('🔧 DEBUG ERROR: $e');
      if (e is DioException) {
        print('🔧 DEBUG URL CALLED: ${e.requestOptions.uri}');
        print('🔧 DEBUG QUERY PARAMS: ${e.requestOptions.queryParameters}');
      }
    }
  }
}
