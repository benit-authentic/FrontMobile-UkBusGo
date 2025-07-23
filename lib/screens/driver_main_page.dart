import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/theme_provider.dart';
import '../providers/user_session_provider.dart';
import '../providers/driver_providers.dart';
import '../widgets/logout_button.dart';
import '../widgets/theme_toggle_button.dart';
import '../utils/app_router.dart';
import 'driver_dashboard.dart';
import 'driver_scan_page.dart';
import 'driver_history_page.dart';

class DriverMainPage extends ConsumerStatefulWidget {
  final int initialIndex;
  
  const DriverMainPage({super.key, this.initialIndex = 0});

  @override
  ConsumerState<DriverMainPage> createState() => _DriverMainPageState();
}

class _DriverMainPageState extends ConsumerState<DriverMainPage> {

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    // Initialiser le provider avec l'index initial
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(driverNavigationIndexProvider.notifier).state = widget.initialIndex;
    });
  }

  // Méthode publique pour changer l'index depuis d'autres widgets
  void changeIndex(int newIndex) {
    if (mounted) {
      ref.read(driverNavigationIndexProvider.notifier).state = newIndex;
    }
  }

  static const List<Widget> _pages = [
    DriverDashboardTab(),
    DriverScanPage(),
    DriverHistoryPage(),
  ];

  @override
  Widget build(BuildContext context) {
    final currentUserAsync = ref.watch(currentUserProvider);
    final themeMode = ref.watch(themeProvider);
    final currentIndex = ref.watch(driverNavigationIndexProvider);
    
    return currentUserAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Erreur utilisateur: $e')),
      data: (user) {
        if (user == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            AppRouter.toWelcome(context);
          });
          return const SizedBox.shrink();
        }
        
        return Scaffold(
          key: _scaffoldKey,
          backgroundColor: Theme.of(context).colorScheme.surface,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            automaticallyImplyLeading: false,
            title: Text(
              _getTitle(currentIndex),
              style: Theme.of(context).textTheme.titleMedium!.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            actions: [
              ThemeToggleButton(
                isDarkMode: themeMode == ThemeMode.dark,
                onToggle: () => ref.read(themeProvider.notifier).toggle(),
              ),
              const SizedBox(width: 8),
              LogoutButton(parentContext: context),
            ],
          ),
          body: IndexedStack(
            index: currentIndex,
            children: _pages,
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
                  width: 1,
                ),
              ),
              boxShadow: [
                BoxShadow(
                  color: Theme.of(context).colorScheme.shadow.withValues(alpha: 0.1),
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: BottomNavigationBar(
              currentIndex: currentIndex,
              onTap: (index) {
                ref.read(driverNavigationIndexProvider.notifier).state = index;
              },
              type: BottomNavigationBarType.fixed,
              backgroundColor: Theme.of(context).colorScheme.surface,
              selectedItemColor: Theme.of(context).colorScheme.primary,
              unselectedItemColor: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
              selectedLabelStyle: Theme.of(context).textTheme.bodySmall!.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
              unselectedLabelStyle: Theme.of(context).textTheme.bodySmall!.copyWith(
                fontSize: 12,
              ),
              items: [
                BottomNavigationBarItem(
                  icon: Container(
                    padding: const EdgeInsets.all(4),
                    child: Icon(
                      currentIndex == 0 ? Icons.dashboard : Icons.dashboard_outlined,
                      size: 24,
                    ),
                  ),
                  label: 'Tableau de bord',
                ),
                BottomNavigationBarItem(
                  icon: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: currentIndex == 1
                        ? BoxDecoration(
                            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          )
                        : null,
                    child: Icon(
                      currentIndex == 1 ? Icons.qr_code_scanner : Icons.qr_code_scanner_outlined,
                      size: 24,
                    ),
                  ),
                  label: 'Scanner',
                ),
                BottomNavigationBarItem(
                  icon: Container(
                    padding: const EdgeInsets.all(4),
                    child: Icon(
                      currentIndex == 2 ? Icons.history : Icons.history_outlined,
                      size: 24,
                    ),
                  ),
                  label: 'Historique',
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _getTitle(int currentIndex) {
    switch (currentIndex) {
      case 0:
        return 'Tableau de bord';
      case 1:
        return 'Scanner un ticket';
      case 2:
        return 'Historique';
      default:
        return 'Chauffeur';
    }
  }
}

// Version simplifiée du dashboard pour l'onglet
class DriverDashboardTab extends StatelessWidget {
  const DriverDashboardTab({super.key});

  @override
  Widget build(BuildContext context) {
    return const DriverDashboard();
  }
}
