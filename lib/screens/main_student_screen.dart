import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/user_session_provider.dart';
import 'student_dashboard.dart';
import 'student_buy_tickets_page.dart';
import 'student_recharge_page.dart';
import 'student_history_page.dart';
import '../widgets/logout_button.dart';
import '../widgets/theme_toggle_button.dart';
import '../providers/theme_provider.dart';
import '../utils/app_router.dart';

class MainStudentScreen extends ConsumerStatefulWidget {
  const MainStudentScreen({super.key});

  @override
  ConsumerState<MainStudentScreen> createState() => _MainStudentScreenState();
}

class _MainStudentScreenState extends ConsumerState<MainStudentScreen> {

  int _currentIndex = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  static const List<Widget> _pages = [
    StudentDashboardContent(),
    StudentBuyTicketsPage(),
    StudentRechargePage(),
    StudentHistoryPage(),
  ];

  @override
  Widget build(BuildContext context) {
    final currentUserAsync = ref.watch(currentUserProvider);
    final themeMode = ref.watch(themeProvider);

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
            title: Text(
              _getAppBarTitle(_currentIndex),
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
              LogoutButton(parentContext: context),
            ],
          ),
          body: IndexedStack(
            index: _currentIndex,
            children: _pages,
          ),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            type: BottomNavigationBarType.fixed,
            selectedItemColor: Theme.of(context).colorScheme.primary,
            unselectedItemColor: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home),
                label: 'Accueil',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.shopping_cart),
                label: 'Acheter',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.add_circle),
                label: 'Recharger',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.history),
                label: 'Historique',
              ),
            ],
          ),
        );
      },
    );
  }

  String _getAppBarTitle(int index) {
    switch (index) {
      case 0:
        return 'Mes Tickets';
      case 1:
        return 'Acheter des Tickets';
      case 2:
        return 'Recharger mon Compte';
      case 3:
        return 'Historique';
      default:
        return 'UK BUS GO';
    }
  }
}
