import 'package:firebase_auth/firebase_auth.dart';

/// Error controlado con un mensaje ya pensado para el usuario.
/// Úsalo en lugar de `Exception("...")` cuando el texto debe mostrarse tal cual.
class AppException implements Exception {
  final String mensaje;
  const AppException(this.mensaje);

  @override
  String toString() => mensaje;
}

class ErrorHandler {
  static const String _mensajeGenerico =
      'Ocurrió un problema inesperado. Inténtalo de nuevo en unos minutos.';

  /// Traduce un código de error de Firebase Auth a un mensaje claro.
  static String getMessage(String errorCode) {
    switch (errorCode) {
      case 'user-not-found':
        return 'El usuario no está registrado.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Correo o contraseña incorrectos.';
      case 'email-already-in-use':
        return 'Este correo ya tiene una cuenta activa.';
      case 'network-request-failed':
        return 'Comprueba tu conexión a internet e inténtalo de nuevo.';
      case 'weak-password':
        return 'La contraseña es demasiado débil (mínimo 6 caracteres).';
      case 'invalid-email':
        return 'El formato del correo electrónico no es válido.';
      case 'too-many-requests':
        return 'Demasiados intentos. Espera un momento y vuelve a intentarlo.';
      case 'user-disabled':
        return 'Esta cuenta está deshabilitada. Contacta con soporte.';
      default:
        return _mensajeGenerico;
    }
  }

  /// Traduce un código de error de Firestore a un mensaje claro.
  static String getMessageFirestore(String code) {
    switch (code) {
      case 'permission-denied':
        return 'No tienes permiso para realizar esta acción.';
      case 'unavailable':
      case 'deadline-exceeded':
        return 'No hay conexión con el servidor. Los cambios se guardarán cuando vuelva.';
      case 'not-found':
        return 'No encontramos la información solicitada.';
      case 'resource-exhausted':
        return 'Se alcanzó el límite del servicio por hoy. Inténtalo más tarde.';
      default:
        return _mensajeGenerico;
    }
  }

  /// Devuelve el mensaje que se puede mostrar al usuario para cualquier error.
  /// Nunca devuelve trazas, nombres de clases ni texto técnico.
  static String mensajeDe(Object error) {
    if (error is AppException) return error.mensaje;
    if (error is FirebaseAuthException) return getMessage(error.code);
    if (error is FirebaseException) return getMessageFirestore(error.code);
    return _mensajeGenerico;
  }
}
