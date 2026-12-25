import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:khaja_attariya/core/l10n/s.dart';
import 'package:khaja_attariya/core/l10n/strings/admin_strings.dart';
import 'package:khaja_attariya/core/network/connectivity_provider.dart';
import 'package:khaja_attariya/core/router/route_names.dart';
import 'package:khaja_attariya/core/security/biometric_auth.dart';
import 'package:khaja_attariya/core/theme/app_theme.dart';
import 'package:khaja_attariya/features/admin_dashboard/application/admin_providers.dart';
import 'package:khaja_attariya/features/admin_dashboard/domain/admin_models.dart';
import 'package:khaja_attariya/features/admin_dashboard/domain/repositories/admin_repository.dart';
import 'package:khaja_attariya/features/admin_dashboard/presentation/admin_dashboard_screen.dart';
import 'package:khaja_attariya/features/admin_dashboard/presentation/sections/coupons_section.dart';
import 'package:khaja_attariya/features/admin_dashboard/presentation/sections/refunds_section.dart';
import 'package:khaja_attariya/features/admin_dashboard/presentation/sections/restaurants_section.dart';
import 'package:khaja_attariya/features/admin_dashboard/presentation/sections/riders_section.dart';
import 'package:khaja_attariya/features/admin_dashboard/presentation/sections/support_section.dart';
import 'package:khaja_attariya/features/admin_dashboard/presentation/sections/today_section.dart';
import 'package:khaja_attariya/features/auth/application/auth_provider.dart';
import 'package:khaja_attariya/features/auth/application/biometric_login.dart';
import 'package:khaja_attariya/features/auth/domain/models/user_model.dart';
import 'package:khaja_attariya/features/notifications/application/notification_provider.dart';
import 'package:khaja_attariya/features/payments/application/payment_provider.dart';
import 'package:khaja_attariya/features/payments/application/refund_provider.dart';
import 'package:khaja_attariya/features/payments/domain/repositories/refund_repository.dart';
import 'package:khaja_attariya/features/payouts/application/payouts_providers.dart';
import 'package:khaja_attariya/features/payouts/domain/payout_models.dart';
import 'package:khaja_attariya/features/payouts/domain/payouts_repository.dart';
import 'package:khaja_attariya/features/rider/application/rider_provider.dart';
import 'package:khaja_attariya/features/rider/domain/models/rider_model.dart';
import 'package:khaja_attariya/features/rider/domain/repositories/rider_repository.dart';
import 'package:khaja_attariya/features/support/application/support_provider.dart';
import 'package:khaja_attariya/features/support/domain/models/ticket_model.dart';
import 'package:khaja_attariya/features/support/domain/models/ticket_reply_model.dart';
import 'package:khaja_attariya/features/support/domain/repositories/support_repository.dart';
import 'package:khaja_attariya/shared/widgets/app_button.dart';
import 'package:khaja_attariya/shared/widgets/app_text_field.dart';
import 'package:khaja_attariya/shared/widgets/glass_bottom_nav.dart';
import 'package:khaja_attariya/shared/widgets/text_tabs.dart';
import 'package:shared_preferences/shared_preferences.dart';

DateTime _ago({int minutes = 0, int days = 0}) =>
    DateTime.now().subtract(Duration(minutes: minutes, days: days));

AdminOrder _order(String id, String status, String restaurant,
        {int minutes = 5}) =>
    AdminOrder(
      id: '$id-0000',
      status: status,
      restaurantName: restaurant,
      customerName: 'Sita Chaudhary',
      totalAmount: 600,
      paymentMethod: 'cash',
      createdAt: _ago(minutes: minutes),
    );

AdminRestaurant _restaurant(String id, String name,
        {bool approved = true, String? note}) =>
    AdminRestaurant(
      id: id,
      name: name,
      ownerName: 'Srijana Shahi',
      ownerPhone: '9865550182',
      imageUrl: null,
      cuisine: 'Momo',
      address: 'Ward 3, Attariya',
      isApproved: approved,
      isActive: true,
      isFeatured: false,
      approvalNote: note,
      createdAt: _ago(days: 2),
    );

RiderModel _rider(String id, String name, {bool approved = true}) => RiderModel(
      id: id,
      fullName: name,
      phone: '9841234567',
      vehicleType: 'motorcycle',
      isOnline: approved,
      isApproved: approved,
      totalDeliveries: 42,
      totalEarnings: 5200,
      createdAt: _ago(days: 3),
    );

/// Remembers what the pages asked the server to do.
class _Admin implements AdminRepository {
  _Admin(this.calls);

  final List<String> calls;
  bool calm = false;

  @override
  String? get currentUserId => 'boss';

  @override
  Future<AdminOverview> fetchOverview() async => AdminOverview(
        ordersToday: 18,
        deliveredToday: 12,
        deliveredValueToday: 8450,
        activeRestaurants: 9,
        pendingRestaurants: calm ? 0 : 1,
        pendingRiders: calm ? 0 : 1,
        openTickets: calm ? 0 : 1,
        pendingRefunds: calm ? 0 : 1,
        pendingSettlements: calm ? 0 : 2,
        pendingSettlementAmount: calm ? 0 : 2300,
      );

  @override
  Future<List<AdminOrder>> fetchOrders() async => [
        _order('aaaa1111', 'pending', 'Himali Momo', minutes: 1),
        _order('bbbb2222', 'ready', 'Momo Ghar', minutes: 18),
        _order('cccc3333', 'delivered', 'Chiya Adda', minutes: 200),
        _order('dddd4444', 'cancelled', 'Sekuwa Corner', minutes: 300),
      ];

  @override
  Future<List<AdminRefund>> fetchRefunds() async => [
        AdminRefund(
            id: 'ref1',
            orderId: 'aaaa1111-0000',
            amount: 320,
            reason: 'Chicken Momo was missing',
            status: 'pending',
            customerName: 'Anil Rana',
            orderTotal: 570,
            createdAt: _ago(minutes: 120)),
        AdminRefund(
            id: 'ref2',
            orderId: 'bbbb2222-0000',
            amount: 600,
            reason: 'Restaurant cancelled',
            status: 'approved',
            customerName: 'Sita Chaudhary',
            orderTotal: 600,
            createdAt: _ago(minutes: 300)),
      ];

  @override
  Future<List<AdminRestaurant>> fetchRestaurants() async => [
        _restaurant('new', 'Newa Lahana', approved: false),
        _restaurant('old', 'Momo Ghar'),
        _restaurant('no', 'Fast Bites', approved: false, note: 'No photos'),
      ];

  @override
  Future<List<AdminSettlement>> fetchSettlements() async => [
        AdminSettlement(
            id: 'dep1',
            riderId: 'r1',
            riderName: 'Ramesh Chaudhary',
            riderPhone: '9841234567',
            amount: 1300,
            status: 'pending',
            note: null,
            createdAt: _ago(minutes: 30),
            confirmedAt: null),
      ];

  @override
  Future<Map<String, double>> fetchRiderCash() async => {'r1': 1300};

  @override
  Future<List<AdminUser>> fetchUsers(AdminUserQuery query) async => [
        AdminUser(
            id: 'boss',
            fullName: 'Bikash Rana',
            phone: '9800000000',
            role: 'admin',
            isActive: true,
            createdAt: _ago(days: 90)),
        AdminUser(
            id: 'u1',
            fullName: 'Hari Bohara',
            phone: null,
            role: 'customer',
            isActive: true,
            createdAt: _ago(days: 9),
            failedDeliveries: 2),
      ];

  @override
  Future<AdminUserCounts?> fetchUserCounts() async => null;

  @override
  Future<List<AdminCoupon>> fetchCoupons() async => [
        AdminCoupon(
            id: 'k1',
            code: 'DASHAIN25',
            description: 'Dashain special',
            discountType: 'percent',
            discountValue: 25,
            minOrderAmount: 300,
            maxDiscount: 150,
            maxUses: 100,
            maxUsesPerCustomer: 1,
            usesCount: 12,
            validFrom: _ago(days: 5),
            validUntil: null,
            isActive: true),
      ];

  @override
  Future<List<AdminAuditEntry>> fetchAudit() async => [
        AdminAuditEntry(
            id: 'log1',
            action: 'update_setting',
            actorName: 'Bikash Rana',
            targetTable: 'platform_settings',
            targetId: 'default_delivery_fee',
            createdAt: _ago(minutes: 60)),
      ];

  @override
  Future<void> insertAuditLog({
    required String? actorId,
    required String action,
    required String targetTable,
    required String targetId,
    Map<String, dynamic>? data,
  }) async {}

  bool _did(String call) {
    calls.add(call);
    return true;
  }

  @override
  Future<bool> approveRestaurant(String id) async =>
      _did('approve restaurant $id');

  @override
  Future<bool> rejectRestaurant(String id, String note) async =>
      _did('refuse restaurant $id: $note');

  @override
  Future<bool> setRestaurantActive(String id, bool active) async =>
      _did('restaurant $id active $active');

  @override
  Future<bool> setPendingRefundAmount(String id, double amount) async =>
      _did('refund $id amount $amount');

  @override
  Future<bool> decidePendingSettlement(String id,
          {required String status, required String adminId}) async =>
      _did('deposit $id $status');

  @override
  Future<bool> setUserActive(String id, bool active) async =>
      _did('user $id active $active');

  @override
  Future<bool> setCouponActive(String id, bool active) async =>
      _did('coupon $id active $active');

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Refunds implements RefundRepository {
  _Refunds(this.calls);
  final List<String> calls;

  @override
  Future<bool> updateStatus(String id, String status) async {
    calls.add('refund $id $status');
    return true;
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Riders implements RiderRepository {
  _Riders(this.calls);
  final List<String> calls;

  @override
  Future<List<RiderModel>> fetchAllRiders() async => [
        _rider('r1', 'Ramesh Chaudhary'),
        _rider('r2', 'Kamal Dhami', approved: false),
      ];

  @override
  Future<void> approve(String id) async => calls.add('approve rider $id');

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Payouts implements PayoutsRepository {
  _Payouts(this.calls);
  final List<String> calls;

  @override
  Future<List<RestaurantPayout>> payouts({String? restaurantId}) async => [
        RestaurantPayout(
            id: 'pay1',
            restaurantId: 'old',
            restaurantName: 'Momo Ghar',
            ordersCount: 14,
            grossSales: 6200,
            commission: 620,
            netAmount: 5580,
            isPaid: false,
            createdAt: _ago(days: 1)),
      ];

  @override
  Future<List<UnsettledRestaurant>> unsettledRestaurants() async => const [];

  @override
  Future<List<UnpaidRider>> unpaidRiders() async => const [
        UnpaidRider(
            riderId: 'r1',
            name: 'Ramesh Chaudhary',
            phone: null,
            deliveries: 7,
            amount: 630)
      ];

  @override
  Future<void> payRider(String riderId, String? reference,
          {required double expectedAmount}) async =>
      calls.add('pay rider $riderId $expectedAmount ${reference ?? '-'}');

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Support implements SupportRepository {
  @override
  Future<List<TicketModel>> allTickets() async => [
        TicketModel(
            id: 't1',
            customerId: 'u1',
            customerName: 'Hari Bohara',
            subject: 'Missing achar',
            message: 'My order came without the achar.',
            status: TicketStatus.open,
            priority: 'normal',
            createdAt: _ago(minutes: 25)),
      ];

  @override
  Future<List<TicketReplyModel>> ticketReplies(String id) async => const [];

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Fingerprint extends BiometricLoginNotifier {
  _Fingerprint(this.result);
  final BiometricResult result;

  @override
  Future<BiometricLoginState> build() async => const BiometricLoginState();

  @override
  Future<BiometricResult> confirm(
          String? userId, BiometricPrompt prompt) async =>
      result;
}

const _phone = Size(390, 844);
const _wide = Size(1366, 900);

void main() {
  late List<String> calls;
  late _Admin admin;
  late BiometricResult fingerprint;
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
    SharedPreferences.setMockInitialValues({});
    calls = [];
    admin = _Admin(calls);
    fingerprint = BiometricResult.passed;
    visited.clear();
  });

  Future<void> show(
    WidgetTester tester, {
    Size size = _phone,
    bool nepali = false,
    bool dark = false,
    double text = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Widget stub(BuildContext _, GoRouterState state) {
      visited.add(state.uri.path);
      return const Scaffold();
    }

    final router = GoRouter(routes: [
      GoRoute(path: '/', builder: (_, __) => const AdminDashboardScreen()),
      GoRoute(path: '${RouteNames.orderDetail}/:id', builder: stub),
      GoRoute(path: RouteNames.profile, builder: stub),
      GoRoute(path: RouteNames.notifications, builder: stub),
    ]);
    addTearDown(router.dispose);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        adminRepositoryProvider.overrideWithValue(admin),
        refundRepositoryProvider.overrideWithValue(_Refunds(calls)),
        riderRepositoryProvider.overrideWithValue(_Riders(calls)),
        payoutsRepositoryProvider.overrideWithValue(_Payouts(calls)),
        supportRepositoryProvider.overrideWithValue(_Support()),
        platformSettingsProvider.overrideWith((ref) async => const {
              'cash_enabled': 'true',
              'khalti_enabled': 'true',
              'esewa_enabled': 'false',
              'default_delivery_fee': '30',
              'commission_percent': '10',
              'rider_share_percent': '15',
              'cod_cash_limit': '5000',
              'min_app_version': '1.0.0',
              'latest_app_version': '1.0.0',
              'terms_version': '1',
            }),
        unreadCountProvider.overrideWith((ref, id) => const AsyncData(0)),
        isOnlineProvider.overrideWithValue(true),
        biometricLoginProvider.overrideWith(() => _Fingerprint(fingerprint)),
        authStateProvider.overrideWith((ref) => Stream.value(UserModel(
            id: 'boss',
            fullName: 'Bikash Rana',
            email: 'bikash@example.com',
            role: 'admin',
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

  final AdminStrings s = S.en.admin;
  Finder bottom(String label) => find.descendant(
      of: find.byType(GlassBottomNav), matching: find.text(label));
  Finder tab(String label) =>
      find.descendant(of: find.byType(TextTabs), matching: find.text(label));
  Finder button(String label) => find.widgetWithText(AppButton, label);
  Finder inDialog(String label) =>
      find.descendant(of: find.byType(Dialog), matching: button(label));

  group('today', () {
    testWidgets('shows the numbers, the work and the running orders',
        (tester) async {
      await show(tester);
      expect(find.text('18'), findsOneWidget);
      expect(find.text(s.waitingForYou), findsOneWidget);
      expect(find.text(s.restaurantsJoining(1)), findsOneWidget);
      expect(find.textContaining('320'), findsOneWidget);
      expect(find.text('Himali Momo'), findsOneWidget);
      expect(find.text('Chiya Adda'), findsNothing, reason: 'it is delivered');
      final late = tester.getTopLeft(find.text('Momo Ghar'));
      expect(late.dy, lessThan(tester.getTopLeft(find.text('Himali Momo')).dy),
          reason: 'the slow order comes first');
      expect(find.text(s.numRidersOnline(1)), findsNothing);
    });

    testWidgets('a waiting row opens its place', (tester) async {
      await show(tester);
      for (final (row, page) in [
        (find.text(s.restaurantsJoining(1)), RestaurantsSection),
        (find.text(s.ridersJoining(1)), RidersSection),
        (find.textContaining(s.refundsToDecide(1)), RefundsSection),
      ]) {
        await tap(tester, row);
        expect(find.byType(page), findsOneWidget);
        await tap(tester, bottom(s.navToday));
      }
      await tap(tester, find.text(s.customersNeedHelp(1)));
      expect(find.byType(SupportSection), findsOneWidget);
    });

    testWidgets('says so calmly when nothing waits', (tester) async {
      admin.calm = true;
      await show(tester);
      expect(find.text(s.nothingWaiting), findsOneWidget);
      expect(find.text(s.restaurantsJoining(1)), findsNothing);
    });
  });

  group('orders', () {
    testWidgets('three tabs, and a row opens the order', (tester) async {
      await show(tester);
      await tap(tester, bottom(s.navOrders));
      expect(find.text('Momo Ghar'), findsOneWidget);
      expect(find.text('Chiya Adda'), findsNothing);
      await tap(tester, tab(s.deliveredTab));
      expect(find.text('Chiya Adda'), findsOneWidget);
      expect(find.text('Momo Ghar'), findsNothing);
      await tap(tester, tab(s.cancelledTab));
      await tap(tester, find.text('Sekuwa Corner'));
      expect(visited, ['${RouteNames.orderDetail}/dddd4444-0000']);
    });

    testWidgets('the search looks through all of them', (tester) async {
      await show(tester);
      await tap(tester, bottom(s.navOrders));
      await tester.enterText(find.byType(TextField), '#cccc');
      await tester.pumpAndSettle();
      expect(find.text('Chiya Adda'), findsOneWidget);
      expect(find.text('Momo Ghar'), findsNothing);
      expect(find.byType(TextTabs), findsNothing);
      await tester.enterText(find.byType(TextField), 'zzzz');
      await tester.pumpAndSettle();
      expect(find.text(s.noResults), findsOneWidget);
    });

    testWidgets('an order without a rider for long leads to the riders',
        (tester) async {
      await show(tester);
      await tap(tester, bottom(s.navOrders));
      await tap(tester, find.text(s.ridersOnlineNow(1)));
      expect(find.byType(RidersSection), findsOneWidget);
    });
  });

  group('money', () {
    testWidgets('approving keeps the asked amount', (tester) async {
      await show(tester);
      await tap(tester, bottom(s.tabMoney));
      await tap(tester, button(s.approve));
      await tap(tester, inDialog(s.approve));
      expect(calls, ['refund ref1 approved']);
    });

    testWidgets('a smaller amount is saved first, a bigger one is refused',
        (tester) async {
      await show(tester);
      await tap(tester, bottom(s.tabMoney));
      await tap(tester, button(s.approve));
      final field = find.descendant(
          of: find.byType(Dialog), matching: find.byType(TextFormField));
      for (final wrong in ['571', '0', '']) {
        await tester.enterText(field, wrong);
        await tap(tester, inDialog(s.approve));
        expect(calls, isEmpty, reason: wrong);
        expect(find.byType(Dialog), findsOneWidget);
      }
      await tester.enterText(field, '200');
      await tap(tester, inDialog(s.approve));
      expect(calls, ['refund ref1 amount 200.0', 'refund ref1 approved']);
    });

    testWidgets('saying no and marking as sent back ask first', (tester) async {
      await show(tester);
      await tap(tester, bottom(s.tabMoney));
      await tap(tester, button(s.reject));
      expect(calls, isEmpty);
      await tap(tester, inDialog(s.reject));
      expect(calls, ['refund ref1 rejected']);
      await tap(tester, button(s.sentItBack));
      await tap(tester, inDialog(s.sentItBack));
      expect(calls.last, 'refund ref2 processed');
    });

    testWidgets('nothing is sent when the fingerprint check is cancelled',
        (tester) async {
      fingerprint = BiometricResult.cancelled;
      await show(tester);
      await tap(tester, bottom(s.tabMoney));
      await tap(tester, button(s.approve));
      await tap(tester, inDialog(s.approve));
      await tap(tester, button(s.sentItBack));
      await tap(tester, inDialog(s.sentItBack));
      expect(calls, isEmpty);
    });

    testWidgets('cash is confirmed and a rider is paid what was shown',
        (tester) async {
      await show(tester);
      await tap(tester, bottom(s.tabMoney));
      await tap(tester, tab(s.navCash));
      await tap(tester, button(s.confirmReceived));
      await tap(tester, inDialog(s.confirmReceived));
      expect(calls, ['deposit dep1 confirmed']);

      await tap(tester, tab(s.navPayouts));
      await tap(tester, button(S.en.ops.payRider));
      await tester.enterText(
          find.descendant(
              of: find.byType(Dialog), matching: find.byType(TextFormField)),
          'KH-22');
      await tap(tester, inDialog(S.en.ops.markPaid));
      expect(calls.last, 'pay rider r1 630.0 KH-22');
    });
  });

  group('people', () {
    testWidgets('approve and refuse a restaurant', (tester) async {
      await show(tester);
      await tap(tester, bottom(s.tabPeople));
      await tap(tester, button(s.approve));
      await tap(tester, inDialog(s.approve));
      expect(calls, ['approve restaurant new']);
      await tap(tester, button(s.reject));
      await tester.enterText(
          find.descendant(
              of: find.byType(Dialog), matching: find.byType(TextFormField)),
          'Menu photos are missing');
      await tap(tester, inDialog(s.reject));
      expect(calls.last, 'refuse restaurant new: Menu photos are missing');
    });

    testWidgets('hiding a restaurant asks first', (tester) async {
      await show(tester);
      await tap(tester, bottom(s.tabPeople));
      await tap(tester, find.text('Momo Ghar'));
      final visible = find.widgetWithText(SwitchListTile, s.customersSeeIt);
      await tap(tester, visible);
      expect(calls, isEmpty);
      await tap(tester, inDialog(s.hide));
      expect(calls, ['restaurant old active false']);
    });

    testWidgets('approve a rider', (tester) async {
      await show(tester);
      await tap(tester, bottom(s.tabPeople));
      await tap(tester, tab(s.navRiders));
      expect(find.textContaining('1,300'), findsOneWidget);
      await tap(tester, button(s.approve));
      await tap(tester, inDialog(s.approve));
      expect(calls, ['approve rider r2']);
    });

    testWidgets('ban someone, but never yourself', (tester) async {
      await show(tester);
      await tap(tester, bottom(s.tabPeople));
      await tap(tester, tab(s.navEveryone));
      await tap(tester, find.text('Bikash Rana'));
      expect(button(s.ban), findsNothing);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      await tap(tester, find.text('Hari Bohara'));
      await tap(tester, button(s.ban));
      await tap(tester, inDialog(s.ban));
      expect(calls, ['user u1 active false']);
      expect(find.byType(BottomSheet), findsNothing);
    });
  });

  group('more', () {
    testWidgets('every page opens and back returns', (tester) async {
      await show(tester);
      await tap(tester, bottom(s.tabMore));
      for (final page in [
        s.navHelp,
        s.navCoupons,
        s.navFees,
        s.navVersion,
        s.navAudit
      ]) {
        await tap(tester, find.text(page));
        expect(find.byType(GlassBottomNav), findsNothing, reason: page);
        expect(find.text(page), findsOneWidget);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(GlassBottomNav), findsOneWidget, reason: page);
      }
      await tap(tester, find.text(s.navAccount));
      expect(visited, [RouteNames.profile]);
    });

    testWidgets('a coupon is switched off in the list', (tester) async {
      await show(tester);
      await tap(tester, bottom(s.tabMore));
      await tap(tester, find.text(s.navCoupons));
      await tap(
          tester,
          find.descendant(
              of: find.byType(CouponsSection), matching: find.byType(Switch)));
      expect(calls, ['coupon k1 active false']);
    });

    testWidgets('discard brings the saved fees back', (tester) async {
      await show(tester);
      await tap(tester, bottom(s.tabMore));
      await tap(tester, find.text(s.navFees));
      expect(button(s.discard), findsNothing);
      final fee = find.descendant(
          of: find.widgetWithText(AppTextField, s.setDeliveryFee),
          matching: find.byType(TextFormField));
      await tester.enterText(fee, '45');
      await tester.pumpAndSettle();
      expect(button(s.discard), findsOneWidget);
      await tap(tester, button(s.discard));
      expect(find.text('45'), findsNothing);
      expect(find.text('30'), findsOneWidget);
      expect(button(s.discard), findsNothing);
    });

    testWidgets('one payment method has to stay on', (tester) async {
      await show(tester);
      await tap(tester, bottom(s.tabMore));
      await tap(tester, find.text(s.navFees));
      for (final way in [s.setCash, s.setKhalti]) {
        await tap(tester, find.widgetWithText(SwitchListTile, way));
      }
      await tester.tap(button(S.en.common.saveChanges));
      await tester.pump();
      expect(find.text(s.atLeastOnePayment), findsOneWidget);
      expect(find.byType(Dialog), findsNothing);
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });
  });

  group('wide screen', () {
    testWidgets('names every page in the side menu', (tester) async {
      await show(tester, size: _wide);
      expect(find.byType(GlassBottomNav), findsNothing);
      for (final name in [
        s.navOrders,
        s.navRefunds,
        s.navRiderCash,
        s.navPayouts,
        s.navRestaurants,
        s.navRiders,
        s.navEveryone,
        s.navHelp,
        s.navCoupons,
        s.navFees,
        s.navVersion,
        s.navAudit,
        s.navAccount,
      ]) {
        await tap(tester, find.text(name).first);
        expect(find.text(name), findsNWidgets(2),
            reason: '$name in the menu and as the title');
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('a search on Today leads to the orders', (tester) async {
      await show(tester, size: _wide);
      expect(find.byType(TodaySection), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'dddd');
      await tester.pumpAndSettle();
      expect(find.byType(TodaySection), findsNothing);
      expect(find.text('Sekuwa Corner'), findsOneWidget);
    });
  });

  group('nothing overflows', () {
    const sizes = [
      ('small phone, Nepali, large text', Size(320, 640), true, false, 1.3),
      ('phone, dark', _phone, false, true, 1.0),
      ('tablet', Size(820, 1180), false, false, 1.0),
    ];
    for (final (name, size, nepali, dark, text) in sizes) {
      testWidgets(name, (tester) async {
        final w = nepali ? S.ne.admin : s;
        await show(tester, size: size, nepali: nepali, dark: dark, text: text);
        for (final (first, tabs) in [
          (w.navOrders, [w.deliveredTab, w.cancelledTab]),
          (w.tabMoney, [w.navCash, w.navPayouts]),
          (w.tabPeople, [w.navRiders, w.navEveryone]),
        ]) {
          await tap(tester, bottom(first));
          expect(tester.takeException(), isNull, reason: first);
          for (final t in tabs) {
            await tap(tester, tab(t));
            expect(tester.takeException(), isNull, reason: '$first $t');
          }
        }
        await tap(tester, bottom(w.tabMore));
        for (final page in [
          w.navHelp,
          w.navCoupons,
          w.navFees,
          w.navVersion,
          w.navAudit
        ]) {
          await tap(tester, find.text(page).last);
          expect(tester.takeException(), isNull, reason: page);
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
        }
      });
    }

    testWidgets('small laptop, Nepali, large text', (tester) async {
      await show(tester, size: const Size(1024, 768), nepali: true, text: 1.3);
      final w = S.ne.admin;
      for (final page in [
        w.navOrders,
        w.navRefunds,
        w.navPayouts,
        w.navRestaurants,
        w.navEveryone,
        w.navHelp,
        w.navFees,
        w.navAccount,
      ]) {
        await tap(tester, find.text(page).first);
        expect(tester.takeException(), isNull, reason: page);
      }
    });
  });
}
