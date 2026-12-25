import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaja_attariya/core/theme/app_theme.dart';
import 'package:khaja_attariya/features/home/application/offers_provider.dart';
import 'package:khaja_attariya/features/home/application/restaurant_provider.dart';
import 'package:khaja_attariya/features/home/presentation/widgets/offer_popup.dart';
import 'package:khaja_attariya/features/payments/domain/models/coupon_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

CouponModel _coupon(String id) => CouponModel(
      id: id,
      code: 'KHAJA$id',
      discountType: 'fixed',
      discountValue: 50,
      minOrderAmount: 0,
      usesCount: 0,
      isActive: true,
      createdAt: DateTime(2026),
    );

void main() {
  final opened = <String>[];

  Future<void> start(WidgetTester tester,
      {List<CouponModel> coupons = const [],
      List<Map<String, dynamic>> banners = const [],
      Size size = const Size(390, 844),
      double text = 1,
      ThemeData? theme}) async {
    opened.clear();
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      key: UniqueKey(),
      overrides: [
        availableCouponsProvider.overrideWith((ref) async => coupons),
        bannersProvider.overrideWith((ref) async => banners),
      ],
      child: MaterialApp(
        theme: theme ?? AppTheme.lightTheme,
        builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(text)),
            child: child!),
        home: Consumer(
          builder: (context, ref, _) => Scaffold(
            body: TextButton(
              onPressed: () => showNewOffer(context, ref, onOpen: opened.add),
              child: const Text('go'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
  }

  Future<List<dynamic>> seen() async {
    final sp = await SharedPreferences.getInstance();
    final key = sp.getKeys().firstWhere(
        (k) => k.contains('offer_popup_seen') && sp.get(k) is String);
    return (jsonDecode(sp.getString(key)!) as Map)['ids'] as List;
  }

  Future<void> nextDay() async {
    final sp = await SharedPreferences.getInstance();
    final key = sp.getKeys().firstWhere(
        (k) => k.contains('offer_popup_seen') && sp.get(k) is String);
    final map = jsonDecode(sp.getString(key)!) as Map;
    await sp.setString(key, jsonEncode({...map, 'day': '2000-01-01'}));
  }

  setUpAll(() => SharedPreferences.setMockInitialValues({}));
  // LocalStore keeps one instance, so empty it instead of replacing it.
  setUp(() async => (await SharedPreferences.getInstance()).clear());

  testWidgets('one offer a day, newest unseen, never the same twice',
      (tester) async {
    final coupons = [_coupon('1'), _coupon('2')];
    await start(tester, coupons: coupons);
    expect(find.text('KHAJA1'), findsOneWidget);
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();

    await start(tester, coupons: coupons);
    expect(find.byType(OfferPopup), findsNothing, reason: 'same day');

    await nextDay();
    await start(tester, coupons: coupons);
    expect(find.text('KHAJA2'), findsOneWidget);
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(await seen(), ['coupon:2', 'coupon:1']);

    await nextDay();
    await start(tester, coupons: coupons);
    expect(find.byType(OfferPopup), findsNothing, reason: 'all seen');
  });

  testWidgets(
      'a banner opens its restaurant; one without a restaurant is skipped',
      (tester) async {
    await start(tester, banners: [
      {'id': 'a', 'title': 'Notice'},
      {'id': 'b', 'title': 'Momo day', 'restaurant_id': 'r9'},
    ]);
    expect(find.text('Momo day'), findsOneWidget);
    await tester.tap(find.text('Order now'));
    await tester.pumpAndSettle();
    expect(opened, ['r9']);
  });

  for (final (name, size) in [
    ('small phone', const Size(320, 560)),
    ('phone on its side', const Size(740, 340)),
    ('tablet', const Size(820, 1180)),
    ('laptop', const Size(1366, 768)),
  ]) {
    testWidgets('fits a $name with large text', (tester) async {
      await start(tester,
          coupons: [_coupon('1')],
          size: size,
          text: 1.6,
          theme: AppTheme.darkTheme);
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.text('Not now'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();
      expect(find.byType(OfferPopup), findsNothing);
    });
  }
}
