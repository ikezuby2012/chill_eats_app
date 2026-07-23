import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:uber_eats/core/utils/UIStateStatus.dart';
import 'package:uber_eats/core/widgets/app_network_image.dart';
import 'package:uber_eats/features/home/domain/entities/food_entity.dart';
import 'package:uber_eats/features/home/presentation/bloc/home_bloc.dart';
import 'package:uber_eats/features/home/presentation/widgets/shimmer_carousel.dart';
import 'package:uber_eats/features/user/home/presentation/bloc/user_home_bloc.dart';

//ShimmerCarousel
class FoodItemCarousel extends StatelessWidget {
  final List<FoodItem> foodItems;
  final UIStateStatus status;

  const FoodItemCarousel({
    super.key,
    required this.foodItems,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case UIStateStatus.loading:
        return ShimmerCarousel();

      case UIStateStatus.error:
        return const SizedBox(
          height: 230,
          child: Center(child: Text("Failed to load food items")),
        );

      case UIStateStatus.empty:
        return const SizedBox.shrink();

      case UIStateStatus.success:
        final items = foodItems.take(4).toList();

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
            itemBuilder: (_, i) => _FoodItemCard(foodItem: items[i]),
          ),
        );
    }
  }
}

class _FoodItemCard extends StatelessWidget {
  final FoodItem foodItem;

  const _FoodItemCard({required this.foodItem});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/menu-item/${foodItem.id}'),
      child: Container(
        width: 160,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF1C1C1E),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                  child: AppNetworkImage(
                    url: foodItem.imageUrl,
                    width: double.infinity,
                    height: 100,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.5),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.add_circle_outline,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    foodItem.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    foodItem.description,
                    style: TextStyle(color: Colors.grey[400], fontSize: 12),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '\$${foodItem.price.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: Color(0xFFBEFF00),
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (foodItem.rating > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.star,
                                color: Color(0xFFBEFF00),
                                size: 12,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                foodItem.rating.toStringAsFixed(1),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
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
