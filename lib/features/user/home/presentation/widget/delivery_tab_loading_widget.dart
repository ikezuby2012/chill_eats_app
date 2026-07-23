import 'package:flutter/material.dart';

Widget _bone({
  required double width,
  required double height,
  double radius = 8,
  bool isDark = true,
}) => Container(
  width: width,
  height: height,
  decoration: BoxDecoration(
    color: isDark ? const Color(0xFF2E2E2E) : const Color(0xFFDDDDDD),
    borderRadius: BorderRadius.circular(radius),
  ),
);

class FilterChipsShimmer extends StatelessWidget {
  final bool isDark;

  const FilterChipsShimmer({required this.isDark});

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 44,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: 6,
      separatorBuilder: (_, __) => const SizedBox(width: 8),
      itemBuilder: (_, i) => _bone(
        width: [72, 60, 90, 55, 52, 65][i % 6].toDouble(),
        height: 36,
        radius: 20,
        isDark: isDark,
      ),
    ),
  );
}

class HorizontalCardListShimmer extends StatelessWidget {
  final bool isDark;
  final double cardWidth, cardHeight;

  const HorizontalCardListShimmer({
    super.key,
    required this.isDark,
    required this.cardWidth,
    required this.cardHeight,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
    height: cardHeight,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: 4,
      separatorBuilder: (_, __) => const SizedBox(width: 12),
      itemBuilder: (_, __) => SizedBox(
        width: cardWidth,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _bone(width: cardWidth, height: 140, radius: 14, isDark: isDark),
            const SizedBox(height: 8),
            _bone(width: cardWidth * 0.7, height: 13, isDark: isDark),
            const SizedBox(height: 6),
            Row(
              children: [
                _bone(width: 80, height: 11, isDark: isDark),
                const SizedBox(width: 8),
                _bone(width: 60, height: 11, isDark: isDark),
              ],
            ),
            const SizedBox(height: 4),
            _bone(width: cardWidth * 0.5, height: 11, isDark: isDark),
          ],
        ),
      ),
    ),
  );
}

class PopularListShimmer extends StatelessWidget {
  final bool isDark;

  const PopularListShimmer({required this.isDark});

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final cardW = screenW * 0.78;
    return SizedBox(
      height: 210,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: 3,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, __) => SizedBox(
          width: cardW,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _bone(width: cardW, height: 150, radius: 16, isDark: isDark),
              const SizedBox(height: 8),
              Row(
                children: [
                  _bone(width: cardW * 0.6, height: 15, isDark: isDark),
                  const Spacer(),
                  _bone(width: 36, height: 14, isDark: isDark),
                ],
              ),
              const SizedBox(height: 6),
              _bone(width: cardW * 0.75, height: 12, isDark: isDark),
            ],
          ),
        ),
      ),
    );
  }
}

class OffersStripShimmer extends StatelessWidget {
  final bool isDark;

  const OffersStripShimmer({required this.isDark});

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 180,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: 4,
      separatorBuilder: (_, __) => const SizedBox(width: 10),
      itemBuilder: (_, __) => SizedBox(
        width: 140,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _bone(width: 140, height: 110, radius: 14, isDark: isDark),
            const SizedBox(height: 6),
            _bone(width: 100, height: 13, isDark: isDark),
            const SizedBox(height: 4),
            _bone(width: 70, height: 11, isDark: isDark),
          ],
        ),
      ),
    ),
  );
}

class QuickEatsShimmer extends StatelessWidget {
  final bool isDark;

  const QuickEatsShimmer({required this.isDark});

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 100,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: 4,
      separatorBuilder: (_, __) => const SizedBox(width: 10),
      itemBuilder: (_, __) => Container(
        width: 200,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1C1C1C) : const Color(0xFFF0F0F0),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            _bone(width: 60, height: 60, radius: 10, isDark: isDark),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _bone(width: 110, height: 12, isDark: isDark),
                  const SizedBox(height: 6),
                  _bone(width: 80, height: 10, isDark: isDark),
                  const SizedBox(height: 6),
                  _bone(width: 60, height: 10, isDark: isDark),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

// ── Fresh groceries ────────────────────────────────────────────────────────────
class AfricaCuisineShimmer extends StatelessWidget {
  final bool isDark;
  const AfricaCuisineShimmer({required this.isDark});

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 155,
    child: ListView.separated(
      scrollDirection:  Axis.horizontal,
      padding:          const EdgeInsets.symmetric(horizontal: 16),
      itemCount:        5,
      separatorBuilder: (_, __) => const SizedBox(width: 10),
      itemBuilder: (_, __) => Container(
        width: 110,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1C1C1C) : const Color(0xFFF0F0F0),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(children: [
          _bone(width: 110, height: 85,
              radius: 0, isDark: isDark), // image area — top corners rounded by parent
          Padding(
            padding: const EdgeInsets.all(8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _bone(width: 90,  height: 11, isDark: isDark),
              const SizedBox(height: 5),
              _bone(width: 60,  height: 10, isDark: isDark),
            ]),
          ),
        ]),
      ),
    ),
  );
}