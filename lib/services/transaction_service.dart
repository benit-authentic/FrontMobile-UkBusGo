import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../models/transaction_history.dart';
import '../screens/student_recharge_page.dart';
import '../config/api_config.dart';
import 'user_service.dart';

class TransactionService {
  static const double ticketPrice = 150; // À ajuster selon le backend

  static Future<List<TransactionHistory>> getHistory(String studentId) async {
    try {
      debugPrint('🔍 TransactionService.getHistory pour studentId: $studentId');
      
      final token = await UserService.getAccessToken();
      if (token == null) {
        debugPrint('❌ Aucun token d\'accès disponible');
        return [];
      }
      
      final dio = Dio(BaseOptions(
        baseUrl: ApiConfig.getBaseUrl(),
        headers: ApiConfig.defaultHeaders,
        connectTimeout: ApiConfig.defaultTimeout,
        receiveTimeout: ApiConfig.defaultTimeout,
      ));
      dio.options.headers['Authorization'] = 'Bearer $token';
      
      debugPrint('📡 Appel API: GET /students/history');
      final response = await dio.get('/students/history');
      
      debugPrint('📥 Réponse API: ${response.statusCode}');
      debugPrint('📄 Données reçues: ${response.data}');
      
      // Le backend retourne un objet avec purchases et validations
      final data = response.data['data'];
      
      if (data is List) {
        debugPrint('📋 Données en format liste directe: ${data.length} éléments');
        // Si data est déjà une liste, on l'utilise directement
        final transactions = data.map((json) => TransactionHistory.fromJson(json)).toList();
        debugPrint('✅ ${transactions.length} transactions parsées');
        return transactions;
      } else if (data is Map) {
        debugPrint('📋 Données en format objet avec purchases/validations');
        // Sinon on traite comme objet avec purchases et validations séparées
        final purchases = (data['purchases'] as List?) ?? [];
        final validations = (data['validations'] as List?) ?? [];
        
        debugPrint('💰 Purchases trouvées: ${purchases.length}');
        debugPrint('✅ Validations trouvées: ${validations.length}');
        
        // Convertir les purchases au bon format
        final purchaseTransactions = purchases.map((purchase) => {
          'type': purchase['type'] ?? 'purchase',
          'amount': purchase['amount'] ?? 0,
          'date': purchase['date'] ?? DateTime.now().toIso8601String(),
        }).toList();
        
        // Convertir les validations au bon format
        final validationTransactions = validations.map((validation) => {
          'type': validation['isValid'] == true ? 'validation' : 'validation_failed',
          'amount': validation['isValid'] == true ? 150.0 : 0.0, // Prix d'un ticket validé ou 0 si échouée
          'date': validation['date'] ?? DateTime.now().toIso8601String(),
        }).toList();
        
        // On fusionne les deux listes
        final all = [...purchaseTransactions, ...validationTransactions];
        all.sort((a, b) => DateTime.parse(b['date']).compareTo(DateTime.parse(a['date'])));
        
        final transactions = all.map((json) => TransactionHistory.fromJson(json)).toList();
        debugPrint('✅ ${transactions.length} transactions totales parsées');
        return transactions;
      } else {
        debugPrint('❌ Format de données inattendu: ${data.runtimeType}');
        return [];
      }
    } catch (e, stackTrace) {
      debugPrint('❌ Erreur lors de la récupération de l\'historique: $e');
      debugPrint('📍 Stack trace: $stackTrace');
      return [];
    }
  }

  static Future<bool> recharge(double amount, dynamic method) async {
    try {
      final token = await UserService.getAccessToken();
      final dio = Dio(BaseOptions(
        baseUrl: ApiConfig.getBaseUrl(),
        headers: ApiConfig.defaultHeaders,
        connectTimeout: ApiConfig.defaultTimeout,
        receiveTimeout: ApiConfig.defaultTimeout,
      ));
      dio.options.headers['Authorization'] = 'Bearer $token';
      final response = await dio.post(
        '/students/recharge',
        data: {
          'amount': amount,
          'network': method == PaymentMethod.flooz ? 'FLOOZ' : 'TMONEY',
        },
      );
      return response.data['success'] == true;
    } catch (e) {
      return false;
    }
  }

  static Future<String?> buyTickets(int quantity) async {
    try {
      final token = await UserService.getAccessToken();
      final dio = Dio(BaseOptions(
        baseUrl: ApiConfig.getBaseUrl(),
        headers: ApiConfig.defaultHeaders,
        connectTimeout: ApiConfig.defaultTimeout,
        receiveTimeout: ApiConfig.defaultTimeout,
      ));
      dio.options.headers['Authorization'] = 'Bearer $token';
      final response = await dio.post(
        '/students/buy-ticket',
        data: {
          'quantity': quantity,
        },
      );
      if (response.data['success'] == true) {
        return response.data['data']['qr'] as String?;
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}
