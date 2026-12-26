import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:khaja_attariya/core/l10n/s.dart';
import 'package:khaja_attariya/core/network/connectivity_provider.dart';
import 'package:khaja_attariya/core/router/route_names.dart';
import 'package:khaja_attariya/core/theme/app_theme.dart';
import 'package:khaja_attariya/shared/providers/theme_provider.dart';
import 'package:khaja_attariya/features/address/application/address_provider.dart';
import 'package:khaja_attariya/features/address/domain/models/address_model.dart';
import 'package:khaja_attariya/features/address/domain/repositories/address_repository.dart';
import 'package:khaja_attariya/features/auth/application/auth_provider.dart';
import 'package:khaja_attariya/features/auth/domain/models/user_model.dart';
import 'package:khaja_attariya/features/cart/application/cart_notifier.dart';
import 'package:khaja_attariya/features/cart/application/cart_storage.dart';
import 'package:khaja_attariya/features/cart/domain/models/cart_state.dart';
import 'package:khaja_attariya/features/cart/presentation/cart_screen.dart';
import 'package:khaja_attariya/features/cart/presentation/widgets/item_options_sheet.dart';
import 'package:khaja_attariya/features/favorites/application/favorites_provider.dart';
import 'package:khaja_attariya/features/favorites/domain/models/favorite_model.dart';
import 'package:khaja_attariya/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:khaja_attariya/features/home/application/restaurant_provider.dart';
import 'package:khaja_attariya/features/home/domain/models/category_model.dart';
import 'package:khaja_attariya/features/home/domain/models/day_part.dart';
import 'package:khaja_attariya/features/home/domain/models/food_item_model.dart';
import 'package:khaja_attariya/features/home/domain/models/menu_option.dart';
import 'package:khaja_attariya/features/home/domain/models/restaurant_model.dart';
import 'package:khaja_attariya/features/home/domain/repositories/restaurant_repository.dart';
import 'package:khaja_attariya/features/home/presentation/home_screen.dart';
import 'package:khaja_attariya/features/orders/application/order_provider.dart';
import 'package:khaja_attariya/features/orders/domain/models/order_item_model.dart';
import 'package:khaja_attariya/features/orders/domain/models/order_model.dart';
import 'package:khaja_attariya/features/orders/domain/repositories/order_repository.dart';
import 'package:khaja_attariya/features/orders/presentation/orders_screen.dart';
import 'package:khaja_attariya/features/payments/application/payment_provider.dart';
import 'package:khaja_attariya/features/profile/presentation/profile_screen.dart';
import 'package:khaja_attariya/features/restaurant/presentation/restaurant_detail_screen.dart';
import 'package:khaja_attariya/features/search/presentation/search_screen.dart';
import 'package:khaja_attariya/core/l10n/app_language.dart';
import 'package:shared_preferences/shared_preferences.dart';

FoodItemModel _food(String id, String name, double price,
        {bool open = true, List<MenuOptionGroup> groups = const []}) =>
    FoodItemModel(
      id: id,
      name: name,
      imageUrl: '',
      price: price,
      restaurantName: 'Momo Ghar',
      restaurantId: 'r1',
      rating: 4.5,
      deliveryTimeMin: 25,
      isVeg: false,
      restaurantOpen: open,
      optionGroups: groups,
    );

class _Restaurants implements RestaurantRepository {
  _Restaurants({this.open = true, this.dishesLoad = true});
  final bool open;
  final bool dishesLoad;

  RestaurantModel get _one => RestaurantModel(
        id: 'r1',
        name: 'Momo Ghar',
        imageUrl: '',
        cuisineType: 'Momo, Nepali',
        rating: 4.8,
        reviewCount: 53,
        deliveryTimeMin: 25,
        deliveryFee: 30,
        isOpen: open,
        offer: '20% off',
      );

  @override
  Future<List<RestaurantModel>> getRestaurants(
          {int page = 0, int pageSize = 20}) async =>
      [_one];

  @override
  Future<RestaurantModel?> getRestaurantById(String id) async => _one;

  @override
  Future<List<FoodItemModel>> getPopularItems() async => getMenuItems('r1');

  @override
  Future<List<FoodItemModel>> getDishesUpTo(int price) async =>
      getMenuItems('r1');

  @override
  Future<List<FoodItemModel>> getDishesFor(DayPart part) async =>
      getMenuItems('r1');

  @override
  Future<List<FoodItemModel>> getMenuItems(String id) async => [
        _food('m1', 'Chicken Momo', 160, open: open),
        _food('m2', 'Veg Thali', 220, open: open),
      ];

  @override
  Future<List<FoodItemModel>> getFoodsByCategory(String id) async =>
      dishesLoad ? [_food('m1', 'Chicken Momo', 160)] : throw Exception('x');

  @override
  Future<List<CategoryModel>> getCategories() async => const [
        CategoryModel(id: 'c1', name: 'Momo', isActive: true, sortOrder: 0),
      ];

  @override
  Future<List<Map<String, dynamic>>> getActiveBanners() async => const [];

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('$i');
}

OrderModel _order(String id, OrderStatus status) => OrderModel(
      id: id,
      customerId: 'u1',
      restaurantId: 'r1',
      restaurantName: 'Momo Ghar',
      status: status,
      subtotal: 320,
      totalAmount: 350,
      deliveryFee: 30,
      paymentMethod: OrderPaymentMethod.cash,
      paymentStatus: OrderPaymentStatus.pending,
      createdAt: DateTime(2026, 12, 20),
      items: [
        OrderItemModel(
            id: 'i-$id',
            orderId: id,
            menuItemId: 'm1',
            name: 'Chicken Momo',
            price: 160,
            quantity: 2,
            subtotal: 320),
      ],
    );

class _Orders implements OrderRepository {
  _Orders(this.orders);
  final List<OrderModel> orders;

  @override
  Stream<List<OrderModel>> watchCustomerOrders(String id, {int? limit}) =>
      Stream.value(orders);

  @override
  Future<bool> hasRating(String id) async => false;

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('$i');
}

class _Addresses implements AddressRepository {
  _Addresses(this.saved);
  final List<AddressModel> saved;

  @override
  Stream<List<AddressModel>> watchAddresses(String id) => Stream.value(saved);

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('$i');
}

class _Favourites implements FavoritesRepository {
  @override
  Stream<List<FavoriteModel>> watchFavorites(String userId) =>
      Stream.value(const []);

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('$i');
}

class _NoStorage implements CartStorage {
  @override
  Future<CartState?> load() async => null;

  @override
  Future<void> save(CartState cart) async {}

  @override
  Future<void> clear() async {}
}

final _home = AddressModel(
    id: 'a1',
    userId: 'u1',
    label: 'Home',
    fullAddress: 'Ward 2, near Shivapuri Mandir',
    isDefault: true,
    createdAt: DateTime(2026));

Future<ProviderContainer> _open(
  WidgetTester tester,
  Widget page, {
  Size size = const Size(390, 844),
  bool nepali = false,
  double textScale = 1,
  bool open = true,
  bool dishesLoad = true,
  List<OrderModel> orders = const [],
  List<AddressModel>? addresses,
  List<FoodItemModel> cart = const [],
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  final overrides = [
    languageNotifierProvider.overrideWith(
        () => LanguageNotifier(nepali ? AppLanguage.ne : AppLanguage.en)),
    restaurantRepositoryProvider
        .overrideWith((_) => _Restaurants(open: open, dishesLoad: dishesLoad)),
    orderRepositoryProvider.overrideWithValue(_Orders(orders)),
    addressRepositoryProvider
        .overrideWithValue(_Addresses(addresses ?? [_home])),
    favoritesRepositoryProvider.overrideWithValue(_Favourites()),
    cartStorageProvider.overrideWithValue(_NoStorage()),
    isOnlineProvider.overrideWithValue(true),
    platformSettingsProvider
        .overrideWith((_) async => const {'default_delivery_fee': '30'}),
    authStateProvider.overrideWith((_) => Stream.value(UserModel(
        id: 'u1',
        fullName: 'Sita Chaudhary',
        email: 'sita@example.com',
        phone: '9841234567',
        role: 'customer',
        isActive: true,
        createdAt: DateTime(2026)))),
  ];
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, __) => page),
    GoRoute(path: RouteNames.cart, builder: (_, __) => const Text('cart')),
    GoRoute(
        path: '${RouteNames.restaurant}/:id',
        builder: (_, state) => Text('menu ${state.pathParameters['id']}')),
  ]);
  await tester.pumpWidget(ProviderScope(
    overrides: overrides,
    child: MaterialApp.router(
      theme: AppTheme.light(nepali: nepali),
      locale: Locale(nepali ? 'ne' : 'en'),
      supportedLocales: const [Locale('en'), Locale('ne')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      routerConfig: router,
    ),
  ));
  final container =
      ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
  for (final food in cart) {
    container.read(cartNotifierProvider.notifier).addItem(food);
  }
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
  return container;
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
    // The default test font is far wider than real text.
    final mukta = FontLoader('Mukta');
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      mukta.addFont(rootBundle.load('assets/fonts/Mukta-$weight.ttf'));
    }
    await mukta.load();
  });
  final s = S.en;

  group('every page fits', () {
    final pages = <String, Widget>{
      'home': const HomeScreen(),
      'restaurant': const RestaurantDetailScreen(restaurantId: 'r1'),
      'cart': const CartScreen(),
      'orders': const OrdersScreen(),
      'search': const SearchScreen(),
      'account': const ProfileScreen(),
    };
    for (final MapEntry(key: name, value: page) in pages.entries) {
      for (final (label, size, nepali, scale) in [
        ('small phone, Nepali, larger text', const Size(320, 640), true, 1.3),
        ('phone, double text', const Size(390, 844), false, 2.0),
        ('laptop', const Size(1366, 768), false, 1.0),
      ]) {
        testWidgets('$name on a $label', (tester) async {
          await _open(tester, page,
              size: size,
              nepali: nepali,
              textScale: scale,
              orders: [
                _order('o1', OrderStatus.preparing),
                _order('o2', OrderStatus.delivered),
              ],
              cart: [
                _food('m1', 'Chicken Momo', 160)
              ]);
          expect(tester.takeException(), isNull);
        });
      }
    }
  });

  group('Home', () {
    testWidgets('shows the order that is on its way', (tester) async {
      await _open(tester, const HomeScreen(), orders: [
        _order('o1', OrderStatus.preparing),
        _order('o2', OrderStatus.delivered),
      ]);
      expect(find.text(s.orders.beingCooked), findsOneWidget);
      expect(find.text(s.orders.orderAgain), findsNothing);
    });

    testWidgets('otherwise offers the last meal again', (tester) async {
      final container = await _open(tester, const HomeScreen(),
          orders: [_order('o2', OrderStatus.delivered)]);
      expect(find.text(s.orders.orderAgain), findsOneWidget);
      await tester.tap(find.text(s.customer.add));
      await tester.pump(const Duration(milliseconds: 500));
      expect(container.read(cartNotifierProvider).totalAmount, 320);
    });

    testWidgets('a closed restaurant adds nothing and says so', (tester) async {
      final container = await _open(tester, const HomeScreen(),
          open: false, orders: [_order('o2', OrderStatus.delivered)]);
      await tester.tap(find.text(s.customer.add));
      await tester.pump(const Duration(milliseconds: 500));
      expect(container.read(cartNotifierProvider).isEmpty, isTrue);
      expect(find.text(s.customer.restaurantClosedCantAdd), findsOneWidget);
    });
  });

  for (final loads in [true, false]) {
    testWidgets('Home: a picked category, dishes ${loads ? '' : 'not '}loaded',
        (tester) async {
      await _open(tester, const HomeScreen(), dishesLoad: loads);
      await tester.tap(find.text('Momo'));
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }
      expect(find.text(s.customer.categoryDishesTitle('Momo')), findsOneWidget);
      expect(find.textContaining('Chicken Momo'),
          loads ? findsOneWidget : findsNothing);
      expect(
          find.text(s.customer.restaurantsServing('Momo'), skipOffstage: false),
          loads ? findsOneWidget : findsNothing);
    });
  }

  testWidgets('Orders: a cancelled order cannot be rated or repeated',
      (tester) async {
    await _open(tester, const OrdersScreen(), orders: [
      _order('o1', OrderStatus.preparing),
      _order('o2', OrderStatus.delivered),
      _order('o3', OrderStatus.cancelled),
    ]);
    expect(find.text(s.orders.beingCooked), findsOneWidget);
    expect(find.text(s.orders.before), findsOneWidget);
    expect(find.text(s.orders.again), findsOneWidget);
    expect(find.text(s.orders.rate), findsOneWidget);
  });

  group('Cart', () {
    final momo = _food('m1', 'Chicken Momo', 160);

    testWidgets('shows food, delivery and total', (tester) async {
      await _open(tester, const CartScreen(), cart: [momo, momo]);
      expect(find.text('Rs\u00A0320'), findsNWidgets(2));
      expect(find.text('Rs\u00A030'), findsOneWidget);
      expect(find.text('Rs\u00A0350'), findsOneWidget);
      expect(find.text(s.customer.placeOrder('Rs\u00A0350')), findsOneWidget);
    });

    testWidgets('note and coupon open when tapped', (tester) async {
      await _open(tester, const CartScreen(), cart: [momo]);
      expect(find.byType(TextField), findsNothing);
      await tester.tap(find.text(s.customer.addNote));
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsOneWidget);
      await tester.tap(find.text(s.customer.useCoupon));
      await tester.pumpAndSettle();
      expect(find.text(s.common.apply), findsOneWidget);
    });

    testWidgets('a missing address is brought into view', (tester) async {
      await _open(tester, const CartScreen(),
          size: const Size(390, 600),
          addresses: const [],
          cart: [for (var i = 0; i < 9; i++) _food('m$i', 'Dish $i', 100)]);
      final field = find.byType(TextField, skipOffstage: false);
      expect(tester.getTopLeft(field).dy, greaterThan(600));
      await tester.tap(find.text(s.customer.placeOrder('Rs\u00A0930')));
      await tester.pumpAndSettle();
      expect(field.hitTestable(), findsOneWidget);
    });
  });

  testWidgets('Account: language and appearance switch at once',
      (tester) async {
    final container = await _open(tester, const ProfileScreen());
    await tester.tap(find.text(s.common.themeDark));
    await tester.pumpAndSettle();
    expect(container.read(themeNotifierProvider), AppThemeMode.dark);
    await tester.tap(find.text('नेपाली'));
    await tester.pumpAndSettle();
    expect(container.read(languageNotifierProvider), AppLanguage.ne);
  });

  testWidgets('Dish sheet: extras and quantity change the price',
      (tester) async {
    final food = _food('m1', 'Chicken Momo', 160, groups: const [
      MenuOptionGroup(id: 'g1', name: 'Achar', minSelect: 1, options: [
        MenuOption(id: 'o1', name: 'Spicy'),
        MenuOption(id: 'o2', name: 'Mild'),
      ]),
      MenuOptionGroup(id: 'g2', name: 'Extras', maxSelect: 1, options: [
        MenuOption(id: 'o3', name: 'Cheese', priceDelta: 40),
      ]),
    ]);
    final container = await _open(
      tester,
      Consumer(
        builder: (context, ref, _) => Scaffold(
          body: TextButton(
              onPressed: () => addFoodToCart(context, ref, food),
              child: const Text('open')),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Cheese'));
    await tester.tap(find.text('Cheese'));
    await tester.tap(find.byTooltip(s.customer.oneMore('Chicken Momo')));
    await tester.pumpAndSettle();
    expect(find.text('Rs\u00A0400'), findsOneWidget);
    await tester.tap(find.text(s.ops.addToCart));
    await tester.pumpAndSettle();
    final item =
        container.read(cartNotifierProvider).groups.single.items.single;
    expect((item.quantity, item.totalPrice, item.optionsLabel),
        (2, 400.0, 'Spicy, Cheese'));
  });
}
