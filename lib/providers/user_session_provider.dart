import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/user_service.dart';
import '../models/user.dart';

/// Provider unifié pour l'utilisateur courant
/// Remplace studentProvider, driverProvider et userSessionProvider
final currentUserProvider = FutureProvider<User?>((ref) async {
  return await UserService.getCurrentUser(ref);
});

/// Provider pour le solde de l'utilisateur (étudiants uniquement)
final userBalanceProvider = FutureProvider<double>((ref) async {
  final user = await ref.watch(currentUserProvider.future);
  if (user?.type != UserType.student) return 0.0;
  return await UserService.getBalance(user!.id, ref);
});

/// Provider pour le nombre de tickets (étudiants uniquement)
final userTicketsProvider = FutureProvider<int>((ref) async {
  final user = await ref.watch(currentUserProvider.future);
  if (user?.type != UserType.student) return 0;
  return await UserService.getTickets(user!.id, ref);
});

/// Modèle typé pour la session utilisateur (compatibilité)
class UserSession {
  final String? token;
  final String? userType;
  final bool isAuthenticated;

  const UserSession({
    required this.token,
    required this.userType,
  }) : isAuthenticated = token != null && userType != null;
}

/// Provider de session pour compatibilité (basé sur les tokens stockés)
final userSessionProvider = FutureProvider<UserSession>((ref) async {
  final token = await UserService.getAccessToken();
  final userType = await UserService.getUserType();
  return UserSession(token: token, userType: userType);
});

/// Provider pour détecter les changements d'utilisateur
final userChangeDetectorProvider = StateProvider<int>((ref) => 0);

/// Service pour notifier les changements d'utilisateur (type safety améliorée)
class UserChangeService {
  static void notifyUserChange(dynamic ref) {
    // Support pour WidgetRef et Ref
    if (ref != null) {
      try {
        ref.invalidate(currentUserProvider);
        ref.invalidate(userSessionProvider);
        ref.read(userChangeDetectorProvider.notifier).state++;
      } catch (e) {
        // En cas d'erreur, on ignore silencieusement
        print('DEBUG: Erreur lors de la notification de changement utilisateur: $e');
      }
    }
  }
}
