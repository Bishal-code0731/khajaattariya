import 'dart:ui';

final _cache = <String, Path>{};
final _token = RegExp(r'[MLHVQTCZmlhvqtcz]|-?\d*\.?\d+');

/// Turns SVG path data (lines and curves, no arcs) into a [Path].
Path svgPath(String data) => _cache.putIfAbsent(data, () => _parse(data));

Path _parse(String data) {
  final tokens = [for (final m in _token.allMatches(data)) m[0]!];
  final path = Path();
  var i = 0;
  var x = 0.0, y = 0.0, startX = 0.0, startY = 0.0;
  var controlX = 0.0, controlY = 0.0;
  var command = 'M';
  double next() => double.parse(tokens[i++]);

  while (i < tokens.length) {
    if (double.tryParse(tokens[i]) == null) command = tokens[i++];
    final relative = command == command.toLowerCase();
    final dx = relative ? x : 0.0, dy = relative ? y : 0.0;
    var curved = false;
    switch (command.toUpperCase()) {
      case 'M':
        x = startX = dx + next();
        y = startY = dy + next();
        path.moveTo(x, y);
        // More pairs after a move are lines.
        command = relative ? 'l' : 'L';
      case 'L':
        x = dx + next();
        y = dy + next();
        path.lineTo(x, y);
      case 'H':
        x = dx + next();
        path.lineTo(x, y);
      case 'V':
        y = dy + next();
        path.lineTo(x, y);
      case 'Q':
        controlX = dx + next();
        controlY = dy + next();
        x = dx + next();
        y = dy + next();
        path.quadraticBezierTo(controlX, controlY, x, y);
        curved = true;
      case 'T':
        controlX = 2 * x - controlX;
        controlY = 2 * y - controlY;
        x = dx + next();
        y = dy + next();
        path.quadraticBezierTo(controlX, controlY, x, y);
        curved = true;
      case 'C':
        final x1 = dx + next(), y1 = dy + next();
        final x2 = dx + next(), y2 = dy + next();
        x = dx + next();
        y = dy + next();
        path.cubicTo(x1, y1, x2, y2, x, y);
      case 'Z':
        path.close();
        x = startX;
        y = startY;
    }
    if (!curved) {
      controlX = x;
      controlY = y;
    }
  }
  return path;
}
