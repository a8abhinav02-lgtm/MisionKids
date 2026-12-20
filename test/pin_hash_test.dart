import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:josue_tareas/providers/auth_provider.dart';
import 'package:josue_tareas/services/pin_hash_service.dart';

void main() {
  group('Migración de PIN en texto plano a hash', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('hive_pin_test_');
      Hive.init(tempDir.path);
    });

    tearDown(() async {
      await Hive.close();
      if (await tempDir.exists()) await tempDir.delete(recursive: true);
    });

    test('un PIN antiguo en texto plano se convierte a hash y se borra', () async {
      FlutterSecureStorage.setMockInitialValues({'pin_padre': '1111'});
      final auth = AuthProvider();
      await auth.inicializar();

      expect(auth.verificarPin('1111'), isTrue);
      expect(auth.verificarPin('2222'), isFalse);

      const storage = FlutterSecureStorage();
      expect(await storage.read(key: 'pin_padre'), isNull);
      expect(await storage.read(key: 'pin_hash'), isNotNull);
      expect(await storage.read(key: 'pin_salt'), isNotNull);
    });
  });

  test('sin PIN guardado, verificarPin siempre devuelve false', () async {
    FlutterSecureStorage.setMockInitialValues({});
    final tempDir = await Directory.systemTemp.createTemp('hive_pin_test2_');
    Hive.init(tempDir.path);
    final auth = AuthProvider();
    await auth.inicializar();
    expect(auth.verificarPin(''), isFalse);
    expect(auth.verificarPin('0000'), isFalse);
    await Hive.close();
    await tempDir.delete(recursive: true);
  });


  group('PinHashService', () {
    test('el mismo PIN y sal producen el mismo hash', () {
      const sal = 'sal-fija-de-prueba';
      expect(
        PinHashService.calcularHash('1234', sal),
        PinHashService.calcularHash('1234', sal),
      );
    });

    test('el hash no contiene el PIN en texto plano', () {
      final sal = PinHashService.generarSal();
      final hash = PinHashService.calcularHash('1234', sal);
      expect(hash.contains('1234'), isFalse);
    });

    test('dos sales distintas producen hashes distintos para el mismo PIN', () {
      final sal1 = PinHashService.generarSal();
      final sal2 = PinHashService.generarSal();
      expect(sal1, isNot(equals(sal2)));
      expect(
        PinHashService.calcularHash('1234', sal1),
        isNot(equals(PinHashService.calcularHash('1234', sal2))),
      );
    });

    test('verificar acepta el PIN correcto y rechaza otro', () {
      final sal = PinHashService.generarSal();
      final hash = PinHashService.calcularHash('4321', sal);
      expect(PinHashService.verificar('4321', sal, hash), isTrue);
      expect(PinHashService.verificar('0000', sal, hash), isFalse);
    });

    test('verificar rechaza cuando no hay hash o sal guardados', () {
      expect(PinHashService.verificar('1234', '', ''), isFalse);
      expect(PinHashService.verificar('1234', 'sal', ''), isFalse);
    });
  });
}
