import 'package:flutter/material.dart';
import 'config/app_theme.dart';
import 'services/user_service.dart';
import 'models/user.dart';
import 'providers/theme_provider.dart';
import 'utils/app_router.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Log pour déboguer les problèmes de chargement
  debugPrint('🚀 Initialisation de l\'application...');
  
  UserService.init();
  
  debugPrint('✅ UserService initialisé');
  
  runApp(const ProviderScope(child: MyApp()));
  
  debugPrint('✅ Application démarrée');
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    
    final themeMode = ref.watch(themeProvider);
    
    debugPrint('📱 Construction de MyApp avec thème: $themeMode');
    
    return MaterialApp(
      title: 'UK BUS GO',
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: themeMode,
      home: const SplashScreen(),
    );
  }
}

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuthAndRedirect();
  }

  Future<void> _checkAuthAndRedirect() async {
    debugPrint('🔍 Vérification de l\'authentification...');
    await Future.delayed(const Duration(milliseconds: 1500));
    try {
      final accessToken = await UserService.getAccessToken();
      final userType = await UserService.getUserType();
      debugPrint('🔑 Token: ${accessToken != null ? 'présent' : 'absent'}');
      debugPrint('👤 Type utilisateur: $userType');
      if (!mounted) return;
      
      if (accessToken != null && userType != null) {
        debugPrint('🔍 Vérification de l\'utilisateur côté backend...');
        // Vérifie que l'utilisateur existe bien côté backend
        final user = await UserService.getCurrentUser(ref);
        if (!mounted) return;
        if (user == null) {
          debugPrint('❌ Utilisateur non trouvé, déconnexion...');
          // Si l'utilisateur n'existe plus, on logout et on va sur Welcome
          await UserService.logout(ref);
          if (!mounted) return;
          AppRouter.toWelcome(context);
          return;
        }
        debugPrint('✅ Utilisateur trouvé: ${user.name} (${user.type})');
        if (!mounted) return;
        await Future.delayed(const Duration(milliseconds: 300));
        if (!mounted) return;
        if (user.type == UserType.student) {
          debugPrint('🎒 Navigation vers interface étudiant...');
          AppRouter.toStudentDashboard(context);
        } else {
          debugPrint('🚗 Navigation vers interface chauffeur...');
          AppRouter.toDriverDashboard(context);
        }
      } else {
        debugPrint('📋 Aucune authentification, navigation vers accueil...');
        AppRouter.toWelcome(context);
      }
    } catch (e) {
      debugPrint('❌ Erreur lors de la vérification: $e');
      if (mounted) {
        AppRouter.toWelcome(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset(
                  'assets/icon/app_icon.png',
                  width: 80,
                  height: 80,
                  errorBuilder: (context, error, stackTrace) {
                    // Fallback en cas d'erreur de chargement de l'image
                    return Icon(
                      Icons.directions_bus,
                      size: 80,
                      color: Theme.of(context).colorScheme.primary,
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'UK BUS GO',
              style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 32),
            CircularProgressIndicator(
              color: Theme.of(context).colorScheme.primary,
            ),
          ],
        ),
      ),
    );
  }
}
