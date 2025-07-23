import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/validation.dart';
import '../services/validation_service.dart';
import '../models/user.dart';
import 'user_session_provider.dart';

// Utilisation du provider unifié au lieu de driverProvider
// final driverProvider est remplacé par currentUserProvider

// Provider pour gérer l'index de navigation du DriverMainPage
final driverNavigationIndexProvider = StateProvider<int>((ref) => 0);

final todayValidationsProvider = FutureProvider.autoDispose<List<Validation>>((ref) async {
  final user = await ref.watch(currentUserProvider.future);
  if (user == null || user.type != UserType.driver) return [];
  return await ValidationService.getTodayValidations();
});

final validationHistoryProvider = FutureProvider.autoDispose<List<Validation>>((ref) async {
  final user = await ref.watch(currentUserProvider.future);
  if (user == null || user.type != UserType.driver) return [];
  return await ValidationService.getValidationHistory();
});

final validationCountProvider = Provider.autoDispose<int>((ref) {
  final validationsAsync = ref.watch(validationHistoryProvider);
  return validationsAsync.when(
    data: (validations) => validations.length,
    loading: () => 0,
    error: (_, __) => 0,
  );
});

final validationStatsProvider = Provider.autoDispose<Map<String, int>>((ref) {
  final validationsAsync = ref.watch(validationHistoryProvider);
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
