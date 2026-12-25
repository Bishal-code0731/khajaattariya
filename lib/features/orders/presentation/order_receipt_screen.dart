import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/l10n/s.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/secure_screen.dart';
import '../../../shared/scenes/bill_scene.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_logo.dart';
import '../../../shared/widgets/app_snackbar.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../application/order_provider.dart';
import '../domain/models/order_model.dart';

String receiptLocation(List<String> orderIds) =>
    Uri(path: RouteNames.receipt, queryParameters: {'ids': orderIds.join(',')})
        .toString();

final _receiptOrdersProvider = FutureProvider.autoDispose
    .family<List<OrderModel>, String>((ref, ids) =>
        ref.read(orderRepositoryProvider).getOrdersByIds(ids.split(',')));

class OrderReceiptScreen extends ConsumerStatefulWidget {
  const OrderReceiptScreen({super.key, required this.orderIds});

  final List<String> orderIds;

  @override
  ConsumerState<OrderReceiptScreen> createState() => _OrderReceiptScreenState();
}

class _OrderReceiptScreenState extends ConsumerState<OrderReceiptScreen> {
  final _receiptKey = GlobalKey();
  bool _sharing = false;

  @override
  void initState() {
    super.initState();
    SecureScreen.enable();
  }

  @override
  void dispose() {
    SecureScreen.disable();
    super.dispose();
  }

  Future<void> _share() async {
    if (_sharing) return;
    final o = context.s.orders;
    setState(() => _sharing = true);
    try {
      final boundary = _receiptKey.currentContext!.findRenderObject()!
          as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 3);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      await Share.shareXFiles(
        [
          XFile.fromData(data!.buffer.asUint8List(),
              mimeType: 'image/png', name: 'khaja-attariya-receipt.png'),
        ],
        text: o.receiptShareText,
      );
    } catch (_) {
      if (mounted) AppSnackbar.warning(context, o.receiptShareFailed);
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final o = context.s.orders;
    final orders = ref.watch(_receiptOrdersProvider(widget.orderIds.join(',')));
    return Scaffold(
      body: SafeArea(
        child: AsyncValueView<List<OrderModel>>(
          value: orders,
          onRetry: () =>
              ref.invalidate(_receiptOrdersProvider(widget.orderIds.join(','))),
          data: (list) => Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      children: [
                        _SuccessHeader(orders: list),
                        const SizedBox(height: AppSpacing.lg),
                        BillPrinter(
                          builder: (_, stamp) => RepaintBoundary(
                            key: _receiptKey,
                            child: ReceiptCard(orders: list, stamp: stamp),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AppButton(
                          label: o.receiptShare,
                          leadingIcon: Icons.ios_share_rounded,
                          variant: AppButtonVariant.text,
                          isLoading: _sharing,
                          onPressed: list.isEmpty ? null : _share,
                        ),
                        if (SecureScreen.supported)
                          Text(o.receiptNoScreenshots,
                              textAlign: TextAlign.center,
                              style: context.text.caption),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.xl,
                        AppSpacing.sm, AppSpacing.xl, AppSpacing.md),
                    child: _ReceiptActions(
                      done: AppButton(
                        label: o.receiptDone,
                        variant: AppButtonVariant.outline,
                        onPressed: () => context.go(RouteNames.home),
                      ),
                      track: AppButton(
                        label: list.length == 1
                            ? o.receiptTrack
                            : o.receiptMyOrders,
                        onPressed: () => context.go(list.length == 1
                            ? '${RouteNames.orderDetail}/${list.first.id}'
                            : RouteNames.orders),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Side by side, or stacked when the text is set very large.
class _ReceiptActions extends StatelessWidget {
  const _ReceiptActions({required this.done, required this.track});

  final Widget done;
  final Widget track;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.textScalerOf(context).scale(10) > 13) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [track, const SizedBox(height: AppSpacing.sm), done],
      );
    }
    return Row(
      children: [
        Expanded(child: done),
        const SizedBox(width: AppSpacing.md),
        Expanded(flex: 2, child: track),
      ],
    );
  }
}

bool receiptIsPrepaid(List<OrderModel> orders) =>
    orders.isNotEmpty &&
    orders.every((o) => o.paymentMethod != OrderPaymentMethod.cash);

/// Every order here is really paid, not only meant to be paid online.
bool receiptIsPaid(List<OrderModel> orders) =>
    orders.isNotEmpty && orders.every((o) => o.isPaid);

class _SuccessHeader extends StatelessWidget {
  const _SuccessHeader({required this.orders});

  final List<OrderModel> orders;

  @override
  Widget build(BuildContext context) {
    final o = context.s.orders;
    final p = context.palette;
    final paid = receiptIsPaid(orders);
    final checking = !paid && receiptIsPrepaid(orders);
    final total = orders.fold<double>(0, (s, x) => s + x.totalAmount);
    return Column(
      children: [
        Text(
            paid
                ? o.receiptPaid
                : checking
                    ? o.receiptChecking
                    : o.receiptPlaced,
            textAlign: TextAlign.center,
            style: context.text.h1),
        const SizedBox(height: AppSpacing.xs),
        Text(
          paid
              ? o.receiptPaidNote
              : checking
                  ? o.receiptCheckingNote
                  : o.receiptCashNote(AppFormat.money(context, total)),
          textAlign: TextAlign.center,
          style: context.text.bodyLarge.copyWith(color: p.textSecondary),
        ),
      ],
    );
  }
}

class ReceiptCard extends StatelessWidget {
  const ReceiptCard({super.key, required this.orders, this.stamp});

  final List<OrderModel> orders;

  /// Brings the stamp down. It is already there when null.
  final Animation<double>? stamp;

  @override
  Widget build(BuildContext context) {
    final o = context.s.orders;
    double sum(double Function(OrderModel x) f) =>
        orders.fold<double>(0, (s, x) => s + f(x));
    final items = sum((x) => x.subtotal);
    final fee = sum((x) => x.deliveryFee);
    final discount = sum((x) => x.discountAmount);
    final total = sum((x) => x.totalAmount);
    final placedAt = orders.isEmpty ? null : orders.first.createdAt;
    final prepaid = receiptIsPrepaid(orders);
    final paid = receiptIsPaid(orders);
    final stampOn = stamp ?? const AlwaysStoppedAnimation(1.0);

    Widget row(String label, String value, {bool strong = false}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            children: [
              Expanded(
                child: Text(label,
                    style: strong ? context.text.label : context.text.body),
              ),
              Text(value,
                  style: strong ? context.text.price : context.text.body),
            ],
          ),
        );

    return BillPaper(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const AppLogoMark(size: 36),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text('Khaja Attariya', style: context.text.h2),
                ),
                Text(o.receiptHeading, style: context.text.labelSecondary),
              ],
            ),
            if (placedAt != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(AppFormat.dateTime(context, placedAt),
                  style: context.text.caption),
            ],
            for (final order in orders) ...[
              const Divider(height: AppSpacing.xl),
              Row(
                children: [
                  Expanded(
                      child: Text(order.restaurantName,
                          style: context.text.label)),
                  Text(AppFormat.orderCode(order.id),
                      style: context.text.caption),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              for (final item in order.items)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${item.quantity} × ${item.name}',
                                style: context.text.body),
                            if (item.optionNames.isNotEmpty)
                              Text(item.optionNames.join(', '),
                                  style: context.text.caption),
                          ],
                        ),
                      ),
                      Text(AppFormat.money(context, item.subtotal),
                          style: context.text.body),
                    ],
                  ),
                ),
            ],
            const Divider(height: AppSpacing.xl),
            row(o.receiptSubtotal, AppFormat.money(context, items)),
            row(o.deliveryFee, AppFormat.money(context, fee)),
            if (discount > 0)
              row(o.discount, '− ${AppFormat.money(context, discount)}'),
            const SizedBox(height: AppSpacing.xs),
            row(o.total, AppFormat.money(context, total), strong: true),
            const SizedBox(height: AppSpacing.sm),
            row(
                o.sectionPayment,
                !prepaid
                    ? o.receiptPaymentCash
                    : paid
                        ? o.receiptPaymentKhalti
                        : o.receiptPaymentNotYet),
            if (paid || !prepaid)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                child: Center(
                  child: BillStamp(
                    label: paid ? 'PAID' : 'ORDERED',
                    labelNe: paid ? 'भुक्तानी भयो' : 'अर्डर भयो',
                    animation: stampOn,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
