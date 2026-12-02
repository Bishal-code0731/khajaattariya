import 'package:flutter_test/flutter_test.dart';
import 'package:khaja_attariya/core/backend/supabase/supabase_error_mapper.dart';
import 'package:khaja_attariya/features/payments/application/payment_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

FunctionException _edgeError(int status, String code) =>
    FunctionException(status: status, details: {'error': code});

PaymentFailure? _failureOf(Object error) {
  final mapped = khaltiInitiateError(error);
  return mapped is PaymentException ? mapped.failure : null;
}

void main() {
  test('reads the error code an edge function returned', () {
    expect(edgeFunctionErrorCode(_edgeError(409, 'payment_in_progress')),
        'payment_in_progress');
    expect(edgeFunctionErrorCode(const FunctionException(status: 500)), isNull);
    expect(edgeFunctionErrorCode(Exception('offline')), isNull);
  });

  test('an unfinished payment on the order reads as already in progress', () {
    expect(_failureOf(_edgeError(409, 'payment_in_progress')),
        PaymentFailure.alreadyInProgress);
  });

  test('nothing left to pay reads as already paid', () {
    expect(_failureOf(_edgeError(409, 'nothing_to_pay')),
        PaymentFailure.alreadyPaid);
  });

  test('gateway problems read as gateway unavailable', () {
    for (final code in [
      'gateway_error',
      'gateway_unreachable',
      'amount_too_small'
    ]) {
      expect(
          _failureOf(_edgeError(502, code)), PaymentFailure.gatewayUnavailable,
          reason: code);
    }
  });

  test('payment failures and unknown errors pass through unchanged', () {
    const known = PaymentException(PaymentFailure.gatewayUnavailable);
    expect(khaltiInitiateError(known), same(known));
    final unknown = _edgeError(404, 'order_not_found');
    expect(khaltiInitiateError(unknown), same(unknown));
  });
}
