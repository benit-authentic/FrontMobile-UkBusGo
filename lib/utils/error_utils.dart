class ErrorUtils {
  /// Parse les erreurs du backend et retourne un message utilisateur approprié
  static String parseBackendError(dynamic error) {
    if (error == null) {
      return 'Une erreur inconnue est survenue';
    }

    String errorString = error.toString();
    
    // Supprimer le préfixe "Exception: " si présent
    if (errorString.startsWith('Exception: ')) {
      errorString = errorString.substring(11);
    }

    // Messages spécifiques pour les erreurs communes
    if (errorString.toLowerCase().contains('phone already exists') ||
        errorString.toLowerCase().contains('téléphone existe déjà') ||
        errorString.toLowerCase().contains('déjà utilisé')) {
      return 'Ce numéro de téléphone est déjà utilisé. Essayez de vous connecter ou utilisez un autre numéro.';
    }

    if (errorString.toLowerCase().contains('invalid credentials') ||
        errorString.toLowerCase().contains('incorrect phone or password') ||
        errorString.toLowerCase().contains('numéro de téléphone ou mot de passe incorrect')) {
      return 'Numéro de téléphone ou mot de passe incorrect. Vérifiez vos identifiants.';
    }

    if (errorString.toLowerCase().contains('network') ||
        errorString.toLowerCase().contains('connection') ||
        errorString.toLowerCase().contains('timeout')) {
      return 'Problème de connexion réseau. Vérifiez votre connexion Internet.';
    }

    if (errorString.toLowerCase().contains('server error') ||
        errorString.toLowerCase().contains('500') ||
        errorString.toLowerCase().contains('internal server')) {
      return 'Erreur du serveur. Veuillez réessayer dans quelques instants.';
    }

    if (errorString.toLowerCase().contains('unauthorized') ||
        errorString.toLowerCase().contains('401')) {
      return 'Session expirée. Veuillez vous reconnecter.';
    }

    if (errorString.toLowerCase().contains('validation')) {
      return 'Données invalides. Vérifiez les informations saisies.';
    }

    if (errorString.toLowerCase().contains('not found') ||
        errorString.toLowerCase().contains('404')) {
      return 'Ressource non trouvée. Veuillez réessayer.';
    }

    // Si c'est déjà un message d'erreur propre, le retourner tel quel
    if (errorString.length < 100 && !errorString.contains('Error:') && !errorString.contains('Exception')) {
      return errorString;
    }

    // Message générique pour les autres erreurs
    return 'Une erreur est survenue. Veuillez réessayer.';
  }

  /// Détermine si l'erreur nécessite une reconnexion
  static bool shouldReconnect(dynamic error) {
    if (error == null) return false;
    
    String errorString = error.toString().toLowerCase();
    return errorString.contains('unauthorized') || 
           errorString.contains('401') ||
           errorString.contains('token') ||
           errorString.contains('session');
  }

  /// Détermine si l'erreur est temporaire et peut être retentée
  static bool isRetryableError(dynamic error) {
    if (error == null) return true;
    
    String errorString = error.toString().toLowerCase();
    
    // Erreurs réseau temporaires
    if (errorString.contains('network') ||
        errorString.contains('connection') ||
        errorString.contains('timeout') ||
        errorString.contains('500') ||
        errorString.contains('502') ||
        errorString.contains('503')) {
      return true;
    }
    
    // Erreurs permanentes (validation, données dupliquées, etc.)
    if (errorString.contains('already exists') ||
        errorString.contains('invalid credentials') ||
        errorString.contains('validation') ||
        errorString.contains('400') ||
        errorString.contains('404')) {
      return false;
    }
    
    return true;
  }
}
