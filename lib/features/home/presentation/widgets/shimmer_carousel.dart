import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:uber_eats/core/theme/app_theme.dart';

class ShimmerCarousel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      height: 220,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemCount: 3,
        itemBuilder: (_, __) => Shimmer.fromColors(
          baseColor: isDark ? AppColors.darkCard : const Color(0xFFE5E7EB),
          highlightColor: isDark
              ? AppColors.darkBorder
              : const Color(0xFFF9FAFB),
          child: Container(
            width: 160,
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : AppColors.lightCard,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      ),
    );
  }
}