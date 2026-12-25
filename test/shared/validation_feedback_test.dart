import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaja_attariya/core/errors/user_message.dart';
import 'package:khaja_attariya/core/l10n/s.dart';
import 'package:khaja_attariya/core/theme/app_theme.dart';
import 'package:khaja_attariya/features/cart/presentation/widgets/coupon_line.dart';
import 'package:khaja_attariya/features/payments/application/coupon_provider.dart';
import 'package:khaja_attariya/features/payments/domain/models/coupon_model.dart';
import 'package:khaja_attariya/features/payments/domain/repositories/coupon_repository.dart';
import 'package:khaja_attariya/shared/widgets/app_prompt_dialog.dart';
import 'package:khaja_attariya/shared/widgets/app_snackbar.dart';
import 'package:khaja_attariya/shared/widgets/unsaved_changes_guard.dart';

CouponModel _coupon({double min = 500, DateTime? until}) => CouponModel(
      id: 'c1',
      code: 'SAVE50',
      discountType: 'fixed',
      discountValue: 50,
      minOrderAmount: min,
      usesCount: 0,
      isActive: true,
      validUntil: until,
      createdAt: DateTime(2026),
    );

class _FakeCoupons implements CouponRepository {
  _FakeCoupons(this.coupon, {this.used = false});
  final CouponModel? coupon;
  final bool used;

  @override
  Future<CouponModel?> findActiveCoupon(String code) async => coupon;
  @override
  Future<bool> hasCustomerUsed(
          {required String couponId, required String customerId}) async =>
      used;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<Object?> _validate(CouponRepository repo, double total) async {
  final c = ProviderContainer(
      overrides: [couponRepositoryProvider.overrideWithValue(repo)]);
  addTearDown(c.dispose);
  await c
      .read(couponValidationProvider.notifier)
      .validateCoupon(code: 'X', orderTotal: total, customerId: 'u1');
  return c.read(couponValidationProvider).error;
}

Widget _app(Widget child, {Locale? locale}) => MaterialApp(
      theme: AppTheme.lightTheme,
      locale: locale,
      home: Scaffold(body: child),
    );

void main() {
  group('coupon problems', () {
    test('each failure gives a typed problem, not English text', () async {
      expect(
          await _validate(_FakeCoupons(null), 600),
          isA<CouponProblem>()
              .having((p) => p.kind, 'kind', CouponProblemKind.notFound));
      expect(
          await _validate(_FakeCoupons(_coupon(until: DateTime(2020))), 600),
          isA<CouponProblem>()
              .having((p) => p.kind, 'kind', CouponProblemKind.expired));
      expect(await _validate(_FakeCoupons(_coupon()), 200),
          isA<CouponProblem>().having((p) => p.minOrderAmount, 'min', 500));
      expect(
          await _validate(_FakeCoupons(_coupon(), used: true), 600),
          isA<CouponProblem>()
              .having((p) => p.kind, 'kind', CouponProblemKind.alreadyUsed));
    });

    test('a coupon is dropped when the cart falls below its minimum', () async {
      final c = ProviderContainer(overrides: [
        couponRepositoryProvider.overrideWithValue(_FakeCoupons(_coupon()))
      ]);
      addTearDown(c.dispose);
      final n = c.read(couponValidationProvider.notifier);
      await n.validateCoupon(code: 'X', orderTotal: 600, customerId: 'u1');
      n.checkMinimum(550);
      expect(c.read(couponValidationProvider).valueOrNull, isNotNull);
      n.checkMinimum(200);
      expect(c.read(couponValidationProvider).error, isA<CouponProblem>());
    });

    testWidgets('coupon problems read in the chosen language', (tester) async {
      late BuildContext ctx;
      await tester.pumpWidget(_app(Builder(builder: (c) {
        ctx = c;
        return const SizedBox();
      })));
      const problem =
          CouponProblem(CouponProblemKind.belowMinimum, minOrderAmount: 500);
      expect(couponErrorText(ctx, problem), contains('500'));
      expect(couponErrorText(ctx, problem),
          S.en.customer.couponMinimum('Rs\u00A0500'));
    });
  });

  test('known app errors map to translated text in both languages', () {
    const err = AppError(AppErrorKind.invalidLogin);
    expect(userMessageFor(S.en.common, err), S.en.common.errInvalidLogin);
    expect(userMessageFor(S.ne.common, err), S.ne.common.errInvalidLogin);
    expect(userMessageFor(S.en.common, const AppError(AppErrorKind.generic)),
        S.en.common.errGeneric);
  });

  group('unsaved changes guard', () {
    Future<void> openForm(WidgetTester tester, bool dirty) async {
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.lightTheme,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => UnsavedChangesGuard(
                  dirty: dirty,
                  child: const Scaffold(body: Text('form')),
                ),
              )),
              child: const Text('open'),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }

    testWidgets('asks before leaving with changes', (tester) async {
      await openForm(tester, true);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text(S.en.common.discardChangesTitle), findsOneWidget);
      await tester.tap(find.text(S.en.common.keepEditing));
      await tester.pumpAndSettle();
      expect(find.text('form'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.tap(find.text(S.en.common.discard));
      await tester.pumpAndSettle();
      expect(find.text('form'), findsNothing);
    });

    testWidgets('leaves straight away without changes', (tester) async {
      await openForm(tester, false);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text(S.en.common.discardChangesTitle), findsNothing);
      expect(find.text('form'), findsNothing);
    });
  });

  testWidgets('prompt dialog shows the validation error and keeps it open',
      (tester) async {
    String? result = 'untouched';
    await tester.pumpWidget(_app(Builder(
      builder: (context) => TextButton(
        onPressed: () async {
          result = await showAppPromptDialog(context,
              title: 'Reason',
              label: 'Note',
              confirmLabel: 'Send',
              validator: (v) =>
                  (v ?? '').trim().length < 5 ? 'Too short' : null);
        },
        child: const Text('ask'),
      ),
    )));
    await tester.tap(find.text('ask'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();
    expect(find.text('Too short'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), '  late delivery  ');
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();
    expect(result, 'late delivery');
  });

  testWidgets('undo on the message bar is reported back', (tester) async {
    bool? undone;
    await tester.pumpWidget(_app(Builder(
      builder: (context) => TextButton(
        onPressed: () async =>
            undone = await AppSnackbar.undoable(context, 'Deleted', 'Undo'),
        child: const Text('delete'),
      ),
    )));
    await tester.tap(find.text('delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(undone, isTrue);
  });
}
