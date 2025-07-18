import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/transaction_history.dart';
import '../services/transaction_service.dart';
import 'user_session_provider.dart';

// Utilisation du provider unifié au lieu de studentProvider
// final studentProvider est remplacé par currentUserProvider

final balanceProvider = FutureProvider.autoDispose<double>((ref) async {
  final user = await ref.watch(currentUserProvider.future);
  if (user == null) return 0.0;
  // Utilise le provider unifié pour le solde
  return await ref.watch(userBalanceProvider.future);
});

final historyProvider = FutureProvider.autoDispose<List<TransactionHistory>>((ref) async {
  final user = await ref.watch(currentUserProvider.future);
  if (user == null) return [];
  return await TransactionService.getHistory(user.id);
});

final ticketsProvider = FutureProvider.autoDispose<int>((ref) async {
  final user = await ref.watch(currentUserProvider.future);
  if (user == null) return 0;
  // Utilise le provider unifié pour les tickets
  return await ref.watch(userTicketsProvider.future);
});
