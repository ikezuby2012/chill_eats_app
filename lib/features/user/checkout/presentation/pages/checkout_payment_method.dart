import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uber_eats/core/theme/app_theme.dart';
import 'package:uber_eats/core/widgets/app_snackbar.dart';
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

  static const int _subtotal = 9900;
  static const int _deliveryFee = 800;
  static const int _serviceFee = 300;
  static const int _promoDiscount = 2000;
  static const int _total = 9000;

  final _emailController = TextEditingController(text: 'john.doe@email.com');
  final _phoneController = TextEditingController(text: '+234 801 234 5678');
  final _descController = TextEditingController(
    text: 'ChillEats Order #CE12345',
  );

  @override
  void initState() {
    super.initState();
    _method = widget.selectedMethod;

    context.read<OrderBloc>().add(GetOrderInfoEvent(widget.orderId));
  }

  @override
  void dispose() {
    _emailController.dispose();
    _phoneController.dispose();
    _descController.dispose();
    super.dispose();
  }

  String _fmt(int v) => v.toString().replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+$)'),
    (m) => '${m[1]},',
  );

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Dynamically switching system color systems (Fixed the textPrimary dark-on-dark issue)
    final bg = isDark ? AppColors.darkBg : AppColors.lightBg;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final textPrimary = isDark ? AppColors.textWhite : AppColors.textDark;
    final textSecondary = AppColors.textGrey;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    final currentMethod = _paymentMethods.firstWhere((m) => m.type == _method);

    return Scaffold(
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
                  style: TextStyle(fontSize: 12, color: textSecondary),
                ),
              ],
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                    color: isDark ? AppColors.darkCard : AppColors.lightCard,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.primary, width: 1.5),
                  ),
                  child: Row(
                    children: [
                      _PaymentIcon(type: _method, isDark: isDark),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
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
                          final result = await PaymentMethodBottomSheet.show(
                            context,
                            initial: _method,
                          );
                          if (result != null) setState(() => _method = result);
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
                  value: '\u20a6${_fmt(_subtotal)}',
                  textPrimary: textPrimary,
                  textSecondary: textSecondary,
                ),
                const SizedBox(height: 10),
                _SummaryRow(
                  label: 'Delivery fee',
                  value: '\u20a6${_fmt(_deliveryFee)}',
                  showInfo: true,
                  textPrimary: textPrimary,
                  textSecondary: textSecondary,
                ),
                const SizedBox(height: 10),
                _SummaryRow(
                  label: 'Service fee',
                  value: '\u20a6${_fmt(_serviceFee)}',
                  showInfo: true,
                  textPrimary: textPrimary,
                  textSecondary: textSecondary,
                ),
                const SizedBox(height: 10),
                _SummaryRow(
                  label: 'Promo discount',
                  labelColor: AppColors.primary,
                  value: '-\u20a6${_fmt(_promoDiscount)}',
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
                      '\u20a6${_fmt(_total)}',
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
                  style: TextStyle(fontSize: 13, color: textSecondary),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkCard : AppColors.lightBg,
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
                          crossAxisAlignment: CrossAxisAlignment.start,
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
                  showEdit: true,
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
                  showEdit: true,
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
              color: AppColors.warning.withOpacity(isDark ? 0.15 : 0.08),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppColors.warning.withOpacity(isDark ? 0.4 : 0.3),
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
                        style: TextStyle(fontSize: 13, color: textSecondary),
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
              onPressed: () {},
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
                    'Continue to ${currentMethod.title} \u2022 \u20a6${_fmt(_total)}',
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
    required this.label,
    required this.controller,
    required this.icon,
    required this.isDark,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    this.showEdit = false,
    this.onEditPressed, // 👈 Added callback hook for editing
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

  @override
  Widget build(BuildContext context) {
    // Replaced hardcoded light gray with your app standard light background
    final fieldBg = isDark ? AppColors.darkCard : AppColors.lightBg;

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
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: fieldBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: border, width: 1.0),
          ),
          child: Row(
            children: [
              Icon(icon, size: 18, color: textSecondary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  controller.text,
                  style: TextStyle(
                    fontSize: 14,
                    color: textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (showEdit)
                InkWell(
                  onTap: onEditPressed ?? () {},
                  borderRadius: BorderRadius.circular(4),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    child: Text(
                      'Edit',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
            ],
          ),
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
