import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

Widget _bone({
  required double width,
  required double height,
  double radius = 8,
  required bool isDark,
}) =>
    Container(
      width:  width,
      height: height,
      decoration: BoxDecoration(
        color:        isDark ? const Color(0xFF2E2E2E) : const Color(0xFFDDDDDD),
        borderRadius: BorderRadius.circular(radius),
      ),
    );

class DineInSkeletonLoading extends StatelessWidget {
  const DineInSkeletonLoading({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final div    = isDark ? const Color(0xFF2A2A2A) : const Color(0xFFEEEEEE);

    return Shimmer.fromColors(
      baseColor:      isDark ? const Color(0xFF252525) : const Color(0xFFE8E8E8),
      highlightColor: isDark ? const Color(0xFF3A3A3A) : const Color(0xFFF5F5F5),
      period:         const Duration(milliseconds: 1100),
      child: CustomScrollView(
        physics: const NeverScrollableScrollPhysics(),
        slivers: [
          SliverList(
            delegate: SliverChildBuilderDelegate(
                  (_, __) => _FullBleedCardSkeleton(isDark: isDark, div: div),
              childCount: 4,
            ),
          ),

          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                  child: Row(children: [
                    _bone(width: 180, height: 20, isDark: isDark),
                    const Spacer(),
                    _bone(width: 48,  height: 14, isDark: isDark),
                  ]),
                ),

                SizedBox(
                  height: 185,
                  child: ListView.separated(
                    scrollDirection:  Axis.horizontal,
                    padding:          const EdgeInsets.symmetric(horizontal: 16),
                    itemCount:        4,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (_, __) => SizedBox(
                      width: 165,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _bone(width: 165, height: 115, radius: 14, isDark: isDark),
                          const SizedBox(height: 8),
                          _bone(width: 130, height: 13, isDark: isDark),
                          const SizedBox(height: 5),
                          _bone(width: 100, height: 11, isDark: isDark),
                          const SizedBox(height: 4),
                          _bone(width: 140, height: 11, isDark: isDark),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),

          SliverList(
            delegate: SliverChildBuilderDelegate(
                  (_, __) => _FullBleedCardSkeleton(isDark: isDark, div: div),
              childCount: 3,
            ),
          ),

          // ── Footer skeleton ───────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: Column(children: [
                _bone(width: double.infinity, height: 50, radius: 12, isDark: isDark),
                const SizedBox(height: 12),
                Center(child: _bone(width: 180, height: 14, isDark: isDark)),
                const SizedBox(height: 20),
                _bone(width: double.infinity, height: 11, isDark: isDark),
                const SizedBox(height: 5),
                _bone(width: double.infinity, height: 11, isDark: isDark),
                const SizedBox(height: 5),
                Center(child: _bone(width: 200, height: 11, isDark: isDark)),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _FullBleedCardSkeleton extends StatelessWidget {
  final bool isDark;
  final Color div;
  const _FullBleedCardSkeleton({required this.isDark, required this.div});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      // Full-width image
      _bone(width: double.infinity, height: 185, radius: 0, isDark: isDark),
      // Name + rating row
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        child: Row(children: [
          Expanded(child: _bone(width: 180, height: 15, isDark: isDark)),
          const SizedBox(width: 12),
          _bone(width: 28,  height: 14, isDark: isDark),
        ]),
      ),
      Container(height: 1, color: div),
    ],
  );
}


class DineInEmptyState extends StatelessWidget {
  final VoidCallback? onRefresh;
  const DineInEmptyState({super.key, this.onRefresh});

  @override
  Widget build(BuildContext context) {
    final isDark    = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A1A);
    final subColor  = isDark ? const Color(0xFF888888) : const Color(0xFF666666);

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          TweenAnimationBuilder<double>(
            tween:    Tween(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 500),
            curve:    Curves.elasticOut,
            builder:  (_, v, child) => Transform.scale(scale: v, child: child),
            child: Container(
              width: 96, height: 96,
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF1C2A1C)
                    : const Color(0xFFE8F5E9),
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Text('🍴', style: TextStyle(fontSize: 44)),
              ),
            ),
          ),

          const SizedBox(height: 24),

          Text('No restaurants for dine-in',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900,
                  color: textColor),
              textAlign: TextAlign.center),

          const SizedBox(height: 8),

          Text(
            'There are no dine-in spots near your current location. Try changing your address.',
            style: TextStyle(fontSize: 13, color: subColor, height: 1.5),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 28),

          if (onRefresh != null)
            OutlinedButton.icon(
              onPressed: onRefresh,
              icon:      const Icon(Icons.location_on_outlined, size: 16),
              label:     const Text('Change location',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                    horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24)),
              ),
            ),
        ]),
      ),
    );
  }
}


class DineInErrorState extends StatelessWidget {
  final String?     message;
  final VoidCallback? onRetry;
  const DineInErrorState({super.key, this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    final isDark    = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A1A);
    final subColor  = isDark ? const Color(0xFF888888) : const Color(0xFF666666);
    final errColor  = isDark ? const Color(0xFFEF5350) : const Color(0xFFE53935);

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          TweenAnimationBuilder<double>(
            tween:    Tween(begin: 0.6, end: 1.0),
            duration: const Duration(milliseconds: 600),
            curve:    Curves.elasticOut,
            builder:  (_, v, child) => Transform.scale(scale: v, child: child),
            child: Container(
              width: 80, height: 80,
              decoration: BoxDecoration(
                color:  errColor.withOpacity(0.1),
                shape:  BoxShape.circle,
                border: Border.all(color: errColor.withOpacity(0.3)),
              ),
              child: Icon(Icons.wifi_off_rounded, size: 36, color: errColor),
            ),
          ),

          const SizedBox(height: 24),

          Text('Something went wrong',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900,
                  color: textColor),
              textAlign: TextAlign.center),

          const SizedBox(height: 8),

          Text(
            message ?? 'We couldn\'t load dine-in restaurants.\nCheck your connection and try again.',
            style: TextStyle(fontSize: 13, color: subColor, height: 1.5),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 28),

          if (onRetry != null)
            ElevatedButton.icon(
              onPressed: onRetry,
              icon:      const Icon(Icons.refresh_rounded, size: 18),
              label:     const Text('Try again',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
              style: ElevatedButton.styleFrom(
                backgroundColor: errColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                    horizontal: 32, vertical: 13),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
        ]),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// 4. UPDATED build() — drop-in replacement
// ══════════════════════════════════════════════════════════════════════════════
//
// @override
// Widget build(BuildContext context) {
//   final isDark = Theme.of(context).brightness == Brightness.dark;
//
//   return BlocBuilder<UserHomeBloc, UserHomeState>(
//     builder: (context, state) {
//
//       // ── Loading ──────────────────────────────────────────────────────
//       if (state.status == UserHomeStatus.loading) {
//         return const DineInSkeletonLoading();
//       }
//
//       // ── Error ────────────────────────────────────────────────────────
//       if (state.status == UserHomeStatus.failure) {
//         return DineInErrorState(
//           message: state.errorMessage,
//           onRetry: () =>
//               context.read<UserHomeBloc>().add(UserHomeRefreshRequested()),
//         );
//       }
//
//       // ── Empty ────────────────────────────────────────────────────────
//       if (state.status == UserHomeStatus.success &&
//           state.dineInRestaurants.isEmpty) {
//         return DineInEmptyState(
//           onRefresh: () =>
//               context.read<UserHomeBloc>().add(UserHomeRefreshRequested()),
//         );
//       }
//
//       // ── Success ──────────────────────────────────────────────────────
//       return CustomScrollView(
//         slivers: [
//           SliverList(
//             delegate: SliverChildBuilderDelegate(
//               (_, i) => _FullBleedCard(
//                   restaurant: _mainRestaurants[i], isDark: isDark),
//               childCount: _mainRestaurants.length,
//             ),
//           ),
//           SliverToBoxAdapter(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Padding(
//                   padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
//                   child: Row(children: [
//                     Text('Popular near you', ...),
//                     const Spacer(),
//                     GestureDetector(
//                       onTap: () => context.push(AppConstants.restaurantRoute),
//                       child: const Text('see all', ...),
//                     ),
//                   ]),
//                 ),
//                 _PopularNearbyStrip(items: _popularNearby, isDark: isDark),
//                 const SizedBox(height: 8),
//               ],
//             ),
//           ),
//           SliverList(
//             delegate: SliverChildBuilderDelegate(
//               (_, i) => _FullBleedCard(
//                   restaurant: _bottomRestaurants[i], isDark: isDark),
//               childCount: _bottomRestaurants.length,
//             ),
//           ),
//           SliverToBoxAdapter(child: _DineInFooter(isDark: isDark)),
//         ],
//       );
//     },
//   );
// }