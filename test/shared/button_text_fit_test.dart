import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaja_attariya/core/theme/app_theme.dart';
import 'package:khaja_attariya/shared/widgets/app_button.dart';
import 'package:khaja_attariya/shared/widgets/app_dialog.dart';

bool _cutOff(WidgetTester tester, String text) {
  final paragraph = tester.renderObject<RenderParagraph>(find.text(text));
  return paragraph.didExceedMaxLines;
}

void main() {
  testWidgets('a long button label wraps instead of being cut', (tester) async {
    const label = 'Delete my account';
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.lightTheme,
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 200,
            child: AppButton(label: label, onPressed: () {}),
          ),
        ),
      ),
    ));

    expect(tester.takeException(), isNull);
    expect(_cutOff(tester, label), isFalse);
    expect(tester.getSize(find.text(label)).height, greaterThan(30));
  });

  testWidgets('dialog buttons stack when the labels do not fit side by side',
      (tester) async {
    tester.view.physicalSize = const Size(360, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.lightTheme,
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => AppDialog.confirm(context,
                title: 'Delete your account?',
                confirmLabel: 'Delete my account',
                destructive: true),
            child: const Text('open'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final confirm = tester.getRect(find.text('Delete my account'));
    final cancel = tester.getRect(find.text('Cancel'));
    expect(confirm.bottom, lessThan(cancel.top));
    expect(_cutOff(tester, 'Delete my account'), isFalse);
  });

  testWidgets('short dialog labels stay side by side', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.lightTheme,
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => AppDialog.confirm(context,
                title: 'Log out?', confirmLabel: 'Log out'),
            child: const Text('open'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final confirm = tester.getRect(find.text('Log out'));
    final cancel = tester.getRect(find.text('Cancel'));
    expect(confirm.center.dy, closeTo(cancel.center.dy, 1));
  });
}
