import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:khaja_attariya/core/errors/user_message.dart';
import 'package:khaja_attariya/core/l10n/s.dart';
import 'package:khaja_attariya/core/network/connectivity_provider.dart';
import 'package:khaja_attariya/core/router/route_names.dart';
import 'package:khaja_attariya/core/security/biometric_auth.dart';
import 'package:khaja_attariya/core/theme/app_theme.dart';
import 'package:khaja_attariya/features/auth/application/auth_provider.dart';
import 'package:khaja_attariya/features/auth/application/biometric_login.dart';
import 'package:khaja_attariya/features/auth/domain/models/user_model.dart';
import 'package:khaja_attariya/features/notifications/application/notification_provider.dart';
import 'package:khaja_attariya/features/orders/application/order_operations_providers.dart';
import 'package:khaja_attariya/features/orders/application/order_provider.dart';
import 'package:khaja_attariya/features/orders/domain/entities/order_contacts.dart';
import 'package:khaja_attariya/features/orders/domain/models/order_item_model.dart';
import 'package:khaja_attariya/features/orders/domain/models/order_model.dart';
import 'package:khaja_attariya/features/orders/domain/repositories/order_operations_repository.dart';
import 'package:khaja_attariya/features/orders/domain/repositories/order_repository.dart';
import 'package:khaja_attariya/features/payments/application/payment_provider.dart';
import 'package:khaja_attariya/features/rider/application/rider_settings.dart';
import 'package:khaja_attariya/features/rider/application/rider_cash_providers.dart';
import 'package:khaja_attariya/features/rider/application/rider_delivery_providers.dart';
import 'package:khaja_attariya/features/rider/application/rider_provider.dart';
import 'package:khaja_attariya/features/rider/domain/entities/cash_entry.dart';
import 'package:khaja_attariya/features/rider/domain/entities/delivery_info.dart';
import 'package:khaja_attariya/features/rider/domain/models/rider_earning_model.dart';
import 'package:khaja_attariya/features/rider/domain/models/rider_model.dart';
import 'package:khaja_attariya/features/rider/domain/models/rider_week.dart';
import 'package:khaja_attariya/features/rider/domain/repositories/rider_cash_repository.dart';
import 'package:khaja_attariya/features/rider/domain/repositories/rider_delivery_repository.dart';
import 'package:khaja_attariya/features/rider/domain/repositories/rider_repository.dart';
import 'package:khaja_attariya/features/rider_dashboard/presentation/rider_dashboard_screen.dart';
import 'package:khaja_attariya/shared/widgets/app_button.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _riderId = 'b1';
final _en = S.en.rider;

OrderModel _order(
  OrderStatus status, {
  String id = 'a1b2c3d4-0000',
  String shop = 'Momo Ghar',
  bool cash = true,
  double total = 600,
  DateTime? arrivedAt,
  DateTime? comingAt,
}) {
  final at = DateTime.now().subtract(const Duration(minutes: 4));
  return OrderModel(
    id: id,
    customerId: 'c1',
    restaurantId: 'r1',
    restaurantName: shop,
    status: status,
    totalAmount: total,
    deliveryFee: 30,
    paymentReady: true,
    paymentMethod: cash ? OrderPaymentMethod.cash : OrderPaymentMethod.khalti,
    paymentStatus: cash ? OrderPaymentStatus.pending : OrderPaymentStatus.paid,
    riderId: status == OrderStatus.ready ? null : _riderId,
    deliveryAddress: 'Ward 2, near Shivapuri Mandir',
    notes: 'Less spicy please',
    arrivedAt: arrivedAt,
    customerComingAt: comingAt,
    createdAt: at,
    updatedAt: at,
    items: const [
      OrderItemModel(
          id: 'i1',
          orderId: 'a1',
          menuItemId: 'm1',
          name: 'Chicken Momo',
          price: 285,
          quantity: 2,
          subtotal: 570),
    ],
  );
}

/// Moves the delivery along the way the server does.
class _Orders implements OrderRepository {
  _Orders({this.active, this.waiting = const []});

  OrderModel? active;
  List<OrderModel> waiting;
  AppError? takeError;
  final calls = <String>[];
  final _changes = StreamController<OrderModel?>.broadcast();

  void _move(OrderModel? next) => _changes.add(active = next);

  @override
  Stream<List<OrderModel>> watchAvailableOrders() => Stream.value(waiting);

  @override
  Stream<OrderModel?> watchRiderActiveOrder(String id) async* {
    yield active;
    yield* _changes.stream;
  }

  @override
  Future<List<OrderModel>> getRiderOrdersSince(String id, DateTime at) async =>
      [_order(OrderStatus.delivered, id: 't1000000-0000')];

  @override
  Future<void> assignRider(String orderId, String riderId) async {
    calls.add('take $orderId for $riderId');
    if (takeError case final error?) throw error;
    _move(_order(OrderStatus.assigned, id: orderId));
  }

  @override
  Future<void> updateStatus(String orderId, OrderStatus status) async {
    calls.add('${status.name} $orderId');
    _move(status == OrderStatus.delivered
        ? null
        : _order(status,
            id: orderId,
            cash: active!.paymentMethod == OrderPaymentMethod.cash));
  }

  @override
  Future<void> releaseDelivery(String orderId) async {
    calls.add('give back $orderId');
    _move(null);
  }

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('$i');
}

class _Doorstep implements RiderDeliveryRepository {
  _Doorstep(this.orders);

  final _Orders orders;
  bool arriveFails = false;
  final calls = <String>[];

  @override
  Future<Map<String, DeliveryInfo>> fetchDeliveryInfo(List<String> ids) async =>
      {
        for (final o in [...orders.waiting, orders.active])
          if (o != null)
            o.id: DeliveryInfo(
                orderId: o.id,
                isCash: o.paymentMethod == OrderPaymentMethod.cash,
                isPaid: o.isPaid,
                restaurantAddress: 'Attariya Chowk',
                restaurantPhone: '091551234'),
      };

  @override
  Future<DateTime> markArrived(String orderId) async {
    calls.add('arrived $orderId');
    if (arriveFails) throw const AppError(AppErrorKind.generic);
    return DateTime.now();
  }

  @override
  Future<void> reportFailedDelivery(String orderId, String reason) async =>
      calls.add('failed $orderId: $reason');
}

class _Riders implements RiderRepository {
  _Riders({
    this.registered = true,
    this.approved = true,
    this.online = true,
    this.note,
  });

  final bool registered;
  final bool approved;
  final String? note;
  bool online;
  List<RiderEarningModel> earnings = const [];
  final calls = <String>[];

  @override
  Future<RiderModel?> fetchProfile(String id) async => registered
      ? RiderModel(
          id: _riderId,
          fullName: 'Ramesh Chaudhary',
          vehicleType: 'motorcycle',
          vehicleNumber: 'Ba 2 Pa 1234',
          isOnline: online,
          isApproved: approved,
          approvalNote: note,
          totalDeliveries: 342,
          totalEarnings: 8208,
          createdAt: DateTime(2026))
      : null;

  @override
  Future<bool> fetchOnlineStatus(String id) async => online;

  @override
  Future<void> setOnline(String id, bool isOnline) async {
    calls.add('online $isOnline');
    online = isOnline;
  }

  @override
  Future<List<RiderEarningModel>> fetchEarnings(String id) async => earnings;

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('$i');
}

class _Cash implements RiderCashRepository {
  _Cash({this.held = 1250, this.ledger = const []});

  final double held;
  final List<CashEntry> ledger;
  final requests = <(double, String?)>[];

  @override
  Future<double> fetchCashInHand(String id) async => held;

  @override
  Future<List<CashEntry>> fetchLedger(String id, {int limit = 100}) async =>
      ledger;

  @override
  Future<void> requestSettlement(
          {required String riderId,
          required double amount,
          String? note}) async =>
      requests.add((amount, note));
}

class _Contacts implements OrderOperationsRepository {
  @override
  Future<OrderContacts> fetchContacts(String id) async => const OrderContacts(
      customer: OrderContact(name: 'Sita Chaudhary', phone: '9841234567'),
      restaurant: OrderContact(name: 'Momo Ghar', phone: '091551234'));

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('$i');
}

class _Fingerprint extends BiometricLoginNotifier {
  _Fingerprint(this.result);

  final BiometricResult result;

  @override
  Future<BiometricLoginState> build() async => const BiometricLoginState();

  @override
  Future<BiometricResult> confirm(String? id, BiometricPrompt prompt) async =>
      result;
}

RiderEarningModel _earning(DateTime at, double amount, {bool paid = false}) =>
    RiderEarningModel(
        id: '${at.microsecondsSinceEpoch}',
        riderId: _riderId,
        orderId: 't1000000-0000',
        amount: amount,
        status: paid ? 'paid' : 'pending',
        createdAt: at);

class _World {
  _World({
    OrderModel? active,
    List<OrderModel> waiting = const [],
    _Riders? riders,
    _Cash? cash,
    this.fingerprint = BiometricResult.passed,
  })  : orders = _Orders(active: active, waiting: waiting),
        riders = riders ?? _Riders(),
        cash = cash ?? _Cash();

  final _Orders orders;
  final _Riders riders;
  final _Cash cash;
  final BiometricResult fingerprint;
  late final doorstep = _Doorstep(orders);
}

Future<void> _open(
  WidgetTester tester,
  _World world, {
  Size size = const Size(390, 844),
  bool nepali = false,
  bool dark = false,
  double textScale = 1,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, __) => const RiderDashboardScreen()),
    for (final path in [
      RouteNames.notifications,
      RouteNames.support,
      RouteNames.profile,
      '${RouteNames.legal}/terms',
    ])
      GoRoute(path: path, builder: (_, __) => Scaffold(body: Text(path))),
  ]);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      orderRepositoryProvider.overrideWithValue(world.orders),
      orderOperationsRepositoryProvider.overrideWithValue(_Contacts()),
      riderRepositoryProvider.overrideWithValue(world.riders),
      riderDeliveryRepositoryProvider.overrideWithValue(world.doorstep),
      riderCashRepositoryProvider.overrideWithValue(world.cash),
      isOnlineProvider.overrideWithValue(true),
      biometricLoginProvider
          .overrideWith(() => _Fingerprint(world.fingerprint)),
      unreadCountProvider
          .overrideWith((ref, id) => const AsyncValue<int>.data(2)),
      platformSettingsProvider.overrideWith((ref) async => const {
            'default_delivery_fee': '30',
            'rider_share_percent': '80',
            'cod_cash_limit': '5000',
            'unreachable_wait_minutes': '10',
            'support_phone': '091551234',
          }),
      authStateProvider.overrideWith((ref) => Stream.value(UserModel(
          id: _riderId,
          fullName: 'Ramesh Chaudhary',
          email: 'ramesh@example.com',
          phone: '9841234567',
          role: 'rider',
          isActive: true,
          createdAt: DateTime(2026)))),
    ],
    child: MaterialApp.router(
      theme: AppTheme.light(nepali: nepali),
      darkTheme: AppTheme.dark(nepali: nepali),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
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
  await _settle(tester);
}

/// The pages keep a timer running, so pumpAndSettle would never return.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

Future<void> _tap(WidgetTester tester, String label) async {
  final target = find.text(label).hitTestable();
  expect(target, findsWidgets, reason: 'no "$label" to tap');
  await tester.tap(target.last);
  await _settle(tester);
}

Future<void> _scrollTo(WidgetTester tester, String label) async {
  await tester.dragUntilVisible(find.text(label),
      find.byType(Scrollable).hitTestable().first, const Offset(0, -80));
  await _settle(tester);
}

bool _enabled(WidgetTester tester, String label) =>
    tester
        .widget<ButtonStyleButton>(find.ancestor(
            of: find.text(label),
            matching: find.bySubtype<ButtonStyleButton>()))
        .onPressed !=
    null;

void main() {
  setUpAll(() async {
    await initializeDateFormatting('ne');
    await initializeDateFormatting('en');
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    // No location in tests.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('flutter.baseflow.com/geolocator'),
            (call) async =>
                call.method == 'isLocationServiceEnabled' ? false : 0);
  });

  group('waiting for work', () {
    testWidgets('a card says what it pays and what to collect', (tester) async {
      await _open(
          tester,
          _World(waiting: [
            _order(OrderStatus.ready),
            _order(OrderStatus.ready,
                id: 'n4000000-0000', shop: 'Tharu Thali Ghar', cash: false),
          ]));

      expect(find.text(_en.onlineTitle), findsOneWidget);
      expect(find.text('Rs\u00A024'), findsNWidgets(2));
      expect(find.text(_en.collectCash('Rs\u00A0600')), findsOneWidget);
      expect(find.text(_en.alreadyPaid), findsOneWidget);
      expect(find.textContaining('ready 4\u00A0min ago'), findsNWidgets(2));
    });

    testWidgets('taking an order opens step 1 and nothing else',
        (tester) async {
      final world = _World(waiting: [_order(OrderStatus.ready)]);
      await _open(tester, world);
      await _tap(tester, _en.takeDelivery);

      expect(world.orders.calls, ['take a1b2c3d4-0000 for $_riderId']);
      expect(find.text(_en.pickUpTitle), findsOneWidget);
      expect(find.text(_en.haveFood), findsOneWidget);
      expect(find.text(_en.takeDelivery), findsNothing);
      expect(find.text(_en.atTheDoor), findsNothing);
    });

    testWidgets('an order another rider took says so', (tester) async {
      final world = _World(waiting: [_order(OrderStatus.ready)]);
      world.orders.takeError = const AppError(AppErrorKind.orderTaken);
      await _open(tester, world);
      await _tap(tester, _en.takeDelivery);

      expect(find.text(_en.alreadyTaken), findsOneWidget);
      expect(find.text(_en.pickUpTitle), findsNothing);
    });

    testWidgets('over the cash limit only paid orders can be taken',
        (tester) async {
      final world = _World(cash: _Cash(held: 4800), waiting: [
        _order(OrderStatus.ready),
        _order(OrderStatus.ready, id: 'n4000000-0000', cash: false),
      ]);
      await _open(tester, world);

      expect(find.text(_en.cashLimitReached('Rs\u00A05,000')), findsOneWidget);
      expect(find.text(_en.takeDelivery), findsOneWidget);

      await _tap(tester, _en.settleTitle);
      expect(find.text(_en.settleSubmit), findsOneWidget);
      expect(world.orders.calls, isEmpty);
    });

    testWidgets('offline shows no orders and one way to start', (tester) async {
      final world = _World(
          riders: _Riders(online: false), waiting: [_order(OrderStatus.ready)]);
      await _open(tester, world);
      expect(find.text(_en.takeDelivery), findsNothing);

      await _tap(tester, _en.goOnline);
      expect(world.riders.calls, ['online true']);
      expect(find.text(_en.takeDelivery), findsOneWidget);
    });

    testWidgets('a rider who is not approved cannot go online', (tester) async {
      final world = _World(
          riders: _Riders(
              online: false, approved: false, note: 'Plate not readable'));
      await _open(tester, world);

      expect(find.textContaining('Plate not readable'), findsOneWidget);
      expect(find.text(_en.goOnline), findsNothing);
      await tester.tap(find.byType(Switch), warnIfMissed: false);
      await _settle(tester);
      expect(world.riders.calls, isEmpty);
    });
  });

  group('one step at a time', () {
    testWidgets('the food is taken only after a yes', (tester) async {
      final world = _World(active: _order(OrderStatus.assigned));
      await _open(tester, world);
      expect(find.text('Momo Ghar'), findsOneWidget);
      expect(find.text('Attariya Chowk'), findsOneWidget);
      expect(find.text('Chicken Momo'), findsOneWidget);
      expect(find.text('“Less spicy please”'), findsOneWidget);
      expect(find.text('Rs\u00A0600'), findsNothing);

      await _tap(tester, _en.haveFood);
      expect(find.text(_en.confirmPickupTitle), findsOneWidget);
      expect(world.orders.calls, isEmpty);

      await _tap(tester, _en.haveFood);
      expect(world.orders.calls, ['pickedUp a1b2c3d4-0000']);
      expect(find.text('Sita Chaudhary'), findsOneWidget);
      expect(find.text(_en.haveFood), findsNothing);
    });

    testWidgets('at the door first, then the cash, then done', (tester) async {
      final world = _World(active: _order(OrderStatus.pickedUp));
      await _open(tester, world);
      expect(find.text('Rs\u00A0600'), findsOneWidget);
      expect(find.text(_en.foodGivenCash), findsNothing);

      await _tap(tester, _en.atTheDoor);
      expect(world.doorstep.calls, ['arrived a1b2c3d4-0000']);
      expect(find.text(_en.toldYouAreHere('Sita')), findsOneWidget);
      expect(find.text(_en.atTheDoor), findsNothing);

      await _tap(tester, _en.foodGivenCash);
      expect(
          find.text(_en.confirmDeliveredCash('Rs\u00A0600')), findsOneWidget);
      expect(world.orders.calls, isEmpty);

      await _tap(tester, _en.markDelivered);
      expect(world.orders.calls, ['delivered a1b2c3d4-0000']);
      expect(find.text(_en.onlineTitle), findsOneWidget);
    });

    testWidgets('a paid order never asks for cash', (tester) async {
      await _open(
          tester,
          _World(
              active: _order(OrderStatus.pickedUp,
                  cash: false, arrivedAt: DateTime.now())));
      expect(find.text(_en.nothingToCollect), findsOneWidget);
      expect(find.text(_en.foodGiven), findsOneWidget);
      expect(find.text(_en.foodGivenCash), findsNothing);
      expect(find.text(_en.collectCashTitle), findsNothing);
    });

    testWidgets('no signal at the door does not block the hand-over',
        (tester) async {
      final world = _World(active: _order(OrderStatus.pickedUp));
      world.doorstep.arriveFails = true;
      await _open(tester, world);
      await _tap(tester, _en.atTheDoor);

      expect(find.text(_en.atTheDoor), findsOneWidget);
      expect(_enabled(tester, _en.foodGivenCash), isTrue);
    });

    testWidgets('the customer who is coming is named', (tester) async {
      await _open(
          tester,
          _World(
              active: _order(OrderStatus.pickedUp,
                  arrivedAt:
                      DateTime.now().subtract(const Duration(minutes: 2)),
                  comingAt: DateTime.now())));
      expect(find.text(_en.comingOut('Sita')), findsOneWidget);
      expect(find.text(_en.cantReachIn('Sita', 8)), findsOneWidget);
      expect(find.text(_en.reportIt), findsNothing);
    });

    testWidgets('after the wait a failed delivery can be reported',
        (tester) async {
      final world = _World(
          active: _order(OrderStatus.pickedUp,
              arrivedAt: DateTime.now().subtract(const Duration(minutes: 11))));
      await _open(tester, world);
      await _scrollTo(tester, _en.reportIt);
      await _tap(tester, _en.reportIt);
      final reason = S.en.ops.failedReasons.first;
      await _tap(tester, reason);
      expect(world.doorstep.calls, isEmpty);

      await _tap(tester, S.en.ops.reportFailed);
      expect(world.doorstep.calls, ['failed a1b2c3d4-0000: $reason']);
    });
  });

  group('help', () {
    testWidgets('gives the delivery back before pick-up', (tester) async {
      final world = _World(active: _order(OrderStatus.assigned));
      await _open(tester, world);
      await _tap(tester, S.en.account.help);
      expect(find.text(_en.callOffice), findsOneWidget);
      expect(find.text(S.en.ops.callPerson('Sita Chaudhary')), findsOneWidget);

      await _tap(tester, _en.giveBack);
      expect(find.text(_en.releaseTitle), findsOneWidget);
      expect(world.orders.calls, isEmpty);

      await _tap(tester, _en.releaseConfirm);
      expect(world.orders.calls, ['give back a1b2c3d4-0000']);
      expect(find.text(_en.onlineTitle), findsOneWidget);
    });

    testWidgets('after pick-up it shows the bag and no way back',
        (tester) async {
      await _open(tester, _World(active: _order(OrderStatus.pickedUp)));
      await _tap(tester, S.en.account.help);
      expect(find.text(_en.giveBack), findsNothing);
      expect(find.text(_en.whatsInTheBag), findsOneWidget);
      expect(find.text('Chicken Momo'), findsOneWidget);
      expect(find.text(S.en.ops.callPerson('Momo Ghar')), findsOneWidget);
    });
  });

  group('money', () {
    final now = DateTime.now();
    DateTime day(int ago) => DateTime(now.year, now.month, now.day - ago, 0, 1);
    final earnings = [
      _earning(day(0), 24),
      _earning(day(1), 30),
      _earning(day(6), 40, paid: true),
      _earning(day(7), 50, paid: true),
    ];

    test('the pay for a delivery keeps its paisa', () {
      final settings = RiderSettings.from(const {'rider_share_percent': '15'});
      expect(settings.estimatedEarning(30), 4.5);
      expect(settings.estimatedEarning(33.33), 5);
    });

    test('a week ends today and leaves older days out', () {
      final week = RiderWeek(earnings, now);
      expect(week.amounts, [40, 0, 0, 0, 0, 30, 24]);
      expect(week.earnedToday, 24);
      expect(week.earnedInWeek, 94);
      expect(week.today, hasLength(1));
      expect(week.before, hasLength(3));
    });

    testWidgets('today, the week and the cash held are on one page',
        (tester) async {
      final world = _World(riders: _Riders()..earnings = earnings);
      await _open(tester, world);
      await _tap(tester, _en.tabMoney);
      expect(find.text(_en.earnedLine(1, 'Rs\u00A094')), findsOneWidget);
      expect(find.text('Rs\u00A01,250'), findsOneWidget);
      expect(find.text(_en.holdUpTo('Rs\u00A05,000')), findsOneWidget);

      await _scrollTo(tester, _en.beforeToday);
      await _tap(tester, _en.beforeToday);
      expect(find.text('Rs\u00A050'), findsOneWidget);
      expect(find.text(_en.paid), findsNWidgets(2));
      expect(find.text('Rs\u00A024'), findsNothing);
    });

    testWidgets('handing in cash cannot exceed what is left to hand in',
        (tester) async {
      final world = _World(
          cash: _Cash(ledger: [
        CashEntry(
            id: 'l1',
            riderId: _riderId,
            type: CashEntryType.settlement,
            amount: 400,
            status: CashEntryStatus.pending,
            createdAt: now),
      ]));
      await _open(tester, world);
      await _tap(tester, _en.tabMoney);
      expect(find.text(_en.pendingSettlement('Rs\u00A0400')), findsOneWidget);

      await _tap(tester, _en.handItIn);
      await tester.enterText(find.byType(TextFormField).first, '900');
      await _tap(tester, _en.settleSubmit);
      expect(world.cash.requests, isEmpty);

      await tester.enterText(find.byType(TextFormField).first, '850');
      await _tap(tester, _en.settleSubmit);
      expect(world.cash.requests.single.$1, 850);
      expect(find.text(_en.settleSuccess), findsOneWidget);
      expect(find.byType(TextFormField), findsNothing);
    });

    testWidgets('a cancelled fingerprint sends nothing', (tester) async {
      final world = _World(fingerprint: BiometricResult.cancelled);
      await _open(tester, world);
      await _tap(tester, _en.tabMoney);
      await _tap(tester, _en.handItIn);
      await tester.enterText(find.byType(TextFormField).first, '500');
      await _tap(tester, _en.settleSubmit);
      expect(world.cash.requests, isEmpty);
      expect(find.text(_en.settleSubmit), findsOneWidget);
    });
  });

  testWidgets('account keeps the vehicle, help and settings', (tester) async {
    await _open(tester, _World());
    await _tap(tester, S.en.account.accountTitle);
    expect(find.text('Ramesh Chaudhary'), findsOneWidget);
    expect(find.text(_en.deliveriesCount(342)), findsOneWidget);
    expect(find.text('Ba 2 Pa 1234 · ${_en.approvedTitle}'), findsOneWidget);
    expect(find.text(S.en.common.logout), findsOneWidget);

    await _tap(tester, _en.vehicleMotorcycle);
    expect(find.text(_en.vehicleTitle), findsOneWidget);
    expect(find.text('984-123-4567'), findsOneWidget);
    expect(find.text(_en.editVehicle), findsNothing);
    await tester.pageBack();
    await _settle(tester);

    await _tap(tester, S.en.account.notifications);
    expect(find.text(RouteNames.notifications), findsOneWidget);
  });

  testWidgets('a rejected rider can correct the vehicle', (tester) async {
    await _open(
        tester,
        _World(
            riders: _Riders(
                online: false, approved: false, note: 'Plate not readable')));
    await _tap(tester, S.en.account.accountTitle);
    await _tap(tester, _en.vehicleMotorcycle);
    await _tap(tester, _en.editVehicle);
    expect(find.text('Ba 2 Pa 1234'), findsOneWidget);
    expect(find.widgetWithText(AppButton, _en.updateDetails), findsOneWidget);
  });

  group('nothing overflows', () {
    final long = DateTime.now().subtract(const Duration(minutes: 2));
    final worlds = <String, _World Function()>{
      'waiting': () => _World(cash: _Cash(held: 4800), waiting: [
            _order(OrderStatus.ready),
            _order(OrderStatus.ready, id: 'n4000000-0000', cash: false),
          ]),
      'pick up': () => _World(active: _order(OrderStatus.assigned)),
      'at the door': () =>
          _World(active: _order(OrderStatus.pickedUp, arrivedAt: long)),
      'not registered': () =>
          _World(riders: _Riders(registered: false, online: false)),
    };
    for (final (size, nepali, scale) in [
      (const Size(320, 640), true, 1.3),
      (const Size(320, 640), false, 1.3),
      (const Size(820, 1180), true, 1.0),
      (const Size(1366, 768), false, 1.0),
    ]) {
      for (final MapEntry(key: name, value: world) in worlds.entries) {
        testWidgets(
            '$name at ${size.width.toInt()} ${nepali ? 'ne' : 'en'} x$scale',
            (tester) async {
          final s = nepali ? S.ne : S.en;
          await _open(tester, world(),
              size: size, nepali: nepali, dark: nepali, textScale: scale);
          expect(tester.takeException(), isNull);
          await _tap(tester, s.rider.tabMoney);
          await _scrollTo(tester, s.rider.beforeToday);
          expect(tester.takeException(), isNull);
          await _tap(tester, s.account.accountTitle);
          await _scrollTo(tester, s.common.logout);
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
