import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/painting.dart';

/// A small low-poly 3D renderer on top of [Canvas.drawVertices].
/// x points right, y up, z towards the viewer.
class V3 {
  const V3(this.x, this.y, this.z);
  final double x, y, z;

  static const zero = V3(0, 0, 0);

  V3 operator +(V3 o) => V3(x + o.x, y + o.y, z + o.z);
  V3 operator -(V3 o) => V3(x - o.x, y - o.y, z - o.z);
  V3 operator *(double s) => V3(x * s, y * s, z * s);
  double dot(V3 o) => x * o.x + y * o.y + z * o.z;
  V3 cross(V3 o) => V3(y * o.z - z * o.y, z * o.x - x * o.z, x * o.y - y * o.x);
  double get length => math.sqrt(dot(this));
  V3 get unit {
    final l = length;
    return l == 0 ? this : this * (1 / l);
  }
}

/// Rotation, scale and position. The columns are where x, y and z end up.
class Xf {
  const Xf(this.ax, this.ay, this.az, [this.at = V3.zero]);
  final V3 ax, ay, az, at;

  static const identity = Xf(V3(1, 0, 0), V3(0, 1, 0), V3(0, 0, 1));

  factory Xf.move(double x, double y, double z) =>
      Xf(identity.ax, identity.ay, identity.az, V3(x, y, z));
  factory Xf.rotX(double t) {
    final c = math.cos(t), s = math.sin(t);
    return Xf(const V3(1, 0, 0), V3(0, c, s), V3(0, -s, c));
  }
  factory Xf.rotY(double t) {
    final c = math.cos(t), s = math.sin(t);
    return Xf(V3(c, 0, -s), const V3(0, 1, 0), V3(s, 0, c));
  }
  factory Xf.rotZ(double t) {
    final c = math.cos(t), s = math.sin(t);
    return Xf(V3(c, s, 0), V3(-s, c, 0), const V3(0, 0, 1));
  }

  V3 dir(V3 p) => V3(
        ax.x * p.x + ay.x * p.y + az.x * p.z,
        ax.y * p.x + ay.y * p.y + az.y * p.z,
        ax.z * p.x + ay.z * p.y + az.z * p.z,
      );
  V3 apply(V3 p) => dir(p) + at;

  /// This transform after [first].
  Xf operator *(Xf first) =>
      Xf(dir(first.ax), dir(first.ay), dir(first.az), apply(first.at));
}

/// Flat-coloured triangles, ready to draw.
class Mesh {
  Mesh._(this.points, this.normals, this.colors, this.glow, this.decal,
      this.center);

  final Float32List points; // 9 per triangle
  final Float32List normals; // 3 per triangle
  final Int32List colors;
  final Uint8List glow; // 1 = not affected by light
  final Uint8List decal; // 1 = lies on another face, drawn after it
  final V3 center;

  int get length => colors.length;
}

class MeshBuilder {
  final _points = <double>[];
  final _normals = <double>[];
  final _colors = <int>[];
  final _glow = <int>[];
  final _decal = <int>[];

  /// Set while adding details that lie flat on another face.
  bool decal = false;

  /// Applied to everything added next.
  Xf xf = Xf.identity;

  int get length => _colors.length;

  /// Adds a triangle facing away from [inside], or as wound when it is null.
  void tri(V3 a, V3 b, V3 c, Color color, {V3? inside, bool glow = false}) {
    var n = (b - a).cross(c - a);
    if (inside != null && n.dot((a + b + c) * (1 / 3) - inside) < 0) {
      final t = b;
      b = c;
      c = t;
      n = n * -1;
    }
    for (final v in [a, b, c]) {
      final w = xf.apply(v);
      _points.addAll([w.x, w.y, w.z]);
    }
    final w = xf.dir(n).unit;
    _normals.addAll([w.x, w.y, w.z]);
    _colors.add(color.toARGB32());
    _glow.add(glow ? 1 : 0);
    _decal.add(decal ? 1 : 0);
  }

  void quad(V3 a, V3 b, V3 c, V3 d, Color color,
      {V3? inside, bool glow = false, bool twoSided = false}) {
    tri(a, b, c, color, inside: inside, glow: glow);
    tri(a, c, d, color, inside: inside, glow: glow);
    if (twoSided) {
      tri(c, b, a, color, glow: glow);
      tri(d, c, a, color, glow: glow);
    }
  }

  /// Upright cylinder or cone ([rTop] = 0) standing on y = [y].
  void tube(double x, double y, double z, double rBase, double rTop, double h,
      Color color,
      {int sides = 6, Color? top, double turn = 0}) {
    final c = V3(x, y + h / 2, z);
    final apex = V3(x, y + h, z);
    for (var i = 0; i < sides; i++) {
      final a = turn + i * 2 * math.pi / sides;
      final b = turn + (i + 1) * 2 * math.pi / sides;
      final p0 = V3(x + rBase * math.cos(a), y, z + rBase * math.sin(a));
      final p1 = V3(x + rBase * math.cos(b), y, z + rBase * math.sin(b));
      if (rTop == 0) {
        tri(p0, p1, apex, color, inside: c);
      } else {
        final q0 = V3(x + rTop * math.cos(a), y + h, z + rTop * math.sin(a));
        final q1 = V3(x + rTop * math.cos(b), y + h, z + rTop * math.sin(b));
        quad(p0, p1, q1, q0, color, inside: c);
        tri(q0, q1, apex, top ?? color, inside: c);
      }
    }
  }

  void ball(double x, double y, double z, double r, Color color,
      {int sides = 7, int rings = 4, double squash = 1}) {
    final c = V3(x, y, z);
    V3 at(int ring, int side) {
      final v = math.pi * ring / rings, u = 2 * math.pi * side / sides;
      return V3(x + r * math.sin(v) * math.cos(u), y + r * squash * math.cos(v),
          z + r * math.sin(v) * math.sin(u));
    }

    for (var i = 0; i < rings; i++) {
      for (var j = 0; j < sides; j++) {
        final a = at(i, j), b = at(i, j + 1);
        final d = at(i + 1, j), e = at(i + 1, j + 1);
        if (i > 0) tri(a, b, e, color, inside: c);
        if (i < rings - 1) tri(a, e, d, color, inside: c);
      }
    }
  }

  Mesh build() {
    var c = V3.zero;
    final n = _points.length ~/ 3;
    for (var i = 0; i < _points.length; i += 3) {
      c = c + V3(_points[i], _points[i + 1], _points[i + 2]);
    }
    return Mesh._(
      Float32List.fromList(_points),
      Float32List.fromList(_normals),
      Int32List.fromList(_colors),
      Uint8List.fromList(_glow),
      Uint8List.fromList(_decal),
      n == 0 ? c : c * (1 / n),
    );
  }
}

/// Light and air shared by everything in a scene.
class Light3D {
  const Light3D({
    this.direction = const V3(-0.45, 0.7, 0.75),
    this.ambient = 0.68,
    this.strength = 0.46,
    this.tint = const Color(0xFFFFFFFF),
  });
  final V3 direction;
  final double ambient;
  final double strength;
  final Color tint;
}

/// Collects triangles for one frame and draws them in a single call.
class Renderer3D {
  Renderer3D({int capacity = 6000})
      : _xy = Float32List(capacity * 6),
        _rgb = Int32List(capacity * 3),
        _capacity = capacity;

  final Float32List _xy;
  final Int32List _rgb;
  final int _capacity;
  int _count = 0;

  Offset origin = Offset.zero;
  double scale = 100;
  double camera = 5;
  Light3D _light = const Light3D();
  V3 _dir = const V3(0, 1, 0);

  int get triangles => _count;

  void begin(
      {required Offset origin,
      required double scale,
      double camera = 5,
      Light3D light = const Light3D()}) {
    _count = 0;
    this.origin = origin;
    this.scale = scale;
    this.camera = camera;
    _light = light;
    _dir = light.direction.unit;
  }

  Offset project(V3 p) {
    final s = scale * camera / (camera - p.z);
    return Offset(origin.dx + p.x * s, origin.dy - p.y * s);
  }

  /// Adds [mesh]. Set [sorted] for shapes whose faces can hide each other.
  void add(Mesh mesh, Xf xf, {bool sorted = true, double alpha = 1}) {
    final start = _count;
    final n = mesh.length;
    final pts = mesh.points, nor = mesh.normals;
    final ax = xf.ax, ay = xf.ay, az = xf.az, at = xf.at;
    final keys = sorted ? <int>[] : null;
    final depth = sorted ? Float32List(n) : null;
    final xy = sorted ? Float32List(n * 6) : _xy;
    final rgb = sorted ? Int32List(n) : null;
    final tintR = _light.tint.r, tintG = _light.tint.g, tintB = _light.tint.b;
    final size = xf.ay.length;
    final a8 = (alpha * 255).round() << 24;

    for (var i = 0; i < n; i++) {
      if (!sorted && _count >= _capacity) return;
      final o = sorted ? i * 6 : _count * 6;
      var zSum = 0.0;
      for (var k = 0; k < 3; k++) {
        final j = i * 9 + k * 3;
        final x = pts[j], y = pts[j + 1], z = pts[j + 2];
        final wz = ax.z * x + ay.z * y + az.z * z + at.z;
        final s = scale * camera / (camera - wz);
        xy[o + k * 2] = origin.dx + (ax.x * x + ay.x * y + az.x * z + at.x) * s;
        xy[o + k * 2 + 1] =
            origin.dy - (ax.y * x + ay.y * y + az.y * z + at.y) * s;
        zSum += wz;
      }
      // Skip faces that point away from the viewer.
      final area = (xy[o + 2] - xy[o]) * (xy[o + 5] - xy[o + 1]) -
          (xy[o + 4] - xy[o]) * (xy[o + 3] - xy[o + 1]);
      if (area >= 0) continue;

      final color = mesh.colors[i];
      int shaded;
      if (mesh.glow[i] == 1) {
        shaded = (color & 0xFFFFFF) | a8;
      } else {
        final nx = nor[i * 3], ny = nor[i * 3 + 1], nz = nor[i * 3 + 2];
        final d = ((ax.x * nx + ay.x * ny + az.x * nz) * _dir.x +
                (ax.y * nx + ay.y * ny + az.y * nz) * _dir.y +
                (ax.z * nx + ay.z * ny + az.z * nz) * _dir.z) /
            size;
        final l = _light.ambient + (d > 0 ? d : d * 0.25) * _light.strength;
        int ch(int shift, double tint) {
          final v = ((color >> shift) & 0xFF) * l * tint;
          return v > 255 ? 255 : v.toInt();
        }

        shaded =
            a8 | (ch(16, tintR) << 16) | (ch(8, tintG) << 8) | ch(0, tintB);
      }
      if (sorted) {
        depth![i] = mesh.decal[i] == 1 ? zSum + 100 : zSum;
        rgb![i] = shaded;
        keys!.add(i);
      } else {
        _rgb[_count * 3] = shaded;
        _rgb[_count * 3 + 1] = shaded;
        _rgb[_count * 3 + 2] = shaded;
        _count++;
      }
    }
    if (!sorted) return;
    keys!.sort((a, b) => depth![a].compareTo(depth[b]));
    for (final i in keys) {
      if (_count >= _capacity) return;
      _xy.setRange(_count * 6, _count * 6 + 6, xy, i * 6);
      _rgb.fillRange(_count * 3, _count * 3 + 3, rgb![i]);
      _count++;
    }
    assert(_count >= start);
  }

  /// Draws what was added so far and starts over.
  void flush(Canvas canvas) {
    if (_count == 0) return;
    final vertices = ui.Vertices.raw(
      ui.VertexMode.triangles,
      Float32List.sublistView(_xy, 0, _count * 6),
      colors: Int32List.sublistView(_rgb, 0, _count * 3),
    );
    canvas.drawVertices(vertices, BlendMode.dst, Paint());
    vertices.dispose();
    _count = 0;
  }
}
