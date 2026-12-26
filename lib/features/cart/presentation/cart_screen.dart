import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/l10n/s.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_snackbar.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/app_top_bar.dart';
import '../../../shared/widgets/empty_state_view.dart';
import '../../../shared/widgets/offline_banner.dart';
import '../../address/application/address_provider.dart';
import '../../address/domain/models/address_model.dart';
import '../../auth/application/auth_provider.dart';
import '../../orders/application/order_provider.dart';
import '../../payments/application/coupon_provider.dart';
import '../../payments/domain/models/coupon_model.dart';
import '../application/cart_notifier.dart';
import '../application/delivery_fee_provider.dart';
import 'widgets/bill_details.dart';
import 'widgets/cart_group.dart';
import 'widgets/cart_line.dart';
import 'widgets/coupon_line.dart';
import 'widgets/delivery_address_line.dart';
import 'widgets/empty_cart_dialog.dart';
import '../../../shared/widgets/busy_overlay.dart';
import '../../../core/utils/word_limit.dart';

const double _pageWidth = 640;

class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  final _formKey = GlobalKey<FormState>();
  final _notesCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _couponCtrl = TextEditingController();

  /// Saved address the user picked; null = default (first) saved address.
  String? _pickedAddressId;

  /// The user chose "Type a different address".
  bool _typeOwnAddress = false;
  bool _noteOpen = false;
  bool _couponOpen = false;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _couponCtrl.addListener(_clearCouponError);
  }

  void _clearCouponError() {
    if (ref.read(couponValidationProvider).hasError) {
      ref.read(couponValidationProvider.notifier).clear();
    }
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    _addressCtrl.dispose();
    _couponCtrl.dispose();
    super.dispose();
  }

  List<AddressModel> _savedAddresses(String? userId) => userId == null
      ? const []
      : (ref.watch(addressListProvider(userId)).valueOrNull ?? const []);

  AddressModel? _selectedAddress(List<AddressModel> saved) {
    if (_typeOwnAddress || saved.isEmpty) return null;
    for (final a in saved) {
      if (a.id == _pickedAddressId) return a;
    }
    return saved.first; // list is ordered default-first
  }

  Future<void> _confirmClear() async {
    final ok = await confirmEmptyCart(context, ref.read(cartNotifierProvider));
    if (!ok || !mounted) return;
    ref.read(cartNotifierProvider.notifier).clearCart();
    ref.read(couponValidationProvider.notifier).clear();
  }

  Future<void> _applyCoupon(double subtotal) async {
    final s = context.s.customer;
    final code = _couponCtrl.text.trim();
    if (code.isEmpty) {
      AppSnackbar.warning(context, s.couponEnterCode);
      return;
    }
    final user = ref.read(authStateProvider).valueOrNull;
    if (user == null) {
      context.push(RouteNames.login);
      return;
    }
    FocusScope.of(context).unfocus();
    await ref
        .read(couponValidationProvider.notifier)
        .validateCoupon(code: code, orderTotal: subtotal, customerId: user.id);
  }

  void _removeCoupon() {
    ref.read(couponValidationProvider.notifier).clear();
    _couponCtrl.clear();
    AppSnackbar.info(context, context.s.customer.couponRemoved);
  }

  Future<void> _checkout(double discount, CouponModel? coupon) async {
    if (_submitting) return;
    final user = ref.read(authStateProvider).valueOrNull;
    if (user == null) {
      context.push(RouteNames.login);
      return;
    }

    // Resolve the delivery address: a saved one (validated too) or typed.
    final selected = _selectedAddress(
        ref.read(addressListProvider(user.id)).valueOrNull ?? const []);
    String address;
    if (selected != null) {
      address = DeliveryAddressLine.addressText(context, selected);
      if (context.validators.address(address) != null) {
        // Saved address is unusable — let the user fix it as text.
        setState(() {
          _typeOwnAddress = true;
          _addressCtrl.text = address;
        });
        WidgetsBinding.instance
            .addPostFrameCallback((_) => _formKey.currentState?.validate());
        return;
      }
    } else {
      address = _addressCtrl.text.trim();
    }
    // Validates the typed address (when shown) and the note.
    final wrong = _formKey.currentState?.validateGranularly() ?? const {};
    if (wrong.isNotEmpty) {
      await Scrollable.ensureVisible(wrong.first.context,
          alignment: 0.3, duration: AppMotion.normal, curve: AppMotion.curve);
      return;
    }

    setState(() => _submitting = true);
    final cartNotifier = ref.read(cartNotifierProvider.notifier);
    final couponNotifier = ref.read(couponValidationProvider.notifier);
    try {
      final cart = ref.read(cartNotifierProvider);
      final orders = await ref.read(placeOrderProvider.notifier).placeOrder(
            cart: cart,
            customerId: user.id,
            deliveryAddress: address,
            deliveryLat: selected?.latitude,
            deliveryLng: selected?.longitude,
            couponId: coupon?.id,
            notes:
                _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
          );
      if (orders == null || orders.isEmpty) {
        if (mounted) {
          AppSnackbar.error(context, ref.read(placeOrderProvider).error);
        }
        return;
      }

      // The order exists now, so empty the cart even if this screen is gone.
      cartNotifier.clearCart();
      couponNotifier.clear();
      if (!mounted) return;
      final router = GoRouter.of(context);
      final orderAmounts = <String, double>{
        for (final o in orders) o.id: o.totalAmount,
      };
      // The order takes the place of the cart, so that Back from the payment
      // shows the order that waits for it and not an empty cart.
      context.pushReplacement(orders.length == 1
          ? '${RouteNames.orderDetail}/${orders.first.id}'
          : RouteNames.orders);
      router.push(RouteNames.payment, extra: {'orderAmounts': orderAmounts});
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) =>
      BusyOverlay(busy: _submitting, child: _buildBusyContent(context));

  Widget _buildBusyContent(BuildContext context) {
    final p = context.palette;
    final s = context.s.customer;
    final cart = ref.watch(cartNotifierProvider);
    final authAsync = ref.watch(authStateProvider);
    final user = authAsync.valueOrNull;
    final placing = ref.watch(placeOrderProvider).isLoading || _submitting;
    ref.listen(cartNotifierProvider, (_, next) {
      ref
          .read(couponValidationProvider.notifier)
          .checkMinimum(next.totalAmount);
    });
    final couponState = ref.watch(couponValidationProvider);
    final appliedCoupon = couponState.valueOrNull;

    final subtotal = cart.totalAmount;
    final discount = appliedCoupon?.calculateDiscount(subtotal) ?? 0;
    final bill = BillDetails(
      subtotal: subtotal.round(),
      deliveryFee:
          (cart.groups.length * ref.watch(estimatedDeliveryFeeProvider))
              .round(),
      discount: discount.round(),
      orderCount: cart.groups.length,
    );

    Widget body;
    Widget? bottom;
    if (cart.isEmpty) {
      body = AppEmptyState(
        icon: Icons.shopping_bag_outlined,
        title: s.emptyCartTitle,
        subtitle: s.emptyCartBody,
        action: AppButton(
          label: s.backToHome,
          expand: false,
          leadingIcon: Icons.storefront_outlined,
          onPressed: () => context.go(RouteNames.home),
        ),
      );
    } else if (user == null && !authAsync.isLoading) {
      body = AppEmptyState(
        icon: Icons.lock_outline_rounded,
        title: s.loginToOrderTitle,
        subtitle: s.loginToOrderBody,
        action: AppButton(
          label: context.s.common.login,
          expand: false,
          onPressed: () => context.push(RouteNames.login),
        ),
      );
    } else {
      final saved = _savedAddresses(user?.id);
      final selected = _selectedAddress(saved);
      final line = Divider(height: 1, color: p.border);
      body = Form(
        key: _formKey,
        // Not a lazy list: every field must exist when the form is checked.
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.screenHorizontal, 0,
              AppSpacing.screenHorizontal, AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (cart.groups.length > 1) ...[
                Text(s.multiRestaurantNote(cart.groups.length),
                    style: context.text.secondary),
                const SizedBox(height: AppSpacing.md),
              ],
              for (final group in cart.groups)
                CartGroup(key: ValueKey(group.restaurantId), group: group),
              line,
              DeliveryAddressLine(
                userId: user?.id,
                controller: _addressCtrl,
                selectedId: selected?.id,
                onChoice: (choice) => setState(() {
                  _typeOwnAddress = choice.typeAnother;
                  _pickedAddressId = choice.address?.id;
                }),
              ),
              line,
              if (_noteOpen)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                  child: AppTextField(
                    label: s.addNote,
                    hint: s.notesHint,
                    controller: _notesCtrl,
                    autofocus: true,
                    maxLines: 3,
                    minLines: 1,
                    maxLength: noteLetters,
                    maxWords: noteWords,
                    textCapitalization: TextCapitalization.sentences,
                    validator:
                        context.validators.note(s.notesField, optional: true),
                  ),
                )
              else
                CartLine(
                  icon: Icons.sticky_note_2_outlined,
                  title: s.addNote,
                  onTap: () => setState(() => _noteOpen = true),
                ),
              line,
              CouponLine(
                controller: _couponCtrl,
                applied: appliedCoupon,
                estimatedDiscount: discount,
                isOpen: _couponOpen,
                isLoading: couponState.isLoading,
                error: couponState.hasError ? couponState.error : null,
                onOpen: () => setState(() => _couponOpen = true),
                onApply: () => _applyCoupon(subtotal),
                onRemove: _removeCoupon,
              ),
              line,
              const SizedBox(height: 14),
              bill,
            ],
          ),
        ),
      );
      bottom = DecoratedBox(
        decoration: BoxDecoration(
            color: p.surface, border: Border(top: BorderSide(color: p.border))),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.screenHorizontal, 14,
                AppSpacing.screenHorizontal, 18),
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                    maxWidth: _pageWidth - 2 * AppSpacing.screenHorizontal),
                child: AppButton(
                  label: s.placeOrder(AppFormat.money(context, bill.total)),
                  isLoading: placing,
                  onPressed:
                      placing ? null : () => _checkout(discount, appliedCoupon),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: p.background,
      appBar: AppTopBar(
        title: s.cartTitle,
        large: true,
        contentWidth: _pageWidth,
        actions: [
          if (!cart.isEmpty)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.sm),
              child: TextButton(
                style: TextButton.styleFrom(
                    foregroundColor: p.textSecondary,
                    textStyle: context.text.labelLarge),
                onPressed: placing ? null : _confirmClear,
                child: Text(s.emptyCart),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          const OfflineBanner(),
          Expanded(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _pageWidth),
                  child: body),
            ),
          ),
        ],
      ),
      bottomNavigationBar: bottom,
    );
  }
}
