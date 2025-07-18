class ApiConfig {
  // Pour émulateur Android (développement local)
  // ignore: unused_field
  static const String _emulatorBaseUrl = 'http://10.0.2.2:5000/api';
  
  // Pour device physique ou iOS simulator (développement local)
  // ignore: unused_field
  static const String _deviceBaseUrl = 'http://192.168.1.100:5000/api';
  
  // Pour production Railway ✅
  static const String _productionBaseUrl = 'https://web-production-554b.up.railway.app/api';
  
  // Configuration actuelle - CHANGÉ POUR PRODUCTION RAILWAY
  static const String baseUrl = _productionBaseUrl;
  
  // Headers par défaut
  static const Map<String, String> defaultHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
  
  // Timeout pour les requêtes
  static const Duration defaultTimeout = Duration(seconds: 30);
  
  // Méthode pour obtenir l'URL selon l'environnement
  static String getBaseUrl() {
    // En production, utilise Railway
    // En développement, décommentez les autres URLs
    return baseUrl;
  }
  
  // URL complète pour les endpoints spécifiques
  static String get healthCheck => '${getBaseUrl().replaceAll('/api', '')}/health';
  static String get documentation => '${getBaseUrl().replaceAll('/api', '')}/api/docs';
  
  // Endpoints principaux
  static String get studentsLogin => '${getBaseUrl()}/students/login';
  static String get studentsRegister => '${getBaseUrl()}/students/register';
  static String get studentsBuyTicket => '${getBaseUrl()}/students/buy-ticket';
  static String get studentsRecharge => '${getBaseUrl()}/students/recharge';
  static String get studentsHistory => '${getBaseUrl()}/students/history';
  
  static String get driversLogin => '${getBaseUrl()}/drivers/login';
  static String get driversRegister => '${getBaseUrl()}/drivers/register';
  static String get driversHistory => '${getBaseUrl()}/drivers/history';
  
  static String get validations => '${getBaseUrl()}/validations';
}
