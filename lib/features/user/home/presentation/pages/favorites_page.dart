import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:uber_eats/core/theme/app_theme.dart';
import 'package:uber_eats/features/user/home/data/controller/favorites_controller.dart';
import 'package:uber_eats/features/user/home/data/entities/favourite_meal.dart';

import '../../data/entities/favourite_restaurant.dart';

class RecentlySavedItem {
  final String id;
  final String name;
  final String restaurantName;
  final String? imageUrl;

  const RecentlySavedItem({
    required this.id,
    required this.name,
    required this.restaurantName,
    this.imageUrl,
  });
}
//
// // ════════════════════════════════════════════════════════════════════════════
// // MOCK DATA
// // ════════════════════════════════════════════════════════════════════════════
//
// const _restaurants = [
//   FavouriteRestaurant(
//     id: 'r1',
//     name: 'Pizza Palace',
//     cuisine: 'Pizza • Italian',
//     imageUrl: 'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=600',
//     logoUrl:
//         'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=100',
//     rating: 4.7,
//     deliveryTime: '30-40 min',
//     deliveryFee: '\$1.99',
//     distance: '2.3 km',
//     isOpen: true,
//   ),
//   FavouriteRestaurant(
//     id: 'r2',
//     name: 'Burger Hub',
//     cuisine: 'Burgers • American',
//     imageUrl:
//         'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=600',
//     logoUrl: 'https://images.unsplash.com/photo-1550547660-d9450f859349?w=100',
//     rating: 4.6,
//     deliveryTime: '25-35 min',
//     deliveryFee: '\$0.99',
//     distance: '1.8 km',
//     isOpen: true,
//   ),
// ];
//
// const _meals = [
//   FavouriteMeal(
//     id: 'm1',
//     name: 'Creamy Alfredo Pasta',
//     restaurantName: 'Pizza Palace',
//     imageUrl:
//         'https://images.unsplash.com/photo-1473093295043-cdd812d0e601?w=300',
//     price: 12.99,
//     originalPrice: 15.99,
//     rating: 4.7,
//   ),
//   FavouriteMeal(
//     id: 'm2',
//     name: 'Classic Beef Burger',
//     restaurantName: 'Burger Hub',
//     imageUrl:
//         'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=300',
//     price: 9.49,
//     originalPrice: 11.49,
//     rating: 4.6,
//   ),
//   FavouriteMeal(
//     id: 'm3',
//     name: 'Salmon Sushi Roll',
//     restaurantName: 'Sushi Master',
//     imageUrl:
//         'https://images.unsplash.com/photo-1569050467447-ce54b3bbc37d?w=300',
//     price: 13.99,
//     originalPrice: 16.99,
//     rating: 4.8,
//   ),
//   FavouriteMeal(
//     id: 'm4',
//     name: 'Chicken Teriyaki Bowl',
//     restaurantName: 'Tokyo Kitchen',
//     imageUrl: 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=300',
//     price: 10.99,
//     originalPrice: 12.99,
//     rating: 4.5,
//   ),
// ];

const _recentlySaved = [
  RecentlySavedItem(
    id: 's1',
    name: 'Chicken Tacos',
    restaurantName: 'Taco Fiesta',
    imageUrl:
        'https://images.unsplash.com/photo-1565299585323-38d6b0865b47?w=300',
  ),
  RecentlySavedItem(
    id: 's2',
    name: 'Chocolate Cake',
    restaurantName: 'Sweet Treats',
    imageUrl:
        'https://images.unsplash.com/photo-1578985545062-69928b1d9587?w=300',
  ),
  RecentlySavedItem(
    id: 's3',
    name: 'Pad Thai',
    restaurantName: 'Thai Spice',
    imageUrl: 'https://images.unsplash.com/photo-1559314809-0d155014e29e?w=300',
  ),
  RecentlySavedItem(
    id: 's4',
    name: 'Caesar Salad',
    restaurantName: 'Green Fresh',
    imageUrl:
        'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=300',
  ),
  RecentlySavedItem(
    id: 's5',
    name: 'Veggie Pizza',
    restaurantName: 'Pizza Palace',
    imageUrl:
        'https://images.unsplash.com/photo-1604382354936-07c5d9983bd3?w=300',
  ),
];

// ════════════════════════════════════════════════════════════════════════════
// DESIGN TOKENS
// ════════════════════════════════════════════════════════════════════════════

final green = AppColors.primary;
final greenLight = AppColors.success;
final red = AppColors.error;

// ════════════════════════════════════════════════════════════════════════════
// FAVOURITES PAGE
// ════════════════════════════════════════════════════════════════════════════

class FavouritesPage extends StatefulWidget {
  const FavouritesPage({super.key});

  @override
  State<FavouritesPage> createState() => _FavouritesPageState();
}

class _FavouritesPageState extends State<FavouritesPage> {
  int _filterIdx = 0;
  bool _searchActive = false;
  final _searchCtrl = TextEditingController();
  final _searchFocus = FocusNode();

  // Heart toggle states keyed by item id
  final Set<String> _unfavourited = {};

  static const _filters = [
    (Icons.grid_view_rounded, 'All'),
    (Icons.storefront_outlined, 'Restaurants'),
    (Icons.lunch_dining_outlined, 'Meals'),
    (Icons.access_time_outlined, 'Recently Added'),
    (Icons.local_offer_outlined, 'Offers'),
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _toggleFav(String id) => setState(() {
    if (_unfavourited.contains(id)) {
      _unfavourited.remove(id);
    } else {
      _unfavourited.add(id);
    }
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final _bg = isDark ? AppColors.darkBg : AppColors.lightBg;
    final textPri = isDark ? AppColors.textWhite : AppColors.textDark;
    final textSec = isDark ? AppColors.textGreyDark : AppColors.textGreyLight;
    final cardBg = isDark ? AppColors.darkCard : AppColors.lightCard;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return Consumer<FavoritesController>(
      builder: (context, favorites, _) {
        final restaurants = favorites.restaurants;
        final meals = favorites.meals;

        return Scaffold(
          backgroundColor: _bg,
          body: SafeArea(
            child: Column(
              children: [
                // ── Header ──────────────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Favorites',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                                color: textPri,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Your saved restaurants and meals',
                              style: TextStyle(fontSize: 13, color: textSec),
                            ),
                          ],
                        ),
                      ),
                      // Search icon button
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // ── Search bar ───────────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: border),
                    ),
                    child: Row(
                      children: [
                        const SizedBox(width: 14),
                        Icon(Icons.search_rounded, color: textSec, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _searchCtrl,
                            focusNode: _searchFocus,
                            style: TextStyle(fontSize: 14, color: textPri),
                            decoration: InputDecoration(
                              hintText: 'Search favorites...',
                              hintStyle: TextStyle(
                                color: textSec,
                                fontSize: 14,
                              ),
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ),
                        if (_searchCtrl.text.isNotEmpty)
                          GestureDetector(
                            onTap: () {
                              _searchCtrl.clear();
                              setState(() {});
                            },
                            child: Padding(
                              padding: EdgeInsets.only(right: 12),
                              child: Icon(
                                Icons.close_rounded,
                                size: 16,
                                color: textSec,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                // ── Filter chips ─────────────────────────────────────────────
                SizedBox(
                  height: 40,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: _filters.length,
                    separatorBuilder: (_, __) => SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final active = i == _filterIdx;
                      return GestureDetector(
                        onTap: () => setState(() => _filterIdx = i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: active ? green : cardBg,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: active ? green : border),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _filters[i].$1,
                                size: 15,
                                color: active ? Colors.white : textSec,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                _filters[i].$2,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: active
                                      ? FontWeight.w700
                                      : FontWeight.normal,
                                  color: active ? Colors.white : textPri,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 6),

                // ── Body ─────────────────────────────────────────────────────
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.only(bottom: 24),
                    children: [
                      // ── Favourite Restaurants ──────────────────────────────
                      if (restaurants.isNotEmpty) ...[
                        _SectionHeader(
                          title: 'Favorite Restaurants',
                          onViewAll: () {},
                          isDark: isDark,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: restaurants
                                .map(
                                  (r) => Expanded(
                                    child: Padding(
                                      padding: EdgeInsets.only(
                                        left: restaurants.indexOf(r) == 0
                                            ? 0
                                            : 4,
                                        right: restaurants.indexOf(r) == 0
                                            ? 4
                                            : 0,
                                      ),
                                      child: _RestaurantCard(
                                        restaurant: r,
                                        isFav: favorites.isRestaurantFavorite(
                                          r.id,
                                        ),
                                        onFavTap: () =>
                                            favorites.toggleRestaurant(r),
                                        isDark: isDark,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        ),

                        const SizedBox(height: 24),
                      ],

                      // ── Saved Meals ────────────────────────────────────────
                      if (meals.isNotEmpty) ...[
                        _SectionHeader(
                          title: 'Saved Meals',
                          onViewAll: () {},
                          isDark: isDark,
                        ),

                        SizedBox(
                          height: 230,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: meals.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 10),
                            itemBuilder: (_, i) => _MealCard(
                              meal: meals[i],
                              isFav: favorites.isMealFavorite(meals[i].id),
                              onFavTap: () => favorites.toggleMeal(meals[i]),
                              onAdd: () {},
                              isDark: isDark,
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),
                      ],

                      // ── Recently Saved ─────────────────────────────────────
                      // _SectionHeader(
                      //   title: 'Recently Saved',
                      //   onViewAll: () {},
                      //   isDark: isDark,
                      // ),
                      // SizedBox(
                      //   height: 145,
                      //   child: ListView.separated(
                      //     scrollDirection: Axis.horizontal,
                      //     padding: const EdgeInsets.symmetric(horizontal: 16),
                      //     itemCount: _recentlySaved.length,
                      //     separatorBuilder: (_, __) =>
                      //         const SizedBox(width: 10),
                      //     itemBuilder: (_, i) => _RecentCard(
                      //       item: _recentlySaved[i],
                      //       isDark: isDark,
                      //     ),
                      //   ),
                      // ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// SECTION HEADER
// ════════════════════════════════════════════════════════════════════════════

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback onViewAll;
  final bool isDark;

  const _SectionHeader({
    required this.title,
    required this.onViewAll,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final textPri = isDark ? AppColors.textWhite : AppColors.textDark;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Row(
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: textPri,
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: onViewAll,
            child: Row(
              children: [
                Text(
                  'View all',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: green,
                  ),
                ),
                SizedBox(width: 2),
                Icon(Icons.chevron_right_rounded, size: 16, color: green),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// RESTAURANT CARD — two-column grid
// ════════════════════════════════════════════════════════════════════════════

class _RestaurantCard extends StatelessWidget {
  final FavouriteRestaurant restaurant;
  final bool isFav;
  final VoidCallback onFavTap;
  final bool isDark;

  const _RestaurantCard({
    required this.restaurant,
    required this.isFav,
    required this.onFavTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark ? AppColors.darkCard : AppColors.lightCard;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textSec = isDark ? AppColors.textGreyDark : AppColors.textGreyLight;
    final textPri = isDark ? AppColors.textWhite : AppColors.textDark;

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Image area ────────────────────────────────────────────────
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
                child: CachedNetworkImage(
                  imageUrl: restaurant.imageUrl ?? '',
                  height: 120,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => Container(
                    height: 120,
                    color: border,
                    child: Icon(
                      Icons.restaurant_outlined,
                      color: textSec,
                      size: 32,
                    ),
                  ),
                ),
              ),
              // "Open Now" badge
              if (restaurant.isOpen)
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: green,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Open Now',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              // Heart button
              Positioned(
                top: 8,
                right: 8,
                child: _HeartBtn(isFav: isFav, onTap: onFavTap, isDark: isDark),
              ),
              // Logo badge bottom-left
              Positioned(
                bottom: 8,
                left: 8,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.12),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                  clipBehavior: Clip.hardEdge,
                  child: restaurant.logoUrl != null
                      ? CachedNetworkImage(
                          imageUrl: restaurant.logoUrl!,
                          fit: BoxFit.cover,
                        )
                      : Icon(
                          Icons.restaurant_outlined,
                          size: 20,
                          color: textSec,
                        ),
                ),
              ),
            ],
          ),

          // ── Info ──────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  restaurant.name,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: textPri,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  restaurant.cuisine,
                  style: TextStyle(fontSize: 11, color: textSec),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                // Rating · time · fee · distance
                Wrap(
                  spacing: 4,
                  children: [
                    _MetaDot(
                      Icons.star_rounded,
                      '${restaurant.rating}',
                      Colors.amber,
                      textPri,
                    ),
                    _Sep(textSec),
                    _MetaText(restaurant.deliveryTime, textSec),
                    _Sep(textSec),
                    _MetaText(restaurant.deliveryFee, textSec),
                    _Sep(textSec),
                    _MetaText(restaurant.distance, textSec),
                  ],
                ),
                const SizedBox(height: 10),
                // Action buttons
                Row(
                  children: [
                    Expanded(
                      child: _ActionBtn(
                        label: 'View More',
                        filled: true,
                        onTap: () => context.push('/restaurant/${restaurant.id}'),
                        isDark: isDark,
                      ),
                    ),

                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// MEAL CARD — horizontal scroll
// ════════════════════════════════════════════════════════════════════════════

class _MealCard extends StatelessWidget {
  final FavouriteMeal meal;
  final bool isFav;
  final VoidCallback onFavTap, onAdd;
  final bool isDark;

  const _MealCard({
    required this.meal,
    required this.isFav,
    required this.onFavTap,
    required this.onAdd,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final textPri = isDark ? AppColors.textWhite : AppColors.textDark;
    final textSec = isDark ? AppColors.textGreyDark : AppColors.textGreyLight;
    final cardBg = isDark ? AppColors.darkCard : AppColors.lightCard;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return Container(
      width: 155,
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 6),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(14),
                ),
                child: CachedNetworkImage(
                  imageUrl: meal.imageUrl ?? '',
                  width: 155,
                  height: 110,
                  fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => Container(
                    width: 155,
                    height: 110,
                    color: border,
                    child: Icon(
                      Icons.fastfood_outlined,
                      color: textSec,
                      size: 32,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: _HeartBtn(
                  isFav: isFav,
                  onTap: onFavTap,
                  size: 30,
                  isDark: isDark,
                ),
              ),
            ],
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  meal.name,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: textPri,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 1),
                Text(
                  meal.restaurantName,
                  style: TextStyle(fontSize: 10, color: textSec),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Text(
                      '₦${meal.price.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: green,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '₦${meal.originalPrice.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 10,
                        color: textSec,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      color: Colors.amber,
                      size: 12,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      '${meal.rating}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: textPri,
                      ),
                    ),
                    const Spacer(),
                    // Add button
                    GestureDetector(
                      onTap: onAdd,
                      child: Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: green,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.add_rounded,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// RECENTLY SAVED CARD
// ════════════════════════════════════════════════════════════════════════════

class _RecentCard extends StatelessWidget {
  final RecentlySavedItem item;
  final bool isDark;

  const _RecentCard({required this.item, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final textSec = isDark ? AppColors.textGreyDark : AppColors.textGreyLight;
    final textPri = isDark ? AppColors.textWhite : AppColors.textDark;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return SizedBox(
      width: 115,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: CachedNetworkImage(
              imageUrl: item.imageUrl ?? '',
              width: 115,
              height: 100,
              fit: BoxFit.cover,
              errorWidget: (_, __, ___) => Container(
                width: 115,
                height: 100,
                color: border,
                child: Icon(Icons.fastfood_outlined, color: textSec, size: 28),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            item.name,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: textPri,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 1),
          Text(
            item.restaurantName,
            style: TextStyle(fontSize: 10, color: textSec),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// SHARED MICRO-WIDGETS
// ════════════════════════════════════════════════════════════════════════════

/// Circular icon button (header actions)
class _IconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool isDark;

  const _IconBtn({
    required this.icon,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final _cardBg = isDark ? AppColors.darkCard : AppColors.lightCard;
    final _border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textPri = isDark ? AppColors.textWhite : AppColors.textDark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: _cardBg,
          shape: BoxShape.circle,
          border: Border.all(color: _border),
        ),
        child: Icon(icon, size: 20, color: textPri),
      ),
    );
  }
}

/// Red heart toggle button overlaid on images
class _HeartBtn extends StatelessWidget {
  final bool isFav;
  final VoidCallback onTap;
  final double size;
  final bool isDark;

  const _HeartBtn({
    required this.isFav,
    required this.onTap,
    this.size = 34,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final textSec = isDark ? AppColors.textGreyDark : AppColors.textGreyLight;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
        child: Icon(
          isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          color: isFav ? red : textSec,
          size: size * 0.50,
        ),
      ),
    );
  }
}

/// "Order Again" / "View Menu" action button
class _ActionBtn extends StatelessWidget {
  final String label;
  final bool filled;
  final VoidCallback onTap;
  final bool isDark;

  const _ActionBtn({
    required this.label,
    required this.filled,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final textPri = isDark ? AppColors.textWhite : AppColors.textDark;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 34,
        decoration: BoxDecoration(
          color: filled ? green : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: filled ? null : Border.all(color: border),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: filled ? Colors.white : textPri,
          ),
        ),
      ),
    );
  }
}

class _MetaDot extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  final Color textColor;

  const _MetaDot(this.icon, this.text, this.color, this.textColor);

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 11, color: color),
      const SizedBox(width: 2),
      Text(
        text,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    ],
  );
}

class _MetaText extends StatelessWidget {
  final String text;
  final Color textColor;

  const _MetaText(this.text, this.textColor);

  @override
  Widget build(BuildContext context) =>
      Text(text, style: TextStyle(fontSize: 10, color: textColor));
}

class _Sep extends StatelessWidget {
  final Color textColor;

  const _Sep(this.textColor);

  @override
  Widget build(BuildContext context) =>
      Text('·', style: TextStyle(fontSize: 10, color: textColor));
}
