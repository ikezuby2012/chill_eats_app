import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:uber_eats/core/constants/app_constants.dart';
import 'package:uber_eats/core/theme/app_theme.dart';
import 'package:uber_eats/features/user/home/presentation/bloc/restaurant_bloc.dart';
import 'package:uber_eats/features/user/home/presentation/bloc/user_home_bloc.dart';
import 'package:uber_eats/features/user/home/presentation/widget/dinetab_loading_widget.dart';

class DineInTabContent extends StatelessWidget {
  const DineInTabContent();

  static const _mainRestaurants = [
    _DineInRestaurant(
      name: 'Burgs Restaurant',
      rating: 4.3,
      imgUrl: 'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=800',
    ),
    _DineInRestaurant(
      name: 'Frish Foods',
      rating: 4.3,
      imgUrl:
          'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=800',
    ),
    _DineInRestaurant(
      name: "Rolls 'n'n Slice",
      rating: 4.3,
      imgUrl:
          'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=800',
    ),
    _DineInRestaurant(
      name: 'Ethipian Sweets',
      rating: 4.3,
      imgUrl:
          'https://images.unsplash.com/photo-1567620905732-2d1ec7ab7445?w=800',
    ),
    _DineInRestaurant(
      name: 'Reez Restaurant',
      rating: 4.3,
      imgUrl: 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=800',
    ),
    _DineInRestaurant(
      name: "Ann's Delicaies",
      rating: 4.3,
      imgUrl:
          'https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=800',
    ),
    _DineInRestaurant(
      name: 'Vida cera',
      rating: 4.3,
      imgUrl:
          'https://images.unsplash.com/photo-1565299585323-38d6b0865b47?w=800',
    ),
    _DineInRestaurant(
      name: 'Caledon Rounds',
      rating: 4.3,
      imgUrl:
          'https://images.unsplash.com/photo-1414235077428-338989a2e8c0?w=800',
    ),
  ];

  static const _popularNearby = [
    _PopularNearbyItem(
      name: 'Pop-pop',
      rating: 4.1,
      deliveryFee: '\$0.29',
      deliveryTime: '10-25 min',
      imgUrl: 'https://images.unsplash.com/photo-1550547660-d9450f859349?w=300',
    ),
    _PopularNearbyItem(
      name: 'Haven C',
      rating: 4.4,
      deliveryFee: '\$0.29',
      deliveryTime: '15-30 min',
      imgUrl:
          'https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=300',
    ),
    _PopularNearbyItem(
      name: 'Sunrise Diner',
      rating: 4.2,
      deliveryFee: 'Free',
      deliveryTime: '12-22 min',
      imgUrl:
          'https://images.unsplash.com/photo-1533089860892-a7c6f0a88666?w=300',
    ),
  ];

  static const _bottomRestaurants = [
    _DineInRestaurant(
      name: 'Brucellos',
      rating: 4.3,
      imgUrl:
          'https://images.unsplash.com/photo-1482049016688-2d3e1b311543?w=800',
    ),
    _DineInRestaurant(
      name: 'Fries & Burgur',
      rating: 4.3,
      imgUrl:
          'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=800',
    ),
    _DineInRestaurant(
      name: 'Africanna Inn',
      rating: 4.3,
      imgUrl:
          'https://images.unsplash.com/photo-1585937421612-70a008356fbe?w=800',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;


    final internationalCuisine = context.select(
          (RestaurantBloc bloc) => bloc.state.internationalCuisine,
    );

    return BlocBuilder<UserHomeBloc, UserHomeState>(
      builder: (context, state) {
        // ── Loading ──────────────────────────────────────────────────────
        if (state.status == UserHomeStatus.loading) {
          return const DineInSkeletonLoading();
        }

        // ── Error ────────────────────────────────────────────────────────
        if (state.status == UserHomeStatus.failure) {
          return DineInErrorState(
            message: state.error,
            onRetry: () =>
                context.read<UserHomeBloc>().add(LoadDineInRestaurantsEvent()),
          );
        }

        // ── Empty ────────────────────────────────────────────────────────
        if (state.status == UserHomeStatus.success &&
            state.nearbyMenuItemDto!.isEmpty) {
          return DineInEmptyState(
            onRefresh: () =>
                context.read<UserHomeBloc>().add(LoadDineInRestaurantsEvent()),
          );
        }

        return CustomScrollView(
          slivers: [
            SliverList(
              delegate: SliverChildBuilderDelegate((_, i) {
                final sortedRestaurants = [...state.nearbyRestaurants]
                  ..sort((a, b) => a.rating.compareTo(b.rating));
                final restaurant = sortedRestaurants[i];

                return _FullBleedCard(
                  restaurant: _DineInRestaurant(
                    name: restaurant.name,
                    rating: restaurant.rating,
                    imgUrl: restaurant.bannerUrl ?? "",
                  ),
                  isDark: isDark,
                );
              }, childCount: state.nearbyRestaurants.length),
            ),
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                    child: Row(
                      children: [
                        Text(
                          'Popular near you',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: () =>
                              context.push(AppConstants.restaurantRoute),
                          child: const Text(
                            'see all',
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
                  _PopularNearbyStrip(
                    items: state.nearbyMenuItemDto!
                        .map(
                          (e) => _PopularNearbyItem(
                            name: e.menuItemName,
                            rating: e.restaurantRating,
                            deliveryTime: e.deliveryTime,
                            imgUrl: e.imageLink,
                            deliveryFee: e.deliveryFee,
                          ),
                        )
                        .toList(),
                    isDark: isDark,
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),

            SliverList(
              delegate: SliverChildBuilderDelegate((_, i) {
                final restaurant = internationalCuisine[i];

                return _FullBleedCard(
                  restaurant: _DineInRestaurant(
                    name: restaurant.name,
                    rating: restaurant.restaurantRating,
                    imgUrl: restaurant.imageUrl ?? "",
                  ),
                  isDark: isDark,
                );
              }, childCount: state.nearbyRestaurants.length),
            ),

            SliverToBoxAdapter(child: _DineInFooter(isDark: isDark)),
          ],
        );
      },
    );
  }
}

class _DineInRestaurant {
  final String name, imgUrl;
  final double rating;

  const _DineInRestaurant({
    required this.name,
    required this.rating,
    required this.imgUrl,
  });
}

class _PopularNearbyItem {
  final String name, deliveryFee, deliveryTime, imgUrl;
  final double rating;

  const _PopularNearbyItem({
    required this.name,
    required this.rating,
    required this.deliveryFee,
    required this.deliveryTime,
    required this.imgUrl,
  });
}

class _FullBleedCard extends StatelessWidget {
  final _DineInRestaurant restaurant;
  final bool isDark;

  const _FullBleedCard({required this.restaurant, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {},
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              CachedNetworkImage(
                imageUrl: restaurant.imgUrl,
                width: double.infinity,
                height: 185,
                fit: BoxFit.cover,
                errorWidget: (_, __, ___) => Container(
                  height: 185,
                  color: isDark ? AppColors.darkCard : const Color(0xFFEEEEEE),
                  child: const Icon(
                    Icons.restaurant,
                    color: AppColors.textGrey,
                    size: 40,
                  ),
                ),
              ),
              // Heart button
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
            ],
          ),
          // Name + rating row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    restaurant.name,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                ),
                Text(
                  '${restaurant.rating}',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
              ],
            ),
          ),
          // Thin divider between cards
          Divider(
            height: 1,
            color: isDark ? AppColors.darkBorder : const Color(0xFFEEEEEE),
          ),
        ],
      ),
    );
  }
}

class _PopularNearbyStrip extends StatelessWidget {
  final List<_PopularNearbyItem> items;
  final bool isDark;

  const _PopularNearbyStrip({required this.items, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 185,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, i) {
          final item = items[i];
          return GestureDetector(
            onTap: () {},
            child: SizedBox(
              width: 165,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: CachedNetworkImage(
                          imageUrl: item.imgUrl,
                          width: 165,
                          height: 115,
                          fit: BoxFit.cover,
                          errorWidget: (_, __, ___) => Container(
                            width: 165,
                            height: 115,
                            color: isDark
                                ? AppColors.darkCard
                                : const Color(0xFFEEEEEE),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.4),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.favorite_border,
                            color: Colors.white,
                            size: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.name,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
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
                        size: 12,
                      ),
                      Text(
                        ' ${item.rating}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Colors.amber,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 1),
                  Text(
                    '${item.deliveryFee} Delivery Fee • ${item.deliveryTime}',
                    style: const TextStyle(
                      fontSize: 10,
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
      ),
    );
  }
}

class _DineInFooter extends StatelessWidget {
  final bool isDark;

  const _DineInFooter({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        children: [
          // BROWSE OR SEARCH button
          GestureDetector(
            onTap: () {},
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : Colors.black,
                  width: 1.5,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Text(
                'BROWSE OR SEARCH',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                  letterSpacing: 0.5,
                  color: isDark ? Colors.white : Colors.black,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          // SEE ALL RESTAURANTS text button
          GestureDetector(
            onTap: () {},
            child: const Text(
              'SEE ALL RESTAURANTS',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13,
                letterSpacing: 0.5,
                color: AppColors.textGrey,
              ),
            ),
          ),
          const SizedBox(height: 20),
          // Legal disclaimer
          const Text(
            'Chill Eats is paid by merchants for marketing and advertising, '
            'which influences the personalised recommendations you see. ',
            style: TextStyle(
              color: AppColors.textGrey,
              fontSize: 11,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
          GestureDetector(
            onTap: () {},
            child: const Text(
              'Learn more or change settings',
              style: TextStyle(
                color: AppColors.textGrey,
                fontSize: 11,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
