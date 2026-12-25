import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../scenes/scene_art.dart';

/// The food a small drawing can show when there is no photo.
enum DishKind {
  momo,
  jhol,
  thali,
  rice,
  noodles,
  sekuwa,
  chiya,
  drink,
  pizza,
  burger,
  roti,
  sweet,
  bowl;

  /// Words in English and Nepali, checked in order (first match wins).
  static const _words = {
    jhol: ['jhol', 'soup', 'thukpa', 'झोल', 'सुप', 'थुक्पा'],
    momo: ['momo', 'dumpling', 'मःम', 'मोमो', 'मम'],
    pizza: ['pizza', 'पिज्जा'],
    burger: ['burger', 'sandwich', 'fast food', 'fries', 'बर्गर'],
    noodles: ['noodle', 'chow', 'chinese', 'pasta', 'चाउ'],
    sekuwa: [
      'sekuwa',
      'bbq',
      'grill',
      'kebab',
      'tandoor',
      'choila',
      'fried chicken',
      'सेकुवा',
    ],
    rice: ['biryani', 'pulao', 'fried rice', 'बिरयानी', 'पुलाउ'],
    thali: [
      'thali',
      'bhat',
      'dal ',
      'khana',
      'dhido',
      'nepali',
      'थाली',
      'भात',
      'खाना',
      'ढिँडो',
    ],
    chiya: ['tea', 'chiya', 'coffee', 'cafe', 'चिया', 'कफी'],
    drink: [
      'drink',
      'juice',
      'lassi',
      'shake',
      'soda',
      'coke',
      'cold',
      'beverage',
      'जुस',
      'लस्सी',
      'पेय',
    ],
    roti: ['roti', 'naan', 'paratha', 'puri', 'रोटी', 'पराठा'],
    sweet: [
      'cake',
      'bakery',
      'sweet',
      'dessert',
      'pastry',
      'mithai',
      'ice cream',
      'केक',
      'बेकरी',
      'मिठाई',
    ],
  };

  static DishKind of(String name) {
    final key = '${name.toLowerCase()} ';
    for (final MapEntry(key: kind, value: words) in _words.entries) {
      if (words.any(key.contains)) return kind;
    }
    return bowl;
  }

  /// What a restaurant is known for: "Momo, Nepali" gives momo.
  static DishKind forRestaurant({required String name, String cuisine = ''}) =>
      firstOf([...cuisine.split(','), name]);

  /// The first of [names] that is a food we can draw.
  static DishKind firstOf(Iterable<String> names) =>
      names.map(of).firstWhere((k) => k != bowl, orElse: () => bowl);
}

/// A small drawing of a dish.
class DishArt extends StatelessWidget {
  const DishArt(this.kind, {super.key, this.size = 56});

  final DishKind kind;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child:
            CustomPaint(size: Size.square(size), painter: _DishPainter(kind)),
      );
}

class _DishPainter extends CustomPainter {
  const _DishPainter(this.kind);

  final DishKind kind;

  @override
  bool shouldRepaint(_DishPainter old) => old.kind != kind;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 96);
    final art = SceneArt(canvas);
    switch (kind) {
      case DishKind.momo:
        _momo(art);
      case DishKind.jhol:
        _jhol(art);
      case DishKind.thali:
        _thali(art);
      case DishKind.rice:
        _rice(art);
      case DishKind.noodles:
        _noodles(art);
      case DishKind.sekuwa:
        _sekuwa(art);
      case DishKind.chiya:
        _glass(art, _tea, _foam, steam: true);
      case DishKind.drink:
        _glass(art, _mango, _froth, steam: false);
      case DishKind.pizza:
        _pizza(art);
      case DishKind.burger:
        _burger(art);
      case DishKind.roti:
        _roti(art);
      case DishKind.sweet:
        _sweet(art);
      case DishKind.bowl:
        _bowl(art);
    }
    canvas.restore();
  }

  static const _plate = SceneColors.steel;
  static const _plateLight = Color(0xFFE1E6E3);
  static const _dough = Color(0xFFFFFAF0);
  static const _doughLine = Color(0xFFDCC79E);
  static const _green = Color(0xFF55845A);
  static const _tomato = Color(0xFFC4694A);
  static const _bun = Color(0xFFD9994F);
  static const _tea = Color(0xFFC58A54);
  static const _foam = Color(0xFFEACDA3);
  static const _mango = Color(0xFFF0B24A);
  static const _froth = Color(0xFFFBE3B0);
  static const _steam = Color(0xFFC7B48F);
  static const _bowlShape = 'M12 46H84Q82 78 48 80Q14 78 12 46Z';
  static const _bowlRim = 'M12 46H84L83 53H13Z';

  static void _dumpling(SceneArt art, String shape) => art
    ..fill(shape, _dough)
    ..line(shape, _doughLine, 1.6);

  static void _momo(SceneArt art) {
    art
      ..oval(48, 70, 40, 11, _plate)
      ..oval(48, 67, 33, 7, _plateLight);
    _dumpling(art, 'M14 66Q14 45 30 41Q46 45 46 66Q30 73 14 66Z');
    _dumpling(art, 'M50 66Q50 45 66 41Q82 45 82 66Q66 73 50 66Z');
    _dumpling(art, 'M30 61Q30 37 48 32Q66 37 66 61Q48 70 30 61Z');
    art.line('M48 32q-9 9 -10 20M48 32v20M48 32q9 9 10 20', _doughLine, 1.6);
  }

  static void _jhol(SceneArt art) {
    art.fill('M14 46Q48 34 82 46Q48 58 14 46Z', const Color(0xFFE6A24A));
    _dumpling(art, 'M22 49Q22 32 36 28Q50 32 50 49Z');
    _dumpling(art, 'M46 49Q46 30 61 26Q76 31 76 49Z');
    art
      ..line('M36 28v15M61 26v16', _doughLine, 1.6)
      ..fill(_bowlShape, SceneColors.clay)
      ..fill(_bowlRim, SceneColors.wood);
  }

  static void _thali(SceneArt art) => art
    ..circle(48, 48, 41, const Color(0xFFE3BC74))
    ..circle(48, 48, 36, const Color(0xFFD9AE64))
    ..circle(26, 35, 10, const Color(0xFFE9B84A))
    ..circle(48, 22, 10, const Color(0xFFC07B45))
    ..circle(70, 35, 10, _green)
    ..circle(68, 62, 10, _tomato)
    ..circle(28, 62, 10, const Color(0xFFFFFDF7))
    ..fill('M34 50q0 -12 14 -13q14 1 14 13q0 13 -14 14q-14 -1 -14 -14Z',
        const Color(0xFFFFFEF9));

  static void _rice(SceneArt art) {
    art.fill('M18 47Q24 22 48 21Q72 22 78 47Z', const Color(0xFFF3D27E));
    const grains = [
      (32, 40, _tomato),
      (44, 31, _green),
      (57, 38, SceneColors.wood),
      (66, 43, _green),
      (48, 43, _tomato),
      (37, 32, _dough),
      (58, 29, _dough),
    ];
    for (final (x, y, color) in grains) {
      art.circle(x.toDouble(), y.toDouble(), 3, color);
    }
    art
      ..fill(_bowlShape, SceneColors.clay)
      ..fill(_bowlRim, SceneColors.wood);
  }

  static void _noodles(SceneArt art) => art
    ..fill('M20 46Q48 18 76 46Z', const Color(0xFFE8B65A))
    ..line(
        'M26 45q8 -14 20 -12M34 46q6 -15 22 -13M46 46q6 -11 20 -8M58 46q4 -5 10 -4',
        const Color(0xFFC98B34),
        2.6)
    ..circle(38, 38, 3.4, _green)
    ..circle(58, 36, 3.4, _tomato)
    ..fill(_bowlShape, AppColors.pine)
    ..fill(_bowlRim, AppColors.pineDeep);

  static void _sekuwa(SceneArt art) {
    art.oval(48, 72, 40, 9, _plate);
    const tilt = -20 * math.pi / 180;
    void stick() {
      art.line('M8 60L88 30', SceneColors.wood, 3);
      const meat = Color(0xFFA85B36);
      art
        ..around(29, 51, () => art.rect(22, 44, 15, 15, meat, r: 4), turn: tilt)
        ..around(65, 38, () => art.rect(58, 31, 15, 15, meat, r: 4), turn: tilt)
        ..around(48, 45, () => art.rect(41, 38, 14, 14, _green, r: 6),
            turn: tilt);
    }

    stick();
    art.around(0, 0, stick, dy: 14);
  }

  static void _glass(SceneArt art, Color drink, Color top,
      {required bool steam}) {
    const glass = 'M30 28H66L62 82H34Z';
    art
      ..fill(glass, const Color(0xB3FFFFFF))
      ..fill('M31 38H65L62 82H34Z', drink)
      ..fill('M31 38H65L64.6 44H31.4Z', top);
    if (steam) {
      art.line('M42 20q-5 -6 0 -12M54 20q-5 -6 0 -12', _steam, 2.6);
    } else {
      art.line('M52 62L60 12L68 9', _tomato, 3.2);
    }
    art.line(glass, const Color(0xFFB9C2BE), 2.6);
  }

  static void _pizza(SceneArt art) => art
    ..fill('M16 26Q48 8 80 26L48 86Z', const Color(0xFFF0C36B))
    ..fill('M14 28Q48 8 82 28L79 34Q48 17 17 34Z', SceneColors.clay)
    ..circle(40, 38, 6, _tomato)
    ..circle(57, 42, 6, _tomato)
    ..circle(47, 59, 5.4, _tomato)
    ..circle(49, 31, 2.6, _green)
    ..circle(41, 50, 2.6, _green);

  static void _burger(SceneArt art) => art
    ..fill('M16 44Q18 20 48 20Q78 20 80 44Z', _bun)
    ..fill('M12 46Q22 56 32 48Q42 56 52 48Q62 56 72 48Q80 54 84 46V52H12Z',
        const Color(0xFF6E9C62))
    ..rect(14, 52, 68, 11, const Color(0xFF8A4B2C), r: 5)
    ..fill('M16 66H80Q80 78 70 78H26Q16 78 16 66Z', _bun);

  static void _roti(SceneArt art) {
    art.oval(48, 74, 40, 8, _plate);
    for (var i = 0; i < 3; i++) {
      final y = 64.0 - i * 9;
      art
        ..oval(48, y + 3, 33, 12, const Color(0xFFC98F4E))
        ..oval(48, y, 33, 12, const Color(0xFFE9C28A));
    }
    const spots = [(36, 44, 4), (52, 41, 5), (62, 48, 3.4), (45, 51, 3)];
    for (final (x, y, r) in spots) {
      art.oval(x.toDouble(), y.toDouble(), r.toDouble(), r * .5,
          const Color(0xFFC98F4E));
    }
  }

  static void _sweet(SceneArt art) => art
    ..oval(48, 78, 38, 7, _plate)
    ..fill('M18 48L78 40V74H18Z', const Color(0xFFE9C28A))
    ..fill('M18 58L78 52V60L18 66Z', _dough)
    ..fill('M18 48Q20 36 54 26Q76 28 78 40V44L18 52Z', const Color(0xFF8A4B2C))
    ..circle(54, 25, 6.4, _tomato)
    ..line('M54 19q1 -7 7 -8', _green, 2.4);

  static void _bowl(SceneArt art) => art
    ..line(
        'M36 38q-6 -7 0 -14M48 34q-6 -7 0 -14M60 38q-6 -7 0 -14', _steam, 2.8)
    ..fill(_bowlShape, AppColors.pine)
    ..fill(_bowlRim, AppColors.pineDeep);
}
