List<int>? _parts(String? version) {
  final core = (version ?? '').trim().split('+').first;
  final pieces = core.split('.');
  if (pieces.length != 3) return null;
  final numbers = pieces.map(int.tryParse).toList();
  if (numbers.any((n) => n == null)) return null;
  return numbers.cast<int>();
}

int? compareVersions(String a, String b) {
  final x = _parts(a);
  final y = _parts(b);
  if (x == null || y == null) return null;
  for (var i = 0; i < 3; i++) {
    if (x[i] != y[i]) return x[i].compareTo(y[i]);
  }
  return 0;
}

bool isUpdateRequired(String current, String? minimum) {
  if (minimum == null || minimum.trim().isEmpty) return false;
  final result = compareVersions(current, minimum);
  return result != null && result < 0;
}
