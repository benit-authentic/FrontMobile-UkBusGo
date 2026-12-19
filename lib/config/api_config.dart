class ApiConfig {
  static const String _defaultBaseUrl = 'http://10.0.2.2:5001/api';

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: _defaultBaseUrl,
  );
  
  // Headers par défaut
  static const Map<String, String> defaultHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
  
  // Timeout pour les requêtes
  static const Duration defaultTimeout = Duration(seconds: 30);
  
  // Méthode pour obtenir l'URL selon l'environnement
  static String getBaseUrl() {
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
