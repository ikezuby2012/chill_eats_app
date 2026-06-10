import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:uber_eats/core/theme/app_theme.dart';
import 'package:uber_eats/features/home/presentation/widgets/best_choice_row.dart';
import 'package:uber_eats/features/home/presentation/widgets/category_row.dart';
import 'package:uber_eats/features/home/presentation/widgets/food_carousel_card.dart';
import 'package:uber_eats/features/home/presentation/widgets/food_item_carousel.dart';
import 'package:uber_eats/features/home/presentation/widgets/promo_banner.dart';
import 'package:uber_eats/features/home/presentation/widgets/sushi_category_row.dart';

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
      _carouselCtrl.animateToPage(next,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut);
    });
  }

  @override
  void dispose() {
    _autoScroll?.cancel();
    _carouselCtrl.dispose();
    super.dispose();
  }

  static const _filterChips = [
    'American', 'Chinese', 'Get Coffees', 'Indian', 'Pizza', 'Sushi', 'Thai',
  ];

  static const _promoSlides = [
    _PromoSlide(
      title:    'Order From Grace',
      subtitle: 'restaurants and cafes',
      badge:    'AD',
      bgColor:  Color(0xFF1A3A2A),
      imgUrl:   'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=600',
    ),
    _PromoSlide(
      title:    'Free Delivery Today',
      subtitle: 'On orders over \$15',
      badge:    'DEAL',
      bgColor:  Color(0xFF1A2A3A),
      imgUrl:   'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=600',
    ),
    _PromoSlide(
      title:    'Lunch Specials',
      subtitle: 'Available 11am – 3pm',
      badge:    'NEW',
      bgColor:  Color(0xFF3A1A2A),
      imgUrl:   'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=600',
    ),
  ];

  static const _featuredRestaurants = [
    _RestaurantCard(
      name: 'San Fran Chops',
      tags: 'American • Steakhouse',
      rating: 4.8, reviewCount: 320,
      deliveryTime: '20–35 min', deliveryFee: 'Free',
      imgUrl: 'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=400',
    ),
    _RestaurantCard(
      name: 'Lumbar Hall',
      tags: 'Burgers • Casual',
      rating: 4.5, reviewCount: 180,
      deliveryTime: '25–40 min', deliveryFee: '\$1.99',
      imgUrl: 'https://images.unsplash.com/photo-1414235077428-338989a2e8c0?w=400',
    ),
    _RestaurantCard(
      name: 'African Flavour',
      tags: 'African • Fusion',
      rating: 4.7, reviewCount: 95,
      deliveryTime: '30–45 min', deliveryFee: 'Free',
      imgUrl: 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=400',
    ),
  ];

  static const _popularRestaurants = [
    _PopularCard(
      name: "Wendy's",
      tags: 'Fast Food • Burgers',
      rating: 4.3, deliveryTime: '15–25 min',
      isAd: true, discount: '20% off',
      imgUrl: 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=600',
      logoUrl: '',
    ),
    _PopularCard(
      name: 'Gourmet Burger Kitchen',
      tags: 'Burgers • American',
      rating: 4.6, deliveryTime: '20–35 min',
      isAd: false, discount: null,
      imgUrl: 'https://images.unsplash.com/photo-1550547660-d9450f859349?w=600',
      logoUrl: '',
    ),
    _PopularCard(
      name: 'Spice Garden',
      tags: 'Indian • Curry',
      rating: 4.5, deliveryTime: '25–40 min',
      isAd: false, discount: '15% off',
      imgUrl: 'https://images.unsplash.com/photo-1585937421612-70a008356fbe?w=600',
      logoUrl: '',
    ),
  ];

  static const _todaysOffers = [
    _OfferCard(
      name: 'Juice Bar',
      discount: '20% off', minOrder: '\$10',
      imgUrl: 'https://images.unsplash.com/photo-1621506289937-a8e4df240d0b?w=300',
    ),
    _OfferCard(
      name: 'Sushi Palace',
      discount: '30% off', minOrder: '\$20',
      imgUrl: 'https://images.unsplash.com/photo-1569050467447-ce54b3bbc37d?w=300',
    ),
    _OfferCard(
      name: 'Wendy\'s',
      discount: 'Free item', minOrder: '\$15',
      imgUrl: 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=300',
    ),
    _OfferCard(
      name: 'Taco Bros',
      discount: '25% off', minOrder: '\$12',
      imgUrl: 'https://images.unsplash.com/photo-1565299585323-38d6b0865b47?w=300',
    ),
  ];

  static const _quickEats = [
    _QuickEatItem(name: 'Milk Bar Cafe', tags: 'Café • Breakfast', deliveryTime: '10–20 min', imgUrl: 'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?w=200'),
    _QuickEatItem(name: 'Cake Way Bakery', tags: 'Bakery • Desserts', deliveryTime: '12–22 min', imgUrl: 'https://images.unsplash.com/photo-1562440499-64c9a111f713?w=200'),
    _QuickEatItem(name: 'Breakfast For All', tags: 'Brunch • Eggs', deliveryTime: '15–25 min', imgUrl: 'https://images.unsplash.com/photo-1533089860892-a7c6f0a88666?w=200'),
    _QuickEatItem(name: 'Noodle House', tags: 'Asian • Noodles', deliveryTime: '18–28 min', imgUrl: 'https://images.unsplash.com/photo-1569050467447-ce54b3bbc37d?w=200'),
  ];

  static const _groceries = [
    _GroceryItem(name: 'Organic Banana', price: '\$0.27/pc', imgUrl: 'https://images.unsplash.com/photo-1543218024-57a70143c369?w=200'),
    _GroceryItem(name: 'Pineapple', price: '\$2.49/ea', imgUrl: 'https://images.unsplash.com/photo-1490885578174-acda8905c2c6?w=200'),
    _GroceryItem(name: 'Orange', price: '\$0.99/ea', imgUrl: 'https://images.unsplash.com/photo-1582979512210-99b6a53386f9?w=200'),
    _GroceryItem(name: 'Strawberry', price: '\$3.99/lb', imgUrl: 'https://images.unsplash.com/photo-1464965911861-746a04b4bca6?w=200'),
  ];

  static const _sweetTreats = [
    _RestaurantCard(name: 'Churro Factory', tags: 'Desserts • Mexican', rating: 4.6, reviewCount: 210, deliveryTime: '15–25 min', deliveryFee: '\$0.99', imgUrl: 'https://images.unsplash.com/photo-1563805042-7684c019e1cb?w=300'),
    _RestaurantCard(name: 'Ice Cream Bar', tags: 'Ice Cream • Shakes', rating: 4.8, reviewCount: 440, deliveryTime: '12–22 min', deliveryFee: 'Free', imgUrl: 'https://images.unsplash.com/photo-1488900128323-21503983a07e?w=300'),
    _RestaurantCard(name: 'Pastry Lane', tags: 'Bakery • Pastries', rating: 4.5, reviewCount: 130, deliveryTime: '18–30 min', deliveryFee: '\$1.49', imgUrl: 'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=300'),
  ];

  static const _pickUpFree = [
    _RestaurantCard(name: 'Chilli Farm', tags: 'Mexican • Spicy', rating: 4.4, reviewCount: 88, deliveryTime: '5–10 min pickup', deliveryFee: 'Free pickup', imgUrl: 'https://images.unsplash.com/photo-1565299585323-38d6b0865b47?w=300'),
    _RestaurantCard(name: 'Sushi Yama', tags: 'Japanese • Sushi', rating: 4.7, reviewCount: 295, deliveryTime: '5–15 min pickup', deliveryFee: 'Free pickup', imgUrl: 'https://images.unsplash.com/photo-1569050467447-ce54b3bbc37d?w=300'),
    _RestaurantCard(name: 'Pasta Roma', tags: 'Italian • Pasta', rating: 4.6, reviewCount: 177, deliveryTime: '8–15 min pickup', deliveryFee: 'Free pickup', imgUrl: 'https://images.unsplash.com/photo-1414235077428-338989a2e8c0?w=300'),
  ];

  static const _stories = [
    _StoryCard(title: '10 Best Burgers in the City', category: 'Food Guide', imgUrl: 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=300'),
    _StoryCard(title: 'How to Build the Perfect Salad', category: 'Nutrition', imgUrl: 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=300'),
    _StoryCard(title: 'Maplewood Tables', category: 'Restaurant Spotlight', imgUrl: 'https://images.unsplash.com/photo-1414235077428-338989a2e8c0?w=300'),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkBg : const Color(0xFFF8F8F8);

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
          SliverToBoxAdapter(child: _FilterChips(chips: _filterChips, isDark: isDark)),
          const SliverToBoxAdapter(child: SizedBox(height: 10)),
          SliverToBoxAdapter(child: _PromoCarousel(
            slides:   _promoSlides,
            ctrl:     _carouselCtrl,
            current:  _carouselIndex,
            onChanged: (i) => setState(() => _carouselIndex = i),
            isDark:   isDark,
          )),
          const SliverToBoxAdapter(child: SizedBox(height: 10)),
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SectionHeader(title: 'Featured', actionLabel: 'See all', isDark: isDark),
                _HorizontalRestaurantList(
                    items: _featuredRestaurants, isDark: isDark, cardWidth: 220),

                const SizedBox(height: 8),

                // 4. Popular near you
                _SectionHeader(title: 'Popular near you', actionLabel: 'See all', isDark: isDark),
                _PopularList(items: _popularRestaurants, isDark: isDark),

                // 5. Today's offers
                _SectionHeader(title: "Today's offers", actionLabel: 'See all', isDark: isDark),
                _OffersStrip(items: _todaysOffers, isDark: isDark),

                // 6. Quick eats
                _SectionHeader(title: 'Quick eats', isDark: isDark),
                _QuickEatsList(items: _quickEats, isDark: isDark),

                // 7. Rewards for you
                _RewardsSection(isDark: isDark),

                // 8. Fresh groceries
                _SectionHeader(title: 'Fresh groceries', actionLabel: 'See all', isDark: isDark),
                _GroceriesStrip(items: _groceries, isDark: isDark),

                // 9. Sweet treats
                _SectionHeader(title: 'Sweet treats', actionLabel: 'See all', isDark: isDark),
                _HorizontalRestaurantList(
                    items: _sweetTreats, isDark: isDark, cardWidth: 200),

                // 10. Pick it up for free
                _SectionHeader(title: 'Pick it up for free', actionLabel: 'See all', isDark: isDark),
                _HorizontalRestaurantList(
                    items: _pickUpFree, isDark: isDark, cardWidth: 200),

                // 11. Latest stories
                _SectionHeader(title: 'Latest stories', isDark: isDark),
                _StoriesStrip(items: _stories, isDark: isDark),

                // 12. Bottom promo banner
                _BottomBanner(isDark: isDark),

                const SizedBox(height: 32),
              ],
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
          SliverToBoxAdapter(child: FoodCarousel()),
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
          SliverToBoxAdapter(child: BestChoiceRow()),
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 20, 16, 8),
              child: Text(
                'Featured List',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          SliverToBoxAdapter(child: FoodItemCarousel()),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      );
  }
}

class _PromoSlide {
  final String title, subtitle, badge, imgUrl;
  final Color bgColor;
  const _PromoSlide({
    required this.title, required this.subtitle, required this.badge,
    required this.imgUrl, required this.bgColor,
  });
}

class _RestaurantCard {
  final String name, tags, deliveryTime, deliveryFee, imgUrl;
  final double rating;
  final int reviewCount;
  const _RestaurantCard({
    required this.name, required this.tags, required this.rating,
    required this.reviewCount, required this.deliveryTime,
    required this.deliveryFee, required this.imgUrl,
  });
}

class _PopularCard {
  final String name, tags, deliveryTime, imgUrl, logoUrl;
  final double rating;
  final bool isAd;
  final String? discount;
  const _PopularCard({
    required this.name, required this.tags, required this.rating,
    required this.deliveryTime, required this.isAd, required this.discount,
    required this.imgUrl, required this.logoUrl,
  });
}

class _OfferCard {
  final String name, discount, minOrder, imgUrl;
  const _OfferCard({
    required this.name, required this.discount,
    required this.minOrder, required this.imgUrl,
  });
}

class _QuickEatItem {
  final String name, tags, deliveryTime, imgUrl;
  const _QuickEatItem({required this.name, required this.tags,
    required this.deliveryTime, required this.imgUrl});
}

class _GroceryItem {
  final String name, price, imgUrl;
  const _GroceryItem({required this.name, required this.price, required this.imgUrl});
}

class _StoryCard {
  final String title, category, imgUrl;
  const _StoryCard({required this.title, required this.category, required this.imgUrl});
}

class _FilterChips extends StatefulWidget {
  final List<String> chips;
  final bool isDark;
  const _FilterChips({required this.chips, required this.isDark});
  @override State<_FilterChips> createState() => _FilterChipsState();
}

class _FilterChipsState extends State<_FilterChips> {
  int _selected = -1;
  @override
  Widget build(BuildContext context) {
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
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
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
              child: Text(widget.chips[i],
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight:
                      active ? FontWeight.w700 : FontWeight.normal,
                      color: active
                          ? Colors.black
                          : (widget.isDark ? Colors.white70 : Colors.black87))),
            ),
          );
        },
      ),
    );
  }
}

class _PromoCarousel extends StatelessWidget {
  final List<_PromoSlide> slides;
  final PageController ctrl;
  final int current;
  final ValueChanged<int> onChanged;
  final bool isDark;
  const _PromoCarousel({
    required this.slides, required this.ctrl, required this.current,
    required this.onChanged, required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      const SizedBox(height: 12),
      SizedBox(
        height: 160,
        child: PageView.builder(
          controller: ctrl,
          itemCount:  slides.length,
          onPageChanged: onChanged,
          itemBuilder: (_, i) {
            final s = slides[i];
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Stack(fit: StackFit.expand, children: [
                  CachedNetworkImage(
                      imageUrl: s.imgUrl, fit: BoxFit.cover,
                      errorWidget: (_, __, ___) =>
                          Container(color: s.bgColor)),
                  // Gradient overlay
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          s.bgColor.withOpacity(0.85),
                          s.bgColor.withOpacity(0.2),
                        ],
                        begin: Alignment.centerLeft,
                        end:   Alignment.centerRight,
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
                              horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.25),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(s.badge,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800)),
                        ),
                        const SizedBox(height: 8),
                        Text(s.title,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                height: 1.1)),
                        const SizedBox(height: 4),
                        Text(s.subtitle,
                            style: TextStyle(
                                color: Colors.white.withOpacity(0.85),
                                fontSize: 13)),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 7),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text('Order Now',
                              style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12)),
                        ),
                      ],
                    ),
                  ),
                ]),
              ),
            );
          },
        ),
      ),
      const SizedBox(height: 10),
      // Page dots
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(slides.length, (i) => AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          width:  i == current ? 20 : 6,
          height: 6,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            color: i == current
                ? AppColors.primary
                : AppColors.textGrey.withOpacity(0.4),
            borderRadius: BorderRadius.circular(3),
          ),
        )),
      ),
    ]);
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// REUSABLE SECTION HEADER
// ═════════════════════════════════════════════════════════════════════════════
class _SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final bool isDark;
  const _SectionHeader({required this.title, this.actionLabel, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 10),
      child: Row(children: [
        Expanded(
          child: Text(title,
              style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: isDark ? Colors.white : Colors.black87)),
        ),
        if (actionLabel != null)
          GestureDetector(
            onTap: () {},
            child: Text(actionLabel!,
                style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13)),
          ),
      ]),
    );
  }
}

class _HorizontalRestaurantList extends StatelessWidget {
  final List<_RestaurantCard> items;
  final bool isDark;
  final double cardWidth;
  const _HorizontalRestaurantList({
    required this.items, required this.isDark, required this.cardWidth,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 220,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, i) => _SmallRestaurantCard(
            item: items[i], isDark: isDark, width: cardWidth),
      ),
    );
  }
}

class _SmallRestaurantCard extends StatelessWidget {
  final _RestaurantCard item;
  final bool isDark;
  final double width;
  const _SmallRestaurantCard(
      {required this.item, required this.isDark, required this.width});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {},
      child: SizedBox(
        width: width,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Image
          Stack(children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: CachedNetworkImage(
                imageUrl: item.imgUrl,
                width: width, height: 140, fit: BoxFit.cover,
                errorWidget: (_, __, ___) => Container(
                    width: width, height: 140,
                    color: AppColors.darkCard,
                    child: const Icon(Icons.restaurant,
                        color: AppColors.textGrey, size: 32)),
              ),
            ),
            // Delivery fee badge
            Positioned(
              bottom: 8, left: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: item.deliveryFee == 'Free' || item.deliveryFee.contains('free')
                      ? AppColors.primary
                      : Colors.black.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(item.deliveryFee,
                    style: TextStyle(
                        color: item.deliveryFee == 'Free' || item.deliveryFee.contains('free')
                            ? Colors.black : Colors.white,
                        fontSize: 10, fontWeight: FontWeight.w800)),
              ),
            ),
            // Heart
            Positioned(
              top: 8, right: 8,
              child: Container(
                width: 28, height: 28,
                decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.45),
                    shape: BoxShape.circle),
                child: const Icon(Icons.favorite_border,
                    color: Colors.white, size: 14),
              ),
            ),
          ]),
          const SizedBox(height: 6),
          Text(item.name,
              style: TextStyle(
                  fontWeight: FontWeight.w800, fontSize: 13,
                  color: isDark ? Colors.white : Colors.black87),
              maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          Row(children: [
            const Icon(Icons.star_rounded, color: Colors.amber, size: 13),
            Text(' ${item.rating} (${item.reviewCount}+)',
                style: const TextStyle(
                    fontSize: 11, color: AppColors.textGrey)),
            const Text(' · ', style: TextStyle(color: AppColors.textGrey)),
            Text(item.deliveryTime,
                style: const TextStyle(
                    fontSize: 11, color: AppColors.textGrey)),
          ]),
          Text(item.tags,
              style: const TextStyle(fontSize: 11, color: AppColors.textGrey),
              maxLines: 1, overflow: TextOverflow.ellipsis),
        ]),
      ),
    );
  }
}

class _PopularList extends StatelessWidget {
  final List<_PopularCard> items;
  final bool isDark;
  const _PopularList({required this.items, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    return SizedBox(
      height: 210,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, i) => _PopularCardWidget(
            item: items[i], isDark: isDark, width: screenW * 0.78),
      ),
    );
  }
}

class _OffersStrip extends StatelessWidget {
  final List<_OfferCard> items;
  final bool isDark;
  const _OffersStrip({required this.items, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 180,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) => GestureDetector(
          onTap: () {},
          child: SizedBox(
            width: 140,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Stack(children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: CachedNetworkImage(
                    imageUrl: items[i].imgUrl,
                    width: 140, height: 110, fit: BoxFit.cover,
                    errorWidget: (_, __, ___) => Container(
                        width: 140, height: 110, color: AppColors.darkCard),
                  ),
                ),
                Positioned(
                  top: 8, left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Text(items[i].discount,
                        style: const TextStyle(
                            color: Colors.black,
                            fontSize: 11, fontWeight: FontWeight.w900)),
                  ),
                ),
              ]),
              const SizedBox(height: 6),
              Text(items[i].name,
                  style: TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 13,
                      color: isDark ? Colors.white : Colors.black87),
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              Text('Min. ${items[i].minOrder}',
                  style: const TextStyle(
                      fontSize: 11, color: AppColors.textGrey)),
            ]),
          ),
        ),
      ),
    );
  }
}

class _PopularCardWidget extends StatelessWidget {
  final _PopularCard item;
  final bool isDark;
  final double width;
  const _PopularCardWidget(
      {required this.item, required this.isDark, required this.width});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {},
      child: SizedBox(
        width: width,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Large banner image
          Stack(children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: CachedNetworkImage(
                imageUrl: item.imgUrl,
                width: width, height: 140, fit: BoxFit.cover,
                errorWidget: (_, __, ___) => Container(
                    width: width, height: 140, color: AppColors.darkCard),
              ),
            ),
            // AD badge
            if (item.isAd)
              Positioned(
                top: 10, left: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.65),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text('Ad',
                      style: TextStyle(color: Colors.white,
                          fontSize: 10, fontWeight: FontWeight.w700)),
                ),
              ),
            // Discount badge
            if (item.discount != null)
              Positioned(
                top: 10, right: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(item.discount!,
                      style: const TextStyle(color: Colors.black,
                          fontSize: 11, fontWeight: FontWeight.w800)),
                ),
              ),
            // Heart
            Positioned(
              bottom: 8, right: 8,
              child: Container(
                width: 28, height: 28,
                decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.45),
                    shape: BoxShape.circle),
                child: const Icon(Icons.favorite_border,
                    color: Colors.white, size: 14),
              ),
            ),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(
              child: Text(item.name,
                  style: TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 15,
                      color: isDark ? Colors.white : Colors.black87),
                  maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
            const Icon(Icons.star_rounded, color: Colors.amber, size: 14),
            Text(' ${item.rating}',
                style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12, color: Colors.amber)),
          ]),
          const SizedBox(height: 2),
          Text('${item.tags} • ${item.deliveryTime}',
              style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
              maxLines: 1, overflow: TextOverflow.ellipsis),
        ]),
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// QUICK EATS — compact 2-item row list
// ═════════════════════════════════════════════════════════════════════════════
class _QuickEatsList extends StatelessWidget {
  final List<_QuickEatItem> items;
  final bool isDark;
  const _QuickEatsList({required this.items, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 100,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) => GestureDetector(
          onTap: () {},
          child: Container(
            width: 200,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isDark ? AppColors.darkBorder : const Color(0xFFEEEEEE),
              ),
            ),
            child: Row(children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: CachedNetworkImage(
                  imageUrl: items[i].imgUrl,
                  width: 60, height: 60, fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => Container(
                      width: 60, height: 60, color: AppColors.darkBorder),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(items[i].name,
                      style: TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 12,
                          color: isDark ? Colors.white : Colors.black87),
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text(items[i].tags,
                      style: const TextStyle(
                          fontSize: 10, color: AppColors.textGrey),
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 3),
                  Row(children: [
                    const Icon(Icons.access_time_rounded,
                        size: 11, color: AppColors.textGrey),
                    const SizedBox(width: 2),
                    Text(items[i].deliveryTime,
                        style: const TextStyle(
                            fontSize: 10, color: AppColors.textGrey)),
                  ]),
                ],
              )),
            ]),
          ),
        ),
      ),
    );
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
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text('Partner',
                    style: TextStyle(color: Colors.black,
                        fontWeight: FontWeight.w900, fontSize: 11)),
              ),
            ]),
            const SizedBox(height: 8),
            const Text('Rewards for you',
                style: TextStyle(color: Colors.white,
                    fontWeight: FontWeight.w900, fontSize: 18)),
            const SizedBox(height: 4),
            const Text('Earn points on every order and redeem for discounts',
                style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.3)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text('Start earning',
                  style: TextStyle(color: Colors.black,
                      fontWeight: FontWeight.w800, fontSize: 12)),
            ),
          ]),
        ),
        const SizedBox(width: 12),
        const Text('🎁', style: TextStyle(fontSize: 56)),
      ]),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// FRESH GROCERIES
// ═════════════════════════════════════════════════════════════════════════════
class _GroceriesStrip extends StatelessWidget {
  final List<_GroceryItem> items;
  final bool isDark;
  const _GroceriesStrip({required this.items, required this.isDark});

  @override
  Widget build(BuildContext context) {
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
              color: isDark ? AppColors.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isDark ? AppColors.darkBorder : const Color(0xFFEEEEEE),
              ),
            ),
            child: Column(children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                child: CachedNetworkImage(
                  imageUrl: items[i].imgUrl,
                  width: 110, height: 85, fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => Container(
                      width: 110, height: 85,
                      color: isDark ? AppColors.darkBorder : const Color(0xFFF0F0F0),
                      child: const Icon(Icons.shopping_basket_outlined,
                          color: AppColors.textGrey)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(items[i].name,
                      style: TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 11,
                          color: isDark ? Colors.white : Colors.black87),
                      maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text(items[i].price,
                      style: const TextStyle(
                          fontSize: 10, color: AppColors.textGrey)),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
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
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: CachedNetworkImage(
                  imageUrl: items[i].imgUrl,
                  width: 200, height: 115, fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => Container(
                      width: 200, height: 115, color: AppColors.darkCard),
                ),
              ),
              const SizedBox(height: 6),
              Text(items[i].category,
                  style: const TextStyle(
                      color: AppColors.primary, fontSize: 10,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(items[i].title,
                  style: TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 12,
                      color: isDark ? Colors.white : Colors.black87),
                  maxLines: 2, overflow: TextOverflow.ellipsis),
            ]),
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
        child: Stack(fit: StackFit.expand, children: [
          CachedNetworkImage(
            imageUrl: 'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=600',
            fit: BoxFit.cover,
            errorWidget: (_, __, ___) => const SizedBox(),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.black.withOpacity(0.75), Colors.transparent],
                begin: Alignment.centerLeft, end: Alignment.centerRight,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Get 30% off your first grocery order',
                      style: TextStyle(color: Colors.white, fontSize: 14,
                          fontWeight: FontWeight.w900)),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text('Shop now',
                        style: TextStyle(color: Colors.black,
                            fontWeight: FontWeight.w800, fontSize: 11)),
                  ),
                ]),
          ),
        ]),
      ),
    );
  }
}
