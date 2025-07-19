import 'package:dio/dio.dart';
import 'error_utils.dart';

class ApiErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // Log l'erreur pour debug
    print('DEBUG: API Error - ${err.type} - ${err.response?.statusCode} - ${err.response?.data}');
    
    // Personnaliser l'erreur selon le type
    DioException modifiedError;
    
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        modifiedError = DioException(
          requestOptions: err.requestOptions,
          type: err.type,
          message: 'Délai d\'attente dépassé. Vérifiez votre connexion.',
        );
        break;
        
      case DioExceptionType.connectionError:
        modifiedError = DioException(
          requestOptions: err.requestOptions,
          type: err.type,
          message: 'Problème de connexion réseau. Vérifiez votre connexion internet.',
        );
        break;
        
      case DioExceptionType.badResponse:
        String message;
        final statusCode = err.response?.statusCode;
        
        switch (statusCode) {
          case 400:
            message = ErrorUtils.parseBackendError(err.response?.data['message']);
            break;
          case 401:
            message = 'Session expirée. Veuillez vous reconnecter.';
            break;
          case 403:
            message = 'Accès non autorisé.';
            break;
          case 404:
            message = 'Ressource non trouvée.';
            break;
          case 409:
            message = ErrorUtils.parseBackendError(err.response?.data['message']);
            break;
          case 422:
            message = 'Données invalides.';
            break;
          case 500:
            message = 'Erreur serveur. Veuillez réessayer.';
            break;
          default:
            message = 'Erreur réseau (${statusCode ?? 'inconnue'}).';
        }
        
        modifiedError = DioException(
          requestOptions: err.requestOptions,
          response: err.response,
          type: err.type,
          message: message,
        );
        break;
        
      case DioExceptionType.cancel:
        modifiedError = DioException(
          requestOptions: err.requestOptions,
          type: err.type,
          message: 'Requête annulée.',
        );
        break;
        
      default:
        modifiedError = err;
    }
    
    handler.next(modifiedError);
  }
}
