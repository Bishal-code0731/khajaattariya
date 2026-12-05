import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaja_attariya/core/l10n/s.dart';
import 'package:khaja_attariya/core/theme/app_theme.dart';
import 'package:khaja_attariya/core/utils/app_version.dart';
import 'package:khaja_attariya/shared/widgets/update_gate.dart';

void main() {
  group('compareVersions', () {
    test('orders by major, minor, patch and ignores the build number', () {
      expect(compareVersions('1.2.0', '1.10.0'), lessThan(0));
      expect(compareVersions('2.0.0', '1.9.9'), greaterThan(0));
      expect(compareVersions('1.0.0+7', '1.0.0'), 0);
    });

    test('returns null for anything that is not x.y.z', () {
      expect(compareVersions('1.0', '1.0.0'), isNull);
      expect(compareVersions('abc', '1.0.0'), isNull);
    });
  });

  group('isUpdateRequired', () {
    test('only when the app is older than the minimum', () {
      expect(isUpdateRequired('1.0.0', '1.1.0'), isTrue);
      expect(isUpdateRequired('1.1.0', '1.1.0'), isFalse);
      expect(isUpdateRequired('1.2.0', '1.1.0'), isFalse);
    });

    test('a missing or broken minimum never blocks anyone', () {
      expect(isUpdateRequired('1.0.0', null), isFalse);
      expect(isUpdateRequired('1.0.0', ''), isFalse);
      expect(isUpdateRequired('1.0.0', 'soon'), isFalse);
    });
  });

  testWidgets('update screen shows both versions and the download button',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.lightTheme,
      home: const UpdateRequiredScreen(
          current: '1.0.0', required: '1.2.0', link: 'https://example.com/app'),
    ));
    expect(find.text(S.en.common.updateTitle), findsOneWidget);
    expect(find.text(S.en.common.updateVersions('1.0.0', '1.2.0')),
        findsOneWidget);
    expect(find.text(S.en.common.updateButton), findsOneWidget);
  });

  testWidgets('without a link it says who to ask', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.lightTheme,
      home: const UpdateRequiredScreen(current: '1.0.0', required: '1.2.0'),
    ));
    expect(find.text(S.en.common.updateNoLink), findsOneWidget);
    expect(find.text(S.en.common.updateButton), findsNothing);
  });
}
