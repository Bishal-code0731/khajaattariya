import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaja_attariya/core/l10n/s.dart';
import 'package:khaja_attariya/core/motion/svg_path.dart';
import 'package:khaja_attariya/core/network/connectivity_provider.dart';
import 'package:khaja_attariya/core/theme/app_theme.dart';
import 'package:khaja_attariya/features/cart/domain/models/cart_state.dart';
import 'package:khaja_attariya/features/cart/presentation/widgets/empty_cart_dialog.dart';
import 'package:khaja_attariya/shared/scenes/chiya_loader.dart';
import 'package:khaja_attariya/shared/scenes/shop_scene.dart';
import 'package:khaja_attariya/shared/scenes/thali_scene.dart';
import 'package:khaja_attariya/shared/widgets/error_state_view.dart';
import 'package:khaja_attariya/shared/widgets/offline_banner.dart';

final _online = StateProvider<bool>((_) => false);

Widget _app(Widget child, {bool stillPictures = false}) => ProviderScope(
      overrides: [isOnlineProvider.overrideWith((ref) => ref.watch(_online))],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        builder: (context, page) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(disableAnimations: stillPictures),
            child: page!),
        home: Scaffold(body: child),
      ),
    );

void main() {
  final c = S.en.common;

  test('path data keeps relative and joined curves in place', () {
    final box = svgPath('M10 10h20v10H10Z').getBounds();
    expect(box, const Rect.fromLTRB(10, 10, 30, 20));
    final wave = svgPath('M0 0q-7 9 0 18q7 -9 0 -18').getBounds();
    expect(wave.top, 0);
    expect(wave.bottom, 18);
  });

  testWidgets('fast loading never shows the chiya', (tester) async {
    await tester
        .pumpWidget(_app(const ChiyaLoader(skeleton: Text('skeleton'))));
    await tester.pump(const Duration(milliseconds: 900));
    expect(find.text('skeleton'), findsOneWidget);
    expect(find.text(c.chiyaTitle), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('slow loading pours chiya, then offers a retry', (tester) async {
    var retries = 0;
    await tester.pumpWidget(_app(ChiyaLoader(
        skeleton: const Text('skeleton'), onRetry: () => retries++)));
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text(c.chiyaTitle), findsOneWidget);
    expect(find.text(c.retry), findsNothing);
    await tester.pump(const Duration(seconds: 9));
    await tester.pump();
    expect(find.text(c.chiyaSlowTitle), findsOneWidget);
    await tester.tap(find.text(c.retry));
    await tester.pump();
    expect(retries, 1);
    expect(find.text(c.chiyaTitle), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('no internet reloads by itself when back online', (tester) async {
    var retries = 0;
    await tester.pumpWidget(_app(Column(children: [
      const OfflineBanner(),
      Expanded(
        child: AppErrorState(
            error: Exception('SocketException: Failed host lookup'),
            onRetry: () => retries++),
      ),
    ])));
    await tester.pump();
    expect(find.text(c.offlineTitle), findsOneWidget);
    expect(find.text(c.retry), findsOneWidget);
    final scope =
        ProviderScope.containerOf(tester.element(find.byType(AppErrorState)));
    scope.read(_online.notifier).state = true;
    await tester.pump();
    expect(retries, 1);
    expect(find.text(c.backOnline), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text(c.backOnline), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('other errors keep their own message', (tester) async {
    await tester.pumpWidget(_app(const AppErrorState(message: 'Menu is off')));
    expect(find.text(c.errorTitle), findsOneWidget);
    expect(find.text('Menu is off'), findsOneWidget);
  });

  for (final keep in [true, false]) {
    testWidgets('emptying the cart: ${keep ? 'keep' : 'empty'}',
        (tester) async {
      bool? answer;
      await tester.pumpWidget(_app(Builder(
        builder: (context) => TextButton(
          onPressed: () async => answer = await confirmEmptyCart(
              context,
              const CartState(groups: [
                CartRestaurantGroup(
                    restaurantId: 'r', restaurantName: 'Momo Ghar')
              ])),
          child: const Text('open'),
        ),
      )));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Momo Ghar'), findsOneWidget);
      final s = S.en.customer;
      await tester.tap(find.text(keep ? s.keepMyFood : s.emptyIt));
      await tester.pumpAndSettle();
      expect(answer, !keep);
    });
  }

  testWidgets('the shutter leaves by itself and a tap ends it', (tester) async {
    late BuildContext page;
    await tester.pumpWidget(_app(Builder(builder: (context) {
      page = context;
      return const Text('home');
    })));
    ShopShutter.of(page)!.play(opening: true, title: 'Welcome back, Sita');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
    expect(find.text('Welcome back, Sita'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pump();
    expect(find.byType(ShutterShow), findsNothing);

    ShopShutter.of(page)!.play(opening: false, title: 'See you soon');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tapAt(const Offset(200, 500));
    await tester.pump();
    expect(find.byType(ShutterShow), findsNothing);
  });

  testWidgets('less motion: no shutter, and scenes rest at once',
      (tester) async {
    late BuildContext page;
    await tester.pumpWidget(_app(Builder(builder: (context) {
      page = context;
      return const Center(child: ThaliScene(level: 3));
    }), stillPictures: true));
    expect(ShopShutter.of(page), isNull);
    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);
  });
}
