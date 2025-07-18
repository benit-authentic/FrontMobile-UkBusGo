import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/validation.dart';
import '../config/api_config.dart';

class ValidationService {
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

  /// Récupère l'historique des validations du chauffeur pour aujourd'hui
  static Future<List<Validation>> getTodayValidations() async {
    try {
      init(); // Assurer que les intercepteurs sont configurés
      final response = await _dio.get('/drivers/history');
      if (response.data['success'] == true) {
        final validationsData = response.data['data'] as List;
        return validationsData.map((json) => Validation.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// Récupère l'historique complet des validations du chauffeur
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
}
