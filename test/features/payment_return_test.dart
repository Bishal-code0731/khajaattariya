import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:khaja_attariya/core/l10n/s.dart';
import 'package:khaja_attariya/core/network/payment_deeplink_listener.dart';
import 'package:khaja_attariya/core/router/route_names.dart';
import 'package:khaja_attariya/core/security/biometric_auth.dart';
import 'package:khaja_attariya/core/theme/app_theme.dart';
import 'package:khaja_attariya/features/auth/application/auth_provider.dart';
import 'package:khaja_attariya/features/auth/application/biometric_login.dart';
import 'package:khaja_attariya/features/auth/domain/models/user_model.dart';
import 'package:khaja_attariya/features/orders/application/order_provider.dart';
import 'package:khaja_attariya/features/orders/domain/models/order_model.dart';
import 'package:khaja_attariya/features/orders/domain/repositories/order_repository.dart';
import 'package:khaja_attariya/features/payments/application/payment_provider.dart';
import 'package:khaja_attariya/features/payments/domain/models/payment_model.dart';
import 'package:khaja_attariya/features/payments/domain/repositories/payment_repository.dart';
import 'package:khaja_attariya/features/payments/presentation/payment_screen.dart';
import 'package:khaja_attariya/shared/widgets/app_back_guard.dart';

class _Orders implements OrderRepository {
  @override
  Future<List<OrderModel>> getOrdersByIds(List<String> orderIds) async => [
        OrderModel(
          id: 'o1',
          customerId: 'u1',
          restaurantId: 'r1',
          restaurantName: 'Momo Ghar',
          status: OrderStatus.pending,
          subtotal: 150,
          totalAmount: 180,
          deliveryFee: 30,
          paymentMethod: OrderPaymentMethod.khalti,
          paymentStatus: OrderPaymentStatus.pending,
          createdAt: DateTime(2026, 12, 25),
          items: const [],
        ),
      ];

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('$i');
}

class _Payments implements PaymentRepository {
  _Payments({this.started = true});
  final bool started;
  String status = 'Initiated';
  int checks = 0;

  final khalti = Completer<KhaltiSession?>();
  final cash = Completer<void>();
  Completer<void>? slowCheck;

  @override
  Future<KhaltiSession?> initiateKhalti({
    required List<String> orderIds,
    required String purchaseOrderName,
  }) =>
      khalti.future;

  @override
  Future<void> createCashPayments({
    required List<String> orderIds,
    required String customerId,
  }) =>
      cash.future;

  @override
  Future<KhaltiVerification> verifyKhalti(String pidx) async {
    checks++;
    await slowCheck?.future;
    return KhaltiVerification(status: status, orderIds: const ['o1']);
  }

  @override
  Future<List<PaymentModel>> customerPayments(String customerId) async => [
        if (started)
          PaymentModel(
            id: 'p1',
            orderId: 'o1',
            customerId: 'u1',
            method: 'khalti',
            status: 'pending',
            amount: 180,
            currency: 'NPR',
            gatewayRef: 'pidx1',
            createdAt: DateTime(2026, 12, 25),
          ),
      ];

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError('$i');
}

class _NoFingerprint extends BiometricLoginNotifier {
  @override
  Future<BiometricLoginState> build() async => const BiometricLoginState();
  @override
  Future<BiometricResult> confirm(String? id, BiometricPrompt prompt) async =>
      BiometricResult.passed;
}

Future<void> _open(WidgetTester tester, _Payments payments) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(overrides: [
    orderRepositoryProvider.overrideWithValue(_Orders()),
    paymentRepositoryProvider.overrideWithValue(payments),
    biometricLoginProvider.overrideWith(_NoFingerprint.new),
    paymentDeepLinkListenerProvider.overrideWithValue(
        PaymentDeepLinkListener(links: const Stream.empty())),
    platformSettingsProvider.overrideWith(
        (_) async => const {'cash_enabled': 'true', 'khalti_enabled': 'true'}),
    authStateProvider.overrideWith((_) => Stream.value(UserModel(
        id: 'u1',
        fullName: 'Sita Chaudhary',
        email: 'sita@example.com',
        phone: '9841234567',
        role: 'customer',
        isActive: true,
        createdAt: DateTime(2026)))),
  ]);
  addTearDown(container.dispose);
  container.listen(authStateProvider, (_, __) {});
  await tester.pump();
  await tester.pumpWidget(UncontrolledProviderScope(
    container: container,
    child: MaterialApp.router(
      theme: AppTheme.light(nepali: false),
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      routerConfig: GoRouter(initialLocation: '/order/pay', routes: [
        GoRoute(
            path: '/order',
            builder: (_, __) => const Scaffold(body: Text('order page')),
            routes: [
              GoRoute(
                  path: 'pay',
                  builder: (_, __) => const AppBackGuard(
                      child: PaymentScreen(orderAmounts: {'o1': 180}))),
            ]),
        GoRoute(
            path: RouteNames.receipt,
            builder: (_, state) =>
                Text('receipt ${state.uri.queryParameters['ids']}')),
      ]),
    ),
  ));
  await _settle(tester);
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
}

Future<void> _leaveAndReturn(WidgetTester tester) async {
  for (final state in [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(state);
  }
  await _settle(tester);
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
    final mukta = FontLoader('Mukta');
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      mukta.addFont(rootBundle.load('assets/fonts/Mukta-$weight.ttf'));
    }
    await mukta.load();
  });
  final o = S.en.orders;

  testWidgets('coming back after paying opens the receipt by itself',
      (tester) async {
    final payments = _Payments();
    await _open(tester, payments);
    expect(find.text(o.khaltiWaitingTitle), findsOneWidget);
    expect(payments.checks, 1);

    payments.status = 'Completed';
    await _leaveAndReturn(tester);
    expect(payments.checks, 2);
    expect(find.text('receipt o1'), findsOneWidget);
  });

  testWidgets('coming back without paying keeps waiting, without a message',
      (tester) async {
    final payments = _Payments();
    await _open(tester, payments);
    await _leaveAndReturn(tester);
    expect(payments.checks, 2);
    expect(find.text(o.khaltiWaitingTitle), findsOneWidget);
    expect(find.text(o.khaltiStillPending), findsNothing);
    // Only eSewa isn't ready; the others are just locked meanwhile.
    expect(find.text(o.comingSoon), findsOneWidget);
  });

  testWidgets('nothing is checked when no Khalti payment was started',
      (tester) async {
    final payments = _Payments(started: false);
    await _open(tester, payments);
    await _leaveAndReturn(tester);
    expect(payments.checks, 0);
  });

  group('while a payment is starting', () {
    final c = S.en.common;
    final pay = find.text(o.payAmount('Rs\u00A0180'));

    Future<_Payments> start(WidgetTester tester, {bool cash = false}) async {
      final payments = _Payments(started: false);
      await _open(tester, payments);
      if (!cash) await tester.tap(find.text('Khalti'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text(c.cancel), findsNothing);
      await tester.tap(cash ? find.text(o.placeOrderCash) : pay);
      await _settle(tester);
      expect(find.text(c.cancel), findsOneWidget);
      return payments;
    }

    testWidgets('Cancel stops waiting, and a late answer changes nothing',
        (tester) async {
      final payments = await start(tester);
      await tester.tap(find.text(c.cancel));
      await _settle(tester);
      expect(find.text(c.cancel), findsNothing);
      expect(pay, findsOneWidget);

      payments.khalti
          .complete(const KhaltiSession(pidx: 'p', paymentUrl: 'https://pay'));
      await _settle(tester);
      expect(find.text(o.khaltiWaitingTitle), findsNothing);
      expect(pay, findsOneWidget);
    });

    testWidgets('no message comes when the cancelled try fails later',
        (tester) async {
      final payments = await start(tester);
      await tester.tap(find.text(c.cancel));
      await _settle(tester);
      payments.khalti.completeError(Exception('no answer'));
      await _settle(tester);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('the back arrow cancels and goes back', (tester) async {
      await start(tester);
      await tester.tap(find.byTooltip('Back'));
      await _settle(tester);
      expect(find.text('order page'), findsOneWidget);
      expect(find.byType(PaymentScreen), findsNothing);
    });

    testWidgets('the phone Back cancels and goes back', (tester) async {
      await start(tester);
      await tester.binding.handlePopRoute();
      await _settle(tester);
      expect(find.text('order page'), findsOneWidget);
    });

    testWidgets('the browser Back, which only removes the page, cancels too',
        (tester) async {
      final payments = await start(tester);
      GoRouter.of(tester.element(find.byType(PaymentScreen))).go('/order');
      await _settle(tester);
      final container = ProviderScope.containerOf(
          tester.element(find.text('order page')),
          listen: false);
      expect(container.read(paymentNotifierProvider).isLoading, isFalse);
      payments.khalti.completeError(Exception('no answer'));
      await _settle(tester);
      expect(container.read(paymentNotifierProvider).error, isNull);
    });

    testWidgets('a cash order that was already placed is said so',
        (tester) async {
      final payments = await start(tester, cash: true);
      await tester.tap(find.byTooltip('Back'));
      await _settle(tester);
      expect(find.text('order page'), findsOneWidget);
      payments.cash.complete();
      await _settle(tester);
      expect(find.text(o.cashAlreadyPlaced), findsOneWidget);
    });

    testWidgets('checking a payment can be cancelled too', (tester) async {
      final payments = _Payments()..slowCheck = Completer();
      await _open(tester, payments);
      expect(find.text(o.payAnotherWay), findsNothing);
      await tester.tap(find.text(c.cancel));
      await _settle(tester);
      expect(find.text(o.payAnotherWay), findsOneWidget);
      payments.status = 'Completed';
      payments.slowCheck!.complete();
      await _settle(tester);
      expect(find.text(o.khaltiWaitingTitle), findsOneWidget);
    });
  });

  test('the return page opens a link the app understands', () {
    final script = File('web/pay/pay.js').readAsStringSync();
    final link = RegExp(r"'(khajaattariya:[^']+pidx=)'").firstMatch(script)![1];
    expect(khaltiPidx(Uri.parse('${link}abc123')), 'abc123');
  });
}
