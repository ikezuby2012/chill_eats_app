import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:uber_eats/core/constants/app_constants.dart';
import 'package:uber_eats/core/theme/app_theme.dart';
import 'package:uber_eats/core/utils/extension.dart';
import 'package:uber_eats/core/widgets/app_network_image.dart';
import 'package:uber_eats/core/widgets/star_rating.dart';
import 'package:uber_eats/features/home/domain/entities/food_entity.dart';
import 'package:uber_eats/features/home/presentation/bloc/home_bloc.dart';
import 'package:uber_eats/features/home/presentation/widgets/shimmer_carousel.dart';
import 'package:uber_eats/features/user/home/data/domain/restaurant_model.dart';
import 'package:uber_eats/features/user/home/presentation/bloc/user_home_bloc.dart';

class FoodCarousel extends StatelessWidget {
  const FoodCarousel({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UserHomeBloc, UserHomeState>(
      builder: (context, state) {
        if (state.status == HomeStatus.loading) {
          return ShimmerCarousel();
        }

        final items = state.nearbyRestaurants.take(4).toList();

        if (items.isEmpty) {
          return const SizedBox.shrink();
        }

        return SizedBox(
          height: 230,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemCount: items.length,
            itemBuilder: (context, index) {
              return _FoodCarouselCard(item: items[index]);
            },
          ),
        );
      },
    );
  }
}

class _FoodCarouselCard extends StatelessWidget {
  final RestaurantDto item;

  const _FoodCarouselCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final description = item.description;

    return GestureDetector(
      onTap: () {
        context.push(AppConstants.productRoute, extra: item);
      },
      child: Container(
        width: 160,
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.lightCard,
          borderRadius: BorderRadius.circular(16),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: AppNetworkImage(
                width: double.infinity,
                url: item.logoUrl ?? item.bannerUrl ?? "",
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 2),

                  Text(
                    description == null || description.isEmpty
                        ? ''
                        : description.length > 20
                        ? '${description.substring(0, 20)}...'
                        : description,
                    style: const TextStyle(
                      color: AppColors.textGrey,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 6),

                  Row(
                    children: [
                      StarRating(rating: item.rating),

                      const Spacer(),

                      Text(
                        item.deliveryFeeLabel,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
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
    );
  }
}
