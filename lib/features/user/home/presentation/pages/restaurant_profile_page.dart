import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:uber_eats/features/home/presentation/widgets/infinite_food_list.dart';
import 'package:uber_eats/features/user/home/presentation/bloc/restaurant_bloc.dart';
import 'package:uber_eats/features/user/home/presentation/bloc/restaurant_state.dart';
import 'package:uber_eats/features/user/home/presentation/widget/restaurant_page_loading.dart';

import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../../home/domain/entities/food_entity.dart';

class RestaurantProfilePage extends StatefulWidget {
  @override
  State<RestaurantProfilePage> createState() => _RestaurantProfilePageState();
}

class _RestaurantProfilePageState extends State<RestaurantProfilePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  int _deliveryTab = 0; // 0=Delivery, 1=Pick-up, 2=Group

  static const _tabs = ['Menu', 'Info', 'Reviews'];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: _tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final size = MediaQuery.of(context).size;

    return BlocBuilder<RestaurantBloc, RestaurantState>(
      builder: (context, state) {
        if (state.status == RestaurantStatus.loading ||
            state.selectedRestaurant == null) {
          return const RestaurantPageLoading();
        }

        // 2. Handle Failure State with Retry Callback
        if (state.status == RestaurantStatus.failure) {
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
                    state.error ?? "Something went wrong",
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

        // 3. Extract verified data objects from Bloc state
        final r = state.selectedRestaurant!;
        final menu = state.menuCategories;

        final List<FoodItem> foodItems = menu.expand((category) {
          return category.items.map(
            (menuItem) => FoodItem(
              id: menuItem.id,
              name: menuItem.name,
              description: "",
              price: menuItem.price.toDouble(),
              imageUrl: menuItem.imageUrl ?? "",
              rating: 0.0,
              calories: menuItem.calories ?? 0,
              prepTimeMin: menuItem.prepTimeMin,
              category: category.name,
              isAvailable: menuItem.isAvailable,
              location: '',
            ),
          );
        }).toList();
        return Scaffold(
          backgroundColor: isDark ? AppColors.darkBg : const Color(0xFF111111),
          body: CustomScrollView(
            slivers: [
              // ── Hero Image SliverAppBar ─────────────────────────────────────
              SliverAppBar(
                expandedHeight: 260,
                pinned: true,
                backgroundColor: Colors.black,
                leading: GestureDetector(
                  onTap: () => context.pop(),
                  child: Container(
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.55),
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
                  _IconCircleBtn(icon: Icons.favorite_border, onTap: () {}),
                  const SizedBox(width: 6),
                  _IconCircleBtn(icon: Icons.share_outlined, onTap: () {}),
                  const SizedBox(width: 12),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Burger hero image
                      CachedNetworkImage(
                        imageUrl: r.bannerUrl ?? AppConstants.burgerUrl,
                        fit: BoxFit.cover,
                      ),
                      // Bottom gradient fade
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        height: 120,
                        child: Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, Colors.black],
                            ),
                          ),
                        ),
                      ),
                      // Uber Eats badge centre
                      const Center(child: _UberEatsBadge()),
                    ],
                  ),
                ),
              ),

              // ── Body (dark card sheet) ──────────────────────────────────────
              SliverToBoxAdapter(
                child: Container(
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkBg : const Color(0xFF111111),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(0),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Restaurant name + meta
                      _RestaurantHeader(
                        restaurant: Restaurant(
                          id: r.id,
                          name: r.name,
                          imageUrl: r.bannerUrl ?? "",
                          deliveryFee: r.deliveryFeeLabel,
                          deliveryTime: r.deliveryTimeLabel,
                          rating: r.rating,
                          categories: menu.map((c) => c.name).toList(),
                          location: r.location,
                          distance: r.distanceLabel,
                          isUberOne: r.isCompanyPartner,
                          reviewCount: r.totalReviews,
                          featuredItems: foodItems,
                        ),
                      ),

                      // Delivery / Pick-up / Group order tabs
                      _DeliveryTabs(
                        selected: _deliveryTab,
                        onSelect: (i) => setState(() => _deliveryTab = i),
                      ),

                      // Delivery fee row
                      _DeliveryInfoRow(),

                      // ── Promo Banner with ClipPath ───────────────────────────
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: _PromoClipBanner(),
                      ),

                      // Featured Items
                      const SizedBox(height: 24),
                      _FeaturedSection(items: foodItems),

                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ── Uber Eats centre badge ─────────────────────────────────────────────────────
class _UberEatsBadge extends StatelessWidget {
  const _UberEatsBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 16),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'Chill',
            style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.w900,
              fontSize: 13,
              height: 1,
            ),
          ),
          const Text(
            'Eats',
            style: TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w900,
              fontSize: 13,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Restaurant Header ──────────────────────────────────────────────────────────
class _RestaurantHeader extends StatelessWidget {
  final Restaurant restaurant;

  const _RestaurantHeader({required this.restaurant});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            restaurant.name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(
                Icons.star_rounded,
                color: AppColors.primary,
                size: 16,
              ),
              const SizedBox(width: 4),
              Text(
                '${restaurant.rating} (${restaurant.reviewCount}+)',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              const SizedBox(width: 6),
              const Text('•', style: TextStyle(color: AppColors.textGrey)),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF9ED63F), Color(0xFF5DA020)],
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
              const Text('•', style: TextStyle(color: AppColors.textGrey)),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: () {},
                child: Row(
                  children: [
                    Text(
                      restaurant.distance,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right,
                      color: Colors.white54,
                      size: 16,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Delivery Tab Switcher ──────────────────────────────────────────────────────
class _DeliveryTabs extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onSelect;

  const _DeliveryTabs({required this.selected, required this.onSelect});

  static const _labels = ['Delivery', 'Pick-up', 'Group order'];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: List.generate(_labels.length, (i) {
            final active = i == selected;
            return Expanded(
              child: GestureDetector(
                onTap: () => onSelect(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: active ? AppColors.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    _labels[i],
                    style: TextStyle(
                      color: active ? Colors.black : Colors.white60,
                      fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

// ── Delivery Info Row ──────────────────────────────────────────────────────────
class _DeliveryInfoRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF1C1C1C),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF2A2A2A)),
        ),
        child: Row(
          children: [
            // Left: delivery fee
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'US\$0 Delivery Fee on US\$15+',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      const Text(
                        'Pricing and fees',
                        style: TextStyle(color: Colors.white54, fontSize: 11),
                      ),
                      const SizedBox(width: 3),
                      Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.white38),
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: Text(
                            'i',
                            style: TextStyle(
                              color: Colors.white54,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Divider
            Container(width: 1, height: 36, color: const Color(0xFF2A2A2A)),
            const SizedBox(width: 14),
            // Right: delivery time
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Text(
                  '10-25 min',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 3),
                const Text(
                  'Delivery time',
                  style: TextStyle(color: Colors.white54, fontSize: 11),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── PROMO BANNER with Custom ClipPath ─────────────────────────────────────────
class _PromoClipBanner extends StatelessWidget {
  const _PromoClipBanner();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 130,
      child: Stack(
        children: [
          // Base container — slightly rounded rect
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF1A2E1A),
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            width: 200,
            child: ClipPath(
              clipper: _WavyLeftClipper(),
              child: CachedNetworkImage(
                imageUrl: AppConstants.saladUrl,
                fit: BoxFit.cover,
                color: Colors.black.withOpacity(0.08),
                colorBlendMode: BlendMode.darken,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 160, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Use by 31 may 2025 11 pm',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Text(
                  'Save 25% (up to US\$10) when\nYou order US \$35 or more',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
                _BookNowButton(),
              ],
            ),
          ),

          // Green accent line on the left edge
          Positioned(
            left: 0,
            top: 16,
            bottom: 16,
            child: Container(
              width: 4,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Organic wavy clip on the left side of the image
class _WavyLeftClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();

    // Start top-left corner with a wave entrance
    path.moveTo(0, 0);
    path.lineTo(size.width, 0);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);

    // Carve out a wavy left edge using cubic beziers
    path.lineTo(0, size.height);
    path.cubicTo(
      30,
      size.height * 0.85,
      -10,
      size.height * 0.65,
      40,
      size.height * 0.5,
    );
    path.cubicTo(80, size.height * 0.35, 10, size.height * 0.2, 50, 0);
    path.lineTo(0, 0);

    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _BookNowButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Text(
          'Book Now',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w800,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}

// ── Featured Items ─────────────────────────────────────────────────────────────
class _FeaturedSection extends StatelessWidget {
  final List<FoodItem> items;

  const _FeaturedSection({required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Row(
            children: [
              const Text(
                'Featured Items',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () {},
                child: const Text(
                  'See All »',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
        // ↓ Infinite-scrolling list — loads more cards as you swipe right
        InfiniteFoodList(
          seedItems: items,
          onItemTap: (item) {
            // Navigate to product detail
            context.push('/menu-item/${item.id}');
          },
        ),
      ],
    );
  }
}

// ── Icon circle button ─────────────────────────────────────────────────────────
class _IconCircleBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _IconCircleBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.55),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 18),
      ),
    );
  }
}

// ── Bottom Nav ─────────────────────────────────────────────────────────────────
class _BottomNav extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70 + MediaQuery.of(context).padding.bottom,
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        border: Border(top: BorderSide(color: Colors.white.withOpacity(0.08))),
      ),
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _NavItem(icon: Icons.home, label: 'Home', active: true),
            _NavItem(icon: Icons.explore_outlined, label: 'Explore'),
            _NavItem(
              icon: Icons.local_grocery_store_outlined,
              label: 'Grocery',
            ),
            _NavItem(icon: Icons.shopping_bag_outlined, label: 'Baskets'),
            _NavItem(icon: Icons.person_outline, label: 'Account'),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;

  const _NavItem({
    required this.icon,
    required this.label,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: active
              ? BoxDecoration(color: AppColors.primary, shape: BoxShape.circle)
              : null,
          child: Icon(
            icon,
            color: active ? Colors.black : Colors.white54,
            size: 22,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            color: active ? AppColors.primary : Colors.white38,
            fontSize: 10,
            fontWeight: active ? FontWeight.w700 : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}
