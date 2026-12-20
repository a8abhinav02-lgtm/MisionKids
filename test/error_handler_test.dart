import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:josue_tareas/services/error_handler.dart';

void main() {
  group('ErrorHandler.mensajeDe', () {
    test('error de Auth conocido devuelve mensaje claro', () {
      final e = FirebaseAuthException(code: 'wrong-password');
      expect(ErrorHandler.mensajeDe(e), 'Correo o contraseña incorrectos.');
    });

    test('error de Auth desconocido no muestra el código técnico', () {
      final e = FirebaseAuthException(code: 'codigo-raro-xyz');
      final mensaje = ErrorHandler.mensajeDe(e);
      expect(mensaje.contains('codigo-raro-xyz'), isFalse);
      expect(mensaje.isNotEmpty, isTrue);
    });

    test('permission-denied de Firestore devuelve mensaje de permiso', () {
      final e = FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied');
      expect(ErrorHandler.mensajeDe(e), 'No tienes permiso para realizar esta acción.');
    });

    test('unavailable de Firestore indica falta de conexión', () {
      final e = FirebaseException(plugin: 'cloud_firestore', code: 'unavailable');
      expect(ErrorHandler.mensajeDe(e).toLowerCase().contains('conexión'), isTrue);
    });

    test('AppException muestra su mensaje tal cual', () {
      const e = AppException('El código de familia no es válido ⛔');
      expect(ErrorHandler.mensajeDe(e), 'El código de familia no es válido ⛔');
    });

    test('excepción genérica no expone texto técnico', () {
      final mensaje = ErrorHandler.mensajeDe(Exception('stacktrace interno: null pointer'));
      expect(mensaje.contains('stacktrace'), isFalse);
      expect(mensaje.contains('Exception'), isFalse);
    });
  });
}
