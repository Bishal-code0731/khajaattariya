import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/s.dart';
import '../../../core/router/navigation_extensions.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/account_row.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_snackbar.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/app_top_bar.dart';
import '../../../shared/widgets/unsaved_changes_guard.dart';
import '../../payments/application/payment_provider.dart';
import '../../payouts/application/payouts_providers.dart';
import '../../payouts/presentation/restaurant_payouts_card.dart';
import '../../profile/presentation/widgets/preference_rows.dart';
import '../application/owner_restaurant_provider.dart';
import '../domain/models/owner_restaurant.dart';
import 'widgets/open_status.dart';
import 'widgets/restaurant_details_form.dart';

/// What the owner is owed, the shop's details and the app's settings.
class RestaurantShopPage extends ConsumerWidget {
  const RestaurantShopPage(
      {super.key, required this.restaurant, required this.ownerId});

  final OwnerRestaurant restaurant;
  final String ownerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s.restaurant;
    final offer = restaurant.offer?.trim() ?? '';
    void open(Widget page) => Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => page));
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(ownerRestaurantProvider(ownerId));
        ref.invalidate(restaurantPayoutSummaryProvider(restaurant.id));
        ref.invalidate(restaurantPayoutsProvider(restaurant.id));
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding:
            const EdgeInsets.only(top: AppSpacing.xs, bottom: AppSpacing.xxl),
        children: [
          if (restaurant.approval == RestaurantApproval.approved)
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.screenHorizontal, 0,
                  AppSpacing.screenHorizontal, 14),
              child: _OwedCard(
                restaurantId: restaurant.id,
                onTap: () => open(_ShopSubPage(
                  title: s.payoutsPage,
                  child: RestaurantPayoutsCard(restaurantId: restaurant.id),
                )),
              ),
            ),
          AccountRow(
            title: s.detailsTitle,
            subtitle: s.detailsSubtitle,
            onTap: () =>
                open(_DetailsPage(restaurant: restaurant, ownerId: ownerId)),
          ),
          AccountRow(
            title: s.hoursTitle,
            subtitle: hoursLine(context, ref, restaurant.id),
            onTap: () => openHours(context, restaurant.id),
          ),
          AccountRow(
            title: s.offerField,
            subtitle: offer.isEmpty ? s.offerNone : offer,
            onTap: () =>
                open(_OfferPage(restaurant: restaurant, ownerId: ownerId)),
          ),
          AccountRow(
            title: s.yourAccount,
            subtitle: s.yourAccountHint,
            onTap: () => context.pushOnce(RouteNames.profile),
          ),
          AccountRow(
            title: s.help,
            onTap: () => context.pushOnce(RouteNames.support),
          ),
          PreferenceRows(logoutMessage: s.logoutConfirmMessage),
        ],
      ),
    );
  }
}

class _OwedCard extends ConsumerWidget {
  const _OwedCard({required this.restaurantId, required this.onTap});

  final String restaurantId;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final s = context.s.restaurant;
    final text = context.text;
    final owed =
        ref.watch(restaurantPayoutSummaryProvider(restaurantId)).valueOrNull;
    final percent = double.tryParse(ref
            .watch(platformSettingsProvider)
            .valueOrNull?['commission_percent'] ??
        '');
    final ink = p.onBrandSoft;
    return Material(
      color: p.brandSoft,
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.willPayYou, style: text.body.copyWith(color: ink)),
                    Text(
                        owed == null
                            ? '…'
                            : AppFormat.money(context, owed.netAmount),
                        style: text.h1),
                    if (owed != null)
                      Text(
                        owed.ordersCount == 0
                            ? s.nothingToPay
                            : s.payoutLine(
                                owed.ordersCount,
                                percent == null
                                    ? AppFormat.money(context, owed.commission)
                                    : '${percent == percent.roundToDouble() ? percent.toInt() : percent}%'),
                        style: text.body.copyWith(color: ink),
                      ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: ink),
            ],
          ),
        ),
      ),
    );
  }
}

/// One thing to change, on a page of its own.
class _ShopSubPage extends StatelessWidget {
  const _ShopSubPage({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppTopBar(title: title, contentWidth: 640),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.screenHorizontal,
              AppSpacing.sm, AppSpacing.screenHorizontal, AppSpacing.xxl),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
                constraints: const BoxConstraints(
                    maxWidth: 640 - 2 * AppSpacing.screenHorizontal),
                child: child),
          ),
        ),
      );
}

class _DetailsPage extends ConsumerWidget {
  const _DetailsPage({required this.restaurant, required this.ownerId});

  final OwnerRestaurant restaurant;
  final String ownerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => _ShopSubPage(
        title: context.s.restaurant.detailsTitle,
        child: RestaurantDetailsForm(
          ownerId: ownerId,
          initial: restaurant,
          submitLabel: context.s.common.saveChanges,
          onSubmit: (input) async {
            try {
              await ref
                  .read(ownerRestaurantActionsProvider)
                  .updateDetails(restaurant.id, input);
              ref.invalidate(ownerRestaurantProvider(ownerId));
              if (context.mounted) {
                AppSnackbar.success(context, context.s.restaurant.detailsSaved);
              }
              return true;
            } catch (e) {
              if (context.mounted) AppSnackbar.error(context, e);
              return false;
            }
          },
        ),
      );
}

class _OfferPage extends ConsumerStatefulWidget {
  const _OfferPage({required this.restaurant, required this.ownerId});

  final OwnerRestaurant restaurant;
  final String ownerId;

  @override
  ConsumerState<_OfferPage> createState() => _OfferPageState();
}

class _OfferPageState extends ConsumerState<_OfferPage> {
  final _formKey = GlobalKey<FormState>();
  late final String _before = widget.restaurant.offer?.trim() ?? '';
  late final _offer = TextEditingController(text: _before);
  bool _saving = false;
  bool _saved = false;

  @override
  void dispose() {
    _offer.dispose();
    super.dispose();
  }

  Future<void> _save(String offer) async {
    if (_saving || !(_formKey.currentState?.validate() ?? false)) return;
    final s = context.s.restaurant;
    setState(() => _saving = true);
    try {
      await ref
          .read(ownerRestaurantActionsProvider)
          .setOffer(widget.restaurant.id, offer.isEmpty ? null : offer);
      ref.invalidate(ownerRestaurantProvider(widget.ownerId));
      if (!mounted) return;
      setState(() => _saved = true);
      AppSnackbar.success(
          context, offer.isEmpty ? s.offerRemoved : s.offerSaved);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).pop();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      AppSnackbar.error(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s.restaurant;
    return UnsavedChangesGuard(
      dirty: !_saved && _offer.text.trim() != _before,
      child: _ShopSubPage(
        title: s.offerField,
        child: Form(
          key: _formKey,
          onChanged: () => setState(() {}),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(s.offerPageHint, style: context.text.secondary),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                label: s.fieldOffer,
                hint: s.hintOffer,
                controller: _offer,
                maxLength: 60,
                validator: context.validators
                    .text(s.offerField, max: 60, optional: true),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: context.s.common.saveChanges,
                isLoading: _saving,
                onPressed: _offer.text.trim() == _before
                    ? null
                    : () => _save(_offer.text.trim()),
              ),
              if (_before.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                AppButton(
                  label: s.removeOffer,
                  variant: AppButtonVariant.text,
                  onPressed: _saving ? null : () => _save(''),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
