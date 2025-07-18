
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/user_service.dart';
import '../utils/app_router.dart';

class LogoutButton extends ConsumerWidget {
  final BuildContext parentContext;
  const LogoutButton({required this.parentContext, super.key});

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    await UserService.logout(ref);
    if (!parentContext.mounted) return;
    AppRouter.toWelcomeReplacement(parentContext);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return IconButton(
      icon: Icon(
        Icons.logout,
        color: Theme.of(context).colorScheme.secondary,
      ),
      onPressed: () async {
        final confirm = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Text('Déconnexion', style: Theme.of(context).textTheme.titleMedium!.copyWith(fontWeight: FontWeight.bold)),
            content: Text('Voulez-vous vraiment vous déconnecter ?', style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text('Annuler', style: TextStyle(color: Theme.of(context).colorScheme.primary)),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text('Déconnecter', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
        if (confirm == true) {
          if (context.mounted) {
            await _logout(context, ref);
          }
        }
      },
    );
  }
}
