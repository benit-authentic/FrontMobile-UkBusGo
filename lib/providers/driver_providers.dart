import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/validation.dart';
import '../services/validation_service.dart';
import '../models/user.dart';
import 'user_session_provider.dart';

// Utilisation du provider unifié au lieu de driverProvider
// final driverProvider est remplacé par currentUserProvider


// Provider pour les validations du jour courant (dashboard)
final todayValidationsProvider = FutureProvider.autoDispose<List<Validation>>((ref) async {
  final user = await ref.watch(currentUserProvider.future);
  if (user == null || user.type != UserType.driver) return [];
  
  // Utiliser la méthode de convenance pour aujourd'hui
  return await ValidationService.getTodayValidations();
});

// Provider pour l'historique des validations par date (page historique)
final validationHistoryProvider = FutureProvider.family.autoDispose<List<Validation>, DateTime>((ref, date) async {
  final user = await ref.watch(currentUserProvider.future);
  if (user == null || user.type != UserType.driver) {
    print('❌ Provider: Utilisateur non connecté ou pas chauffeur');
    return [];
  }
  
  print('🔍 Provider validationHistoryProvider appelé avec date: ${date.toIso8601String().substring(0, 10)}');
  final validations = await ValidationService.getValidationsByDate(date);
  print('📊 Provider: ${validations.length} validations récupérées');
  return validations;
});

final validationCountProvider = Provider.family.autoDispose<int, DateTime>((ref, date) {
  final validationsAsync = ref.watch(validationHistoryProvider(date));
  return validationsAsync.when(
    data: (validations) => validations.length,
    loading: () => 0,
    error: (_, __) => 0,
  );
});

final validationStatsProvider = Provider.family.autoDispose<Map<String, int>, DateTime>((ref, date) {
  final validationsAsync = ref.watch(validationHistoryProvider(date));
  return validationsAsync.when(
    data: (validations) {
      final successful = validations.where((v) => v.isValid).length;
      final failed = validations.where((v) => !v.isValid).length;
      final total = validations.length;
      return {
        'successful': successful,
        'failed': failed,
        'total': total,
      };
    },
    loading: () => {'successful': 0, 'failed': 0, 'total': 0},
    error: (_, __) => {'successful': 0, 'failed': 0, 'total': 0},
  );
});
