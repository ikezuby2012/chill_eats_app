import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:uber_eats/core/theme/app_theme.dart';
import 'package:uber_eats/core/utils/UIStateStatus.dart';
import 'package:uber_eats/features/home/domain/entities/food_entity.dart';
import 'package:uber_eats/features/home/presentation/widgets/best_choice_row.dart';
import 'package:uber_eats/features/home/presentation/widgets/food_carousel_card.dart';
import 'package:uber_eats/features/home/presentation/widgets/food_item_carousel.dart';
import 'package:uber_eats/features/user/home/data/controller/favorites_controller.dart';
import 'package:uber_eats/features/user/home/data/entities/favourite_restaurant.dart';
import 'package:uber_eats/features/user/home/presentation/bloc/restaurant_bloc.dart';
import 'package:uber_eats/features/user/home/presentation/bloc/restaurant_state.dart';
import 'package:uber_eats/features/user/home/presentation/bloc/user_home_bloc.dart';
import 'package:uber_eats/features/user/home/presentation/pages/favorites_page.dart';
import 'package:uber_eats/features/user/home/presentation/widget/delivery_tab_loading_widget.dart';

class DeliveryTabContent extends StatefulWidget {
  const DeliveryTabContent({super.key});

  @override
  State<DeliveryTabContent> createState() => _DeliveryTabContentState();
}

class _DeliveryTabContentState extends State<DeliveryTabContent> {
  int _carouselIndex = 0;
  final _carouselCtrl = PageController();
  Timer? _autoScroll;

  @override
  void initState() {
    super.initState();
    _autoScroll = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted) return;
      final next = (_carouselIndex + 1) % _promoSlides.length;
      _carouselCtrl.animateToPage(
        next,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _autoScroll?.cancel();
    _carouselCtrl.dispose();
    super.dispose();
  }

  static const _promoSlides = [
    _PromoSlide(
      title: 'Order From Grace',
      subtitle: 'restaurants and cafes',
      badge: 'AD',
      bgColor: Color(0xFF1A3A2A),
      imgUrl:
          'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=600',
    ),
    _PromoSlide(
      title: 'Free Delivery Today',
      subtitle: 'On orders over \$15',
      badge: 'DEAL',
      bgColor: Color(0xFF1A2A3A),
      imgUrl:
          'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=600',
    ),
    _PromoSlide(
      title: 'Lunch Specials',
      subtitle: 'Available 11am – 3pm',
      badge: 'NEW',
      bgColor: Color(0xFF3A1A2A),
      imgUrl: 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=600',
    ),
  ];

  static const _featuredRestaurants = [
    _RestaurantCard(
      Id: "",
      name: 'San Fran Chops',
      tags: 'American • Steakhouse',
      rating: 4.8,
      reviewCount: 320,
      deliveryTime: '20–35 min',
      deliveryFee: 'Free',
      imgUrl: 'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=400',
    ),
    _RestaurantCard(
      Id: "",
      name: 'Lumbar Hall',
      tags: 'Burgers • Casual',
      rating: 4.5,
      reviewCount: 180,
      deliveryTime: '25–40 min',
      deliveryFee: '\$1.99',
      imgUrl:
          'https://images.unsplash.com/photo-1414235077428-338989a2e8c0?w=400',
    ),
    _RestaurantCard(
      Id: "",
      name: 'African Flavour',
      tags: 'African • Fusion',
      rating: 4.7,
      reviewCount: 95,
      deliveryTime: '30–45 min',
      deliveryFee: 'Free',
      imgUrl:
          'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=400',
    ),
  ];

  static const _AfricaCuisine = [];

  static const _sweetTreats = [
    _RestaurantCard(
      Id: "",
      name: 'Ice Cream Bar',
      tags: 'Ice Cream • Shakes',
      rating: 4.8,
      reviewCount: 440,
      deliveryTime: '12–22 min',
      deliveryFee: 'Free',
      imgUrl:
          'https://images.unsplash.com/photo-1488900128323-21503983a07e?w=300',
    ),
  ];

  static const _pickUpFree = [
    _RestaurantCard(
      Id: "",
      name: 'Chilli Farm',
      tags: 'Mexican • Spicy',
      rating: 4.4,
      reviewCount: 88,
      deliveryTime: '5–10 min pickup',
      deliveryFee: 'Free pickup',
      imgUrl:
          'https://images.unsplash.com/photo-1565299585323-38d6b0865b47?w=300',
    ),
    _RestaurantCard(
      Id: "",
      name: 'Sushi Yama',
      tags: 'Japanese • Sushi',
      rating: 4.7,
      reviewCount: 295,
      deliveryTime: '5–15 min pickup',
      deliveryFee: 'Free pickup',
      imgUrl:
          'https://images.unsplash.com/photo-1569050467447-ce54b3bbc37d?w=300',
    ),
    _RestaurantCard(
      Id: "",
      name: 'Pasta Roma',
      tags: 'Italian • Pasta',
      rating: 4.6,
      reviewCount: 177,
      deliveryTime: '8–15 min pickup',
      deliveryFee: 'Free pickup',
      imgUrl:
          'https://images.unsplash.com/photo-1414235077428-338989a2e8c0?w=300',
    ),
  ];

  static const _stories = [
    _StoryCard(
      title: '10 Best Burgers in the City',
      category: 'Food Guide',
      imgUrl:
          'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=300',
    ),
    _StoryCard(
      title: 'How to Build the Perfect Salad',
      category: 'Nutrition',
      imgUrl:
          'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=300',
    ),
    _StoryCard(
      title: 'Maplewood Tables',
      category: 'Restaurant Spotlight',
      imgUrl:
          'https://images.unsplash.com/photo-1414235077428-338989a2e8c0?w=300',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkBg : const Color(0xFFF8F8F8);

    return BlocBuilder<RestaurantBloc, RestaurantState>(
      builder: (_, state) {
        return CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // Promo banner
            // SliverToBoxAdapter(child: PromoBanner()),
            // Category pills
            // SliverToBoxAdapter(child: CategoryRow()),
            // Sushi subcategory
            // SliverToBoxAdapter(child: SushiCategoryRow()),
            // Food carousel
            const SliverToBoxAdapter(child: SizedBox(height: 10)),
            SliverToBoxAdapter(
              child: _FilterChips(
                chips: state.categories.map((e) => e.name).toList(),
                isDark: isDark,
                status: state.status == RestaurantStatus.loading
                    ? UIStateStatus.loading
                    : UIStateStatus.success,
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 10)),
            SliverToBoxAdapter(
              child: _PromoCarousel(
                slides: _promoSlides,
                ctrl: _carouselCtrl,
                current: _carouselIndex,
                onChanged: (i) => setState(() => _carouselIndex = i),
                isDark: isDark,
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 10)),
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionHeader(
                    title: 'Featured',
                    actionLabel: 'See all',
                    isDark: isDark,
                  ),
                  _HorizontalRestaurantList(
                    items: state.featured
                        .map(
                          (e) => _RestaurantCard(
                            Id: e.id,
                            name: e.name,
                            tags: "",
                            rating: e.rating,
                            reviewCount: e.totalReviews,
                            deliveryTime:
                                "${e.estDeliveryMin}-${e.estDeliveryMax} min",
                            deliveryFee: e.deliveryFeeLabel,
                            imgUrl:
                                e.bannerUrl ??
                                "https://images.unsplash.com/photo-1414235077428-338989a2e8c0?w=300",
                          ),
                        )
                        .toList(), //_featuredRestaurants,
                    isDark: isDark,
                    cardWidth: 220,
                    status: state.status == RestaurantStatus.loading
                        ? UIStateStatus.loading
                        : UIStateStatus.success,
                  ),

                  const SizedBox(height: 8),

                  // 4. Popular near you
                  _SectionHeader(
                    title: 'Popular near you',
                    actionLabel: 'See all',
                    isDark: isDark,
                  ),
                  _PopularList(
                    items: state.popularRestaurants
                        .map(
                          (e) => _PopularCard(
                            Id: e.id,
                            name: e.name,
                            tags: e.name,
                            rating: e.rating,
                            deliveryTime:
                                "${e.estDeliveryMin}-${e.estDeliveryMax} min",
                            isAd: true,
                            discount: "",
                            imgUrl: e.bannerUrl ?? "",
                            logoUrl: e.logoUrl ?? "",
                          ),
                        )
                        .toList(),
                    isDark: isDark,
                    status: state.status == RestaurantStatus.loading
                        ? UIStateStatus.loading
                        : UIStateStatus.success,
                  ),

                  // 5. Today's offers
                  _SectionHeader(
                    title: "Recent offers",
                    actionLabel: 'See all',
                    isDark: isDark,
                  ),
                  _OffersStrip(
                    items: state.recentOffers
                        .map(
                          (e) => _OfferCard(
                            menuId: e.menuItemId,
                            name: e.menuItemName,
                            discount: "New",
                            imgUrl: e.menuItemImage ?? "",
                            minOrder: e.deliveryFee,
                          ),
                        )
                        .toList(),
                    isDark: isDark,
                    status: state.status == RestaurantStatus.loading
                        ? UIStateStatus.loading
                        : UIStateStatus.success,
                  ),

                  // 6. Quick eats
                  _SectionHeader(title: 'Quick eats', isDark: isDark),
                  _QuickEatsList(
                    items: state.quickEats
                        .map(
                          (e) => _QuickEatItem(
                            menuId: e.menuItemId,
                            name: e.menuItemName,
                            imgUrl: e.menuItemImage ?? "",
                            deliveryTime: e.deliveryTime,
                            tags: e.restaurantName,
                          ),
                        )
                        .toList(),
                    isDark: isDark,
                    status: state.status == RestaurantStatus.loading
                        ? UIStateStatus.loading
                        : UIStateStatus.success,
                  ),

                  // 7. Rewards for you
                  _RewardsSection(isDark: isDark),

                  // 8. Fresh AfricaCuisine
                  _SectionHeader(
                    title: 'Africa Cuisine',
                    actionLabel: 'See all',
                    isDark: isDark,
                  ),
                  _AfricaCuisineStrip(
                    items: state.africaCuisine
                        .map(
                          (e) => _GroceryItem(
                            menuId: e.menuItemId,
                            name: e.name,
                            imgUrl: e.imageUrl ?? "",
                            price: "₦${e.price}",
                          ),
                        )
                        .toList(),
                    isDark: isDark,
                    status: state.status == RestaurantStatus.loading
                        ? UIStateStatus.loading
                        : UIStateStatus.success,
                  ),

                  // 9. Sweet treats
                  _SectionHeader(
                    title: 'Chicken and Protein',
                    actionLabel: 'See all',
                    isDark: isDark,
                  ),
                  _HorizontalRestaurantList(
                    items: state.protein
                        .map(
                          (e) => _RestaurantCard(
                            Id: e.restaurantId,
                            name: e.name,
                            tags: e.categoryName,
                            rating: e.restaurantRating,
                            reviewCount: 20,
                            deliveryTime: e.deliveryTime,
                            deliveryFee: e.deliveryFee,
                            imgUrl:
                                e.imageUrl ??
                                "https://images.unsplash.com/photo-1414235077428-338989a2e8c0?w=300",
                          ),
                        )
                        .toList(),
                    isDark: isDark,
                    cardWidth: 200,
                    status: state.status == RestaurantStatus.loading
                        ? UIStateStatus.loading
                        : UIStateStatus.success,
                  ),

                  // 10. Pick it up for free
                  _SectionHeader(
                    title: 'Cheap Delivery fee',
                    actionLabel: 'See all',
                    isDark: isDark,
                  ),
                  _HorizontalRestaurantList(
                    items: state.cheapDelivery
                        .map(
                          (e) => _RestaurantCard(
                            Id: e.restaurantId,
                            name: e.menuItemName,
                            tags: "",
                            rating: e.restaurantRating,
                            reviewCount: 0,
                            deliveryTime: e.deliveryTime,
                            deliveryFee: "₦${e.deliveryFee}",
                            imgUrl:
                                e.menuItemImage ??
                                "https://images.unsplash.com/photo-1414235077428-338989a2e8c0?w=300",
                          ),
                        )
                        .toList(),
                    isDark: isDark,
                    cardWidth: 200,
                    status: state.status == RestaurantStatus.loading
                        ? UIStateStatus.loading
                        : UIStateStatus.success,
                  ),

                  // 11. Latest stories
                  _SectionHeader(title: 'Latest stories', isDark: isDark),
                  _StoriesStrip(items: _stories, isDark: isDark),

                  // 12. Bottom promo banner
                  _BottomBanner(isDark: isDark),

                  const SizedBox(height: 32),
                ],
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 20)),

            BlocBuilder<UserHomeBloc, UserHomeState>(
              builder: (context, state) {
                if (state.nearbyRestaurants.isNotEmpty) {
                  return SliverToBoxAdapter(child: FoodCarousel());
                }

                return const SliverToBoxAdapter(child: SizedBox.shrink());
              },
            ),
            // Best Choice section
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 20, 16, 8),
                child: Text(
                  'Best Choice',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: BestChoiceRow(
                status: state.status == RestaurantStatus.loading
                    ? UIStateStatus.loading
                    : UIStateStatus.success,
                foodItems: state.popularBestChoice
                    .map(
                      (e) => FoodItem(
                        id: e.menuItemId,
                        name: e.menuItemName,
                        description: e.description ?? "",
                        price: e.price,
                        imageUrl: e.menuItemImage ?? "",
                      ),
                    )
                    .toList(),
              ),
            ),
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 20, 16, 8),
                child: Text(
                  'Featured List',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: FoodItemCarousel(
                status: state.status == RestaurantStatus.loading
                    ? UIStateStatus.loading
                    : UIStateStatus.success,
                foodItems: state.internationalCuisine
                    .map(
                      (e) => FoodItem(
                        id: e.id,
                        name: e.name,
                        description:
                            '${e.categoryName} • ${e.restaurantName}' ?? "",
                        price: e.price,
                        imageUrl: e.imageUrl ?? "",
                      ),
                    )
                    .toList(),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        );
      },
    );
  }
}

class _PromoSlide {
  final String title, subtitle, badge, imgUrl;
  final Color bgColor;

  const _PromoSlide({
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.imgUrl,
    required this.bgColor,
  });
}

class _RestaurantCard {
  final String Id, name, tags, deliveryTime, deliveryFee, imgUrl;
  final double rating;
  final int reviewCount;

  const _RestaurantCard({
    required this.Id,
    required this.name,
    required this.tags,
    required this.rating,
    required this.reviewCount,
    required this.deliveryTime,
    required this.deliveryFee,
    required this.imgUrl,
  });
}

class _PopularCard {
  final String Id, name, tags, deliveryTime, imgUrl, logoUrl;
  final double rating;
  final bool isAd;
  final String? discount;

  const _PopularCard({
    required this.Id,
    required this.name,
    required this.tags,
    required this.rating,
    required this.deliveryTime,
    required this.isAd,
    required this.discount,
    required this.imgUrl,
    required this.logoUrl,
  });
}

class _OfferCard {
  final String menuId, name, discount, minOrder, imgUrl;

  const _OfferCard({
    required this.menuId,
    required this.name,
    required this.discount,
    required this.minOrder,
    required this.imgUrl,
  });
}

class _QuickEatItem {
  final String menuId, name, tags, deliveryTime, imgUrl;

  const _QuickEatItem({
    required this.menuId,
    required this.name,
    required this.tags,
    required this.deliveryTime,
    required this.imgUrl,
  });
}

class _GroceryItem {
  final String menuId, name, price, imgUrl;

  const _GroceryItem({
    required this.menuId,
    required this.name,
    required this.price,
    required this.imgUrl,
  });
}

class _StoryCard {
  final String title, category, imgUrl;

  const _StoryCard({
    required this.title,
    required this.category,
    required this.imgUrl,
  });
}

class _FilterChips extends StatefulWidget {
  final UIStateStatus status;
  final List<String> chips;
  final bool isDark;

  const _FilterChips({
    required this.chips,
    required this.isDark,
    required this.status,
  });

  @override
  State<_FilterChips> createState() => _FilterChipsState();
}

class _FilterChipsState extends State<_FilterChips> {
  int _selected = -1;

  @override
  Widget build(BuildContext context) {
    switch (widget.status) {
      case UIStateStatus.loading:
        return FilterChipsShimmer(isDark: widget.isDark);
      case UIStateStatus.empty:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.folder_open_rounded, size: 64, color: Colors.grey),
                const SizedBox(height: 16),
                Text(
                  'No data found here.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 15,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        );
      case UIStateStatus.error:
        return Center();
      case UIStateStatus.success:
        return SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: widget.chips.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final active = i == _selected;
              return GestureDetector(
                onTap: () => setState(() => _selected = active ? -1 : i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: active
                        ? AppColors.primary
                        : (widget.isDark ? AppColors.darkCard : Colors.white),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: active
                          ? AppColors.primary
                          : (widget.isDark
                                ? AppColors.darkBorder
                                : const Color(0xFFDDDDDD)),
                    ),
                  ),
                  child: Text(
                    widget.chips[i],
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: active ? FontWeight.w700 : FontWeight.normal,
                      color: active
                          ? Colors.black
                          : (widget.isDark ? Colors.white70 : Colors.black87),
                    ),
                  ),
                ),
              );
            },
          ),
        );
    }
  }
}

class _PromoCarousel extends StatelessWidget {
  final List<_PromoSlide> slides;
  final PageController ctrl;
  final int current;
  final ValueChanged<int> onChanged;
  final bool isDark;

  const _PromoCarousel({
    required this.slides,
    required this.ctrl,
    required this.current,
    required this.onChanged,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 12),
        SizedBox(
          height: 160,
          child: PageView.builder(
            controller: ctrl,
            itemCount: slides.length,
            onPageChanged: onChanged,
            itemBuilder: (_, i) {
              final s = slides[i];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CachedNetworkImage(
                        imageUrl: s.imgUrl,
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) =>
                            Container(color: s.bgColor),
                      ),
                      // Gradient overlay
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              s.bgColor.withOpacity(0.85),
                              s.bgColor.withOpacity(0.2),
                            ],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                        ),
                      ),
                      // Text
                      Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.25),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                s.badge,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              s.title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                height: 1.1,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              s.subtitle,
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.85),
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                'Order Now',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        // Page dots
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            slides.length,
            (i) => AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: i == current ? 20 : 6,
              height: 6,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: i == current
                    ? AppColors.primary
                    : AppColors.textGrey.withOpacity(0.4),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// REUSABLE SECTION HEADER
// ═════════════════════════════════════════════════════════════════════════════
class _SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final bool isDark;

  const _SectionHeader({
    required this.title,
    this.actionLabel,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w900,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
          ),
          if (actionLabel != null)
            GestureDetector(
              onTap: () {},
              child: Text(
                actionLabel!,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HorizontalRestaurantList extends StatelessWidget {
  final UIStateStatus status;
  final List<_RestaurantCard> items;
  final bool isDark;
  final double cardWidth;

  const _HorizontalRestaurantList({
    required this.items,
    required this.isDark,
    required this.cardWidth,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case UIStateStatus.empty:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.folder_open_rounded, size: 64, color: Colors.grey),
                const SizedBox(height: 16),
                Text(
                  'No data found here.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 15,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        );
      case UIStateStatus.error:
        return Center();
      case UIStateStatus.loading:
        return HorizontalCardListShimmer(
          isDark: isDark,
          cardWidth: cardWidth,
          cardHeight: 220,
        );
      case UIStateStatus.success:
        return SizedBox(
          height: 220,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (_, i) => _SmallRestaurantCard(
              item: items[i],
              isDark: isDark,
              width: cardWidth,
            ),
          ),
        );
    }
  }
}

class _SmallRestaurantCard extends StatelessWidget {
  final _RestaurantCard item;
  final bool isDark;
  final double width;

  const _SmallRestaurantCard({
    required this.item,
    required this.isDark,
    required this.width,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<FavoritesController>(
      builder: (context, favorites, _) {
        final isFavorite = favorites.isRestaurantFavorite(item.Id);

        return GestureDetector(
          onTap: () => context.push('/restaurant/${item.Id}'),
          child: SizedBox(
            width: width,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: CachedNetworkImage(
                        imageUrl: item.imgUrl,
                        width: width,
                        height: 140,
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) => Container(
                          width: width,
                          height: 140,
                          color: AppColors.darkCard,
                          child: const Icon(
                            Icons.restaurant,
                            color: AppColors.textGrey,
                            size: 32,
                          ),
                        ),
                      ),
                    ),
                    // Delivery fee badge
                    Positioned(
                      bottom: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color:
                              item.deliveryFee == 'Free' ||
                                  item.deliveryFee.contains('free')
                              ? AppColors.primary
                              : Colors.black.withOpacity(0.7),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          item.deliveryFee,
                          style: TextStyle(
                            color:
                                item.deliveryFee == 'Free' ||
                                    item.deliveryFee.contains('free')
                                ? Colors.black
                                : Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    // Heart
                    Positioned(
                      top: 8,
                      right: 8,
                      child: GestureDetector(
                        onTap: () async => await favorites.toggleRestaurant(
                          FavouriteRestaurant(
                            id: item.Id,
                            name: item.name,
                            cuisine: "",
                            imageUrl: item.imgUrl,
                            logoUrl: "",
                            rating: item.rating,
                            deliveryTime: item.deliveryTime,
                            deliveryFee: item.deliveryFee,
                            distance: "",
                            isOpen: true,
                          ),
                        ),
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.45),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isFavorite ? Icons.favorite : Icons.favorite_border,
                            color: isFavorite ? Colors.red : Colors.white,
                            size: 14,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  item.name,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      color: Colors.amber,
                      size: 13,
                    ),
                    Text(
                      ' ${item.rating} (${item.reviewCount}+)',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textGrey,
                      ),
                    ),
                    const Text(
                      ' · ',
                      style: TextStyle(color: AppColors.textGrey),
                    ),
                    Text(
                      item.deliveryTime,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textGrey,
                      ),
                    ),
                  ],
                ),
                Text(
                  item.tags,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textGrey,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PopularList extends StatelessWidget {
  final List<_PopularCard> items;
  final bool isDark;
  final UIStateStatus status;

  const _PopularList({
    required this.items,
    required this.isDark,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;

    switch (status) {
      case UIStateStatus.success:
        return SizedBox(
          height: 210,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (_, i) => _PopularCardWidget(
              item: items[i],
              isDark: isDark,
              width: screenW * 0.78,
            ),
          ),
        );

      case UIStateStatus.loading:
        return PopularListShimmer(isDark: isDark);

      case UIStateStatus.empty:
        return SizedBox(
          height: 210,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.auto_awesome, size: 40, color: Colors.grey.shade400),
                const SizedBox(height: 8),
                const Text(
                  'All quiet here',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  'Check back later for new arrivals.',
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
                ),
              ],
            ),
          ),
        );

      case UIStateStatus.error:
        return SizedBox(
          height: 210,
          child: Center(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.red.withOpacity(0.15)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    color: Colors.redAccent,
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Something went wrong',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: Colors.redAccent,
                          ),
                        ),
                        Text(
                          'We couldn\'t load the content. Swipe down to retry.',
                          style: TextStyle(
                            color: Colors.red.shade400,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
    }
  }
}

class _OffersStrip extends StatelessWidget {
  final List<_OfferCard> items;
  final bool isDark;
  final UIStateStatus status;

  const _OffersStrip({
    required this.items,
    required this.isDark,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = isDark ? Colors.white : Colors.black87;
    final subTextColor = isDark ? Colors.white54 : AppColors.textGrey;

    switch (status) {
      case UIStateStatus.success:
        return SizedBox(
          height: 180,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, i) => GestureDetector(
              onTap: () => context.push('/menu-item/${items[i].menuId}'),
              child: SizedBox(
                width: 140,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: CachedNetworkImage(
                            imageUrl: items[i].imgUrl,
                            width: 140,
                            height: 110,
                            fit: BoxFit.cover,
                            errorWidget: (_, __, ___) => Container(
                              width: 140,
                              height: 110,
                              color: AppColors.darkCard,
                            ),
                          ),
                        ),
                        Positioned(
                          top: 8,
                          left: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(7),
                            ),
                            child: Text(
                              items[i].discount,
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      items[i].name,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: textColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'Min. ${items[i].minOrder}',
                      style: TextStyle(fontSize: 11, color: subTextColor),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

      case UIStateStatus.loading:
        // A clean, skeletal layout matching your horizontal card layout structure
        return OffersStripShimmer(isDark: isDark);

      case UIStateStatus.empty:
        return SizedBox(
          height: 180,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.local_offer_outlined, size: 32, color: subTextColor),
                const SizedBox(height: 8),
                Text(
                  'No offers active right now',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
                Text(
                  'Check back soon for exclusive deals!',
                  style: TextStyle(fontSize: 11, color: subTextColor),
                ),
              ],
            ),
          ),
        );

      case UIStateStatus.error:
        return SizedBox(
          height: 180,
          child: Center(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(isDark ? 0.08 : 0.04),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.red.withOpacity(0.15)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.sentiment_dissatisfied_rounded,
                    color: Colors.redAccent,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Couldn\'t fetch deals',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: isDark
                                ? Colors.red.shade300
                                : Colors.red.shade800,
                          ),
                        ),
                        Text(
                          'Pull down to refresh and try again.',
                          style: TextStyle(color: subTextColor, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
    }
  }
}

class _PopularCardWidget extends StatelessWidget {
  final _PopularCard item;
  final bool isDark;
  final double width;

  const _PopularCardWidget({
    required this.item,
    required this.isDark,
    required this.width,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<FavoritesController>(
      builder: (context, favorites, _) {
        final isFavorite = favorites.isRestaurantFavorite(item.Id);
        return GestureDetector(
          onTap: () => context.push('/restaurant/${item.Id}'),
          child: SizedBox(
            width: width,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Large banner image
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: CachedNetworkImage(
                        imageUrl: item.imgUrl,
                        width: width,
                        height: 140,
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) => Container(
                          width: width,
                          height: 140,
                          color: AppColors.darkCard,
                        ),
                      ),
                    ),
                    // AD badge
                    if (item.isAd)
                      Positioned(
                        top: 10,
                        left: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.65),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'Ad',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    // Discount badge
                    if (item.discount != null)
                      Positioned(
                        top: 10,
                        right: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            item.discount!,
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    // Heart
                    Positioned(
                      bottom: 8,
                      right: 8,
                      child: GestureDetector(
                        onTap: () async {
                          await favorites.toggleRestaurant(
                            FavouriteRestaurant(
                              id: item.Id,
                              name: item.name,
                              cuisine: "",
                              imageUrl: item.imgUrl,
                              logoUrl: item.logoUrl,
                              rating: item.rating,
                              deliveryTime: item.deliveryTime,
                              deliveryFee: "",
                              distance: "",
                              isOpen: true,
                            ),
                          );
                        },
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.45),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isFavorite ? Icons.favorite : Icons.favorite_border,
                            color: isFavorite ? Colors.red : Colors.white,
                            size: 14,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.name,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const Icon(
                      Icons.star_rounded,
                      color: Colors.amber,
                      size: 14,
                    ),
                    Text(
                      ' ${item.rating}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                        color: Colors.amber,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${item.tags} • ${item.deliveryTime}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textGrey,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// QUICK EATS — compact 2-item row list
// ═════════════════════════════════════════════════════════════════════════════
class _QuickEatsList extends StatelessWidget {
  final List<_QuickEatItem> items;
  final bool isDark;
  final UIStateStatus status;

  const _QuickEatsList({
    required this.items,
    required this.isDark,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark ? AppColors.darkCard : Colors.white;
    final borderColor = isDark ? AppColors.darkBorder : const Color(0xFFEEEEEE);
    final skeletonBg = isDark
        ? Colors.white.withOpacity(0.05)
        : Colors.grey.shade100;
    final textColor = isDark ? Colors.white : Colors.black87;
    final subTextColor = isDark ? Colors.white54 : AppColors.textGrey;

    switch (status) {
      case UIStateStatus.success:
        return SizedBox(
          height: 100,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, i) => GestureDetector(
              onTap: () => context.push('/menu-item/${items[i].menuId}'),
              child: Container(
                width: 200,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: borderColor),
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: CachedNetworkImage(
                        imageUrl: items[i].imgUrl,
                        width: 60,
                        height: 60,
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) => Container(
                          width: 60,
                          height: 60,
                          color: AppColors.darkBorder,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            items[i].name,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                              color: textColor,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            items[i].tags,
                            style: TextStyle(fontSize: 10, color: subTextColor),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              Icon(
                                Icons.access_time_rounded,
                                size: 11,
                                color: subTextColor,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                items[i].deliveryTime,
                                style: TextStyle(
                                  fontSize: 10,
                                  color: subTextColor,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

      case UIStateStatus.loading:
        return QuickEatsShimmer(isDark: isDark);

      case UIStateStatus.empty:
        return SizedBox(
          height: 100,
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.restaurant_menu_rounded,
                  size: 24,
                  color: subTextColor.withOpacity(0.6),
                ),
                const SizedBox(width: 12),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'No quick options nearby',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                      ),
                    ),
                    Text(
                      'Check back during rush hours!',
                      style: TextStyle(fontSize: 10, color: subTextColor),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );

      case UIStateStatus.error:
        return SizedBox(
          height: 100,
          child: Center(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(isDark ? 0.08 : 0.04),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.orange.withOpacity(0.2)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.fastfood_outlined,
                    color: Colors.orangeAccent,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hungry? We hit a snag.',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                          color: isDark
                              ? Colors.orange.shade300
                              : Colors.orange.shade900,
                        ),
                      ),
                      Text(
                        'Refresh to load your local kitchens.',
                        style: TextStyle(color: subTextColor, fontSize: 10),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
    }
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// REWARDS FOR YOU
// ═════════════════════════════════════════════════════════════════════════════
class _RewardsSection extends StatelessWidget {
  final bool isDark;

  const _RewardsSection({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A3A1A), Color(0xFF2A5A2A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'Partner',
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w900,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Rewards for you',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Earn points on every order and redeem for discounts',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Start earning',
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          const Text('🎁', style: TextStyle(fontSize: 56)),
        ],
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// FRESH AfricaCuisine
// ═════════════════════════════════════════════════════════════════════════════
class _AfricaCuisineStrip extends StatelessWidget {
  final List<_GroceryItem> items;
  final bool isDark;
  final UIStateStatus status;

  const _AfricaCuisineStrip({
    required this.items,
    required this.isDark,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark ? AppColors.darkCard : Colors.white;
    final borderColor = isDark ? AppColors.darkBorder : const Color(0xFFEEEEEE);
    final skeletonBg = isDark
        ? Colors.white.withOpacity(0.05)
        : Colors.grey.shade100;
    final textColor = isDark ? Colors.white : Colors.black87;
    final subTextColor = isDark ? Colors.white54 : AppColors.textGrey;

    switch (status) {
      case UIStateStatus.success:
        return SizedBox(
          height: 155,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, i) => GestureDetector(
              onTap: () {},
              child: Container(
                width: 110,
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(14),
                      ),
                      child: CachedNetworkImage(
                        imageUrl: items[i].imgUrl,
                        width: 110,
                        height: 85,
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) => Container(
                          width: 110,
                          height: 85,
                          color: isDark
                              ? AppColors.darkBorder
                              : const Color(0xFFF0F0F0),
                          child: const Icon(
                            Icons.shopping_basket_outlined,
                            color: AppColors.textGrey,
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            items[i].name,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 11,
                              color: textColor,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            items[i].price,
                            style: TextStyle(fontSize: 10, color: subTextColor),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

      case UIStateStatus.loading:
        // Skeleton mock mirrors the card's distinct top-image & bottom-text bounding boxes
        return AfricaCuisineShimmer(isDark: isDark);

      case UIStateStatus.empty:
        return SizedBox(
          height: 155,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.storefront_outlined,
                  size: 28,
                  color: subTextColor.withOpacity(0.7),
                ),
                const SizedBox(height: 6),
                Text(
                  'Kitchen is being stocked',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  ),
                ),
                Text(
                  'Authentic ingredients coming soon.',
                  style: TextStyle(fontSize: 10, color: subTextColor),
                ),
              ],
            ),
          ),
        );

      case UIStateStatus.error:
        return SizedBox(
          height: 155,
          child: Center(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.amber.withOpacity(isDark ? 0.08 : 0.05),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.amber.withOpacity(0.2)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.cloud_off_rounded,
                    color: Colors.amber,
                    size: 22,
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Connection hiccup',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                            color: isDark
                                ? Colors.amber.shade200
                                : Colors.amber.shade900,
                          ),
                        ),
                        Text(
                          'We couldn\'t load the market. Tap to reload.',
                          style: TextStyle(color: subTextColor, fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
    }
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// LATEST STORIES
// ═════════════════════════════════════════════════════════════════════════════
class _StoriesStrip extends StatelessWidget {
  final List<_StoryCard> items;
  final bool isDark;

  const _StoriesStrip({required this.items, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 175,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, i) => GestureDetector(
          onTap: () {},
          child: SizedBox(
            width: 200,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: CachedNetworkImage(
                    imageUrl: items[i].imgUrl,
                    width: 200,
                    height: 115,
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) => Container(
                      width: 200,
                      height: 115,
                      color: AppColors.darkCard,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  items[i].category,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  items[i].title,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// BOTTOM BANNER
// ═════════════════════════════════════════════════════════════════════════════
class _BottomBanner extends StatelessWidget {
  final bool isDark;

  const _BottomBanner({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 24, 16, 0),
      height: 100,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(18),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          fit: StackFit.expand,
          children: [
            CachedNetworkImage(
              imageUrl:
                  'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=600',
              fit: BoxFit.cover,
              errorWidget: (_, __, ___) => const SizedBox(),
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.black.withOpacity(0.75), Colors.transparent],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Get 30% off your first grocery order',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Shop now',
                      style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.w800,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
