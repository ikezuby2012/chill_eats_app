import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uber_eats/core/constants/app_constants.dart';
import 'package:uber_eats/core/theme/app_theme.dart';
import 'package:uber_eats/core/utils/extension.dart';
import 'package:uber_eats/core/widgets/app_input_decoration.dart';
import 'package:uber_eats/core/widgets/app_loader.dart';
import 'package:uber_eats/core/widgets/app_snackbar.dart';
import 'package:uber_eats/features/user/cart/presentation/bloc/cart_bloc.dart';
import 'package:uber_eats/features/user/cart/presentation/bloc/cart_state.dart';
import 'package:uber_eats/features/user/home/presentation/bloc/address_bloc.dart';
import 'package:uber_eats/features/user/menuItem/presentation/pages/menu_item_note_page.dart';
import 'package:uber_eats/features/user/orders/presentation/bloc/order_bloc.dart';

class OrderDetailPage extends StatefulWidget {
  final String orderId;

  const OrderDetailPage({super.key, required this.orderId});

  @override
  State<OrderDetailPage> createState() => _OrderDetailPageState();
}

class _OrderDetailPageState extends State<OrderDetailPage> {
  String _selectedDeliveryOption =
      'Standard'; // 'Priority', 'Standard', 'Schedule'
  bool _requestUtensils = false;
  String? _note;
  String? _contactName;
  String? _contactEmail;
  String? _contactPhone;

  String get customerNotes {
    return [
      if ((_note ?? "").trim().isNotEmpty) (_note ?? "").trim(),
      if (_requestUtensils) "Customer requested utensils.",
    ].join("\n");
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final backgroundColor = isDark ? AppColors.darkBg : AppColors.lightBg;
    final appBarColor = isDark ? AppColors.darkBg : AppColors.lightSurface;
    final cardColor = isDark ? AppColors.darkCard : AppColors.lightCard;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    final primaryTextColor = isDark ? AppColors.textWhite : AppColors.textDark;
    final secondaryTextColor = AppColors.textGrey;

    final orderLoading = context.select<OrderBloc, bool>(
      (bloc) => bloc.state.status == OrderSubmissionStatus.creating,
    );

    return MultiBlocListener(
      listeners: [
        BlocListener<OrderBloc, OrderState>(
          listenWhen: (prev, curr) => prev.status != curr.status,
          listener: (context, state) {
            print("Listener fired");
            print(state.status);

            if (state.status == OrderSubmissionStatus.orderCreated) {
              print("ORDER CREATED");
              context.push('/checkout/payment/${state.createdOrder?.id}');
            }

            if (state.status == OrderSubmissionStatus.failure) {
              AppSnackBar.show(
                context,
                state.errorMessage ?? "Unable to create Order",
                type: AppToastType.error,
                duration: const Duration(seconds: 8),
              );
            }
          },
        ),
      ],
      child: BlocBuilder<CartBloc, CartState>(
        builder: (context, cartState) {
          if (cartState.status == CartStatus.loading) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (cartState.userCartData == null || cartState.cartSummary == null) {
            return const Scaffold(
              body: Center(child: Text("Your cart is empty")),
            );
          }

          final cart = cartState.userCartData!;
          final summary = cartState.cartSummary!;

          return Stack(
            children: [
              Scaffold(
                backgroundColor: backgroundColor,
                appBar: AppBar(
                  backgroundColor: appBarColor,
                  elevation: 0,
                  leading: IconButton(
                    icon: Icon(Icons.arrow_back, color: primaryTextColor),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  title: Text(
                    'Delivery Details',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: primaryTextColor,
                    ),
                  ),
                ),
                body: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16.0,
                          vertical: 16.0,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // ── Location & Delivery Note Options ───────────────────
                            Material(
                              color: cardColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                                side: BorderSide(color: borderColor),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Column(
                                children: [
                                  BlocBuilder<AddressBloc, AddressState>(
                                    builder: (context, state) {
                                      final address =
                                          state.selectedAddress ??
                                          state.userAddresses?.firstWhere(
                                            (e) => e.isDefault,
                                            orElse: () =>
                                                state.userAddresses!.first,
                                          );

                                      return _buildListTile(
                                        icon: Icons.location_on_outlined,
                                        title:
                                            address?.street ?? "Select Address",
                                        subtitle: address == null
                                            ? ""
                                            : "${address.city}, ${address.state}",
                                        isDark: isDark,
                                        borderColor: borderColor,
                                        onTap: () => _showAddressBottomSheet(
                                          context,
                                          isDark,
                                        ),
                                      );
                                    },
                                  ),
                                  Divider(height: 1, color: borderColor),
                                  _buildListTile(
                                    icon: Icons.person_outline,
                                    title: 'Meet at the door',
                                    subtitle: 'Add delivery note',
                                    subtitleColor: AppColors.primary,
                                    // Limed brand color for interactive subheaders
                                    isDark: isDark,
                                    borderColor: borderColor,
                                    onTap: () async {
                                      final note = await _openNoteSheet(
                                        context,
                                        cart.id,
                                        context.read<CartBloc>(),
                                      );

                                      if (note != null) {
                                        setState(() {
                                          _note = note;
                                        });
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),

                            // ── Delivery Speed Selection ───────────────────────────
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Free Delivery',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: primaryTextColor,
                                  ),
                                ),
                                Text(
                                  summary.freeDelivery ? "Yes" : "N/A",
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            _buildDeliveryOptionCard(
                              id: 'Priority',
                              title: 'Priority',
                              subtitle: 'Delivered directly to you',
                              trailing: '+₦1,200.00',
                              isSelected: _selectedDeliveryOption == 'Priority',
                              isDark: isDark,
                              cardColor: cardColor,
                              borderColor: borderColor,
                              onTap: () => setState(
                                () => _selectedDeliveryOption == 'Standard',
                              ),
                            ),
                            const SizedBox(height: 8),
                            _buildDeliveryOptionCard(
                              id: 'Standard',
                              title: 'Standard',
                              isSelected: _selectedDeliveryOption == 'Standard',
                              isDark: isDark,
                              cardColor: cardColor,
                              borderColor: borderColor,
                              onTap: () => setState(
                                () => _selectedDeliveryOption == 'Standard',
                              ),
                            ),
                            const SizedBox(height: 8),
                            _buildDeliveryOptionCard(
                              id: 'Schedule',
                              title: 'Schedule',
                              isSelected: _selectedDeliveryOption == 'Schedule',
                              isDark: isDark,
                              cardColor: cardColor,
                              borderColor: borderColor,
                              onTap: () => setState(
                                () => _selectedDeliveryOption == 'Standard',
                              ),
                            ),
                            const SizedBox(height: 24),

                            // ── Your Items List ────────────────────────────────────
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Your items',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: primaryTextColor,
                                  ),
                                ),
                                TextButton(
                                  onPressed: () {},
                                  child: const Text(
                                    'see menu',
                                    style: TextStyle(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            ...?cart.items?.map(
                              (item) => _buildBasketItem(
                                qty: item.quantity,
                                name: item.menuItem?.name ?? "",
                                details: item.menuItem?.description ?? "",
                                price: NumberFormat.currency(
                                  locale: 'en_NG',
                                  symbol: '₦',
                                ).format(item.unitPrice * item.quantity),
                                isDark: isDark,
                                cardColor: cardColor,
                                borderColor: borderColor,
                              ),
                            ),
                            const SizedBox(height: 16),
                            // ── Action Buttons (Add items / Utensils) ──────────────
                            OutlinedButton.icon(
                              onPressed: () {},
                              style: OutlinedButton.styleFrom(
                                backgroundColor: cardColor,
                                side: BorderSide(color: borderColor),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                              ),
                              icon: const Icon(
                                Icons.add_circle_outline,
                                size: 18,
                                color: AppColors.primary,
                              ),
                              label: Text(
                                'Add items',
                                style: TextStyle(
                                  color: primaryTextColor,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),

                            Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: cardColor,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(color: borderColor),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Request utensils, etc.',
                                          style: TextStyle(
                                            color: primaryTextColor,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 13,
                                          ),
                                        ),
                                        Checkbox(
                                          activeColor: AppColors.primary,
                                          value: _requestUtensils,
                                          onChanged: (val) => setState(
                                            () =>
                                                _requestUtensils = val ?? false,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                // const SizedBox(width: 8),
                                // Container(
                                //   padding: const EdgeInsets.symmetric(
                                //     horizontal: 16,
                                //     vertical: 18,
                                //   ),
                                //   decoration: BoxDecoration(
                                //     color: cardColor,
                                //     borderRadius: BorderRadius.circular(16),
                                //     border: Border.all(color: borderColor),
                                //   ),
                                //   child: Text(
                                //     'Add note',
                                //     style: TextStyle(
                                //       color: primaryTextColor,
                                //       fontWeight: FontWeight.w800,
                                //       fontSize: 13,
                                //     ),
                                //   ),
                                // ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            // ── Gift & Promo Tiles ─────────────────────────────────
                            Material(
                              color: cardColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                                side: BorderSide(color: borderColor),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Column(
                                children: [
                                  _buildListTile(
                                    icon: Icons.card_giftcard_outlined,
                                    title: 'Make it a gift',
                                    subtitle:
                                        'Add recipient info and a message',
                                    isDark: isDark,
                                    borderColor: borderColor,
                                    onTap: () =>
                                        _showGiftBottomSheet(context, isDark),
                                  ),
                                  Divider(height: 1, color: borderColor),
                                  _buildListTile(
                                    icon: Icons.local_offer_outlined,
                                    title: cart.promoCode.isNullOrEmpty
                                        ? 'No Promotion applied'
                                        : 'Promotion applied',
                                    subtitle: cart.promoCode.isNullOrEmpty
                                        ? 'No Promotion applied'
                                        : 'You’re saving ${summary.promoDiscount}',
                                    subtitleColor: AppColors.success,
                                    isDark: isDark,
                                    borderColor: borderColor,
                                    onTap: () {},
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),

                            // ── Payment Calculations Breakdown ─────────────────────
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: cardColor,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: borderColor),
                              ),
                              child: Column(
                                children: [
                                  _buildSummaryRow(
                                    label: 'Subtotal',
                                    value: NumberFormat.currency(
                                      locale: 'en_NG',
                                      symbol: '₦',
                                    ).format(summary.subtotal),
                                    isDark: isDark,
                                  ),
                                  if (cart.promoCode.isNotNullOrEmpty)
                                    _buildSummaryRow(
                                      label: 'Promotion',
                                      value: NumberFormat.currency(
                                        locale: 'en_NG',
                                        symbol: '₦',
                                      ).format(summary.promoDiscount),
                                      valueColor: AppColors.success,
                                      isDark: isDark,
                                    ),
                                  _buildSummaryRow(
                                    label: 'Delivery fee',
                                    value: NumberFormat.currency(
                                      locale: 'en_NG',
                                      symbol: '₦',
                                    ).format(summary.deliveryFee),
                                    showInfo: true,
                                    isDark: isDark,
                                  ),
                                  _buildSummaryRow(
                                    label: 'Taxes & Other fees',
                                    value: NumberFormat.currency(
                                      locale: 'en_NG',
                                      symbol: '₦',
                                    ).format(summary.tax),
                                    showInfo: true,
                                    isDark: isDark,
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 8.0,
                                    ),
                                    child: Divider(
                                      color: borderColor,
                                      height: 1,
                                    ),
                                  ),
                                  _buildSummaryRow(
                                    label: 'Total',
                                    value: NumberFormat.currency(
                                      locale: 'en_NG',
                                      symbol: '₦',
                                    ).format(summary.total),
                                    isTotal: true,
                                    isDark: isDark,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),

                            // ── Terms & Disclaimer Footer ──────────────────────────
                            Text(
                              'If you’re not around when the courier arrives, they’ll leave your order at the door. By placing your order, you agree to take full responsibility for it once it’s delivered.',
                              style: TextStyle(
                                fontSize: 11,
                                color: secondaryTextColor,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                bottomNavigationBar: _BottomBar(
                  total: summary.total.toInt(),
                  isDark: isDark,
                  surface: appBarColor,
                  border: borderColor,
                  textPrimary: primaryTextColor,
                  onCheckout: () {
                    final addressState = context.read<AddressBloc>().state;

                    final addressId =
                        addressState.selectedAddress?.id ??
                        addressState.userAddresses
                            ?.firstWhere(
                              (a) => a.isDefault,
                              orElse: () => addressState.userAddresses!.first,
                            )
                            .id;

                    context.read<OrderBloc>().add(
                      OrderCreateEvent(
                        addressId: addressId!,
                        contactEmail: _contactEmail,
                        contactName: _contactName,
                        contactPhone: _contactPhone,
                        customerNotes: customerNotes,
                      ),
                    );
                  },
                ),
              ),

              if (orderLoading) ...[
                AppLoader.overlay(label: "creating your order"),
              ],
            ],
          );
        },
      ),
    );
  }

  Future<String?> _openNoteSheet(
    BuildContext context,
    String id,
    CartBloc bloc,
  ) async {
    return await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: bloc,
          child: MenuItemNotePage(Id: id, existingNote: ""),
        ),
      ),
    );
  }

  void _showAddressBottomSheet(BuildContext context, bool isDark) {
    final backgroundColor = isDark
        ? AppColors.darkSurface
        : AppColors.lightSurface;
    final cardColor = isDark ? AppColors.darkCard : AppColors.lightCard;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final primaryTextColor = isDark ? AppColors.textWhite : AppColors.textDark;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.55,
          minChildSize: 0.4,
          maxChildSize: 0.85,
          expand: false,
          builder: (context, scrollController) {
            return Container(
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: Column(
                children: [
                  // ── Grab Handle / Pull Bar ───────────────────────────
                  const SizedBox(height: 12),
                  Container(
                    width: 40,
                    height: 5,
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkBorder
                          : AppColors.lightBorder,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ── Header Title ─────────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Select Address',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: primaryTextColor,
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.close, color: primaryTextColor),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: Colors.transparent),

                  Expanded(
                    child: BlocBuilder<AddressBloc, AddressState>(
                      builder: (context, state) {
                        if (state.fetchStatus ==
                            AddressSubmissionStatus.loading) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        if (state.fetchStatus ==
                            AddressSubmissionStatus.failure) {
                          return const Center(
                            child: Text("Unable to load addresses"),
                          );
                        }

                        final addresses = state.userAddresses ?? [];

                        if (addresses.isEmpty) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.location_off_outlined,
                                  size: 50,
                                  color: AppColors.textGrey,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  "No saved addresses",
                                  style: TextStyle(
                                    color: primaryTextColor,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        return ListView.builder(
                          controller: scrollController,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          itemCount: addresses.length,
                          itemBuilder: (_, index) {
                            final address = addresses[index];

                            final isSelected = address.isDefault;

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Material(
                                color: cardColor,
                                // borderRadius: BorderRadius.circular(16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  side: BorderSide(
                                    color: isSelected
                                        ? AppColors.primary
                                        : borderColor,
                                    width: isSelected ? 1.8 : 1,
                                  ),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 6,
                                  ),
                                  leading: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? AppColors.primary.withOpacity(.12)
                                          : (isDark
                                                ? AppColors.darkInput
                                                : AppColors.lightBg),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      address.label == "Home"
                                          ? Icons.home_outlined
                                          : address.label == "Office"
                                          ? Icons.work_outline
                                          : Icons.location_on_outlined,
                                      color: isSelected
                                          ? AppColors.primary
                                          : AppColors.textGrey,
                                    ),
                                  ),

                                  title: Row(
                                    children: [
                                      Text(
                                        address.label,
                                        style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                          color: primaryTextColor,
                                        ),
                                      ),

                                      if (isSelected) ...[
                                        const SizedBox(width: 8),

                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.primary,
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                          ),
                                          child: const Text(
                                            "ACTIVE",
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 9,
                                              fontWeight: FontWeight.w900,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),

                                  subtitle: Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      "${address.street}, ${address.city}, ${address.state}",
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textGrey,
                                      ),
                                    ),
                                  ),

                                  trailing: isSelected
                                      ? const Icon(
                                          Icons.check_circle,
                                          color: AppColors.primary,
                                        )
                                      : null,

                                  onTap: () {
                                    // context.read<AddressBloc>().add(
                                    //   AddressSelected(address),
                                    // );

                                    Navigator.pop(context);
                                  },
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                  // ── Add New Address CTA Base ─────────────────────────
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      16,
                      12,
                      16,
                      MediaQuery.of(context).padding.bottom + 16,
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: () =>
                            context.push(AppConstants.addressSearch),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        icon: const Icon(
                          Icons.add_location_alt_outlined,
                          size: 20,
                        ),
                        label: const Text(
                          'Add New Address',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSegmentButton({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? AppColors.darkInput : AppColors.textDark)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
            color: isSelected
                ? AppColors.textWhite
                : (isDark ? AppColors.textGrey : AppColors.textGreyLight),
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildListTile({
    required IconData icon,
    required String title,
    required String subtitle,
    Color? subtitleColor,
    required bool isDark,
    required Color borderColor,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      onTap: onTap,
      leading: Icon(
        icon,
        color: isDark ? AppColors.textGrey : AppColors.textGreyLight,
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 14,
          color: isDark ? AppColors.textWhite : AppColors.textDark,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          color: subtitleColor ?? AppColors.textGreyLight,
          fontSize: 12,
          fontWeight: subtitleColor != null
              ? FontWeight.w800
              : FontWeight.normal,
        ),
      ),
      trailing: Icon(
        Icons.chevron_right,
        color: isDark ? AppColors.darkBorder : AppColors.textGrey,
      ),
    );
  }

  Widget _buildDeliveryOptionCard({
    required String id,
    required String title,
    String? subtitle,
    String? trailing,
    required bool isSelected,
    required bool isDark,
    required Color cardColor,
    required Color borderColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.primary : borderColor,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                      color: isDark ? AppColors.textWhite : AppColors.textDark,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: AppColors.textGreyLight,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null)
              Text(
                trailing,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                  color: AppColors.primary,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBasketItem({
    required int qty,
    required String name,
    required String details,
    required String price,
    required bool isDark,
    required Color cardColor,
    required Color borderColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkInput : AppColors.lightBg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '$qty',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: isDark ? AppColors.textWhite : AppColors.textDark,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: isDark ? AppColors.textWhite : AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  details,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textGreyLight,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.local_offer,
                    color: AppColors.primary,
                    size: 14,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    price,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                price,
                style: TextStyle(
                  fontSize: 11,
                  decoration: TextDecoration.lineThrough,
                  color: isDark ? AppColors.darkBorder : AppColors.textGrey,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUpsellPromo({
    required String title,
    required String promoText,
    required bool isDark,
    required Color cardColor,
    required Color borderColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: isDark ? AppColors.textWhite : AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  promoText,
                  style: TextStyle(
                    color: AppColors.success,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkInput
                  : AppColors.primary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.add,
              color: isDark ? AppColors.textWhite : AppColors.primary,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow({
    required String label,
    required String value,
    bool showInfo = false,
    bool isTotal = false,
    Color? valueColor,
    required bool isDark,
  }) {
    final defaultColor = isDark ? AppColors.textWhite : AppColors.textDark;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: isTotal ? 16 : 13,
                  fontWeight: isTotal ? FontWeight.w800 : FontWeight.normal,
                  color: isTotal ? defaultColor : AppColors.textGreyLight,
                ),
              ),
              if (showInfo) ...[
                const SizedBox(width: 4),
                Icon(
                  Icons.info_outline,
                  size: 14,
                  color: isDark ? AppColors.textGrey : AppColors.textGreyLight,
                ),
              ],
            ],
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isTotal ? 16 : 13,
              fontWeight: FontWeight.w800,
              color: valueColor ?? (isTotal ? AppColors.primary : defaultColor),
            ),
          ),
        ],
      ),
    );
  }

  void _showGiftBottomSheet(BuildContext context, bool isDark) async {
    final result = await showModalBottomSheet<Map<String, String>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _GiftBottomSheetContent(isDark: isDark),
    );

    if (result != null) {
      final name = result['name'];
      final phone = result['phone'];
      final email = result['email'];

      setState(() {
        _contactEmail = email;
        _contactName = name;
        _contactPhone = phone;
      });
    }
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.total,
    required this.isDark,
    required this.surface,
    required this.border,
    required this.textPrimary,
    required this.onCheckout,
  });

  final int total;
  final bool isDark;
  final Color surface;
  final Color border;
  final Color textPrimary;
  final VoidCallback onCheckout;

  String _fmt(int v) => v.toString().replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+$)'),
    (m) => '${m[1]},',
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      decoration: BoxDecoration(
        color: surface,
        border: Border(top: BorderSide(color: border, width: 0.8)),
      ),
      child: Row(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Total',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? AppColors.textGreyLight : AppColors.textDark,
                ),
              ),
              Text(
                '₦${_fmt(total)}',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: onCheckout,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'Place order • ₦${_fmt(total)}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GiftBottomSheetContent extends StatefulWidget {
  final bool isDark;

  const _GiftBottomSheetContent({required this.isDark});

  @override
  State<_GiftBottomSheetContent> createState() =>
      _GiftBottomSheetContentState();
}

class _GiftBottomSheetContentState extends State<_GiftBottomSheetContent> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      // Inputs are valid. You can now save this to your state/backend.
      final giftData = {
        'name': _nameController.text.trim(),
        'phone': _phoneController.text.trim(),
        'email': _emailController.text.trim(),
      };

      // Close the bottom sheet
      Navigator.pop(context, giftData);
    }
  }

  @override
  Widget build(BuildContext context) {
    final surface = widget.isDark
        ? AppColors.darkSurface
        : AppColors.lightSurface;
    final textPrimary = widget.isDark
        ? AppColors.textWhite
        : AppColors.textDark;
    final border = widget.isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return Container(
      decoration: BoxDecoration(
        color: surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      // Padding handles the keyboard sliding up
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Drag handle ──
            Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 8),
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // ── Header ──
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Gift Details',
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

            // ── Form ──
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Who are you sending this to?',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textGrey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Name Input
                      AppTextField(
                        controller: _nameController,
                        hint: 'Recipient Name',
                        icon: Icons.person_outline,
                        isDark: widget.isDark,
                        textCapitalization: TextCapitalization.words,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter a valid name';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Phone Input
                      AppTextField(
                        controller: _phoneController,
                        hint: 'Phone Number',
                        icon: Icons.phone_outlined,
                        isDark: widget.isDark,
                        keyboardType: TextInputType.phone,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter a phone number';
                          }
                          if (value.trim().length < 8) {
                            return 'Please enter a valid phone number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Email Input
                      AppTextField(
                        controller: _emailController,
                        hint: 'Email Address',
                        icon: Icons.mail_outline,
                        isDark: widget.isDark,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _submit(),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter an email address';
                          }

                          final emailValid = RegExp(
                            r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+\-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+",
                          ).hasMatch(value.trim());

                          if (!emailValid) {
                            return 'Please enter a valid email';
                          }

                          return null;
                        },
                      ),
                      const SizedBox(height: 32),

                      // Submit Button
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text(
                            'Save Gift Details',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
