import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class RestaurantPageLoading extends StatelessWidget {
  const RestaurantPageLoading();

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Shimmer.fromColors(
      baseColor: const Color(0xFF2A2A2A),
      highlightColor: const Color(0xFF3A3A3A),
      child: Column(
        children: [
          Container(height: 250, color: const Color(0xFF2A2A2A)),
          const SizedBox(height: 16),
          ...List.generate(
            5,
            (i) => Container(
              height: 90,
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              decoration: BoxDecoration(
                color: const Color(0xFF2A2A2A),
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
