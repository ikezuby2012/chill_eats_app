import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:uber_eats/core/theme/app_theme.dart';
import 'package:uber_eats/core/widgets/app_snackbar.dart';
import 'package:uber_eats/features/user/cart/presentation/bloc/cart_bloc.dart';
import 'package:uber_eats/features/user/cart/presentation/bloc/cart_event.dart';
import 'package:uber_eats/features/user/cart/presentation/bloc/cart_state.dart';
import 'package:uber_eats/features/user/grocery/domain/entities/grocery_entities.dart';
import 'package:uber_eats/features/user/home/presentation/widget/restaurant_page_loading.dart';
import 'package:uber_eats/features/user/menuItem/presentation/bloc/menu_item_bloc.dart';
import 'package:uber_eats/features/user/menuItem/presentation/pages/menu_item_note_page.dart';

import '../../data/domain/related_menu_item_dto.dart';

class MenuItemDetailPage extends StatefulWidget {
  const MenuItemDetailPage({super.key});

  @override
  State<MenuItemDetailPage> createState() => _MenuItemDetailPageState();
}

class _MenuItemDetailPageState extends State<MenuItemDetailPage> {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    String? _note;

    return BlocListener<CartBloc, CartState>(
      listener: (context, cartState) {
        if (cartState.status == CartStatus.failure) {
          AppSnackBar.show(
            context,
            cartState.errorMessage ?? "An error occurred",
            type: AppToastType.error,
            duration: const Duration(seconds: 10),
          );
        }
      },
      child: BlocBuilder<MenuItemBloc, MenuItemState>(
        builder: (context, state) {
          if (state.status == MenuItemStatus.loading ||
              state.selectedMenuItem == null) {
            return const RestaurantPageLoading();
          }

          // 2. Handle Failure State with Retry Callback
          if (state.status == MenuItemStatus.failure) {
            return Scaffold(
              backgroundColor: isDark
                  ? AppColors.darkBg
                  : const Color(0xFF111111),
              body: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, color: Colors.white54),
                    const SizedBox(height: 12),
                    Text(
                      state.errorMessage ?? "Something went wrong",
                      style: const TextStyle(color: Colors.white),
                    ),
                    TextButton(
                      onPressed: () {
                        // context.read<RestaurantBloc>().add(
                        //   LoadRestaurantDetail(widget.restaurantId),
                        // );
                      },
                      child: const Text("Retry"),
                    ),
                  ],
                ),
              ),
            );
          }

          final menuItem = state.selectedMenuItem!;

          return Scaffold(
            backgroundColor: isDark ? AppColors.darkBg : Colors.white,
            appBar: AppBar(
              backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.of(context).pop(),
              ),
              actions: [
                Stack(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.shopping_cart_outlined),
                      onPressed: () => context.push("/cart"),
                    ),
                    // if (state.cartCount > 0)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Container(
                        width: 14,
                        height: 14,
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            '1',
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 8,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            body: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Hero image ────────────────────────────────────────────
                  if (state.selectedMenuItem?.restaurantBanner != null)
                    CachedNetworkImage(
                      imageUrl: state.selectedMenuItem?.restaurantBanner ?? "",
                      width: double.infinity,
                      height: 240,
                      fit: BoxFit.cover,
                      errorWidget: (_, __, ___) => Container(
                        height: 240,
                        color: isDark
                            ? AppColors.darkCard
                            : const Color(0xFFF5F5F5),
                        child: const Icon(
                          Icons.shopping_basket_outlined,
                          size: 64,
                          color: AppColors.textGrey,
                        ),
                      ),
                    )
                  else
                    Container(
                      height: 240,
                      color: isDark
                          ? AppColors.darkCard
                          : const Color(0xFFF5F5F5),
                      child: const Center(
                        child: Icon(
                          Icons.shopping_basket_outlined,
                          size: 64,
                          color: AppColors.textGrey,
                        ),
                      ),
                    ),

                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (state.selectedMenuItem!.restaurantIsOpen) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: const Text(
                              'Open',
                              style: TextStyle(
                                color: Colors.green,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                        ],
                        Text(
                          state.selectedMenuItem?.name ?? "",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),

                        const SizedBox(height: 20),
                        Text(
                          'Information',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _InfoTable(
                          product: GroceryProduct(
                            id: menuItem.id,
                            name: menuItem.name,
                            pricePerUnit: menuItem.price.toDouble(),
                            packageDesc: menuItem.description,
                          ),
                          isDark: isDark,
                        ),

                        // ── Nutrition facts ──────────────────────────────────

                        // ── Related products ─────────────────────────────────
                        const SizedBox(height: 24),
                        _RelatedProducts(
                          product: state.relatedMenuItems ?? [],
                          isDark: isDark,
                        ),

                        const SizedBox(height: 100), // space for bottom bar
                      ],
                    ),
                  ),
                ],
              ),
            ),

            bottomNavigationBar: BlocBuilder<CartBloc, CartState>(
              builder: (context, cartState) {
                final qty = cartState.itemCount(menuItem.id);

                return _DetailBottomBar(
                  qty: qty,
                  isDark: isDark,
                  onAdd: () {
                    context.read<CartBloc>().add(
                      CartItemAdded(
                        menuItemId: menuItem.id,
                        quantity: 1,
                        notes: _note,
                      ),
                    );
                  },
                  onDec: () {
                    final cartItem = cartState.findByMenuItemId(menuItem.id);

                    if (cartItem != null) {
                      context.read<CartBloc>().add(
                        CartItemRemoved(cartItem.id),
                      );
                    }
                  },
                  onNote: () async {
                    final note = await _openNoteSheet(
                      context,
                      menuItem.id,
                      cartState,
                      context.read<CartBloc>(),
                    );

                    if (note != null) {
                      setState(() {
                        _note = note;
                      });
                    }
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }

  Future<String?> _openNoteSheet(
    BuildContext context,
    String id,
    CartState state,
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
}

class _InfoTable extends StatelessWidget {
  final GroceryProduct product;
  final bool isDark;

  const _InfoTable({required this.product, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final rows = [
      ('Price', product.priceLabel),
      if (product.pricePerGround != null)
        (
          'Price per ground',
          '₦${product.pricePerGround!.toStringAsFixed(2)}/lb',
        ),
      if (product.packageDesc != null) ('Package', product.packageDesc!),
    ];
    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: isDark ? AppColors.darkBorder : const Color(0xFFDDDDDD),
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: rows.asMap().entries.map((entry) {
          final isLast = entry.key == rows.length - 1;
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              border: isLast
                  ? null
                  : Border(
                      bottom: BorderSide(
                        color: isDark
                            ? AppColors.darkBorder
                            : const Color(0xFFEEEEEE),
                      ),
                    ),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 2, // Allocates 2 parts of available space
                  child: Text(
                    entry.value.$1,
                    style: TextStyle(
                      color: isDark ? Colors.white70 : Colors.black54,
                      fontSize: 13,
                    ),
                    maxLines: 2, // Safely wraps to a 2nd line if needed
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 3,
                  // Allocates 3 parts of available space (adjust ratios as needed)
                  child: Text(
                    entry.value.$2,
                    textAlign: TextAlign.end,
                    // Keeps value text aligned to the right
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black87,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                    maxLines: 3,
                    // Safely wraps value text if it is exceptionally long
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _RelatedProducts extends StatelessWidget {
  final List<RelatedMenuItemDto> product;
  final bool isDark;

  const _RelatedProducts({required this.product, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Related',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 64,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: product.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, i) => ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: CachedNetworkImage(
                imageUrl:
                    product[i].imageLink ??
                    'https://images.unsplash.com/photo-1582476578856-f72c1db5ef0e?w=200',
                width: 64,
                height: 64,
                fit: BoxFit.cover,
                errorWidget: (_, __, ___) => Container(
                  width: 64,
                  height: 64,
                  color: isDark ? AppColors.darkCard : const Color(0xFFF0F0F0),
                  child: const Icon(
                    Icons.image_not_supported_outlined,
                    color: AppColors.textGrey,
                    size: 20,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DetailBottomBar extends StatelessWidget {
  final int qty;
  final bool isDark;
  final VoidCallback onAdd, onDec, onNote;

  const _DetailBottomBar({
    required this.qty,
    required this.isDark,
    required this.onAdd,
    required this.onDec,
    required this.onNote,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        12,
        16,
        MediaQuery.of(context).padding.bottom + 12,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.withOpacity(0.15))),
      ),
      child: Row(
        children: [
          // Qty stepper
          Container(
            height: 40,
            decoration: BoxDecoration(
              border: Border.all(
                color: isDark ? AppColors.darkBorder : const Color(0xFFDDDDDD),
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: qty > 0 ? onDec : null,
                  child: Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.remove_rounded,
                      size: 18,
                      color: qty > 0
                          ? (isDark ? Colors.white : Colors.black87)
                          : AppColors.textGrey,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    '${qty}pc',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: onAdd,
                  child: Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.add_rounded,
                      size: 18,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Leave a note button
          Expanded(
            child: GestureDetector(
              onTap: onNote,
              child: Container(
                height: 40,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: isDark
                        ? AppColors.darkBorder
                        : const Color(0xFFDDDDDD),
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.edit_outlined,
                      size: 15,
                      color: AppColors.textGrey,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Leave a note',
                      style: TextStyle(
                        color: AppColors.textGrey,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
