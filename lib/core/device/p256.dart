import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as crypto_hash;

final _p = BigInt.parse(
  'ffffffff00000001000000000000000000000000ffffffffffffffffffffffff',
  radix: 16,
);
final _a = _p - BigInt.from(3);
final _n = BigInt.parse(
  'ffffffff00000000ffffffffffffffffbce6faada7179e84f3b9cac2fc632551',
  radix: 16,
);
final _gx = BigInt.parse(
  '6b17d1f2e12c4247f8bce6e563a440f277037d812deb33a0f4a13945d898c296',
  radix: 16,
);
final _gy = BigInt.parse(
  '4fe342e2fe1a7f9b8ee7eb4a7c0f9e162bce33576b315ececbb6406837bf51f5',
  radix: 16,
);

class _Point {
  const _Point(this.x, this.y, {this.infinity = false});

  static final zero = _Point(BigInt.zero, BigInt.zero, infinity: true);
  static final generator = _Point(_gx, _gy);

  final BigInt x;
  final BigInt y;
  final bool infinity;
}

BigInt _mod(BigInt v, BigInt m) {
  final r = v % m;
  return r.isNegative ? r + m : r;
}

_Point _double(_Point p) {
  if (p.infinity || p.y == BigInt.zero) return _Point.zero;
  final num = _mod(BigInt.from(3) * p.x * p.x + _a, _p);
  final den = _mod(BigInt.two * p.y, _p).modInverse(_p);
  final lam = _mod(num * den, _p);
  final x3 = _mod(lam * lam - BigInt.two * p.x, _p);
  final y3 = _mod(lam * (p.x - x3) - p.y, _p);
  return _Point(x3, y3);
}

_Point _add(_Point p, _Point q) {
  if (p.infinity) return q;
  if (q.infinity) return p;
  if (p.x == q.x) {
    return p.y == q.y ? _double(p) : _Point.zero;
  }
  final lam = _mod((q.y - p.y) * _mod(q.x - p.x, _p).modInverse(_p), _p);
  final x3 = _mod(lam * lam - p.x - q.x, _p);
  final y3 = _mod(lam * (p.x - x3) - p.y, _p);
  return _Point(x3, y3);
}

_Point _mul(BigInt k, _Point p) {
  var result = _Point.zero;
  var addend = p;
  var scalar = k;
  while (scalar > BigInt.zero) {
    if (scalar.isOdd) result = _add(result, addend);
    addend = _double(addend);
    scalar >>= 1;
  }
  return result;
}

Uint8List _bigIntToBytes32(BigInt value) {
  final out = Uint8List(32);
  var v = value;
  for (var i = 31; i >= 0; i--) {
    out[i] = (v & BigInt.from(0xff)).toInt();
    v >>= 8;
  }
  return out;
}

BigInt _bytesToBigInt(List<int> bytes) {
  var out = BigInt.zero;
  for (final b in bytes) {
    out = (out << 8) | BigInt.from(b);
  }
  return out;
}

BigInt _randomScalar(Random rng) {
  while (true) {
    final bytes = List<int>.generate(32, (_) => rng.nextInt(256));
    final v = _bytesToBigInt(bytes);
    if (v >= BigInt.one && v < _n) return v;
  }
}

class P256KeyPair {
  const P256KeyPair({required this.d, required this.x, required this.y});

  final Uint8List d;
  final Uint8List x;
  final Uint8List y;

  static P256KeyPair generate([Random? random]) {
    final rng = random ?? Random.secure();
    final d = _randomScalar(rng);
    final pub = _mul(d, _Point.generator);
    return P256KeyPair(
      d: _bigIntToBytes32(d),
      x: _bigIntToBytes32(pub.x),
      y: _bigIntToBytes32(pub.y),
    );
  }

  Uint8List signSha256RawRS(List<int> message, [Random? random]) {
    final rng = random ?? Random.secure();
    final z = _bytesToBigInt(crypto_hash.sha256.convert(message).bytes);
    final dInt = _bytesToBigInt(d);
    while (true) {
      final k = _randomScalar(rng);
      final pt = _mul(k, _Point.generator);
      final r = _mod(pt.x, _n);
      if (r == BigInt.zero) continue;
      final s = _mod(k.modInverse(_n) * (z + r * dInt), _n);
      if (s == BigInt.zero) continue;
      return Uint8List.fromList([
        ..._bigIntToBytes32(r),
        ..._bigIntToBytes32(s),
      ]);
    }
  }

  static bool verifySha256RawRS({
    required List<int> x,
    required List<int> y,
    required List<int> message,
    required List<int> rawRS,
  }) {
    if (rawRS.length != 64) return false;
    final r = _bytesToBigInt(rawRS.sublist(0, 32));
    final s = _bytesToBigInt(rawRS.sublist(32, 64));
    if (r < BigInt.one || r >= _n || s < BigInt.one || s >= _n) return false;
    final z = _bytesToBigInt(crypto_hash.sha256.convert(message).bytes);
    final w = s.modInverse(_n);
    final u1 = _mod(z * w, _n);
    final u2 = _mod(r * w, _n);
    final pub = _Point(_bytesToBigInt(x), _bytesToBigInt(y));
    final pt = _add(_mul(u1, _Point.generator), _mul(u2, pub));
    if (pt.infinity) return false;
    return _mod(pt.x, _n) == r;
  }
}
