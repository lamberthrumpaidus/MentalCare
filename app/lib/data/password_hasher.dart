import 'dart:convert';
import 'dart:math';
import 'package:cryptography/cryptography.dart';

/// Hash kata sandi lokal dengan PBKDF2-HMAC-SHA256 dan salt acak per akun.
/// Tidak digunakan sebagai pengganti sistem autentikasi server produksi.
class PasswordHasher {
  const PasswordHasher();
  static const int iterations = 120000;

  Pbkdf2 get _algorithm => Pbkdf2.hmacSha256(
    iterations: iterations,
    bits: 256,
  );

  List<int> newSalt() {
    final rng = Random.secure();
    return List<int>.generate(16, (_) => rng.nextInt(256));
  }

  Future<String> deriveHash(String password, List<int> salt) async {
    final secretKey = await _algorithm.deriveKeyFromPassword(
      password: password,
      nonce: salt,
    );
    return base64Encode(await secretKey.extractBytes());
  }

  Future<({String salt, String hash})> create(String password) async {
    final salt = newSalt();
    return (salt: base64Encode(salt), hash: await deriveHash(password, salt));
  }

  Future<bool> verify(String password, String saltBase64, String hashBase64) async {
    try {
      final actual = base64Decode(await deriveHash(password, base64Decode(saltBase64)));
      final expected = base64Decode(hashBase64);
      if (actual.length != expected.length) return false;
      var differences = 0;
      for (var i = 0; i < actual.length; i++) {
        differences |= actual[i] ^ expected[i];
      }
      return differences == 0;
    } on FormatException {
      return false;
    }
  }
}
