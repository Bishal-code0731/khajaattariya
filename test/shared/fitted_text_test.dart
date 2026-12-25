import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaja_attariya/core/theme/app_theme.dart';
import 'package:khaja_attariya/core/theme/app_typography.dart';
import 'package:khaja_attariya/shared/widgets/fitted_text.dart';

void main() {
  setUpAll(() async {
    final mukta = FontLoader('Mukta')
      ..addFont(rootBundle.load('assets/fonts/Mukta-Bold.ttf'));
    await mukta.load();
  });

  Future<RenderParagraph> show(WidgetTester tester, String text, double width,
      {int maxLines = 1}) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.lightTheme,
      home: Center(
        child: SizedBox(
          width: width,
          child: FittedText(text,
              maxLines: maxLines, style: AppTypography.headingLarge),
        ),
      ),
    ));
    return tester.renderObject<RenderParagraph>(find.text(text));
  }

  double size(RenderParagraph p) => (p.text as TextSpan).style!.fontSize!;

  testWidgets('keeps its size when there is room', (tester) async {
    expect(size(await show(tester, 'Momo Ghar', 200)), 26);
  });

  testWidgets('gets smaller instead of ending in dots', (tester) async {
    final p = await show(tester, 'Bishal Momo House', 200);
    expect(p.didExceedMaxLines, isFalse);
    expect(size(p), inExclusiveRange(19.5, 26));
  });

  testWidgets('a very long name uses the second line', (tester) async {
    final p = await show(tester, 'Shree Attariya Sweets and Momo House', 200,
        maxLines: 2);
    expect(p.didExceedMaxLines, isFalse);
    expect(size(p), 19.5);
  });
}
