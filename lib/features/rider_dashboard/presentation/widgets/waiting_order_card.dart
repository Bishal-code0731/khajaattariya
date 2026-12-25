import 'package:flutter/material.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../orders/domain/models/order_model.dart';
import '../../../rider/application/rider_settings.dart';
import '../../../rider/domain/entities/delivery_info.dart';
import 'tall_button.dart';

/// Whether the rider has to take cash at the door. Goes by the order until the
/// payment details have loaded, so cash is never missed.
bool collectsCash(OrderModel order, DeliveryInfo? info) =>
    info?.mustCollectCash ??
    (order.paymentMethod == OrderPaymentMethod.cash && !order.isPaid);

/// A packed order a rider can take: what it pays, from where, to where.
class WaitingOrderCard extends StatefulWidget {
  const WaitingOrderCard({
    super.key,
    required this.order,
    required this.settings,
    required this.info,
    required this.cashInHand,
    required this.canTake,
    required this.onTake,
    required this.onHandIn,
  });

  final OrderModel order;
  final RiderSettings settings;

  /// Null while loading.
  final DeliveryInfo? info;
  final double? cashInHand;
  final bool canTake;
  final Future<void> Function() onTake;

  /// Offered instead of taking the order when it would break the cash limit.
  final VoidCallback onHandIn;

  @override
  State<WaitingOrderCard> createState() => _WaitingOrderCardState();
}

class _WaitingOrderCardState extends State<WaitingOrderCard> {
  bool _taking = false;

  Future<void> _take() async {
    setState(() => _taking = true);
    await widget.onTake();
    if (mounted) setState(() => _taking = false);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final text = context.text;
    final r = context.s.rider;
    final order = widget.order;
    final cash = collectsCash(order, widget.info);
    final held = widget.cashInHand;
    final overLimit = cash &&
        held != null &&
        widget.settings
            .wouldExceedLimit(cashInHand: held, orderTotal: order.totalAmount);
    final readySince = order.updatedAt;
    final from = widget.info?.restaurantAddress?.trim() ?? '';
    final to = order.deliveryAddress?.trim() ?? '';

    return AppCard(
      radius: 18,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(order.restaurantName, style: text.h2),
                    Text(
                        readySince == null
                            ? r.itemsCount(order.itemCount)
                            : r.itemsReady(order.itemCount,
                                AppFormat.waited(context, readySince)),
                        style: text.secondary),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                      AppFormat.money(context,
                          widget.settings.estimatedEarning(order.deliveryFee)),
                      style: text.h2.copyWith(color: p.brand)),
                  Text(r.youEarn, style: text.secondary),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          _FromTo(
              from: from.isEmpty ? order.restaurantName : from,
              to: to.isEmpty ? r.noAddress : to),
          const SizedBox(height: AppSpacing.md),
          if (cash)
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md, vertical: AppSpacing.xs),
                decoration: BoxDecoration(
                    color: p.accentSoft,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm)),
                child: Text(
                    r.collectCash(AppFormat.money(context, order.totalAmount)),
                    style: text.h3),
              ),
            )
          else
            Text(r.alreadyPaid, style: text.secondary),
          if (overLimit) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
                r.cashLimitReached(
                    AppFormat.money(context, widget.settings.codCashLimit)),
                style: text.label.copyWith(color: p.accentText)),
          ],
          const SizedBox(height: AppSpacing.md),
          overLimit
              ? TallButton(
                  label: r.settleTitle, soft: true, onPressed: widget.onHandIn)
              : TallButton(
                  label: r.takeDelivery,
                  isLoading: _taking,
                  onPressed: widget.canTake && !_taking ? _take : null),
        ],
      ),
    );
  }
}

/// Pick-up and drop-off, joined by a green bracket.
class _FromTo extends StatelessWidget {
  const _FromTo({required this.from, required this.to});

  final String from;
  final String to;

  @override
  Widget build(BuildContext context) {
    final style = context.text.bodyLarge;
    Widget line(String value) => Text(value, style: style);
    return CustomPaint(
      painter: _BracketPainter(context.palette.brand),
      child: Padding(
        padding: const EdgeInsets.only(left: 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            line(from),
            const SizedBox(height: AppSpacing.xxs),
            line(to),
          ],
        ),
      ),
    );
  }
}

class _BracketPainter extends CustomPainter {
  const _BracketPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const r = 5.0, right = 11.0, left = 2.0;
    final top = size.height * .24, bottom = size.height * .76;
    canvas.drawPath(
        Path()
          ..moveTo(right, top)
          ..lineTo(left + r, top)
          ..quadraticBezierTo(left, top, left, top + r)
          ..lineTo(left, bottom - r)
          ..quadraticBezierTo(left, bottom, left + r, bottom)
          ..lineTo(right, bottom),
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round);
  }

  @override
  bool shouldRepaint(_BracketPainter old) => old.color != color;
}
