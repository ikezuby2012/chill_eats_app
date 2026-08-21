import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:uber_eats/core/theme/app_theme.dart';
import 'package:uber_eats/features/user/cart/presentation/bloc/cart_bloc.dart';
import 'package:uber_eats/features/user/cart/presentation/bloc/cart_event.dart';
import 'package:uber_eats/features/user/cart/presentation/bloc/cart_state.dart';
import 'package:uber_eats/features/user/home/data/controller/favorites_controller.dart';
import 'package:uber_eats/features/user/home/data/domain/menu_category_dto.dart';
import 'package:uber_eats/features/user/home/data/domain/menu_item_dto.dart';
import 'package:uber_eats/features/user/home/data/entities/favourite_restaurant.dart';
import 'package:uber_eats/features/user/home/presentation/bloc/restaurant_bloc.dart';
import 'package:uber_eats/features/user/home/presentation/bloc/restaurant_state.dart';

class RestaurantDetailPage extends StatefulWidget {
  final String restaurantId;

  const RestaurantDetailPage({super.key, required this.restaurantId});

  @override
  State<RestaurantDetailPage> createState() => _RestaurantDetailPageState();
}

class _RestaurantDetailPageState extends State<RestaurantDetailPage> {
  final _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();

    context.read<RestaurantBloc>().add(
      LoadRestaurantDetail(widget.restaurantId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryTextColor = isDark ? AppColors.textWhite : AppColors.textDark;

    return BlocBuilder<RestaurantBloc, RestaurantState>(
      builder: (context, state) {
        if (state.status == RestaurantStatus.loading ||
            state.selectedRestaurant == null) {
          return const _DetailSkeleton();
        }

        if (state.status == RestaurantStatus.failure) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline),
                  const SizedBox(height: 12),
                  Text(state.error ?? "Something went wrong"),
                  TextButton(
                    onPressed: () {
                      context.read<RestaurantBloc>().add(
                        LoadRestaurantDetail(widget.restaurantId),
                      );
                    },
                    child: const Text("Retry"),
                  ),
                ],
              ),
            ),
          );
        }

        final r = state.selectedRestaurant!;

        final menu = state.menuCategories;

        return Consumer<FavoritesController>(
          builder: (context, favorites, _) {
            final isFavorite = favorites.isRestaurantFavorite(r.id);
            return Scaffold(
              backgroundColor: isDark
                  ? const Color(0xFF111111)
                  : const Color(0xFFF8F8F8),
              body: CustomScrollView(
                controller: _scrollCtrl,
                slivers: [
                  // ── Hero image app bar ─────────────────────────────────────────
                  SliverAppBar(
                    expandedHeight: 250,
                    pinned: true,
                    backgroundColor: isDark
                        ? const Color(0xFF1A1A1A)
                        : Colors.white,
                    leading: GestureDetector(
                      onTap: () => context.pop(),
                      child: Container(
                        margin: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.5),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.arrow_back_ios_new,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ),
                    actions: [
                      _CircleOverlayBtn(
                        icon: isFavorite
                            ? Icons.favorite
                            : Icons.favorite_border,
                        onTap: () async => await favorites.toggleRestaurant(
                          FavouriteRestaurant(
                            id: r.id,
                            name: r.name,
                            cuisine: r.location,
                            imageUrl: r.bannerUrl,
                            logoUrl: r.logoUrl,
                            rating: r.rating,
                            deliveryTime: r.deliveryTimeLabel,
                            deliveryFee: r.deliveryFeeLabel,
                            distance: r.distanceLabel,
                            isOpen: r.isOpen,
                          ),
                        ),
                        isFavorite: isFavorite,
                      ),
                      const SizedBox(width: 4),
                      // _CircleOverlayBtn(
                      //   icon: Icons.share_outlined,
                      //   onTap: () {},
                      //   isFavorite: false,
                      // ),
                      // const SizedBox(width: 8),
                    ],
                    flexibleSpace: FlexibleSpaceBar(
                      background: Stack(
                        fit: StackFit.expand,
                        children: [
                          CachedNetworkImage(
                            imageUrl: r.bannerUrl ?? r.logoUrl ?? '',
                            fit: BoxFit.cover,
                            errorWidget: (_, __, ___) =>
                                Container(color: const Color(0xFF1A1A1A)),
                          ),
                          // Gradient fade to bottom
                          const DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Colors.transparent, Colors.black87],
                                stops: [0.5, 1.0],
                              ),
                            ),
                          ),
                          // Logo badge
                          if (r.logoUrl != null)
                            Center(
                              child: Container(
                                width: 72,
                                height: 72,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.3),
                                      blurRadius: 16,
                                    ),
                                  ],
                                ),
                                child: ClipOval(
                                  child: CachedNetworkImage(
                                    imageUrl: r.logoUrl!,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),

                  SliverToBoxAdapter(
                    child: Column(
                      children: [
                        // ── Restaurant header ────────────────────────────────────────
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      r.name,
                                      style: TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w800,
                                        color: isDark
                                            ? Colors.white
                                            : Colors.black87,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: r.isOpen
                                          ? Colors.green
                                          : Colors.red.shade700,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      r.isOpen ? 'Open' : 'Closed',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.star_rounded,
                                    color: Colors.amber,
                                    size: 16,
                                  ),
                                  Text(
                                    ' ${r.rating.toStringAsFixed(1)} (${r.totalReviews}+)',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                      color: Colors.amber,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  if (r.isCompanyPartner)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          colors: [
                                            Color(0xFF8DC63F),
                                            Color(0xFF5DA020),
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: const Text(
                                        'Company Partner',
                                        style: TextStyle(
                                          color: Colors.black,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  const SizedBox(width: 6),
                                  if (r.distanceLabel.isNotEmpty) ...[
                                    Text(
                                      '· ${r.distanceLabel}',
                                      style: TextStyle(
                                        color: isDark
                                            ? Colors.white54
                                            : Colors.black45,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              if (r.description != null) ...[
                                const SizedBox(height: 6),
                                Text(
                                  r.description!,
                                  style: TextStyle(
                                    color: isDark
                                        ? Colors.white54
                                        : Colors.black54,
                                    fontSize: 13,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ],
                          ),
                        ),

                        // ── Delivery info row ────────────────────────────────────────
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF1C1C1C)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: Colors.grey.withOpacity(0.15),
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        r.deliveryFeeLabel,
                                        style: TextStyle(
                                          color: isDark
                                              ? Colors.white
                                              : Colors.black87,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 13,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      const Text(
                                        'Pricing and fees',
                                        style: TextStyle(
                                          color: Colors.grey,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 32,
                                  color: Colors.grey.withOpacity(0.2),
                                ),
                                const SizedBox(width: 16),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      r.deliveryTimeLabel,
                                      style: TextStyle(
                                        color: isDark
                                            ? Colors.white
                                            : Colors.black87,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    const Text(
                                      'Delivery time',
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ── Menu sections ────────────────────────────────────────────────
                  ...menu.map(
                    (cat) => _MenuSection(
                      category: cat,
                      textColor: primaryTextColor,
                    ),
                  ),

                  const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
                ],
              ),

              // ── Cart FAB (appears when cart has items for this restaurant) ─────
              floatingActionButton: BlocBuilder<CartBloc, CartState>(
                builder: (_, cartState) {
                  if (cartState.items.isEmpty) return const SizedBox.shrink();
                  return FloatingActionButton.extended(
                    onPressed: () => context.push('/cart'),
                    backgroundColor: AppColors.primary,
                    icon: const Icon(
                      Icons.shopping_bag_outlined,
                      color: Colors.white,
                    ),
                    label: Text(
                      'Cart  ·  ${cartState.items.length} item${cartState.items.length > 1 ? 's' : ''}  ·  \$${cartState.total.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}

// ── Menu section (category + items list) ──────────────────────────────────────
class _MenuSection extends StatelessWidget {
  final MenuCategoryDto category;
  final Color textColor;

  const _MenuSection({required this.category, required this.textColor});

  @override
  Widget build(BuildContext context) {
    if (category.items.isEmpty)
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 10),
            child: Text(
              category.name,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: textColor,
              ),
            ),
          ),
          ...category.items.map((item) => _MenuItemTile(item: item)),
        ],
      ),
    );
  }
}

// ── Single menu item row ───────────────────────────────────────────────────────
class _MenuItemTile extends StatelessWidget {
  final MenuItemDto item;

  const _MenuItemTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cartBloc = context.read<CartBloc>();

    return GestureDetector(
      onTap: () => context.push('/menu-item/${item.id}'),
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1C1C1C) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.withOpacity(0.1)),
        ),
        child: Row(
          children: [
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (item.isPopular)
                        Container(
                          margin: const EdgeInsets.only(right: 6),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.orange.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'Popular',
                            style: TextStyle(
                              color: Colors.orange,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      Flexible(
                        child: Text(
                          item.name,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: isDark ? Colors.white : Colors.black87,
                            decoration: item.isAvailable
                                ? null
                                : TextDecoration.lineThrough,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  if (item.description != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      item.description!,
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      if (item.hasDiscount) ...[
                        Text(
                          '₦${item.discountPrice!.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: AppColors.primaryDark,
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '₦${item.price.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ] else
                        Text(
                          '₦${item.price.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: AppColors.primaryDark,
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                      const SizedBox(width: 8),
                      if (item.calories != null)
                        Text(
                          '${item.calories} kcal',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 11,
                          ),
                        ),
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.access_time,
                        size: 11,
                        color: Colors.grey,
                      ),
                      Text(
                        ' ${item.prepTimeMin} min',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            // Image + Add button
            Column(
              children: [
                if (item.imageUrl != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: CachedNetworkImage(
                      imageUrl: item.imageUrl!,
                      width: 80,
                      height: 70,
                      fit: BoxFit.cover,
                      errorWidget: (_, __, ___) => Container(
                        width: 80,
                        height: 70,
                        color: const Color(0xFF2A2A2A),
                        child: const Icon(
                          Icons.fastfood,
                          color: Colors.white38,
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 6),
                _AddToCartButton(item: item, cartBloc: cartBloc),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Add to cart button ─────────────────────────────────────────────────────────
class _AddToCartButton extends StatelessWidget {
  final MenuItemDto item;
  final CartBloc cartBloc;

  const _AddToCartButton({required this.item, required this.cartBloc});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartBloc, CartState>(
      builder: (_, state) {
        final inCart = state.itemCount(item.id);

        if (!item.isAvailable) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.grey.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'Unavailable',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          );
        }

        if (inCart == 0) {
          return GestureDetector(
            onTap: () =>
                cartBloc.add(CartItemAdded(menuItemId: item.id, quantity: 1)),
            child: Container(
              width: 80,
              padding: const EdgeInsets.symmetric(vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(20),
              ),
              alignment: Alignment.center,
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add, color: Colors.white, size: 14),
                  SizedBox(width: 2),
                  Text(
                    'Add',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        // Quantity stepper
        return Container(
          width: 80,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              GestureDetector(
                onTap: () => cartBloc.add(CartItemRemoved(item.id)),
                child: const SizedBox(
                  width: 24,
                  height: 28,
                  child: Icon(Icons.remove, color: Colors.white, size: 14),
                ),
              ),
              Text(
                '$inCart',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
              GestureDetector(
                onTap: () => cartBloc.add(
                  CartItemAdded(menuItemId: item.id, quantity: 1),
                ),
                child: const SizedBox(
                  width: 24,
                  height: 28,
                  child: Icon(Icons.add, color: Colors.white, size: 14),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ── Skeleton loading ───────────────────────────────────────────────────────────
class _DetailSkeleton extends StatelessWidget {
  const _DetailSkeleton();

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Shimmer.fromColors(
      baseColor: const Color(0xFF2A2A2A),
      highlightColor: const Color(0xFF3A3A3A),
      child: Column(
        children: [
          Container(height: 250, color: const Color(0xFF2A2A2A)),
          const SizedBox(height: 16),
          ...List.generate(
            5,
            (i) => Container(
              height: 90,
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              decoration: BoxDecoration(
                color: const Color(0xFF2A2A2A),
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _CircleOverlayBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool isFavorite;

  const _CircleOverlayBtn({
    required this.icon,
    required this.onTap,
    required this.isFavorite,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.5),
        shape: BoxShape.circle,
      ),
      child: Icon(
        icon,
        color: isFavorite ? Colors.red : Colors.white,
        size: 18,
      ),
    ),
  );
}
