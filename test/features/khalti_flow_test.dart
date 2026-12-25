import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaja_attariya/core/network/payment_deeplink_listener.dart';
import 'package:khaja_attariya/features/payments/application/payment_provider.dart';
import 'package:khaja_attariya/features/payments/domain/repositories/payment_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show FunctionException;

class _FakePayments implements PaymentRepository {
  _FakePayments({this.answer, this.error});
  final KhaltiVerification? answer;
  final Object? error;
  List<String>? startedFor;

  @override
  Future<KhaltiVerification> verifyKhalti(String pidx) async {
    if (error != null) throw error!;
    return answer!;
  }

  @override
  Future<KhaltiSession?> initiateKhalti({
    required List<String> orderIds,
    required String purchaseOrderName,
    required String returnUrl,
  }) async {
    startedFor = orderIds;
    return const KhaltiSession(pidx: 'p1', paymentUrl: 'https://pay');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

ProviderContainer _container(PaymentRepository repo) {
  final c = ProviderContainer(
      overrides: [paymentRepositoryProvider.overrideWithValue(repo)]);
  addTearDown(c.dispose);
  return c;
}

Future<KhaltiCheckResult> _check(_FakePayments repo) => _container(repo)
    .read(paymentNotifierProvider.notifier)
    .checkKhaltiPayment(pidx: 'p1');

void main() {
  group('checking a Khalti payment', () {
    test('paid', () async {
      expect(
          await _check(_FakePayments(
              answer: const KhaltiVerification(status: 'Completed'))),
          KhaltiCheckResult.received);
    });

    test('paid after the order was cancelled says the money goes back',
        () async {
      expect(
          await _check(_FakePayments(
              answer:
                  const KhaltiVerification(status: 'Completed', refund: true))),
          KhaltiCheckResult.refunding);
    });

    test('a wrong amount needs a person', () async {
      expect(
          await _check(_FakePayments(
              error: const FunctionException(
                  status: 409, details: {'error': 'amount_mismatch'}))),
          KhaltiCheckResult.needsReview);
    });

    test('expired and cancelled links have failed', () async {
      for (final status in ['Expired', 'User canceled']) {
        expect(
            await _check(
                _FakePayments(answer: KhaltiVerification(status: status))),
            KhaltiCheckResult.failed,
            reason: status);
      }
    });

    test('an unknown answer or no signal never counts as failed', () async {
      expect(
          await _check(_FakePayments(
              answer: const KhaltiVerification(status: 'Something new'))),
          KhaltiCheckResult.pending);
      expect(await _check(_FakePayments(error: Exception('offline'))),
          KhaltiCheckResult.pending);
    });
  });

  test('only the chosen orders are paid', () async {
    final repo = _FakePayments();
    await _container(repo)
        .read(paymentNotifierProvider.notifier)
        .initiateKhaltiPayment(orderIds: ['a']);
    expect(repo.startedFor, ['a']);
  });

  group('the link back from Khalti', () {
    final link = Uri.parse('khajaattariya://payment/khalti-callback?pidx=abc');

    test('only our payment link is accepted', () {
      expect(khaltiPidx(link), 'abc');
      expect(khaltiPidx(Uri.parse('https://payment/x?pidx=abc')), isNull);
      expect(khaltiPidx(Uri.parse('khajaattariya://other?pidx=abc')), isNull);
      expect(khaltiPidx(Uri.parse('khajaattariya://payment/x')), isNull);
    });

    test('goes to the open payment screen, otherwise to the app', () async {
      final links = StreamController<Uri>();
      final listener = PaymentDeepLinkListener(links: links.stream);
      addTearDown(() {
        listener.dispose();
        links.close();
      });
      final app = <String>[];
      final screen = <String>[];
      void onScreen(String pidx) => screen.add(pidx);

      listener.listen(app.add);
      listener.attach(onScreen);
      links.add(link);
      links.add(link);
      await pumpEventQueue();
      expect(screen, ['abc'], reason: 'the same link twice in a row is one');
      expect(app, isEmpty);

      listener.detach(onScreen);
      links.add(link.replace(queryParameters: {'pidx': 'def'}));
      await pumpEventQueue();
      expect(app, ['def']);
    });
  });
}
