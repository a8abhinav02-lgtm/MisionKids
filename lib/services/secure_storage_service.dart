import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  final _storage = const FlutterSecureStorage();

  /// Guarda solo el hash y la sal del PIN (nunca el PIN en texto plano).
  Future<void> savePinHash(String hash, String sal) async {
    await _storage.write(key: 'pin_hash', value: hash);
    await _storage.write(key: 'pin_salt', value: sal);
  }

  Future<String?> readPinHash() async {
    return await _storage.read(key: 'pin_hash');
  }

  Future<String?> readPinSalt() async {
    return await _storage.read(key: 'pin_salt');
  }

  /// Lee el PIN en texto plano guardado por versiones anteriores de la app.
  Future<String?> readLegacyPin() async {
    return await _storage.read(key: 'pin_padre');
  }

  /// Elimina el PIN en texto plano de versiones anteriores.
  Future<void> deleteLegacyPin() async {
    await _storage.delete(key: 'pin_padre');
  }

  Future<void> clearAll() async {
    await _storage.deleteAll();
  }
}
