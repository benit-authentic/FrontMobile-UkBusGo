import 'package:flutter/material.dart';
import '../screens/welcome_page.dart';
import '../screens/main_student_screen.dart';
import '../screens/driver_main_page.dart';

/// Service de navigation centralisé pour éviter la duplication
class AppRouter {
  /// Navigue vers la page d'accueil
  static void toWelcome(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const WelcomePage()),
      (route) => false,
    );
  }

  /// Navigue vers le dashboard étudiant
  static void toStudentDashboard(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const MainStudentScreen()),
      (route) => false,
    );
  }

  /// Navigue vers le dashboard chauffeur
  static void toDriverDashboard(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const DriverMainPage()),
      (route) => false,
    );
  }

  /// Redirection simple vers l'accueil (pour les boutons de logout)
  static void toWelcomeReplacement(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const WelcomePage()),
    );
  }
}
