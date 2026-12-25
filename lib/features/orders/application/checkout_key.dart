import 'dart:math';

/// Gives a retry of the same checkout the same key, and a changed one a new key.
class CheckoutKeys {
  CheckoutKeys({Random? random}) : _random = random ?? Random.secure();

  final Random _random;
  String? _signature;
  String? _key;

  String keyFor(String signature) {
    if (_key == null || signature != _signature) {
      _signature = signature;
      _key = _uuid();
    }
    return _key!;
  }

  void clear() => _key = null;

  String _uuid() {
    final b = List<int>.generate(16, (_) => _random.nextInt(256));
    b[6] = (b[6] & 0x0f) | 0x40;
    b[8] = (b[8] & 0x3f) | 0x80;
    final h = b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
    return '${h.substring(0, 8)}-${h.substring(8, 12)}-'
        '${h.substring(12, 16)}-${h.substring(16, 20)}-${h.substring(20)}';
  }
}
