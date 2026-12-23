import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// Turns a password into a hash (PBKDF2 with SHA-256), so the real password
/// is never saved. Each user has a random [newSalt], so two users with the
/// same password still get different hashes.
abstract final class PasswordHasher {
  static const int _rounds = 10000;

  static String newSalt() {
    final random = Random.secure();
    return base64Url.encode(List.generate(16, (_) => random.nextInt(256)));
  }

  static String hash(String password, String salt) {
    final hmac = Hmac(sha256, utf8.encode(password));
    // PBKDF2: hash the salt, then hash the result again and again.
    var block = hmac.convert([...utf8.encode(salt), 0, 0, 0, 1]).bytes;
    final result = Uint8List.fromList(block);
    for (var i = 1; i < _rounds; i++) {
      block = hmac.convert(block).bytes;
      for (var j = 0; j < result.length; j++) {
        result[j] ^= block[j];
      }
    }
    return result.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
  }
}
