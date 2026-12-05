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
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.xl),
                children: [
                  _SuccessHeader(orders: list),
                  const SizedBox(height: AppSpacing.xl),
                  RepaintBoundary(
                    key: _receiptKey,
                    child: ReceiptCard(orders: list),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (SecureScreen.supported)
                    Text(o.receiptNoScreenshots,
                        textAlign: TextAlign.center,
                        style: context.text.caption),
                  const SizedBox(height: AppSpacing.lg),
                  AppButton(
                    label: o.receiptShare,
                    leadingIcon: Icons.ios_share_rounded,
                    isLoading: _sharing,
                    onPressed: list.isEmpty ? null : _share,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppButton(
                    label:
                        list.length == 1 ? o.receiptTrack : o.receiptMyOrders,
                    variant: AppButtonVariant.outline,
                    onPressed: () => context.go(list.length == 1
                        ? '${RouteNames.orderDetail}/${list.first.id}'
                        : RouteNames.orders),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppButton(
                    label: o.receiptDone,
                    variant: AppButtonVariant.text,
                    onPressed: () => context.go(RouteNames.home),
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

bool receiptIsPrepaid(List<OrderModel> orders) =>
    orders.isNotEmpty &&
    orders.every((o) => o.paymentMethod != OrderPaymentMethod.cash);

class _SuccessHeader extends StatelessWidget {
  const _SuccessHeader({required this.orders});

  final List<OrderModel> orders;

  @override
  Widget build(BuildContext context) {
    final o = context.s.orders;
    final p = context.palette;
    final prepaid = receiptIsPrepaid(orders);
    final total = orders.fold<double>(0, (s, x) => s + x.totalAmount);
    return Column(
      children: [
        CircleAvatar(
          radius: 36,
          backgroundColor: p.successSoft,
          child: Icon(Icons.check_rounded, size: 40, color: p.success),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(prepaid ? o.receiptPaid : o.receiptPlaced,
            textAlign: TextAlign.center, style: context.text.h1),
        const SizedBox(height: AppSpacing.xs),
        Text(
          prepaid
              ? o.receiptPaidNote
              : o.receiptCashNote(AppFormat.money(context, total)),
          textAlign: TextAlign.center,
          style: context.text.bodyLarge.copyWith(color: p.textSecondary),
        ),
      ],
    );
  }
}

class ReceiptCard extends StatelessWidget {
  const ReceiptCard({super.key, required this.orders});

  final List<OrderModel> orders;

  @override
  Widget build(BuildContext context) {
    final o = context.s.orders;
    final p = context.palette;
    double sum(double Function(OrderModel x) f) =>
        orders.fold<double>(0, (s, x) => s + f(x));
    final items = sum((x) => x.subtotal);
    final fee = sum((x) => x.deliveryFee);
    final discount = sum((x) => x.discountAmount);
    final total = sum((x) => x.totalAmount);
    final placedAt = orders.isEmpty ? null : orders.first.createdAt;
    final prepaid = receiptIsPrepaid(orders);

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

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: p.border),
      ),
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
                    child:
                        Text(order.restaurantName, style: context.text.label)),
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
          row(o.sectionPayment,
              prepaid ? o.receiptPaymentKhalti : o.receiptPaymentCash),
        ],
      ),
    );
  }
}
