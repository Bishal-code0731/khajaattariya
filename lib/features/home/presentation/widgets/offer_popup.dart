import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/cache/local_store.dart';
import '../../../../core/l10n/s.dart';
import '../../../../core/motion/pop_in_dialog.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/food_box.dart';
import '../../application/offers_provider.dart';
import '../../application/restaurant_provider.dart';
import 'offer_news.dart';

const _seenKey = 'offer_popup_seen';

/// Shows at most one new offer a day. The same offer never comes back.
Future<void> showNewOffer(BuildContext context, WidgetRef ref,
    {required ValueChanged<String> onOpen}) async {
  try {
    final saved = await LocalStore.instance.loadMap(_seenKey);
    final today = DateTime.now().toIso8601String().substring(0, 10);
    if (saved?['day'] == today || !context.mounted) return;
    final (coupons, banners) = await (
      ref.read(availableCouponsProvider.future),
      ref.read(bannersProvider.future),
    ).wait;
    if (!context.mounted) return;
    final news = offerNews(context, coupons: coupons, banners: banners);
    final seen = {...((saved?['ids'] as List?) ?? const []).cast<String>()};
    final fresh = news.where((n) => !seen.contains(n.id)).firstOrNull;
    if (fresh == null || !context.mounted) return;
    if (ModalRoute.of(context)?.isCurrent != true) return;
    await LocalStore.instance.saveMap(_seenKey, {
      'day': today,
      'ids': [fresh.id, ...seen].take(60).toList(),
    });
    if (!context.mounted) return;
    final go = await showPopInDialog<bool>(
        context: context, builder: (_) => OfferPopup(news: fresh));
    if (go != true || !context.mounted) return;
    if (fresh.code != null) {
      await copyOfferCode(context, fresh.code!);
    } else if (fresh.restaurantId != null) {
      onOpen(fresh.restaurantId!);
    }
  } catch (_) {
    // An offer is never worth an error message.
  }
}

class OfferPopup extends StatelessWidget {
  const OfferPopup({super.key, required this.news});
  final OfferNews news;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.s.customer;
    return Dialog(
      insetPadding: const EdgeInsets.all(AppSpacing.xl),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ColoredBox(
                color: p.accentSoft,
                child: const SizedBox(
                  width: double.infinity,
                  height: 190,
                  child: Center(child: FoodBox()),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  children: [
                    Text(s.newOfferTitle, style: context.text.labelSecondary),
                    const SizedBox(height: AppSpacing.xs),
                    Text(news.title,
                        textAlign: TextAlign.center, style: context.text.h1),
                    if ((news.body ?? '').trim().isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Text(news.body!.trim(),
                          textAlign: TextAlign.center,
                          style: context.text.secondary),
                    ],
                    if (news.code != null) ...[
                      const SizedBox(height: AppSpacing.lg),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xl, vertical: AppSpacing.md),
                        decoration: BoxDecoration(
                          color: p.surfaceAlt,
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusSm),
                          border: Border.all(color: p.accent, width: 1.5),
                        ),
                        child: Text(news.code!,
                            style: context.text.h2.copyWith(
                                color: p.textPrimary, letterSpacing: 2)),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.xl),
                    AppButton(
                      label: news.code != null ? s.copyCode : s.offerOrderNow,
                      onPressed: () => Navigator.of(context).pop(true),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    AppButton(
                      label: s.notNow,
                      variant: AppButtonVariant.text,
                      onPressed: () => Navigator.of(context).pop(false),
                    ),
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
