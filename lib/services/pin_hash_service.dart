import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Hash con sal para el PIN de los padres.
///
/// Nunca se guarda el PIN en texto plano en el dispositivo ni en la nube
/// (en la versión final). Se guarda solo el hash y la sal.
///
/// Nota: un PIN de 4 dígitos tiene solo 10.000 combinaciones, así que el hash
/// protege contra lectura casual de la base de datos, pero no contra un
/// atacante que tenga el hash y pruebe todas las combinaciones. La protección
/// real depende de las reglas de Firestore y de que solo los padres lean
/// el documento de la familia.
class PinHashService {
  PinHashService._();

  static const int _iteraciones = 20000;
  static const int _bytesSal = 16;

  /// Genera una sal aleatoria codificada en base64.
  static String generarSal() {
    final random = Random.secure();
    final bytes = List<int>.generate(_bytesSal, (_) => random.nextInt(256));
    return base64Encode(bytes);
  }

  /// Calcula el hash del [pin] usando la [sal] indicada.
  static String calcularHash(String pin, String sal) {
    List<int> digest = utf8.encode('$sal:$pin');
    for (var i = 0; i < _iteraciones; i++) {
      digest = sha256.convert(digest).bytes;
    }
    return base64Encode(digest);
  }

  /// Indica si [pin] coincide con el [hash] guardado para la [sal] dada.
  static bool verificar(String pin, String sal, String hash) {
    if (sal.isEmpty || hash.isEmpty) return false;
    return calcularHash(pin, sal) == hash;
  }
}
