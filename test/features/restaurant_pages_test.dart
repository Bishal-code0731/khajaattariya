import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:khaja_attariya/core/l10n/app_language.dart';
import 'package:khaja_attariya/core/l10n/strings/restaurant_strings.dart';
import 'package:khaja_attariya/core/network/connectivity_provider.dart';
import 'package:khaja_attariya/core/router/route_names.dart';
import 'package:khaja_attariya/core/theme/app_theme.dart';
import 'package:khaja_attariya/features/auth/application/auth_provider.dart';
import 'package:khaja_attariya/features/auth/domain/models/user_model.dart';
import 'package:khaja_attariya/features/orders/application/order_operations_providers.dart';
import 'package:khaja_attariya/features/orders/application/order_provider.dart';
import 'package:khaja_attariya/features/orders/domain/entities/order_contacts.dart';
import 'package:khaja_attariya/features/orders/domain/models/order_item_model.dart';
import 'package:khaja_attariya/features/orders/domain/models/order_model.dart';
import 'package:khaja_attariya/features/orders/domain/repositories/order_operations_repository.dart';
import 'package:khaja_attariya/features/orders/domain/repositories/order_repository.dart';
import 'package:khaja_attariya/features/payments/application/payment_provider.dart';
import 'package:khaja_attariya/features/payouts/application/payouts_providers.dart';
import 'package:khaja_attariya/features/payouts/domain/payout_models.dart';
import 'package:khaja_attariya/features/restaurant_dashboard/application/analytics_provider.dart';
import 'package:khaja_attariya/features/restaurant_dashboard/application/menu_management_provider.dart';
import 'package:khaja_attariya/features/restaurant_dashboard/application/owner_restaurant_provider.dart';
import 'package:khaja_attariya/features/restaurant_dashboard/domain/models/owner_menu_item.dart';
import 'package:khaja_attariya/features/restaurant_dashboard/domain/models/owner_restaurant.dart';
import 'package:khaja_attariya/features/restaurant_dashboard/domain/repositories/menu_item_repository.dart';
import 'package:khaja_attariya/features/restaurant_dashboard/domain/repositories/owner_restaurant_repository.dart';
import 'package:khaja_attariya/features/restaurant_dashboard/domain/repositories/restaurant_analytics_repository.dart';
import 'package:khaja_attariya/features/restaurant_dashboard/presentation/orders_page.dart';
import 'package:khaja_attariya/features/restaurant_dashboard/presentation/restaurant_dashboard_screen.dart';
import 'package:khaja_attariya/features/restaurant_dashboard/presentation/widgets/kitchen_order.dart';
import 'package:khaja_attariya/features/restaurant_dashboard/presentation/widgets/order_ticket.dart';
import 'package:khaja_attariya/features/restaurant_dashboard/presentation/widgets/sales_export.dart';
import 'package:khaja_attariya/features/restaurant_hours/application/restaurant_hours_provider.dart';
import 'package:khaja_attariya/features/restaurant_hours/domain/models/restaurant_hours_model.dart';
import 'package:khaja_attariya/features/restaurant_hours/domain/repositories/restaurant_hours_repository.dart';
import 'package:khaja_attariya/shared/widgets/app_button.dart';
import 'package:shared_preferences/shared_preferences.dart';

OrderModel _order(
  String id,
  OrderStatus status, {
  int minutesAgo = 4,
  String dish = 'Chicken Momo',
  int quantity = 2,
  String? note,
  String? rider,
  bool paymentReady = true,
  OrderPaymentMethod method = OrderPaymentMethod.cash,
}) {
  final at = DateTime.now().subtract(Duration(minutes: minutesAgo));
  return OrderModel(
    id: '$id-00000000',
    customerId: 'c1',
    restaurantId: 'r1',
    restaurantName: 'Momo Ghar',
    status: status,
    totalAmount: 350,
    deliveryFee: 30,
    paymentReady: paymentReady,
    paymentMethod: method,
    paymentStatus: method == OrderPaymentMethod.cash || !paymentReady
        ? OrderPaymentStatus.pending
        : OrderPaymentStatus.paid,
    riderId: rider,
    notes: note,
    createdAt: at,
    updatedAt: at,
    items: [
      OrderItemModel(
          id: id,
          orderId: id,
          menuItemId: 'm1',
          name: dish,
          price: 160,
          quantity: quantity,
          subtotal: 320),
    ],
  );
}

class _Orders implements OrderRepository {
  _Orders(this.orders);
  final List<OrderModel> orders;
  final moves = <(String, OrderStatus)>[];

  /// Later versions of the list, as live updates bring them.
  final updates = StreamController<List<OrderModel>>.broadcast();

  @override
  Stream<List<OrderModel>> watchRestaurantOrders(String id) async* {
    yield orders;
    yield* updates.stream;
  }

  final delivered = <String, DateTime>{};

  @override
  Future<Map<String, DateTime>> deliveryTimes(List<String> ids) async => {
        for (final MapEntry(:key, :value) in delivered.entries)
          if (ids.contains(key)) key: value
      };

  @override
  Future<void> updateStatus(String id, OrderStatus status) async =>
      moves.add((id, status));

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('$i');
}

class _Operations implements OrderOperationsRepository {
  final cancelled = <(String, String)>[];

  @override
  Future<OrderContacts> fetchContacts(String id) async =>
      const OrderContacts(rider: OrderContact(name: 'Ramesh Chaudhary'));

  @override
  Future<void> cancelWithReason(String id, String reason) async =>
      cancelled.add((id, reason));

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('$i');
}

class _Owner implements OwnerRestaurantRepository {
  _Owner({this.isOpen = true, this.approved = true});
  bool isOpen;
  bool approved;
  int busy = 0;
  String? offer = '20% off';
  final calls = <String>[];

  @override
  Future<OwnerRestaurant?> fetchForOwner(String id) async => OwnerRestaurant(
        id: 'r1',
        name: 'Momo Ghar',
        cuisineType: 'Momo, Nepali',
        deliveryTimeMin: 25,
        isOpen: isOpen,
        isApproved: approved,
        isActive: true,
        address: 'Ward 1, Attariya',
        phone: '9841234567',
        offer: offer,
        busyExtraMinutes: busy,
        busyUntil:
            busy == 0 ? null : DateTime.now().add(const Duration(hours: 1)),
      );

  @override
  Future<void> setOpen(String id, bool open) async {
    calls.add('open $open');
    isOpen = open;
  }

  @override
  Future<void> setBusy(String id, int minutes) async {
    calls.add('busy $minutes');
    busy = minutes;
  }

  @override
  Future<void> setOffer(String id, String? value) async {
    calls.add('offer $value');
    offer = value;
  }

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('$i');
}

class _Menu implements MenuItemRepository {
  bool inUse = false;
  final available = <String, bool>{'m1': true, 'm2': false};
  final deleted = <String>[];

  @override
  Future<List<OwnerMenuItem>> fetchOwnerItems(String id) async => [
        for (final (id, name) in [('m1', 'Chicken Momo'), ('m2', 'Veg Thali')])
          if (!deleted.contains(id))
            OwnerMenuItem(
                id: id,
                name: name,
                price: 160,
                isVeg: id == 'm2',
                isAvailable: available[id]!,
                categoryId: id == 'm1' ? 'c1' : null),
      ];

  @override
  Future<List<MenuCategory>> fetchCategories() async =>
      const [MenuCategory(id: 'c1', name: 'Momo')];

  @override
  Future<void> setAvailable(String id, bool value) async =>
      available[id] = value;

  @override
  Future<void> delete(String id) async {
    if (inUse) throw const MenuItemInUseException();
    deleted.add(id);
  }

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('$i');
}

class _Sales implements RestaurantAnalyticsRepository {
  int reads = 0;

  @override
  Future<List<DailySales>> fetchDailySales(String id, DateTime since) async {
    reads++;
    final n = DateTime.now();
    return [
      for (var i = 0; i < 20; i++)
        DailySales(
            date: DateTime(n.year, n.month, n.day - i),
            totalOrders: 2,
            totalRevenue: 1000),
    ];
  }

  @override
  Future<RestaurantAnalyticsSummary> fetchSummary(String id) async =>
      const RestaurantAnalyticsSummary(
        totalOrders: 40,
        completedOrders: 38,
        cancelledOrders: 2,
        cancellationRate: .05,
        uniqueCustomers: 64,
        repeatCustomers: 27,
        topFoods: [
          TopFoodItem(name: 'Chicken Momo', quantitySold: 92, revenue: 14720),
        ],
        ordersByHour: {12: 5, 19: 26},
      );
}

class _Hours implements RestaurantHoursRepository {
  @override
  Future<List<RestaurantHoursModel>> fetchHours(String id) async => [
        for (var d = 1; d <= 7; d++)
          RestaurantHoursModel(
              id: '$d',
              restaurantId: id,
              weekday: d,
              isOpen: true,
              openTime: '10:00:00',
              closeTime: '21:30:00'),
      ];

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('$i');
}

void main() {
  late _Orders orders;
  late _Operations operations;
  late _Owner owner;
  late _Menu menu;
  late _Sales sales;
  final visited = <String>[];

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await initializeDateFormatting();
    final mukta = FontLoader('Mukta');
    for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      mukta.addFont(rootBundle.load('assets/fonts/Mukta-$w.ttf'));
    }
    await mukta.load();
  });

  setUp(() {
    orders = _Orders([
      _order('new1', OrderStatus.pending, note: 'Less spicy please'),
      _order('unpaid', OrderStatus.pending,
          minutesAgo: 9,
          dish: 'Jhol Momo',
          paymentReady: false,
          method: OrderPaymentMethod.khalti),
      _order('cook', OrderStatus.preparing,
          minutesAgo: 12, dish: 'Veg Thali', quantity: 1),
      _order('acc', OrderStatus.confirmed,
          minutesAgo: 6, dish: 'Milk Tea', quantity: 3),
      _order('wait', OrderStatus.assigned, dish: 'Veg Momo', rider: 'b1'),
      _order('done', OrderStatus.delivered,
          minutesAgo: 0, dish: 'Buff Momo', rider: 'b1'),
      _order('gone', OrderStatus.cancelled, minutesAgo: 0, dish: 'Lassi'),
    ]);
    operations = _Operations();
    owner = _Owner();
    menu = _Menu();
    sales = _Sales();
    visited.clear();
  });

  Future<void> show(
    WidgetTester tester, {
    Size size = const Size(390, 1600),
    bool ne = false,
    bool dark = false,
    double text = 1,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final router = GoRouter(routes: [
      GoRoute(path: '/', builder: (_, __) => const RestaurantDashboardScreen()),
      for (final path in [
        '${RouteNames.orderDetail}/:id',
        '${RouteNames.restaurantHours}/:id',
        RouteNames.profile,
        RouteNames.support,
      ])
        GoRoute(
            path: path,
            builder: (_, state) {
              visited.add(state.uri.path);
              return const Scaffold(body: Text('elsewhere'));
            }),
    ]);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        languageNotifierProvider.overrideWith(
            () => LanguageNotifier(ne ? AppLanguage.ne : AppLanguage.en)),
        authStateProvider.overrideWith((ref) => Stream.value(UserModel(
            id: 'o1',
            fullName: 'Bikash Rana',
            email: 'b@example.com',
            role: 'restaurant',
            isActive: true,
            createdAt: DateTime(2026)))),
        orderRepositoryProvider.overrideWithValue(orders),
        orderOperationsRepositoryProvider.overrideWithValue(operations),
        ownerRestaurantRepositoryProvider.overrideWithValue(owner),
        menuItemRepositoryProvider.overrideWithValue(menu),
        restaurantAnalyticsRepositoryProvider.overrideWithValue(sales),
        restaurantHoursRepositoryProvider.overrideWithValue(_Hours()),
        restaurantPayoutSummaryProvider('r1').overrideWith((ref) async =>
            const PayoutSummary(
                ordersCount: 63,
                grossSales: 24390,
                commission: 2439,
                netAmount: 21951)),
        restaurantPayoutsProvider('r1').overrideWith((ref) async => const []),
        platformSettingsProvider.overrideWith((ref) async => const {
              'commission_percent': '10',
              'order_accept_timeout_minutes': '15'
            }),
        isOnlineProvider.overrideWithValue(true),
      ],
      child: MaterialApp.router(
        theme: AppTheme.light(nepali: ne),
        darkTheme: AppTheme.dark(nepali: ne),
        themeMode: dark ? ThemeMode.dark : ThemeMode.light,
        locale: Locale(ne ? 'ne' : 'en'),
        supportedLocales: const [Locale('en'), Locale('ne')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(text)),
            child: child!),
        routerConfig: router,
      ),
    ));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Lets the message at the top go away, since it covers the title row.
  Future<void> messageGone(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
  }

  Future<void> leave(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  }

  testWidgets('sales are read again after a delivery', (tester) async {
    await show(tester);
    await tap(tester, find.text('Sales'));
    final before = sales.reads;
    orders.updates.add(orders.orders);
    await tester.pumpAndSettle();
    expect(sales.reads, before);
    orders.updates
        .add([...orders.orders, _order('later', OrderStatus.delivered)]);
    await tester.pumpAndSettle();
    expect(sales.reads, before + 1);
    await leave(tester);
  });

  group('orders', () {
    testWidgets('a new order is accepted from its ticket', (tester) async {
      await show(tester);
      expect(find.byType(OrderTicket), findsOneWidget);
      expect(find.text('“Less spicy please”'), findsOneWidget);
      expect(find.text('Accept within 11 min'), findsOneWidget);
      await tap(tester, find.text('Accept'));
      expect(orders.moves, [('new1-00000000', OrderStatus.confirmed)]);
      await leave(tester);
    });

    testWidgets('an order still being paid cannot be accepted', (tester) async {
      await show(tester);
      expect(find.text('Accept'), findsOneWidget);
      expect(find.textContaining('Waiting for payment'), findsOneWidget);
      final badge = tester.widget<Badge>(find.byType(Badge).first);
      expect((badge.label! as Text).data, '1');
      await tap(tester, find.text('2 Jhol Momo'));
      expect(find.textContaining("hasn't finished paying"), findsOneWidget);
      expect(find.text('Accept'), findsOneWidget);
      await leave(tester);
    });

    testWidgets('refusing an order asks for a reason', (tester) async {
      await show(tester);
      await tap(tester, find.text("Can't take it"));
      expect(operations.cancelled, isEmpty);
      await tap(tester, find.text('Kitchen is too busy'));
      await tap(tester, find.byType(AppButton).last);
      expect(operations.cancelled, [('new1-00000000', 'Kitchen is too busy')]);
      await leave(tester);
    });

    testWidgets('cooking moves on with one button per order', (tester) async {
      await show(tester);
      expect(find.textContaining('Cooking for 12 min'), findsOneWidget);
      expect(find.textContaining('Accepted 6 min ago'), findsOneWidget);
      await tap(tester, find.text('Ready'));
      await tap(tester, find.text('Start'));
      expect(orders.moves, [
        ('cook-00000000', OrderStatus.ready),
        ('acc-00000000', OrderStatus.preparing),
      ]);
      await leave(tester);
    });

    testWidgets('the rider is named, and every detail is one tap away',
        (tester) async {
      await show(tester);
      expect(
          find.textContaining('Ramesh is coming to collect'), findsOneWidget);
      await tap(tester, find.text('2 Veg Momo'));
      await tap(tester, find.text('Phone numbers and details'));
      expect(visited, ['${RouteNames.orderDetail}/wait-00000000']);
      await leave(tester);
    });

    testWidgets('an accepted order can still be cancelled', (tester) async {
      await show(tester);
      await tap(tester, find.text('3 Milk Tea'));
      expect(find.text('Cancel this order'), findsOneWidget);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      await tap(tester, find.text('1 Veg Thali'));
      expect(find.text('Cancel this order'), findsNothing);
      await leave(tester);
    });

    test('done today goes by the day of delivery', () {
      final now = DateTime(2026, 12, 25, 1);
      OrderModel order(String id, OrderStatus status) => OrderModel(
            id: id,
            customerId: 'c1',
            restaurantId: 'r1',
            restaurantName: 'Momo Ghar',
            status: status,
            totalAmount: 100,
            deliveryFee: 30,
            createdAt: DateTime(2026, 12, 24, 23, 30),
            updatedAt: DateTime(2026, 12, 25, 0, 30),
          );
      final orders = KitchenOrders([
        order('delivered after midnight', OrderStatus.delivered),
        order('only paid out today', OrderStatus.delivered),
        order('cancelled', OrderStatus.cancelled),
      ], lateDeliveries: {
        'delivered after midnight': DateTime(2026, 12, 25, 0, 30),
        'only paid out today': DateTime(2026, 12, 24, 23, 55),
      }, now: now);
      expect(orders.done.map((o) => o.id), ['delivered after midnight']);
      expect(orders.deliveredTotal, 100);
    });

    testWidgets('an older order delivered today still counts after its payout',
        (tester) async {
      final now = DateTime.now();
      orders.orders.add(OrderModel(
        id: 'old',
        customerId: 'c1',
        restaurantId: 'r1',
        restaurantName: 'Momo Ghar',
        status: OrderStatus.delivered,
        totalAmount: 810,
        deliveryFee: 30,
        createdAt: now.subtract(const Duration(days: 2)),
        updatedAt: now,
      ));
      orders.delivered['old'] = now;
      await show(tester);
      expect(find.text('Done today: 2 orders, Rs\u00A01,160'), findsOneWidget);
      await leave(tester);
    });

    testWidgets('finished orders of today have their own page', (tester) async {
      await show(tester);
      await tap(tester, find.text('Done today: 1 order, Rs\u00A0350'));
      expect(find.text('2 Buff Momo'), findsOneWidget);
      expect(find.text('2 Lassi'), findsOneWidget);
      await leave(tester);
    });

    testWidgets('no orders: says so, and offers to open a closed shop',
        (tester) async {
      orders = _Orders([]);
      owner = _Owner(isOpen: false);
      await show(tester);
      expect(find.text("You're closed"), findsOneWidget);
      await tap(tester, find.text('Open now'));
      expect(find.text('Are you taking orders?'), findsOneWidget);
      await leave(tester);
    });

    testWidgets('a wide screen shows three columns', (tester) async {
      await show(tester, size: const Size(1180, 820));
      final x = [
        for (final title in ['New', 'In the kitchen', 'Waiting for the rider'])
          tester.getTopLeft(find.text(title)).dx,
      ];
      expect(x[0] < x[1] && x[1] < x[2], isTrue);
      expect(find.byWidgetPredicate((w) => w is KitchenOrder && w.card),
          findsNWidgets(4));
      await leave(tester);
    });
  });

  group('open, busy or closed', () {
    testWidgets('busy, open again and closed', (tester) async {
      await show(tester);
      await tap(tester, find.text('Open'));
      expect(find.text('Today 10 AM to 9:30 PM'), findsOneWidget);
      await tap(tester, find.text('+20 min'));
      expect(owner.calls, ['busy 20']);
      expect(find.text('Busy +20 min'), findsOneWidget);
      await messageGone(tester);

      await tap(tester, find.text('Busy +20 min'));
      await tap(tester, find.text('Open'));
      expect(owner.calls, ['busy 20', 'busy 0']);
      await messageGone(tester);

      await tap(tester, find.text('Open'));
      await tap(tester, find.text('Closed for now'));
      expect(owner.calls.last, 'open false');
      expect(find.text('Closed'), findsOneWidget);
      await leave(tester);
    });
  });

  group('menu', () {
    testWidgets('dishes sit under their category and can be hidden',
        (tester) async {
      await show(tester);
      await tap(tester, find.text('Menu'));
      expect(find.text('Momo'), findsOneWidget);
      expect(find.text('Other dishes'), findsOneWidget);
      expect(find.text('Rs\u00A0160 · Hidden from customers'), findsOneWidget);
      await tap(tester, find.byType(Switch).first);
      expect(menu.available['m1'], isFalse);
      await leave(tester);
    });

    testWidgets('delete is in the dish form, and says when it cannot be done',
        (tester) async {
      menu.inUse = true;
      await show(tester);
      await tap(tester, find.text('Menu'));
      await tap(
          tester, find.textContaining('Chicken Momo', findRichText: true));
      await tap(tester, find.text('Delete dish'));
      await tap(tester, find.text('Delete'));
      expect(find.text("This dish can't be deleted"), findsOneWidget);
      await tap(tester, find.text('Hide from menu'));
      expect(menu.available['m1'], isFalse);
      expect(find.text('Delete dish'), findsNothing);
      await leave(tester);
    });
  });

  group('sales', () {
    testWidgets('one number for today, 7 days or 30 days', (tester) async {
      await show(tester);
      await tap(tester, find.text('Sales'));
      expect(find.text('Rs\u00A07,000'), findsOneWidget);
      expect(find.text('14 orders in the last 7 days'), findsOneWidget);
      expect(find.textContaining('busiest around 7 PM'), findsOneWidget);
      expect(find.text('92 sold'), findsOneWidget);
      await tap(tester, find.text('30 days'));
      expect(find.text('Rs\u00A020,000'), findsOneWidget);
      await tap(tester, find.text('Today').first);
      expect(find.text('Rs\u00A01,000'), findsOneWidget);
      await leave(tester);
    });

    testWidgets('the other numbers are kept on their own page', (tester) async {
      await show(tester);
      await tap(tester, find.text('Sales'));
      await tap(tester, find.text('More numbers'));
      expect(find.text('Average order'), findsOneWidget);
      expect(find.text('2 (5.0%)'), findsOneWidget);
      expect(find.text('Busiest hours'), findsOneWidget);
      expect(find.text('Kitchen timeline'), findsOneWidget);
      await leave(tester);
    });

    test('the file has days and best sellers', () {
      final csv = salesCsv(
          [
            DailySales(
                date: DateTime(2026, 12, 24),
                totalOrders: 2,
                totalRevenue: 500),
          ],
          const RestaurantAnalyticsSummary(
            totalOrders: 1,
            completedOrders: 1,
            cancelledOrders: 0,
            cancellationRate: 0,
            uniqueCustomers: 1,
            repeatCustomers: 0,
            topFoods: [
              TopFoodItem(name: 'Momo, "jhol"', quantitySold: 3, revenue: 450)
            ],
            ordersByHour: {},
          ));
      expect(csv, contains('2026-12-24,2,500.0'));
      expect(csv, contains('"Momo, ""jhol""",3,450.0'));
    });
  });

  group('shop', () {
    testWidgets('says what will be paid and opens every setting',
        (tester) async {
      await show(tester);
      await tap(tester, find.text('Shop'));
      expect(find.text('Rs\u00A021,951'), findsOneWidget);
      expect(find.text('63 orders, after 10% commission'), findsOneWidget);
      await tap(tester, find.text('Rs\u00A021,951'));
      expect(find.text('Your payouts'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tap(tester, find.text('Name, photo and address'));
      expect(find.text('Save changes'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tap(tester, find.text('Opening hours'));
      expect(visited, ['${RouteNames.restaurantHours}/r1']);
      await leave(tester);
    });

    testWidgets('the offer is changed on its own', (tester) async {
      await show(tester);
      await tap(tester, find.text('Shop'));
      await tap(tester, find.text('Offer'));
      await tester.enterText(find.byType(TextFormField), 'Free tea');
      await tester.pumpAndSettle();
      await tap(tester, find.text('Save changes'));
      expect(owner.calls, ['offer Free tea']);
      expect(find.text('Free tea'), findsOneWidget);

      await tap(tester, find.text('Offer'));
      await tap(tester, find.text('Remove the offer'));
      expect(owner.calls.last, 'offer null');
      expect(find.text('No offer now'), findsOneWidget);
      await leave(tester);
    });

    testWidgets('a shop waiting for approval has no payout card',
        (tester) async {
      owner = _Owner(approved: false);
      await show(tester);
      await tap(tester, find.text('Shop'));
      expect(find.text('Khaja Attariya will pay you'), findsNothing);
      await leave(tester);
    });
  });

  test('hours are said the way people say them', () {
    const en = RestaurantStrings(false), ne = RestaurantStrings(true);
    expect([en.clock(0, 0), en.clock(12, 0), en.clock(21, 30)],
        ['12 AM', '12 PM', '9:30 PM']);
    expect([ne.clock(10, 0), ne.clock(13, 0), ne.clock(19, 0), ne.clock(21, 5)],
        ['बिहान 10', 'दिउँसो 1', 'साँझ 7', 'राति 9:05']);
  });

  group('fits', () {
    for (final (name, size, ne, dark, text) in [
      (
        'small phone, Nepali, large text',
        const Size(320, 640),
        true,
        false,
        1.3
      ),
      ('phone, dark', const Size(390, 844), false, true, 1.0),
      ('tablet', const Size(820, 1180), true, false, 1.0),
      ('laptop', const Size(1366, 768), false, false, 1.0),
      ('laptop, Nepali, large text', const Size(1024, 768), true, true, 1.3),
    ]) {
      testWidgets(name, (tester) async {
        await show(tester, size: size, ne: ne, dark: dark, text: text);
        for (final tab in ne
            ? ['मेनु', 'बिक्री', 'पसल', 'अर्डर']
            : ['Menu', 'Sales', 'Shop', 'Orders']) {
          await tester.tap(find.text(tab).last);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: tab);
          final list = find.byType(ListView);
          if (list.evaluate().isNotEmpty) {
            await tester.drag(list.first, const Offset(0, -900));
            await tester.pumpAndSettle();
          }
          expect(tester.takeException(), isNull, reason: '$tab, scrolled');
        }
        await tester.tap(find.text(ne ? 'खुला' : 'Open').first);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'open sheet');
        await leave(tester);
      });
    }
  });
}
