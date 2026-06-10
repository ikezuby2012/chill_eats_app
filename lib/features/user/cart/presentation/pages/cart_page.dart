import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:uber_eats/features/user/cart/domain/entities/cart.dart';
import 'package:uber_eats/features/user/cart/domain/entities/cart_item.dart';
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
    context.read<CartBloc>().add(CartStarted());
  }

  @override
  void dispose() {
    _promoCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocConsumer<CartBloc, CartState>(
      // ── Conflict dialog listener ─────────────────────────────────────────
      listener: (context, state) {
        if (state.conflictPending != null) {
          _showConflictDialog(context, state.conflictPending!);
        }
        if (state.status == CartStatus.failure && state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(state.errorMessage!),
            backgroundColor: Colors.red.shade700,
            behavior: SnackBarBehavior.floating,
          ));
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor:
          isDark ? const Color(0xFF111111) : const Color(0xFFF8F8F8),
          appBar: AppBar(
            title: Text(
              state.isEmpty
                  ? 'Your Cart'
                  : 'Your Cart (${state.cart.items.length})',
              style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : Colors.black87),
            ),
            backgroundColor:
            isDark ? const Color(0xFF1A1A1A) : Colors.white,
            actions: [
              if (!state.isEmpty)
                TextButton(
                  onPressed: () => _confirmClear(context),
                  child: const Text('Clear',
                      style: TextStyle(color: Colors.red)),
                ),
            ],
          ),
          body: state.status == CartStatus.loading
              ? const Center(child: CircularProgressIndicator())
              : state.isEmpty
              ? const _EmptyCartView()
              : _CartBody(
            cart:       state.cart,
            promoCtrl:  _promoCtrl,
            promoError: state.promoError,
            isPromoLoading: state.isPromoLoading,
            isMutating: state.isMutating,
          ),
          bottomNavigationBar: state.isEmpty
              ? null
              : _CheckoutBar(
            cart:        state.cart,
            canCheckout: state.canCheckout,
            isMutating:  state.isMutating,
          ),
        );
      },
    );
  }

  void _showConflictDialog(BuildContext ctx, CartConflictPending conflict) {
    showDialog<bool>(
      context: ctx,
      barrierDismissible: false, // user must make a choice
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Start a new cart?',
            style: TextStyle(fontWeight: FontWeight.w800)),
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
              ctx.read<CartBloc>().add(CartCleared());
              // Immediately re-fetch to restore state
              ctx.read<CartBloc>().add(CartStarted());
            },
            child: const Text('Keep current cart'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              // Step 4: clear cart
              ctx.read<CartBloc>().add(CartCleared());
              // Step 5: re-add the pending item
              ctx.read<CartBloc>().add(CartConflictResolved(
                menuItemId:   conflict.incomingMenuItemId,
                restaurantId: conflict.incomingRestaurantId,
              ));
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Start new cart'),
          ),
        ],
      ),
    );
  }

  void _confirmClear(BuildContext ctx) {
    showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        title: const Text('Clear cart?'),
        content: const Text('All items will be removed.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              ctx.read<CartBloc>().add(CartCleared());
            },
            child: const Text('Clear', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _CartBody extends StatelessWidget {
  final Cart cart;
  final TextEditingController promoCtrl;
  final String? promoError;
  final bool isPromoLoading;
  final bool isMutating;

  const _CartBody({
    required this.cart,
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
        if (cart.restaurantName != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Row(children: [
              const Icon(Icons.storefront_outlined, size: 16, color: Colors.grey),
              const SizedBox(width: 6),
              Text(cart.restaurantName!,
                  style: const TextStyle(color: Colors.grey, fontSize: 13)),
            ]),
          ),

        // Cart items
        ...cart.items.map((item) => _CartItemTile(item: item, isDark: isDark)),

        const SizedBox(height: 8),

        // Promo code input
        _PromoSection(
          ctrl:      promoCtrl,
          promoCode: cart.promoCode,
          error:     promoError,
          isLoading: isPromoLoading,
        ),

        const SizedBox(height: 12),

        // Order summary
        _OrderSummaryCard(summary: cart.summary, isDark: isDark),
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

    return Dismissible(
      key: Key(item.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => bloc.add(CartItemRemoved(item.id)),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: Colors.red,
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1C1C1C) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.withOpacity(0.1)),
        ),
        child: Row(children: [
          // Thumbnail
          if (item.imageUrl != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: CachedNetworkImage(
                imageUrl: item.imageUrl!,
                width: 60, height: 60, fit: BoxFit.cover,
                errorWidget: (_, __, ___) => Container(
                    width: 60, height: 60, color: const Color(0xFF2A2A2A),
                    child: const Icon(Icons.fastfood, color: Colors.white38)),
              ),
            ),
          const SizedBox(width: 12),

          // Name + price snapshot note
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(item.name,
                style: TextStyle(
                    fontWeight: FontWeight.w700, fontSize: 14,
                    color: isDark ? Colors.white : Colors.black87),
                maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 3),
            Text(
              '\$${item.unitPrice.toStringAsFixed(2)} each',
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
            if (item.notes != null) ...[
              const SizedBox(height: 2),
              Text(item.notes!,
                  style: const TextStyle(color: Colors.grey, fontSize: 11,
                      fontStyle: FontStyle.italic)),
            ],
          ])),

          // Quantity stepper (capped at 20)
          _QuantityStepper(item: item, bloc: bloc),

          // Line total
          const SizedBox(width: 10),
          SizedBox(
            width: 56,
            child: Text(
              '\$${item.lineTotal.toStringAsFixed(2)}',
              textAlign: TextAlign.right,
              style: const TextStyle(
                  color: Colors.blue, fontWeight: FontWeight.w800, fontSize: 14),
            ),
          ),
        ]),
      ),
    );
  }
}

class _QuantityStepper extends StatelessWidget {
  final CartItem item;
  final CartBloc bloc;
  const _QuantityStepper({required this.item, required this.bloc});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.blue,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        _StepBtn(
          icon: Icons.remove,
          // At qty 1, minus removes the item entirely
          onTap: () => item.quantity <= 1
              ? bloc.add(CartItemRemoved(item.id))
              : bloc.add(CartItemQuantityChanged(
              cartItemId: item.id, quantity: item.quantity - 1)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text('${item.quantity}',
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
        ),
        _StepBtn(
          icon: Icons.add,
          // PRD: stepper ceiling at 20
          onTap: item.quantity >= 20
              ? null
              : () => bloc.add(CartItemQuantityChanged(
              cartItemId: item.id, quantity: item.quantity + 1)),
        ),
      ]),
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
      width: 28, height: 32,
      alignment: Alignment.center,
      child: Icon(icon,
          size: 16,
          color: onTap == null ? Colors.white38 : Colors.white),
    ),
  );
}

// ── Promo code section ─────────────────────────────────────────────────────────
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
    final bloc   = context.read<CartBloc>();

    // Promo already applied
    if (promoCode != null) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.green.withOpacity(0.1),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.green.withOpacity(0.4)),
        ),
        child: Row(children: [
          const Icon(Icons.local_offer_outlined, color: Colors.green, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(promoCode!,
                style: const TextStyle(
                    color: Colors.green, fontWeight: FontWeight.w700)),
          ),
          GestureDetector(
            onTap: () => bloc.add(CartPromoRemoved()),
            child: const Icon(Icons.close, color: Colors.green, size: 18),
          ),
        ]),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: TextField(
              controller: ctrl,
              textCapitalization: TextCapitalization.characters,
              decoration: InputDecoration(
                hintText: 'Promo code',
                prefixIcon: const Icon(Icons.local_offer_outlined, size: 18),
                filled: true,
                fillColor: isDark ? const Color(0xFF1C1C1C) : Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: error != null ? Colors.red : Colors.grey.withOpacity(0.3),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: error != null ? Colors.red : Colors.grey.withOpacity(0.2),
                  ),
                ),
                errorText: error,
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
                  : () => bloc.add(CartPromoApplied(ctrl.text.trim())),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: isLoading
                  ? const SizedBox(width: 18, height: 18,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white))
                  : const Text('Apply', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ),
        ]),
      ]),
    );
  }
}

// ── Order summary card ─────────────────────────────────────────────────────────
class _OrderSummaryCard extends StatelessWidget {
  final CartSummary summary;
  final bool isDark;
  const _OrderSummaryCard({required this.summary, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C1C) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
      ),
      child: Column(children: [
        const Align(
          alignment: Alignment.centerLeft,
          child: Text('Order Summary',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        ),
        const SizedBox(height: 12),
        _SummaryRow('Subtotal',      '\$${summary.subtotal.toStringAsFixed(2)}'),
        _SummaryRow('Delivery fee',  '\$${summary.deliveryFee.toStringAsFixed(2)}'),
        if (summary.discount > 0)
          _SummaryRow('Promo discount',
              '-\$${summary.discount.toStringAsFixed(2)}',
              valueColor: Colors.green),
        _SummaryRow('Tax (8.5%)',    '\$${summary.tax.toStringAsFixed(2)}',
            dimmed: true),
        const Divider(height: 20),
        _SummaryRow('Total',
            '\$${summary.total.toStringAsFixed(2)}',
            isBold: true, fontSize: 16),

        // ── Minimum order warning ──────────────────────────────────────────
        // PRD: MeetsMinimumOrder flag — show shortfall when false
        if (!summary.meetsMinimumOrder && summary.shortfallAmount != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.orange.withOpacity(0.4)),
            ),
            child: Row(children: [
              const Icon(Icons.info_outline, color: Colors.orange, size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Add \$${summary.shortfallAmount!.toStringAsFixed(2)} more to meet the minimum order',
                  style: const TextStyle(
                      color: Colors.orange, fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
            ]),
          ),
        ],
      ]),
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

  const _SummaryRow(this.label, this.value, {
    this.valueColor,
    this.isBold  = false,
    this.dimmed  = false,
    this.fontSize = 14,
  });

  @override
  Widget build(BuildContext context) {
    final base = dimmed ? Colors.grey : null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(children: [
        Text(label, style: TextStyle(fontSize: fontSize, color: base,
            fontWeight: isBold ? FontWeight.w800 : FontWeight.normal)),
        const Spacer(),
        Text(value, style: TextStyle(
            fontSize: fontSize, fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
            color: valueColor ?? base)),
      ]),
    );
  }
}

// ── Checkout bottom bar ────────────────────────────────────────────────────────
class _CheckoutBar extends StatelessWidget {
  final Cart cart;
  final bool canCheckout; // PRD: false when !meetsMinimumOrder
  final bool isMutating;

  const _CheckoutBar({
    required this.cart,
    required this.canCheckout,
    required this.isMutating,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(16, 12, 16, MediaQuery.of(context).padding.bottom + 12),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF1A1A1A) : Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.withOpacity(0.15))),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton(
          // PRD: disabled when !meetsMinimumOrder
          onPressed: canCheckout && !isMutating
              ? () => context.push('/checkout/${cart.id}')
              : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            disabledBackgroundColor: Colors.blue.withOpacity(0.4),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          child: isMutating
              ? const SizedBox(width: 22, height: 22,
              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : Text(
            canCheckout
                ? 'Checkout  ·  \$${cart.summary.total.toStringAsFixed(2)}'
                : 'Minimum order not met',
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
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
  Widget build(BuildContext context) => Center(
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Text('🛒', style: TextStyle(fontSize: 64)),
      const SizedBox(height: 16),
      const Text('Your cart is empty',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
      const SizedBox(height: 6),
      const Text('Add items from a restaurant to get started',
          style: TextStyle(color: Colors.grey)),
      const SizedBox(height: 24),
      ElevatedButton(
        onPressed: () => context.go('/home'),
        style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue, foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
        child: const Text('Browse restaurants',
            style: TextStyle(fontWeight: FontWeight.w700)),
      ),
    ]),
  );
}
