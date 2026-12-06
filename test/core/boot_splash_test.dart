import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaja_attariya/features/auth/presentation/splash_screen.dart';
import 'package:khaja_attariya/main.dart';

void main() {
  testWidgets('boot splash builds without errors', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: BootSplashApp()));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byType(SplashScreen), findsOneWidget);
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
