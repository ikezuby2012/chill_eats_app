import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:uber_eats/core/constants/app_constants.dart';
import 'package:uber_eats/core/utils/UIStateStatus.dart';
import 'package:uber_eats/features/home/domain/entities/food_entity.dart';
import 'package:uber_eats/features/home/presentation/bloc/home_bloc.dart';
import 'package:uber_eats/features/home/presentation/widgets/shimmer_carousel.dart';
import 'package:uber_eats/features/user/home/presentation/bloc/user_home_bloc.dart';
import 'package:uber_eats/features/user/home/presentation/widget/delivery_tab_loading_widget.dart';

import '../../../../core/theme/app_theme.dart';

class BestChoiceRow extends StatelessWidget {
  final List<FoodItem> foodItems;
  final UIStateStatus status;

  // Added constructor to properly receive variables
  const BestChoiceRow({
    super.key,
    required this.foodItems,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    // Determine theme mode context dynamically
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final subTextColor = isDark ? Colors.white54 : Colors.grey;

    switch (status) {
      case UIStateStatus.success:
        if (foodItems.isEmpty) return const SizedBox.shrink();

        return SizedBox(
          height: 180,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemCount: foodItems.length,
            itemBuilder: (_, i) => _BestChoiceCard(item: foodItems[i]),
          ),
        );

      case UIStateStatus.loading:
        return ShimmerCarousel();

      case UIStateStatus.empty:
        return SizedBox(
          height: 180,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.star_outline_rounded,
                  size: 36,
                  color: subTextColor.withOpacity(0.6),
                ),
                const SizedBox(height: 8),
                Text(
                  'No curated choices today',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                Text(
                  'Our top picks will return shortly.',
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
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(isDark ? 0.08 : 0.04),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.red.withOpacity(0.15)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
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
                          'Failed to load premium picks',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: isDark
                                ? Colors.red.shade300
                                : Colors.red.shade800,
                          ),
                        ),
                        Text(
                          'Swipe down or tap to try again.',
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

class _BestChoiceCard extends StatelessWidget {
  final FoodItem item;

  const _BestChoiceCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push(AppConstants.productRoute, extra: item),
      child: Container(
        width: 180,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          image: DecorationImage(
            image: NetworkImage(item.imageUrl),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(0.35),
              BlendMode.darken,
            ),
          ),
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              item.name,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              item.description,
              style: const TextStyle(color: Colors.white70, fontSize: 11),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),
            Text(
              '\$${item.price.toStringAsFixed(2)}',
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
