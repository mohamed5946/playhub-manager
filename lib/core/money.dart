import 'dart:convert';
import 'dart:math' as math;
import 'package:crypto/crypto.dart';

/// All monetary values are stored and computed as integer piasters (1 EGP = 100 piasters).
/// This eliminates floating-point rounding errors in financial computations.
class Money {
  final int piasters;
  const Money(this.piasters);

  factory Money.fromEgp(num egp) => Money((egp * 100).round());
  factory Money.zero() => const Money(0);

  double get egp => piasters / 100.0;
  bool get isZero => piasters == 0;

  Money operator +(Money o) => Money(piasters + o.piasters);
  Money operator -(Money o) => Money(piasters - o.piasters);
  Money operator *(int q) => Money(piasters * q);

  String format() => '${egp.toStringAsFixed(2)} ج.م';

  @override
  String toString() => format();

  @override
  bool operator ==(Object other) => other is Money && other.piasters == piasters;
  @override
  int get hashCode => piasters.hashCode;
}

class PasswordHasher {
  static const _rounds = 10000;

  static String generateSalt() {
    final r = math.Random.secure();
    final bytes = List<int>.generate(16, (_) => r.nextInt(256));
    return base64Encode(bytes);
  }

  static String hash(String password, String salt) {
    List<int> data = utf8.encode('$salt|$password|$salt');
    for (var i = 0; i < _rounds; i++) {
      data = sha256.convert(data).bytes;
    }
    return base64Encode(data);
  }

  static bool verify(String password, String salt, String hash) {
    return hash == PasswordHasher.hash(password, salt);
  }
}