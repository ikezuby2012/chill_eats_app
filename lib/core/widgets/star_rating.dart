import 'package:flutter/material.dart';
import 'package:uber_eats/core/theme/app_theme.dart';

class StarRating extends StatelessWidget {
  final double rating;
  final int reviewCount;
  final double size;

  const StarRating({super.key, required this.rating, this.reviewCount = 0, this.size = 12});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.star_rounded, color: AppColors.primary, size: size + 2),
        const SizedBox(width: 2),
        Text('$rating',
            style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary, fontSize: size)),
        if (reviewCount > 0) ...[
          const SizedBox(width: 3),
          Text('($reviewCount+)',
              style: TextStyle(color: AppColors.textGrey, fontSize: size - 1)),
        ],
      ],
    );
  }
}