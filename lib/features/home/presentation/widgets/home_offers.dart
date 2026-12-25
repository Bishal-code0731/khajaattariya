import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/motion/reduced_motion.dart';
import '../../../../core/router/navigation_extensions.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_network_image.dart';
import '../../../../shared/widgets/dish_art.dart';
import '../../../../shared/widgets/fitted_text.dart';
import '../../application/offers_provider.dart';
import '../../application/restaurant_provider.dart';
import 'offer_news.dart';
import 'slide_row.dart';

/// Offers on Home. They move on by themselves for two rounds, or until someone
/// touches them.
class HomeOffers extends ConsumerStatefulWidget {
  const HomeOffers({super.key, required this.side});

  final double side;

  @override
  ConsumerState<HomeOffers> createState() => _HomeOffersState();
}

class _HomeOffersState extends ConsumerState<HomeOffers> {
  static const _stay = Duration(seconds: 5);
  static const _gap = 12.0;

  final _scroll = ScrollController();
  final _front = ValueNotifier(0);
  Timer? _timer;
  double _step = 1;
  int _count = 0, _moves = 0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() => _front.value = (_scroll.offset / _step).round());
    _timer = Timer.periodic(_stay, (_) => _next());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _scroll.dispose();
    _front.dispose();
    super.dispose();
  }

  void _stop() => _timer?.cancel();

  void _next() {
    if (!mounted || !_scroll.hasClients) return;
    if (reducedMotion(context) || MediaQuery.accessibleNavigationOf(context)) {
      return;
    }
    // Not behind a pop-up, another page or tab, or above the screen.
    final box = context.findRenderObject();
    if (ModalRoute.of(context)?.isCurrent == false ||
        !TickerMode.getNotifier(context).value ||
        box is! RenderBox ||
        box.localToGlobal(Offset(0, box.size.height)).dy < 0) {
      return;
    }
    final position = _scroll.position;
    final end = position.maxScrollExtent;
    if (end <= 0) return;
    if (++_moves >= _count * 2) _stop();
    final next = position.pixels >= end - 1
        ? 0.0
        : math.min(((position.pixels / _step).round() + 1) * _step, end);
    _scroll.animateTo(next,
        duration: const Duration(milliseconds: 650),
        curve: Curves.easeInOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    final sources = [
      ref.watch(availableCouponsProvider),
      ref.watch(bannersProvider),
      ref.watch(restaurantsProvider),
    ];
    // All at once, so the page moves down only once.
    final waiting = sources.any((a) => a.isLoading && !a.hasValue);
    final offers = waiting
        ? const <OfferNews>[]
        : offerNews(
            context,
            coupons: ref.watch(availableCouponsProvider).valueOrNull,
            banners: ref.watch(bannersProvider).valueOrNull,
            restaurants: ref.watch(restaurantsProvider).valueOrNull,
          ).take(6).toList();

    final Widget row = offers.isEmpty
        ? const SizedBox(width: double.infinity)
        : Padding(
            padding: const EdgeInsets.only(top: 18),
            child: LayoutBuilder(builder: (context, box) {
              final room = box.maxWidth - widget.side * 2;
              final width = offers.length == 1
                  ? math.min(room, 420.0)
                  : math.min(room * .87, 340.0);
              _step = width + _gap;
              _count = offers.length;
              return Listener(
                onPointerDown: (_) => _stop(),
                onPointerSignal: (_) => _stop(),
                onPointerPanZoomStart: (_) => _stop(),
                child: ValueListenableBuilder(
                  valueListenable: _front,
                  builder: (context, front, _) => SlideRow(
                    controller: _scroll,
                    cardWidth: width,
                    gap: _gap,
                    side: widget.side,
                    sameHeight: true,
                    children: [
                      for (final (i, offer) in offers.indexed)
                        _OfferCard(
                          offer: offer,
                          index: i,
                          count: offers.length,
                          width: width,
                          front: i == front,
                          onTap: () => _use(offer),
                        ),
                    ],
                  ),
                ),
              );
            }),
          );
    if (reducedMotion(context)) return row;
    return AnimatedSize(
        duration: AppMotion.normal,
        curve: AppMotion.curve,
        alignment: Alignment.topCenter,
        child: row);
  }

  void _use(OfferNews offer) {
    if (offer.code != null) {
      copyOfferCode(context, offer.code!);
    } else if (offer.restaurantId != null) {
      context.pushOnce('${RouteNames.restaurant}/${offer.restaurantId}');
    }
  }
}

class _OfferCard extends StatelessWidget {
  const _OfferCard(
      {required this.offer,
      required this.index,
      required this.count,
      required this.width,
      required this.front,
      required this.onTap});

  final OfferNews offer;
  final int index, count;
  final double width;
  final bool front;
  final VoidCallback onTap;

  static const _pad = 18.0;

  /// Foods for coupons, which belong to no dish.
  static const _coupons = [DishKind.momo, DishKind.burger, DishKind.sweet];

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.s.customer;
    final text = context.text;
    final (color, ink) = [
      (p.accentSoft, p.textPrimary),
      (AppColors.pine, AppColors.white),
      (p.brandSoft, p.textPrimary),
      (p.surfaceAlt, p.textPrimary),
    ][index % 4];
    final art = width < 290 ? 108.0 : 134.0;
    final room = width - _pad - art + 6;
    final small = offer.place ?? '';
    final title = FittedText.forWords(
        context,
        offer.title,
        (offer.title.length > 24 ? text.h2 : text.h1)
            .copyWith(color: ink, height: context.s.isNe ? 1.3 : 1.15),
        room);

    return Semantics(
      button: true,
      label: [small, offer.title, offer.code ?? '']
          .where((e) => e.isNotEmpty)
          .join('. '),
      hint: s.offerPage(index + 1, count),
      excludeSemantics: true,
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: [
              PositionedDirectional(
                end: -12,
                top: 0,
                bottom: 0,
                child: Center(
                  child: _Bob(
                    moving: front,
                    child: (offer.imageUrl ?? '').trim().isNotEmpty
                        ? Padding(
                            padding: const EdgeInsetsDirectional.only(end: 28),
                            child: AppNetworkImage(
                                url: offer.imageUrl,
                                dish: DishKind.of(offer.title),
                                width: 104,
                                height: 104,
                                borderRadius:
                                    BorderRadius.circular(AppSpacing.radiusLg)))
                        : DishArt(
                            offer.dish ?? _coupons[index % _coupons.length],
                            size: art),
                  ),
                ),
              ),
              Container(
                constraints: const BoxConstraints(minHeight: 156),
                padding: const EdgeInsets.symmetric(
                    horizontal: _pad, vertical: AppSpacing.lg),
                alignment: AlignmentDirectional.topStart,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Padding, not a fixed width: the card's height is measured with it.
                    Padding(
                      padding: EdgeInsetsDirectional.only(
                          end: width - _pad * 2 - room),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 2,
                        children: [
                          if (small.isNotEmpty)
                            Text(small, style: text.body.copyWith(color: ink)),
                          Text(offer.title, style: title),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const Spacer(),
                    if (offer.code != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusSm),
                          border: Border.all(color: p.accent, width: 1.5),
                        ),
                        child: Text(offer.code!,
                            style: FittedText.forWords(
                                context,
                                offer.code!,
                                text.label
                                    .copyWith(color: ink, letterSpacing: 1.2),
                                width - _pad * 2 - 24)),
                      )
                    else
                      Text(s.offerOrderNow,
                          style: text.label.copyWith(
                              color: ink, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lifts the dish gently while its card is in front.
class _Bob extends StatefulWidget {
  const _Bob({required this.moving, required this.child});

  final bool moving;
  final Widget child;

  @override
  State<_Bob> createState() => _BobState();
}

class _BobState extends State<_Bob> with SingleTickerProviderStateMixin {
  late final _play = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 3600));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.moving) _start();
  }

  @override
  void didUpdateWidget(_Bob old) {
    super.didUpdateWidget(old);
    if (widget.moving && !old.moving) _start();
  }

  void _start() {
    if (reducedMotion(context) || _play.isAnimating) return;
    _play.forward(from: 0);
  }

  @override
  void dispose() {
    _play.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _play,
        child: RepaintBoundary(child: widget.child),
        builder: (_, child) {
          final up = (1 - math.cos(_play.value * 2 * math.pi)) / 2;
          return Transform.translate(
            offset: Offset(0, -7 * up),
            child: Transform.rotate(angle: -.05 * up, child: child),
          );
        },
      );
}
