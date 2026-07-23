import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:uber_eats/core/theme/app_theme.dart';
import 'package:uber_eats/core/widgets/app_snackbar.dart';
import 'package:uber_eats/features/user/cart/domain/entities/cart.dart';
import 'package:uber_eats/features/user/cart/domain/entities/cart_item.dart';
import 'package:uber_eats/features/user/cart/domain/entities/user_cart.dart';
import 'package:uber_eats/features/user/cart/presentation/bloc/cart_bloc.dart';
import 'package:uber_eats/features/user/cart/presentation/bloc/cart_event.dart';
import 'package:uber_eats/features/user/cart/presentation/bloc/cart_state.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final _promoCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    // context.read<CartBloc>().add(CartStarted());
  }

  @override
  void dispose() {
    _promoCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDark ? AppColors.darkBg : AppColors.lightBg;
    final appBarColor = isDark ? AppColors.darkBg : AppColors.lightSurface;
    final primaryTextColor = isDark ? AppColors.textWhite : AppColors.textDark;

    return BlocConsumer<CartBloc, CartState>(
      listener: (context, state) {
        final String cartId = state.userCartData?.id ?? "";
        if (state.conflictPending != null) {
          _showConflictDialog(
            context,
            state.conflictPending!,
            state.userCartData?.id ?? "",
          );
        }

        if (state.status == CartStatus.failure && state.errorMessage != null) {
          AppSnackBar.show(
            context,
            state.errorMessage ?? "An error occurred",
            type: AppToastType.error,
            duration: const Duration(seconds: 8),
          );
        }
      },
      builder: (context, state) {
        if (state.status == CartStatus.loading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.status == CartStatus.failure || state.userCartData == null || state.cartSummary == null) {
          return const _EmptyCartView();
        }

        final userCart = state.userCartData!;

        for (final item in userCart.items ?? []) {
          print("${item.id} -> ${item.quantity},");
        }

        return Scaffold(
          backgroundColor: backgroundColor,
          appBar: AppBar(
            title: Text(
              state.userCartData!.items!.isEmpty
                  ? 'Your Cart'
                  : 'Your Cart (${state.userCartData!.items?.length})',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: primaryTextColor,
              ),
            ),
            backgroundColor: appBarColor,
            actions: [
              if (!state.isEmpty)
                TextButton(
                  onPressed: () =>
                      _confirmClear(context, state.userCartData?.id ?? ""),
                  child: const Text(
                    'Clear',
                    style: TextStyle(color: AppColors.error),
                  ),
                ),
            ],
          ),
          body: _CartBody(
            cart: userCart,
            cartSummary: state.cartSummary!,
            promoCtrl: _promoCtrl,
            promoError: state.promoError,
            isPromoLoading: state.isPromoLoading,
            isMutating: state.isMutating,
          ),
          bottomNavigationBar: state.isEmpty
              ? null
              : _CheckoutBar(
                  cart: state.userCartData!,
                  cartSummary: state.cartSummary!,
                  canCheckout: state.canCheckout,
                  isMutating: state.isMutating,
                ),
        );
      },
    );
  }

  void _showConflictDialog(
    BuildContext ctx,
    CartConflictPending conflict,
    String cartId,
  ) {
    showDialog<bool>(
      context: ctx,
      barrierDismissible: false, // user must make a choice
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Start a new cart?',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        content: Text(
          'Your cart has items from ${conflict.existingRestaurantName}. '
          'Adding this item will clear your current cart.',
          style: const TextStyle(height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              // User cancelled — clear the pending conflict from state
              ctx.read<CartBloc>().add(CartCleared(cartId));
              // Immediately re-fetch to restore state
              ctx.read<CartBloc>().add(CartStarted());
            },
            child: const Text('Keep current cart'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              // Step 4: clear cart
              ctx.read<CartBloc>().add(CartCleared(cartId));
              // Step 5: re-add the pending item
              ctx.read<CartBloc>().add(
                CartConflictResolved(
                  menuItemId: conflict.incomingMenuItemId,
                  restaurantId: conflict.incomingRestaurantId,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Start new cart'),
          ),
        ],
      ),
    );
  }

  void _confirmClear(BuildContext ctx, String cartId) {
    showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        backgroundColor: Theme.of(ctx).brightness == Brightness.dark
            ? AppColors.darkCard
            : AppColors.lightCard,
        title: const Text('Clear cart?'),
        content: const Text('All items will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              ctx.read<CartBloc>().add(CartCleared(cartId));
            },
            child: const Text('Clear', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _CartBody extends StatelessWidget {
  final UserCart cart;
  final CartSummary cartSummary;
  final TextEditingController promoCtrl;
  final String? promoError;
  final bool isPromoLoading;
  final bool isMutating;

  const _CartBody({
    required this.cart,
    required this.cartSummary,
    required this.promoCtrl,
    required this.promoError,
    required this.isPromoLoading,
    required this.isMutating,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ListView(
      padding: const EdgeInsets.only(bottom: 16),
      children: [
        // Restaurant label
        if (cart.restaurant?.name != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Row(
              children: [
                const Icon(
                  Icons.storefront_outlined,
                  size: 16,
                  color: AppColors.textGrey,
                ),
                const SizedBox(width: 6),
                Text(
                  cart.restaurant!.name ?? "",
                  style: const TextStyle(
                    color: AppColors.textGrey,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

        // Cart items
        ...?cart.items?.map(
          (item) => _CartItemTile(item: item, isDark: isDark),
        ),

        const SizedBox(height: 8),

        // Promo code input
        _PromoSection(
          ctrl: promoCtrl,
          promoCode: cart.promoCode,
          error: promoError,
          isLoading: isPromoLoading,
        ),

        const SizedBox(height: 12),

        // Order summary
        _OrderSummaryCard(summary: cartSummary, isDark: isDark),
      ],
    );
  }
}

// ── Cart item tile with quantity stepper ───────────────────────────────────────
class _CartItemTile extends StatelessWidget {
  final CartItem item;
  final bool isDark;

  const _CartItemTile({required this.item, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<CartBloc>();
    final cardColor = isDark ? AppColors.darkCard : AppColors.lightCard;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return Dismissible(
      key: Key(item.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => bloc.add(CartItemRemoved(item.id)),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: AppColors.error,
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          children: [
            // Thumbnail
            if (item.menuItem?.imageUrl != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: CachedNetworkImage(
                  imageUrl: item.menuItem!.imageUrl ?? "",
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => Container(
                    width: 60,
                    height: 60,
                    color: isDark ? AppColors.darkInput : AppColors.lightBg,
                    child: Icon(
                      Icons.fastfood,
                      color: isDark
                          ? AppColors.textGreyLight
                          : AppColors.textGrey,
                    ),
                  ),
                ),
              ),
            const SizedBox(width: 12),

            // Name + price snapshot note
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.menuItem!.name,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: isDark ? AppColors.textWhite : AppColors.textDark,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '₦${item.unitPrice.toStringAsFixed(2)} each',
                    style: const TextStyle(
                      color: AppColors.textGrey,
                      fontSize: 12,
                    ),
                  ),
                  if (item.notes != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      item.notes!,
                      style: const TextStyle(
                        color: AppColors.textGrey,
                        fontSize: 11,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Quantity stepper (capped at 20)
            _QuantityStepper(item: item, bloc: bloc, isDark: isDark),

            // Line total
            const SizedBox(width: 10),
            SizedBox(
              width: 56,
              child: Text(
                '₦${item.lineTotal.toStringAsFixed(2)}',
                textAlign: TextAlign.right,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuantityStepper extends StatelessWidget {
  final CartItem item;
  final CartBloc bloc;
  final bool isDark;

  const _QuantityStepper({
    required this.item,
    required this.bloc,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepBtn(
            icon: Icons.remove,
            onTap: () {
              item.quantity <= 1
                  ? bloc.add(CartItemRemoved(item.id))
                  : bloc.add(
                      CartItemQuantityChanged(
                        cartItemId: item.id,
                        ActionType: UpdateCartItemQualityAction.Decrease,
                      ),
                    );
            },
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              '${item.quantity}',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
          ),
          _StepBtn(
            icon: Icons.add,
            onTap: item.quantity >= 20
                ? null
                : () => bloc.add(
                    CartItemQuantityChanged(
                      cartItemId: item.id,
                      ActionType: UpdateCartItemQualityAction.Increase,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _StepBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _StepBtn({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 28,
      height: 32,
      alignment: Alignment.center,
      child: Icon(
        icon,
        size: 16,
        color: onTap == null ? Colors.white38 : Colors.white,
      ),
    ),
  );
}

class _PromoSection extends StatelessWidget {
  final TextEditingController ctrl;
  final String? promoCode;
  final String? error;
  final bool isLoading;

  const _PromoSection({
    required this.ctrl,
    required this.promoCode,
    required this.error,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bloc = context.read<CartBloc>();
    final cardColor = isDark ? AppColors.darkCard : AppColors.lightCard;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    if (promoCode != null) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.success.withOpacity(0.1),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.success.withOpacity(0.4)),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.local_offer_outlined,
              color: AppColors.success,
              size: 18,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                promoCode!,
                style: const TextStyle(
                  color: AppColors.success,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            GestureDetector(
              onTap: () =>
                  bloc.add(CartPromoRemoved(bloc.state.userCartData!.id ?? "")),
              child: const Icon(
                Icons.close,
                color: AppColors.success,
                size: 18,
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: ctrl,
                  textCapitalization: TextCapitalization.characters,
                  style: TextStyle(
                    color: isDark ? AppColors.textWhite : AppColors.textDark,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Promo code',
                    hintStyle: const TextStyle(color: AppColors.textGrey),
                    prefixIcon: const Icon(
                      Icons.local_offer_outlined,
                      size: 18,
                      color: AppColors.textGrey,
                    ),
                    filled: true,
                    fillColor: cardColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: error != null ? AppColors.error : borderColor,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: error != null ? AppColors.error : borderColor,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: error != null
                            ? AppColors.error
                            : AppColors.primary,
                      ),
                    ),
                    errorText: error,
                    errorStyle: const TextStyle(color: AppColors.error),
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: isLoading || ctrl.text.trim().isEmpty
                      ? null
                      : () => bloc.add(
                          CartPromoApplied(
                            bloc.state.userCartData!.id,
                            ctrl.text.trim(),
                          ),
                        ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    disabledBackgroundColor: AppColors.primary.withOpacity(0.4),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: isLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Apply',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OrderSummaryCard extends StatelessWidget {
  final CartSummary summary;
  final bool isDark;

  const _OrderSummaryCard({required this.summary, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final cardColor = isDark ? AppColors.darkCard : AppColors.lightCard;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final primaryTextColor = isDark ? AppColors.textWhite : AppColors.textDark;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Order Summary',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 15,
                color: primaryTextColor,
              ),
            ),
          ),
          const SizedBox(height: 12),
          _SummaryRow(
            'Subtotal',
            '₦${summary.subtotal.toStringAsFixed(2)}',
            isDark: isDark,
          ),
          _SummaryRow(
            'Delivery fee',
            '₦${summary.deliveryFee.toStringAsFixed(2)}',
            isDark: isDark,
          ),
          if (summary.promoDiscount > 0)
            _SummaryRow(
              'Promo discount',
              '-₦${summary.promoDiscount.toStringAsFixed(2)}',
              valueColor: AppColors.success,
              isDark: isDark,
            ),
          _SummaryRow(
            'Tax (8.5%)',
            '₦${summary.tax.toStringAsFixed(2)}',
            dimmed: true,
            isDark: isDark,
          ),
          Divider(height: 20, color: borderColor),
          _SummaryRow(
            'Total',
            '₦${summary.total.toStringAsFixed(2)}',
            isBold: true,
            fontSize: 16,
            isDark: isDark,
          ),

          // ── Minimum order warning ──────────────────────────────────────────
          if (!summary.meetMinimumOrder && summary.shortfallAmount != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.warning.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.warning.withOpacity(0.4)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline,
                    color: AppColors.warning,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Add ₦${summary.shortfallAmount!.toStringAsFixed(2)} more to meet the minimum order',
                      style: const TextStyle(
                        color: AppColors.warning,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final bool isBold;
  final bool dimmed;
  final double fontSize;
  final bool isDark;

  const _SummaryRow(
    this.label,
    this.value, {
    this.valueColor,
    this.isBold = false,
    this.dimmed = false,
    this.fontSize = 14,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final baseColor = dimmed
        ? AppColors.textGrey
        : (isDark ? AppColors.textWhite : AppColors.textDark);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: fontSize,
              color: dimmed ? AppColors.textGrey : baseColor,
              fontWeight: isBold ? FontWeight.w800 : FontWeight.normal,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
              color: valueColor ?? (isBold ? AppColors.primary : baseColor),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Checkout bottom bar ────────────────────────────────────────────────────────
class _CheckoutBar extends StatelessWidget {
  final UserCart cart;
  final CartSummary cartSummary;
  final bool canCheckout;
  final bool isMutating;

  const _CheckoutBar({
    required this.cart,
    required this.cartSummary,
    required this.canCheckout,
    required this.isMutating,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final barColor = isDark ? AppColors.darkBg : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        12,
        16,
        MediaQuery.of(context).padding.bottom + 12,
      ),
      decoration: BoxDecoration(
        color: barColor,
        border: Border(top: BorderSide(color: borderColor)),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton(
          onPressed: canCheckout && !isMutating
              ? () => context.push('/orders/${cart.id}')
              : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            disabledBackgroundColor: AppColors.primary.withOpacity(0.4),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: isMutating
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(
                  canCheckout
                      ? 'Order  ·  ₦${cartSummary.total.toStringAsFixed(2)}'
                      : 'Minimum order not met',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
        ),
      ),
    );
  }
}

// ── Empty cart ─────────────────────────────────────────────────────────────────
class _EmptyCartView extends StatelessWidget {
  const _EmptyCartView();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryTextColor = isDark ? AppColors.textWhite : AppColors.textDark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🛒', style: TextStyle(fontSize: 64)),
            const SizedBox(height: 16),
            Text(
              'Your cart is empty',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: primaryTextColor,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Add items from a restaurant to get started',
              style: TextStyle(color: AppColors.textGrey),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go('/home'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'Browse restaurants',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
