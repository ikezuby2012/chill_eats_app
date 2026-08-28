import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uber_eats/core/theme/app_theme.dart';
import 'package:uber_eats/core/utils/extension.dart';
import 'package:uber_eats/core/widgets/app_loader.dart';
import 'package:uber_eats/core/widgets/app_snackbar.dart';
import 'package:uber_eats/features/user/checkout/presentation/bloc/payment_bloc.dart';
import 'package:uber_eats/features/user/checkout/presentation/bloc/payment_event.dart';
import 'package:uber_eats/features/user/checkout/presentation/bloc/payment_state.dart';
import 'package:uber_eats/features/user/checkout/presentation/pages/monnify_web_view.dart';
import 'package:uber_eats/features/user/home/presentation/widget/restaurant_page_loading.dart';
import 'package:uber_eats/features/user/orders/presentation/bloc/order_bloc.dart';

// ---------------------------------------------------------------------------
// Payment method model
// ---------------------------------------------------------------------------

enum PaymentMethodType { monnify, card, bankTransfer, wallet, cashOnDelivery }

class PaymentMethod {
  const PaymentMethod({
    required this.type,
    required this.title,
    required this.subtitle,
    this.isRecommended = false,
    this.isDisabled = false,
  });

  final PaymentMethodType type;
  final String title;
  final String subtitle;
  final bool isRecommended;
  final bool isDisabled;
}

const _paymentMethods = [
  PaymentMethod(
    type: PaymentMethodType.monnify,
    title: 'Monnify',
    subtitle: 'Pay securely with Monnify',
    isRecommended: true,
  ),
  PaymentMethod(
    type: PaymentMethodType.card,
    title: 'Debit/Credit Card',
    subtitle: 'Visa, Mastercard and other cards',
    isDisabled: true,
  ),
  PaymentMethod(
    type: PaymentMethodType.bankTransfer,
    title: 'Bank Transfer',
    subtitle: 'Transfer directly from your bank',
    isDisabled: true,
  ),
  PaymentMethod(
    type: PaymentMethodType.cashOnDelivery,
    title: 'Cash on Delivery',
    subtitle: 'Pay with cash when your order arrives',
    isDisabled: true,
  ),
];

// ---------------------------------------------------------------------------
// Bottom sheet — choose payment method
// ---------------------------------------------------------------------------

class PaymentMethodBottomSheet extends StatefulWidget {
  const PaymentMethodBottomSheet({
    super.key,
    this.initialSelection = PaymentMethodType.monnify,
    this.onSelected,
  });

  final PaymentMethodType initialSelection;
  final ValueChanged<PaymentMethodType>? onSelected;

  static Future<PaymentMethodType?> show(
    BuildContext context, {
    PaymentMethodType initial = PaymentMethodType.monnify,
  }) {
    return showModalBottomSheet<PaymentMethodType>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => PaymentMethodBottomSheet(
        initialSelection: initial,
        onSelected: (v) => Navigator.of(context).pop(v),
      ),
    );
  }

  @override
  State<PaymentMethodBottomSheet> createState() =>
      _PaymentMethodBottomSheetState();
}

class _PaymentMethodBottomSheetState extends State<PaymentMethodBottomSheet> {
  late PaymentMethodType _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialSelection;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Theme alignment updates
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final bg = isDark ? AppColors.darkBg : AppColors.lightBg;
    final textPrimary = isDark ? AppColors.textWhite : AppColors.textDark;
    final textSecondary = AppColors.textGrey;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return DraggableScrollableSheet(
      initialChildSize: 0.82,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (_, controller) {
        return Container(
          decoration: BoxDecoration(
            color: surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              // Drag handle
              Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 4),
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 8, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Choose payment method',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(Icons.close, color: textPrimary, size: 22),
                    ),
                  ],
                ),
              ),
              // List of methods
              Expanded(
                child: ListView(
                  controller: controller,
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  children: [
                    ..._paymentMethods.map(
                      (method) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _PaymentOptionTile(
                          method: method,
                          isSelected: _selected == method.type,
                          onTap: method.isDisabled
                              ? () {
                                  AppSnackBar.show(
                                    context,
                                    "Payment Method unavailable at the moment",
                                    type: AppToastType.warning,
                                    duration: const Duration(seconds: 6),
                                  );
                                }
                              : () {
                                  setState(() => _selected = method.type);
                                  widget.onSelected?.call(method.type);
                                },
                          isDark: isDark,
                          textPrimary: textPrimary,
                          textSecondary: textSecondary,
                          border: border,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    _SecureFooter(
                      bg: bg,
                      textPrimary: textPrimary,
                      textSecondary: textSecondary,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PaymentOptionTile extends StatelessWidget {
  const _PaymentOptionTile({
    required this.method,
    required this.isSelected,
    required this.onTap,
    required this.isDark,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
  });

  final PaymentMethod method;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isDark;
  final Color textPrimary;
  final Color textSecondary;
  final Color border;

  @override
  Widget build(BuildContext context) {
    final tileBg = isSelected
        ? (isDark ? AppColors.darkCard : AppColors.lightCard)
        : Colors.transparent;
    final tileBorder = isSelected ? AppColors.primary : border;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: tileBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: tileBorder, width: isSelected ? 1.5 : 1),
        ),
        child: Row(
          children: [
            _PaymentIcon(type: method.type, isDark: isDark),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        method.title,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: textPrimary,
                        ),
                      ),
                      if (method.isRecommended) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.darkBg
                                : AppColors.lightBg,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: AppColors.primary.withOpacity(0.3),
                            ),
                          ),
                          child: const Text(
                            'Recommended',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ] else ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.darkBg
                                : AppColors.lightBg,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: AppColors.primary.withOpacity(0.3),
                            ),
                          ),
                          child: const Text(
                            'Coming Soon',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textGreyLight,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    method.subtitle,
                    style: TextStyle(fontSize: 13, color: textSecondary),
                  ),
                ],
              ),
            ),
            _RadioIndicator(isSelected: isSelected),
          ],
        ),
      ),
    );
  }
}

class _PaymentIcon extends StatelessWidget {
  const _PaymentIcon({required this.type, required this.isDark});

  final PaymentMethodType type;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    switch (type) {
      case PaymentMethodType.monnify:
        return Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Center(
            child: Text(
              ':.',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w900,
                letterSpacing: -2,
              ),
            ),
          ),
        );
      case PaymentMethodType.card:
        return SizedBox(
          width: 46,
          height: 46,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _CardBadge(color: const Color(0xFFEB001B), offset: 0),
              _CardBadge(color: const Color(0xFF1A1F71), offset: -8),
            ],
          ),
        );
      case PaymentMethodType.bankTransfer:
        return _IconCircle(
          icon: Icons.account_balance_outlined,
          isDark: isDark,
        );
      case PaymentMethodType.wallet:
        return _IconCircle(
          icon: Icons.account_balance_wallet_outlined,
          isDark: isDark,
          color: AppColors.primary,
        );
      case PaymentMethodType.cashOnDelivery:
        return _IconCircle(
          icon: Icons.payments_outlined,
          isDark: isDark,
          color: AppColors.success,
        );
    }
  }
}

class _CardBadge extends StatelessWidget {
  const _CardBadge({required this.color, required this.offset});

  final Color color;
  final double offset;

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: Offset(offset, 0),
      child: Container(
        width: 28,
        height: 18,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
    );
  }
}

class _IconCircle extends StatelessWidget {
  const _IconCircle({required this.icon, required this.isDark, this.color});

  final IconData icon;
  final bool isDark;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final bg = isDark ? AppColors.darkCard : AppColors.lightBg;
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: Icon(
        icon,
        color: color ?? (isDark ? AppColors.textWhite : AppColors.textDark),
        size: 22,
      ),
    );
  }
}

// ── Radio Selection Indicator ──────────────────────────────────────────────────
class _RadioIndicator extends StatelessWidget {
  const _RadioIndicator({required this.isSelected});

  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isSelected ? AppColors.primary : AppColors.textGrey,
          width: isSelected ? 6 : 2,
        ),
      ),
    );
  }
}

// ── Secure Footer Block ────────────────────────────────────────────────────────
class _SecureFooter extends StatelessWidget {
  const _SecureFooter({
    required this.bg,
    required this.textPrimary,
    required this.textSecondary,
  });

  final Color bg;
  final Color textPrimary;
  final Color textSecondary;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(Icons.security, color: AppColors.primary, size: 28),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '100% Secure Payment',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Your payment information is encrypted and safe with us.',
                  style: TextStyle(fontSize: 13, color: textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Full payment screen
// ---------------------------------------------------------------------------

class CreatePaymentScreen extends StatefulWidget {
  const CreatePaymentScreen({
    super.key,
    required this.orderId,
    this.selectedMethod = PaymentMethodType.monnify,
  });

  final String orderId;
  final PaymentMethodType selectedMethod;

  @override
  State<CreatePaymentScreen> createState() => _CreatePaymentScreenState();
}

class _CreatePaymentScreenState extends State<CreatePaymentScreen> {
  late PaymentMethodType _method;

  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _descController;

  @override
  void initState() {
    super.initState();
    _method = widget.selectedMethod;

    _emailController = TextEditingController();
    _phoneController = TextEditingController();
    _descController = TextEditingController();

    context.read<OrderBloc>().add(GetOrderInfoEvent(widget.orderId));
  }

  @override
  void dispose() {
    _emailController.dispose();
    _phoneController.dispose();
    _descController.dispose();

    super.dispose();
  }

  String _fmt(double v) => v.toString().replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+$)'),
    (m) => '${m[1]},',
  );

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bg = isDark ? AppColors.darkBg : AppColors.lightBg;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final textPrimary = isDark ? AppColors.textWhite : AppColors.textDark;
    final textSecondary = AppColors.textGrey;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    final currentMethod = _paymentMethods.firstWhere((m) => m.type == _method);

    final paymentLoading = context.select<PaymentBloc, bool>(
      (bloc) => bloc.state.status == PaymentStatus.loading,
    );

    return MultiBlocListener(
      listeners: [
        BlocListener<PaymentBloc, PaymentState>(
          listenWhen: (prev, curr) => prev.status != curr.status,
          listener: (context, state) {
            print("Payment listener fired");
            print("Payment status: ${state.status}");

            if (state.status == PaymentStatus.success) {
              print("PAYMENT SUCCESS");
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => BlocProvider.value(
                    value: context.read<PaymentBloc>(),
                    child: MonnifyWebView(
                      checkoutUrl: state.intent!.checkoutLink!,
                      paymentReference: state.intent!.gatewayReference,
                    ),
                  ),
                ),
              );
              return;
            }

            if (state.status == PaymentStatus.failure) {
              AppSnackBar.show(
                context,
                state.errorMessage ?? "Unable to process payment",
                type: AppToastType.error,
                duration: const Duration(seconds: 8),
              );
            }
          },
        ),
      ],
      child: BlocConsumer<OrderBloc, OrderState>(
        listener: (context, orderState) {
          if (orderState.createdOrder != null) {
            final order = orderState.createdOrder!;
            if (_emailController.text.isEmpty) {
              _emailController.text = order.contactEmail ?? '';
            }
            if (_phoneController.text.isEmpty) {
              _phoneController.text = order.contactPhone ?? '';
            }
            if (_descController.text.isEmpty) {
              _descController.text = 'ChillEats Order #${order.orderCode}';
            }
          }
        },
        builder: (context, orderState) {
          if (orderState.status == OrderSubmissionStatus.failure) {
            return Scaffold(
              backgroundColor: isDark
                  ? AppColors.darkBg
                  : const Color(0xFF111111),
              body: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.white54,
                      size: 40,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      orderState.errorMessage ?? "Something went wrong",
                      style: const TextStyle(color: Colors.white),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () {
                        context.read<OrderBloc>().add(
                          GetOrderInfoEvent(widget.orderId),
                        );
                      },
                      child: const Text("Retry"),
                    ),
                  ],
                ),
              ),
            );
          }

          if (orderState.createdOrder == null) {
            return const RestaurantPageLoading();
          }

          final order = orderState.createdOrder!;
          final subtotal = order.subTotal ?? 0;
          final deliveryFee = order.deliveryFee ?? 0;
          final serviceFee = 0;
          final discount = order.discount ?? 0;
          final total =
              order.total ?? (subtotal + deliveryFee + serviceFee - discount);

          return Stack(
            children: [
              Scaffold(
                backgroundColor: bg,
                appBar: AppBar(
                  backgroundColor: surface,
                  elevation: 0,
                  scrolledUnderElevation: 0,
                  leading: IconButton(
                    icon: Icon(Icons.arrow_back, color: textPrimary),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  title: Text(
                    'Payment',
                    style: TextStyle(
                      color: textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  centerTitle: false,
                  bottom: PreferredSize(
                    preferredSize: const Size.fromHeight(32),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.lock_outline,
                            color: AppColors.success,
                            size: 15,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'All payments are secure and encrypted',
                            style: TextStyle(
                              fontSize: 12,
                              color: textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                body: ListView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  children: [
                    // Selected method Card
                    _Card(
                      surface: surface,
                      border: border,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Selected method',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: textPrimary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.darkCard
                                  : AppColors.lightCard,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.primary,
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              children: [
                                _PaymentIcon(type: _method, isDark: isDark),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        currentMethod.title,
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        currentMethod.subtitle,
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () async {
                                    final result =
                                        await PaymentMethodBottomSheet.show(
                                          context,
                                          initial: _method,
                                        );
                                    if (result != null)
                                      setState(() => _method = result);
                                  },
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.check_circle,
                                        color: AppColors.primary,
                                        size: 18,
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        'Change',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Order Summary Card
                    _Card(
                      surface: surface,
                      border: border,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Order summary',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: textPrimary,
                            ),
                          ),
                          const SizedBox(height: 14),
                          _SummaryRow(
                            label: 'Subtotal',
                            value: '\u20a6${_fmt(subtotal)}',
                            textPrimary: textPrimary,
                            textSecondary: textSecondary,
                          ),
                          const SizedBox(height: 10),
                          _SummaryRow(
                            label: 'Delivery fee',
                            value: '\u20a6${_fmt(deliveryFee)}',
                            showInfo: true,
                            textPrimary: textPrimary,
                            textSecondary: textSecondary,
                          ),
                          const SizedBox(height: 10),
                          _SummaryRow(
                            label: 'Service fee',
                            value: '\u20a6${_fmt(serviceFee.toDouble())}',
                            showInfo: true,
                            textPrimary: textPrimary,
                            textSecondary: textSecondary,
                          ),
                          const SizedBox(height: 10),
                          _SummaryRow(
                            label: 'Promo discount',
                            labelColor: AppColors.primary,
                            value: '-\u20a6${_fmt(discount)}',
                            valueColor: AppColors.primary,
                            textPrimary: textPrimary,
                            textSecondary: textSecondary,
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Divider(color: border, height: 1),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Total payable',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: textPrimary,
                                ),
                              ),
                              Text(
                                '\u20a6${_fmt(total)}',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Redirect details summary info box
                    _Card(
                      surface: surface,
                      border: border,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Pay with ${currentMethod.title}',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'You will be redirected to ${currentMethod.title} to complete your payment',
                            style: TextStyle(
                              fontSize: 13,
                              color: textSecondary,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.darkCard
                                  : AppColors.lightBg,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.security,
                                  color: AppColors.primary,
                                  size: 26,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Safe, secure and trusted',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        'Your payment is protected by ${currentMethod.title}\'s secure payment gateway.',
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Customer Information form Card
                    _Card(
                      surface: surface,
                      border: border,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Customer information',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: textPrimary,
                            ),
                          ),
                          const SizedBox(height: 14),
                          _InfoField(
                            label: 'Email address',
                            controller: _emailController,
                            icon: Icons.mail_outline,
                            isDark: isDark,
                            textPrimary: textPrimary,
                            textSecondary: textSecondary,
                            border: border,
                            showEdit: false,
                          ),
                          const SizedBox(height: 12),
                          _InfoField(
                            label: 'Phone number',
                            controller: _phoneController,
                            icon: Icons.phone_outlined,
                            isDark: isDark,
                            textPrimary: textPrimary,
                            textSecondary: textSecondary,
                            border: border,
                            showEdit: false,
                          ),
                          const SizedBox(height: 12),
                          _InfoField(
                            label: 'Payment description',
                            controller: _descController,
                            icon: Icons.receipt_outlined,
                            isDark: isDark,
                            textPrimary: textPrimary,
                            textSecondary: textSecondary,
                            border: border,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Notice banner with adaptive coloring for warnings (No hardcoded styles)
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.warning.withOpacity(
                          isDark ? 0.15 : 0.08,
                        ),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.warning.withOpacity(
                            isDark ? 0.4 : 0.3,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.access_time,
                            color: AppColors.warning,
                            size: 22,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'You will be redirected to ${currentMethod.title}',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'Click the button below to continue to our secure payment gateway.',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Action Button
                    SizedBox(
                      height: 56,
                      child: ElevatedButton(
                        onPressed: () {
                          final orderId = orderState.createdOrder?.id;
                          print(orderId);
                          if (orderId.isNotNullOrEmpty) {
                            context.read<PaymentBloc>().add(
                              PaymentCreateIntentEvent(orderId: orderId!),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.lock_outline, size: 18),
                            const SizedBox(width: 10),
                            Text(
                              'Continue to ${currentMethod.title} \u2022 \u20a6${_fmt(total)}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Terms & Privacy Agreement Footer text
                    RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        style: TextStyle(fontSize: 12, color: textSecondary),
                        children: [
                          const TextSpan(text: 'By continuing, you agree to '),
                          TextSpan(
                            text: "${currentMethod.title}'s ",
                            style: TextStyle(
                              color: textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const TextSpan(text: 'Terms of Service'),
                          const TextSpan(text: ' and '),
                          const TextSpan(
                            text: 'Privacy Policy',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const TextSpan(text: '.'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),

              if (paymentLoading) ...[
                AppLoader.overlay(label: "Processing Payment..."),
              ],
            ],
          );
        },
      ),
    );
  }
}

// ── Shared Card Wrapper Component ─────────────────────────────────────────────
class _Card extends StatelessWidget {
  const _Card({
    required this.child,
    required this.surface,
    required this.border,
  });

  final Widget child;
  final Color surface;
  final Color border;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: child,
    );
  }
}

class _InfoField extends StatelessWidget {
  const _InfoField({
    super.key,
    required this.label,
    required this.controller,
    required this.icon,
    required this.isDark,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    this.showEdit = false,
    this.onEditPressed,
    this.keyboardType = TextInputType.text,
  });

  final String label;
  final TextEditingController controller;
  final IconData icon;
  final bool isDark;
  final Color textPrimary;
  final Color textSecondary;
  final Color border;
  final bool showEdit;
  final VoidCallback? onEditPressed;
  final TextInputType keyboardType;

  @override
  Widget build(BuildContext context) {
    final fieldBg = isDark ? AppColors.darkCard : AppColors.lightBg;
    bool isEditing = false;
    final focusNode = FocusNode();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        StatefulBuilder(
          builder: (context, setState) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: fieldBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isEditing ? AppColors.primary : border,
                  width: isEditing ? 1.5 : 1.0,
                ),
              ),
              child: Row(
                children: [
                  Icon(icon, size: 18, color: textSecondary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: isEditing
                        ? TextField(
                            controller: controller,
                            focusNode: focusNode,
                            keyboardType: keyboardType,
                            style: TextStyle(
                              fontSize: 14,
                              color: textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                            decoration: const InputDecoration(
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(vertical: 4),
                              border: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              enabledBorder: InputBorder.none,
                            ),
                          )
                        : Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Text(
                              controller.text.isEmpty
                                  ? 'Not specified'
                                  : controller.text,
                              style: TextStyle(
                                fontSize: 14,
                                color: controller.text.isEmpty
                                    ? textSecondary.withOpacity(0.6)
                                    : textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                  ),
                  if (showEdit)
                    InkWell(
                      onTap: () {
                        // Trigger external callback if supplied
                        if (onEditPressed != null) {
                          onEditPressed!();
                        }

                        // Toggle internal editing mode
                        setState(() {
                          isEditing = !isEditing;
                        });

                        if (isEditing) {
                          focusNode.requestFocus();
                        } else {
                          focusNode.unfocus();
                        }
                      },
                      borderRadius: BorderRadius.circular(4),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        child: Text(
                          isEditing ? 'Save' : 'Edit',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: isEditing
                                ? AppColors.success
                                : AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    required this.textPrimary,
    required this.textSecondary,
    this.labelColor,
    this.valueColor,
    this.showInfo = false,
  });

  final String label;
  final String value;
  final Color? labelColor;
  final Color? valueColor;
  final Color textPrimary;
  final Color textSecondary;
  final bool showInfo;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: labelColor ?? textSecondary,
                fontWeight: labelColor != null
                    ? FontWeight.w600
                    : FontWeight.normal,
              ),
            ),
            if (showInfo) ...[
              const SizedBox(width: 4),
              Icon(Icons.info_outline, size: 14, color: textSecondary),
            ],
          ],
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: valueColor ?? textPrimary,
          ),
        ),
      ],
    );
  }
}
