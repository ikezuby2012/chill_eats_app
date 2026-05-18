import 'package:flutter/material.dart';
import 'package:uber_eats/core/theme/app_theme.dart';

class MockCats {
  static const cats = ['Featured', 'Picked', 'Pizzas', 'Fasfoods'];
}

class SushiCategoryRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cats = ['All Type', 'Sashimi', 'Nigiri', 'Temaki', 'Maki'];
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemCount: cats.length,
        itemBuilder: (_, i) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: i == 0 ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            border: i == 0
                ? null
                : Border.all(color: AppColors.darkBorder.withOpacity(0.5)),
          ),
          child: Text(
            cats[i],
            style: TextStyle(
              color: i == 0 ? Colors.black : AppColors.textGrey,
              fontWeight: i == 0 ? FontWeight.w700 : FontWeight.normal,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }
}
