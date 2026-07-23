import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:uber_eats/core/constants/app_constants.dart';
import 'package:uber_eats/core/theme/app_theme.dart';
import 'package:uber_eats/features/user/home/presentation/bloc/user_home_bloc.dart';
import 'package:uber_eats/features/user/home/presentation/widget/pickup_skeleton_loading.dart';

class PickupTabContent extends StatefulWidget {
  const PickupTabContent({super.key});

  @override
  State<PickupTabContent> createState() => _PickupTabContentState();
}

class _PickupTabContentState extends State<PickupTabContent> {
  int _selectedCategory = -1;

  static const _categories = [
    _PickupCategory(label: 'Fast Food', emoji: '🍟'),
    _PickupCategory(label: 'Caribbean', emoji: '🥘'),
    _PickupCategory(label: 'Chinese', emoji: '🥡'),
    _PickupCategory(label: 'French', emoji: '🥐'),
    _PickupCategory(label: 'Indian', emoji: '🍛'),
    _PickupCategory(label: 'Sushi', emoji: '🍣'),
  ];

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocBuilder<UserHomeBloc, UserHomeState>(
      builder: (context, state) {
        if (state.status == UserHomeStatus.loading) {
          return const PickUpSkeletonLoading();
        }

        if (state.status == UserHomeStatus.failure) {
          return PickUpErrorState(
            message: state.error,
            onRetry: () =>
                context.read<UserHomeBloc>().add(LoadPickupRestaurantsEvent()),
          );
        }

        if (state.status == UserHomeStatus.success &&
            state.nearbyRestaurants.isEmpty) {
          return PickUpEmptyState(
            onRefresh: () =>
                context.read<UserHomeBloc>().add(LoadPickupRestaurantsEvent()),
          );
        }

        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _PickupMapSection(isDark: isDark, userCoordinate: state.userCoordinate!, nearbyCoordinates: state.nearbyCoordinates,)),
            SliverToBoxAdapter(
              child: _PickupCategoryChips(
                categories: state.categories.map((e) => _PickupCategory(label: e, emoji: '🍟')).toList(),
                selectedIndex: _selectedCategory,
                onSelected: (i) => setState(
                  () => _selectedCategory = _selectedCategory == i ? -1 : i,
                ),
                isDark: isDark,
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (_, i) {
                  final restaurant = state.nearbyRestaurants[i];

                  return _PickupRestaurantCard(
                    restaurant: _PickupRestaurant(
                      Id: restaurant.id,
                      name: restaurant.name,
                      imgUrl: restaurant.bannerUrl ?? "",
                      tags: restaurant.isCompanyPartner ? "Company Partner" : "",
                      deliveryTime:
                      "${restaurant.estDeliveryMin}-${restaurant.estDeliveryMax} min",
                      pickupTime: restaurant.deliveryTimeLabel,
                      rating: restaurant.rating,
                    ),
                    isDark: isDark,
                  );
                },
                childCount: state.nearbyRestaurants.length,
              ),
            ),
            const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
          ],
        );
      },
    );
  }
}

class _PickupCategory {
  final String label, emoji;

  const _PickupCategory({required this.label, required this.emoji});
}

class _PickupCategoryChips extends StatelessWidget {
  final List<_PickupCategory> categories;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final bool isDark;

  const _PickupCategoryChips({
    required this.categories,
    required this.selectedIndex,
    required this.onSelected,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final active = i == selectedIndex;
          final cat = categories[i];
          return GestureDetector(
            onTap: () => onSelected(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: active
                    ? Colors.black
                    : (isDark ? AppColors.darkCard : Colors.white),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: active
                      ? Colors.black
                      : (isDark
                            ? AppColors.darkBorder
                            : const Color(0xFFDDDDDD)),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(cat.emoji, style: const TextStyle(fontSize: 14)),
                  const SizedBox(width: 5),
                  Text(
                    cat.label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: active ? FontWeight.w700 : FontWeight.normal,
                      color: active
                          ? Colors.white
                          : (isDark ? Colors.white70 : Colors.black87),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ── Restaurant card below the map ──────────────────────────────────────────────
class _PickupRestaurant {
  final String Id, name, tags, deliveryTime, pickupTime, imgUrl;
  final double rating;

  const _PickupRestaurant({
    required this.Id,
    required this.name,
    required this.tags,
    required this.rating,
    required this.deliveryTime,
    required this.pickupTime,
    required this.imgUrl,
  });
}

class _PickupRestaurantCard extends StatelessWidget {
  final _PickupRestaurant restaurant;
  final bool isDark;

  const _PickupRestaurantCard({required this.restaurant, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push("/restaurant-profile/${restaurant.Id}"), //AppConstants.restaurantRoute
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              CachedNetworkImage(
                imageUrl: restaurant.imgUrl,
                width: double.infinity,
                height: 200,
                fit: BoxFit.cover,
                errorWidget: (_, __, ___) => Container(
                  height: 200,
                  color: isDark ? AppColors.darkCard : const Color(0xFFEEEEEE),
                  child: const Icon(
                    Icons.restaurant,
                    color: AppColors.textGrey,
                    size: 40,
                  ),
                ),
              ),
              // Heart
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.4),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.favorite_border,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ),
              // Pickup time badge
              Positioned(
                bottom: 10,
                left: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.directions_walk_rounded,
                        size: 13,
                        color: Colors.black87,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        restaurant.pickupTime,
                        style: const TextStyle(
                          color: Colors.black87,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        restaurant.name,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${restaurant.tags} · ${restaurant.deliveryTime}',
                        style: const TextStyle(
                          color: AppColors.textGrey,
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      color: Colors.amber,
                      size: 14,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      '${restaurant.rating}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: Colors.amber,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Divider(
            height: 1,
            color: isDark ? AppColors.darkBorder : const Color(0xFFEEEEEE),
          ),
        ],
      ),
    );
  }
}

class _PickupMapSection extends StatefulWidget {
  final bool isDark;
  final LatLng userCoordinate;
  final List<LatLng> nearbyCoordinates;

  const _PickupMapSection({required this.isDark, required this.userCoordinate, required this.nearbyCoordinates});

  @override
  State<_PickupMapSection> createState() => _PickupMapSectionState();
}

class _PickupMapSectionState extends State<_PickupMapSection>
    with SingleTickerProviderStateMixin {
  final MapController _mapCtrl = MapController();
  late AnimationController _pulseCtrl;
  late Animation<double> _pulse;

  // London Hall area coordinates
  late final _center = widget.userCoordinate;

  // Mock restaurant pin positions around the centre
  // static const _pins = [
  //   LatLng(51.5120, -0.1350),
  //   LatLng(51.5090, -0.1180),
  //   LatLng(51.5050, -0.1300),
  //   LatLng(51.5140, -0.1250),
  //   LatLng(51.5030, -0.1200),
  //   LatLng(51.5070, -0.1400),
  //   LatLng(51.5100, -0.1100),
  //   LatLng(51.5060, -0.1450),
  //   LatLng(51.5130, -0.1150),
  //   LatLng(51.5020, -0.1350),
  //   LatLng(51.5085, -0.1320),
  //   LatLng(51.5045, -0.1230),
  // ];

  late final List<LatLng> _pins = widget.nearbyCoordinates;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _pulse = Tween<double>(
      begin: 0.4,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _mapCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 310,
      child: Stack(
        children: [
          // ── flutter_map ──────────────────────────────────────────────────────
          FlutterMap(
            mapController: _mapCtrl,
            options: MapOptions(
              initialCenter: _center,
              initialZoom: 14.5,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.pinchZoom | InteractiveFlag.drag,
              ),
            ),
            children: [
              // CartoDB light tiles — matches the light map in the design
              TileLayer(
                urlTemplate:
                    'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png',
                subdomains: const ['a', 'b', 'c', 'd'],
                // tileProvider: CancellableNetworkTileProvider(),
                userAgentPackageName: 'com.example.uber_eats_clone',
                retinaMode: true,
              ),

              // Restaurant pin markers (fork & knife icon)
              MarkerLayer(
                markers: widget.nearbyCoordinates
                    .map(
                      (pos) => Marker(
                        point: pos,
                        width: 36,
                        height: 36,
                        child: _RestaurantPin(),
                      ),
                    )
                    .toList(),
              ),

              // Current location pulse
              AnimatedBuilder(
                animation: _pulse,
                builder: (_, __) => CircleLayer(
                  circles: [
                    CircleMarker(
                      point: _center,
                      radius: 22 + (_pulse.value * 14),
                      color: const Color(
                        0xFF1A1A1A,
                      ).withOpacity(0.06 * _pulse.value),
                      borderColor: const Color(
                        0xFF1A1A1A,
                      ).withOpacity(0.25 * _pulse.value),
                      borderStrokeWidth: 1.5,
                      useRadiusInMeter: false,
                    ),
                    CircleMarker(
                      point: _center,
                      radius: 10,
                      color: const Color(0xFF1A1A1A).withOpacity(0.15),
                      borderColor: Colors.black,
                      borderStrokeWidth: 2,
                      useRadiusInMeter: false,
                    ),
                  ],
                ),
              ),

              // User location marker
              MarkerLayer(
                markers: [
                  Marker(
                    point: _center,
                    width: 32,
                    height: 32,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.25),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.person_pin_circle_rounded,
                        color: Colors.black,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),

          // ── Search bar overlaid on the map ───────────────────────────────────
          Positioned(
            top: 14,
            left: 16,
            right: 16,
            child: _MapSearchBar(isDark: widget.isDark),
          ),
        ],
      ),
    );
  }
}

// Restaurant fork-and-knife pin marker
class _RestaurantPin extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: const Center(child: Text('🍽️', style: TextStyle(fontSize: 14))),
    );
  }
}

// Search bar floating above the map
class _MapSearchBar extends StatelessWidget {
  final bool isDark;

  const _MapSearchBar({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          const SizedBox(width: 14),
          const Icon(Icons.search_rounded, color: Color(0xFF888888), size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              style: const TextStyle(color: Color(0xFF333333), fontSize: 14),
              decoration: InputDecoration(
                hintText: 'What are you craving?',
                hintStyle: const TextStyle(
                  color: Color(0xFF888888),
                  fontSize: 14,
                ),
                border: InputBorder.none,
                focusedBorder: InputBorder.none,
                enabledBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
          // QR scan icon
          GestureDetector(
            onTap: () {},
            child: Container(
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F0F0),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.qr_code_scanner_rounded,
                size: 18,
                color: Color(0xFF333333),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
