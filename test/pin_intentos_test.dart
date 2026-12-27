import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:josue_tareas/providers/auth_provider.dart';

void main() {
  late Directory tempDir;
  late AuthProvider auth;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    tempDir = await Directory.systemTemp.createTemp('hive_pin_intentos_');
    Hive.init(tempDir.path);
    auth = AuthProvider();
    await auth.inicializar();
    // PIN de prueba definido en modo local
    await auth.restablecerPinConContrasena(password: '', nuevoPin: '4321');
  });

  tearDown(() async {
    await Hive.close();
    if (await tempDir.exists()) await tempDir.delete(recursive: true);
  });

  test('un PIN correcto entra sin bloqueo', () async {
    expect(await auth.intentarPin('4321'), isTrue);
    expect(auth.tiempoRestanteBloqueoPin, Duration.zero);
  });

  test('menos de 5 fallos no bloquean', () async {
    for (var i = 0; i < 4; i++) {
      expect(await auth.intentarPin('0000'), isFalse);
    }
    expect(auth.tiempoRestanteBloqueoPin, Duration.zero);
  });

  test('5 fallos seguidos bloquean la entrada', () async {
    for (var i = 0; i < 5; i++) {
      await auth.intentarPin('0000');
    }
    expect(auth.tiempoRestanteBloqueoPin > Duration.zero, isTrue);
  });

  test('durante el bloqueo ni el PIN correcto entra', () async {
    for (var i = 0; i < 5; i++) {
      await auth.intentarPin('0000');
    }
    expect(await auth.intentarPin('4321'), isFalse);
  });

  test('un acierto antes del bloqueo reinicia el contador', () async {
    for (var i = 0; i < 4; i++) {
      await auth.intentarPin('0000');
    }
    expect(await auth.intentarPin('4321'), isTrue);
    for (var i = 0; i < 4; i++) {
      await auth.intentarPin('0000');
    }
    expect(auth.tiempoRestanteBloqueoPin, Duration.zero);
  });
}
