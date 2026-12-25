import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaja_attariya/core/l10n/app_language.dart';
import 'package:khaja_attariya/core/l10n/s.dart';
import 'package:khaja_attariya/features/auth/presentation/splash_screen.dart';
import 'package:khaja_attariya/features/auth/presentation/widgets/loading_dots.dart';
import 'package:khaja_attariya/main.dart';
import 'package:khaja_attariya/shared/providers/theme_provider.dart';
import 'package:khaja_attariya/shared/scenes/diyo_scene.dart';
import 'package:khaja_attariya/shared/widgets/app_logo.dart';
import 'package:khaja_attariya/shared/widgets/language_toggle.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('boot splash builds without errors', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: BootSplashApp()));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byType(SplashScreen), findsOneWidget);
  });

  testWidgets('the lit diyo, name and dots are there from the first frame',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(child: BootSplashApp()));
    expect(find.text('Khaja Attariya'), findsOneWidget);
    expect(find.byType(LoadingDots), findsOneWidget);
    final screen = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(screen.backgroundColor, DiyoPainter.day);
  });

  for (final size in const [Size(320, 568), Size(740, 360), Size(820, 1180)]) {
    testWidgets('the words stay above the flame at $size', (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = size;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const ProviderScope(child: BootSplashApp()));
      expect(tester.takeException(), isNull);
      expect(find.byType(AppLogoMark), findsOneWidget);
      expect(tester.getBottomLeft(find.text('Khaja Attariya')).dy,
          lessThan(DiyoPainter.flameTop(size)));
      expect(tester.getTopLeft(find.text(S.en.common.tagline)).dy,
          greaterThan(tester.getBottomLeft(find.byType(LoadingDots)).dy));
    });
  }

  testWidgets('the start screen follows the choice saved in the app',
      (tester) async {
    SharedPreferences.setMockInitialValues(
        {'app_theme_mode': 'dark', 'app_language': 'ne'});
    await tester.pumpWidget(ProviderScope(
        overrides: await savedChoices(), child: const BootSplashApp()));
    final screen = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(screen.backgroundColor, DiyoPainter.night);
    expect(find.text(S.ne.common.tagline), findsOneWidget);
  });

  test('the app itself begins with the saved choice, not with the device\'s',
      () async {
    SharedPreferences.setMockInitialValues(
        {'app_theme_mode': 'light', 'app_language': 'ne'});
    final container = ProviderContainer(overrides: await savedChoices());
    addTearDown(container.dispose);
    // Every value counts here: the first one is already drawn.
    expect(container.read(themeNotifierProvider), AppThemeMode.light);
    expect(container.read(languageNotifierProvider), AppLanguage.ne);
  });

  testWidgets('nothing to press, and very large text stays within the limit',
      (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(const ProviderScope(child: BootSplashApp()));
    expect(find.byType(LanguageToggle), findsNothing);
    final tagline = tester.element(find.text(S.en.common.tagline));
    expect(MediaQuery.textScalerOf(tagline).scale(16), 20);
  });

  testWidgets('boot splash ignores a deep link start address', (tester) async {
    tester.binding.platformDispatcher.defaultRouteNameTestValue = '/home';
    addTearDown(
        tester.binding.platformDispatcher.clearDefaultRouteNameTestValue);
    await tester.pumpWidget(const ProviderScope(child: BootSplashApp()));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byType(SplashScreen), findsOneWidget);
  });
}
