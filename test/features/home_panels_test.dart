import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:khaja_attariya/core/l10n/s.dart';
import 'package:khaja_attariya/core/network/connectivity_provider.dart';
import 'package:khaja_attariya/core/router/route_names.dart';
import 'package:khaja_attariya/core/theme/app_theme.dart';
import 'package:khaja_attariya/features/auth/application/auth_provider.dart';
import 'package:khaja_attariya/features/cart/application/cart_notifier.dart';
import 'package:khaja_attariya/features/cart/application/delivery_fee_provider.dart';
import 'package:khaja_attariya/features/home/application/home_panels.dart';
import 'package:khaja_attariya/features/home/application/offers_provider.dart';
import 'package:khaja_attariya/features/home/application/restaurant_provider.dart';
import 'package:khaja_attariya/features/home/domain/models/category_model.dart';
import 'package:khaja_attariya/features/home/domain/models/day_part.dart';
import 'package:khaja_attariya/features/home/domain/models/food_item_model.dart';
import 'package:khaja_attariya/features/home/domain/models/restaurant_model.dart';
import 'package:khaja_attariya/features/home/domain/repositories/restaurant_repository.dart';
import 'package:khaja_attariya/features/home/presentation/home_screen.dart';
import 'package:khaja_attariya/features/home/presentation/widgets/dish_panels.dart';
import 'package:khaja_attariya/features/home/presentation/widgets/home_offers.dart';
import 'package:khaja_attariya/features/home/presentation/widgets/popular_panel.dart';
import 'package:khaja_attariya/features/payments/domain/models/coupon_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

RestaurantModel _place(String id, String name, String food,
        {double rating = 4.5,
        int reviews = 20,
        bool open = true,
        String? offer}) =>
    RestaurantModel(
        id: id,
        name: name,
        imageUrl: '',
        cuisineType: food,
        rating: rating,
        reviewCount: reviews,
        deliveryTimeMin: 25,
        deliveryFee: 30,
        isOpen: open,
        offer: offer);

FoodItemModel _dish(String name, double price, [String place = 'r1']) =>
    FoodItemModel(
        id: '$place $name',
        name: name,
        imageUrl: '',
        price: price,
        restaurantName: 'Place $place',
        restaurantId: place,
        rating: 4.5,
        deliveryTimeMin: 25,
        isVeg: true);

final _places = [
  _place('r1', 'Bishal Momo House', 'Momo', rating: 4.8, offer: '20% off'),
  _place('r2', 'Bipisha Kitchen', 'Thali', rating: 4.6),
  _place('r3', 'Newa Lahana', 'Sekuwa', rating: 4.7, offer: 'Rs 50 off'),
];

class _Repository implements RestaurantRepository {
  _Repository({List<RestaurantModel>? places, List<FoodItemModel>? dishes})
      : places = places ?? _places,
        dishes = dishes ??
            [
              _dish('Milk Tea', 40),
              _dish('Veg Momo', 150),
              _dish('Chicken Momo', 180, 'r2'),
              _dish('Dal Bhat Set', 250, 'r2'),
              _dish('Pizza', 450, 'r3'),
            ];

  final List<RestaurantModel> places;
  final List<FoodItemModel> dishes;
  final asked = <int>[];
  bool fails = false;

  @override
  Future<List<RestaurantModel>> getRestaurants(
          {int page = 0, int pageSize = 20}) async =>
      places;

  @override
  Future<List<FoodItemModel>> getDishesUpTo(int price) async {
    asked.add(price);
    if (fails) throw Exception('offline');
    return [
      for (final d in dishes)
        if (d.price <= price) d
    ];
  }

  @override
  Future<List<FoodItemModel>> getDishesFor(DayPart part) async =>
      dishes.where((d) => part.suits(d.name)).toList();

  @override
  Future<List<FoodItemModel>> getFoodsByCategory(String id) async =>
      [_dish('Veg Momo', 150)];

  @override
  Future<List<CategoryModel>> getCategories() async => const [
        CategoryModel(id: 'c1', name: 'Momo', isActive: true, sortOrder: 0),
      ];

  @override
  Future<List<Map<String, dynamic>>> getActiveBanners() async => const [];

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('$i');
}

final _coupon = CouponModel(
    id: 'c1',
    code: 'DASHAIN20',
    discountType: 'percent',
    discountValue: 20,
    minOrderAmount: 300,
    usesCount: 0,
    isActive: true,
    createdAt: DateTime(2026));

void main() {
  final s = S.en.customer;
  const money = 'Rs\u00A0';

  Future<ProviderContainer> open(WidgetTester tester, _Repository repository,
      {List<CouponModel> coupons = const [],
      DateTime? now,
      bool lessMotion = false}) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    if (lessMotion) {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    }
    final container = ProviderContainer(overrides: [
      restaurantRepositoryProvider.overrideWithValue(repository),
      availableCouponsProvider.overrideWith((_) async => coupons),
      homeClockProvider
          .overrideWithValue(() => now ?? DateTime(2026, 12, 25, 16)),
      isOnlineProvider.overrideWithValue(true),
      estimatedDeliveryFeeProvider.overrideWithValue(30),
      authStateProvider.overrideWith((_) => Stream.value(null)),
    ]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        theme: AppTheme.light(nepali: false),
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        routerConfig: GoRouter(routes: [
          GoRoute(path: '/', builder: (_, __) => const HomeScreen()),
          GoRoute(
              path: '${RouteNames.restaurant}/:id',
              builder: (_, state) =>
                  Text('menu ${state.pathParameters['id']}')),
        ]),
      ),
    ));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
    return container;
  }

  ScrollPosition rowOf(WidgetTester tester, Type panel) => tester
      .state<ScrollableState>(find.descendant(
          of: find.byType(panel), matching: find.byType(Scrollable)))
      .position;

  test('the day has four parts', () {
    DayPart at(int hour, [int minute = 0]) =>
        DayPart.at(DateTime(2026, 12, 25, hour, minute));
    expect([at(3, 59), at(18), at(23)], everyElement(DayPart.dinner));
    expect([at(4), at(10, 29)], everyElement(DayPart.morning));
    expect([at(10, 30), at(14, 59)], everyElement(DayPart.lunch));
    expect([at(15), at(17, 59)], everyElement(DayPart.tea));
  });

  test('a dish suits a part of the day by its whole words', () {
    expect(DayPart.morning.suits('Masala Milk Tea'), isTrue);
    expect(DayPart.morning.suits('Chicken Steam Momo'), isFalse);
    expect(DayPart.morning.suits('मसला चिया'), isTrue);
    expect(DayPart.lunch.suits('Veg Thali'), isTrue);
    expect(DayPart.tea.suits('Chicken momo'), isTrue);
    expect(DayPart.dinner.suits('Roti set'), isTrue);
  });

  test('popular means open and rated by many people', () {
    final popular = popularRestaurants([
      _place('one', 'One review', 'Momo', rating: 5, reviews: 1),
      _place('many', 'Many reviews', 'Momo', rating: 4.8, reviews: 90),
      _place('new', 'No reviews', 'Momo', rating: 0, reviews: 0),
      _place('shut', 'Closed', 'Momo', rating: 5, reviews: 90, open: false),
    ]);
    expect(popular.map((r) => r.id), ['many', 'one']);
  });

  test('restaurants take turns in a row of dishes', () {
    final mixed = mixRestaurants([
      _dish('a', 1),
      _dish('b', 1),
      _dish('c', 1),
      _dish('d', 1, 'r2'),
      _dish('e', 1, 'r3'),
    ], count: 4);
    expect(mixed.map((d) => d.name), ['a', 'd', 'e', 'b']);
  });

  testWidgets('Home shows the panels in order, a food kind hides them',
      (tester) async {
    await open(tester, _Repository(), coupons: [_coupon]);
    final tops = [
      find.byType(HomeOffers),
      find.text(s.popularNearYou),
      find.text(s.dayTea),
      find.text(s.dishesUpTo('${money}150')),
      find.text(s.restaurantsTitle),
    ].map((f) => tester.getTopLeft(f).dy).toList();
    expect(tops, [...tops]..sort());
    expect(find.text('DASHAIN20'), findsOneWidget);

    await tester.tap(find.text('Momo').first);
    await tester.pumpAndSettle();
    expect(find.text(s.popularNearYou), findsNothing);
    expect(find.text(s.dayTea), findsNothing);
    expect(find.byType(ChoiceChip), findsNothing);
  });

  testWidgets('the heading follows the time of the day', (tester) async {
    await open(tester, _Repository(), now: DateTime(2026, 12, 25, 20));
    expect(find.text(s.dayDinner), findsOneWidget);
    expect(find.text(s.dayTea), findsNothing);
  });

  testWidgets('panels without enough to show stay away', (tester) async {
    await open(
        tester,
        _Repository(places: [
          _place('r1', 'New one', 'Momo', rating: 0, reviews: 0),
          _place('r2', 'New two', 'Thali', rating: 0, reviews: 0),
        ], dishes: [
          _dish('Milk Tea', 40)
        ]));
    expect(find.text(s.popularNearYou), findsNothing);
    expect(find.text(s.dayTea), findsNothing);
    expect(
        tester.getSize(find.byType(HomeOffers, skipOffstage: false)).height, 0);
    expect(find.textContaining('Milk Tea', findRichText: true), findsOneWidget);
  });

  group('the money filter', () {
    testWidgets('changes the dishes', (tester) async {
      final repository = _Repository();
      await open(tester, repository, now: DateTime(2026, 12, 25, 5));
      Finder dish(String name) => find.textContaining(name, findRichText: true);
      expect(repository.asked, [150]);
      expect(dish('Veg Momo'), findsOneWidget);
      expect(dish('Pizza'), findsNothing);

      await tester.tap(find.widgetWithText(ChoiceChip, '${money}500'));
      await tester.pumpAndSettle();
      expect(repository.asked, [150, 500]);
      expect(find.text(s.dishesUpTo('${money}500')), findsOneWidget);
      expect(dish('Pizza'), findsOneWidget);

      await tester.tap(find.widgetWithText(ChoiceChip, '${money}100'));
      await tester.pumpAndSettle();
      expect(dish('Veg Momo'), findsNothing);
      expect(dish('Milk Tea'), findsOneWidget);
    });

    testWidgets('says so when nothing costs that little', (tester) async {
      await open(tester, _Repository(dishes: [_dish('Pizza', 450)]));
      expect(find.text(s.noDishesUpTo('${money}150')), findsOneWidget);
      expect(find.byType(ChoiceChip), findsNWidgets(dishAmounts.length));
    });

    testWidgets('can try again after an error', (tester) async {
      final repository = _Repository()..fails = true;
      await open(tester, repository);
      expect(find.text(s.dishesNotLoaded), findsOneWidget);
      repository.fails = false;
      await tester.tap(find.text(S.en.common.retry));
      await tester.pumpAndSettle();
      expect(find.text(s.dishesNotLoaded), findsNothing);
      expect(find.textContaining('Veg Momo', findRichText: true), findsWidgets);
    });

    testWidgets('+ and − change how many are in the cart', (tester) async {
      final container =
          await open(tester, _Repository(), now: DateTime(2026, 12, 25, 5));
      double total() => container.read(cartNotifierProvider).totalAmount;
      Future<void> press(String tooltip) async {
        await tester.tap(find.byTooltip(tooltip));
        await tester.pumpAndSettle();
      }

      await press('${s.add} Milk Tea');
      expect(find.text('1'), findsOneWidget);
      await press(s.oneMore('Milk Tea'));
      expect(find.text('2'), findsOneWidget);
      expect(total(), 80);
      await press(s.oneLess('Milk Tea'));
      expect(total(), 40);
      await press(s.removeItem('Milk Tea'));
      expect(container.read(cartNotifierProvider).isEmpty, isTrue);
      expect(find.byTooltip('${s.add} Milk Tea'), findsOneWidget);
    });

    testWidgets('a plate has the same + and −', (tester) async {
      final container = await open(tester, _Repository());
      final plate = find.descendant(
          of: find.byType(DayPartPanel),
          matching: find.byTooltip('${s.add} Milk Tea'));
      await tester.tap(plate);
      await tester.pumpAndSettle();
      final less = find.descendant(
          of: find.byType(DayPartPanel),
          matching: find.byTooltip(s.removeItem('Milk Tea')));
      expect(container.read(cartNotifierProvider).totalAmount, 40);
      await tester.tap(less);
      await tester.pumpAndSettle();
      expect(container.read(cartNotifierProvider).isEmpty, isTrue);
      expect(plate, findsOneWidget);
    });
  });

  group('offers', () {
    testWidgets('move by themselves until they are touched', (tester) async {
      await open(tester, _Repository(), coupons: [_coupon]);
      final row = rowOf(tester, HomeOffers);
      expect(row.pixels, 0);
      await tester.pump(const Duration(seconds: 5));
      await tester.pump(const Duration(seconds: 1));
      final second = row.pixels;
      expect(second, greaterThan(200));

      final hold =
          await tester.startGesture(tester.getCenter(find.byType(HomeOffers)));
      await hold.cancel();
      await tester.pump(const Duration(seconds: 6));
      await tester.pump(const Duration(seconds: 1));
      expect(row.pixels, second);
    });

    testWidgets('stand still when the phone asks for less motion',
        (tester) async {
      await open(tester, _Repository(), coupons: [_coupon], lessMotion: true);
      await tester.pump(const Duration(seconds: 6));
      await tester.pump(const Duration(seconds: 1));
      expect(rowOf(tester, HomeOffers).pixels, 0);
    });

    testWidgets('copy a code or open the restaurant', (tester) async {
      final copied = <String>[];
      tester.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          copied.add((call.arguments as Map)['text'] as String);
        }
        return null;
      });
      await open(tester, _Repository(), coupons: [_coupon]);
      await tester.tap(find.text('DASHAIN20'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(copied, ['DASHAIN20']);

      await tester.drag(find.byType(HomeOffers), const Offset(-300, 0));
      await tester.pumpAndSettle();
      await tester.tap(find.text(s.offerOrderNow).first);
      await tester.pumpAndSettle();
      expect(find.text('menu r1'), findsOneWidget);
    });
  });

  testWidgets('a flick on the popular row stops at a card, which is largest',
      (tester) async {
    await open(tester, _Repository());
    final row = rowOf(tester, PopularPanel);
    await tester.fling(
        find.descendant(
            of: find.byType(PopularPanel), matching: find.byType(Scrollable)),
        const Offset(-60, 0),
        500);
    await tester.pumpAndSettle();
    expect(row.pixels, closeTo(250, 1));
  });
}
