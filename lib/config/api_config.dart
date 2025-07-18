class ApiConfig {
  // Pour émulateur Android
  static const String _emulatorBaseUrl = 'http://10.0.2.2:5000/api';
  
  // Pour device physique ou iOS simulator (remplacez par votre IP locale)
  // ignore: unused_field
  static const String _deviceBaseUrl = 'http://192.168.1.100:5000/api';
  
  // Pour production
  // ignore: unused_field
  static const String _productionBaseUrl = 'https://your-api-domain.com/api';
  
  // Configuration actuelle (changez selon votre environnement)
  static const String baseUrl = _emulatorBaseUrl;
  
  // Méthode pour obtenir l'URL selon l'environnement
  static String getBaseUrl() {
    // Vous pouvez ajouter de la logique ici pour détecter automatiquement
    // l'environnement ou utiliser des variables d'environnement
    return baseUrl;
  }
}
