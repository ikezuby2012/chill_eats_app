import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

Widget _bone({
  required double width,
  required double height,
  double radius = 8,
  required bool isDark,
}) => Container(
  width: width,
  height: height,
  decoration: BoxDecoration(
    color: isDark ? const Color(0xFF2E2E2E) : const Color(0xFFDDDDDD),
    borderRadius: BorderRadius.circular(radius),
  ),
);

class PickUpSkeletonLoading extends StatelessWidget {
  const PickUpSkeletonLoading({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Shimmer.fromColors(
      baseColor: isDark ? const Color(0xFF252525) : const Color(0xFFE8E8E8),
      highlightColor: isDark
          ? const Color(0xFF3A3A3A)
          : const Color(0xFFF5F5F5),
      period: const Duration(milliseconds: 1100),
      child: CustomScrollView(
        physics: const NeverScrollableScrollPhysics(),
        slivers: [
          // ── Map section ──────────────────────────────────────────────────
          SliverToBoxAdapter(child: _MapSkeleton(isDark: isDark)),

          // ── Category chips ───────────────────────────────────────────────
          SliverToBoxAdapter(
            child: SizedBox(
              height: 52,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                itemCount: 6,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) => _bone(
                  width: [90.0, 100.0, 80.0, 72.0, 80.0, 68.0][i],
                  height: 36,
                  radius: 20,
                  isDark: isDark,
                ),
              ),
            ),
          ),

          // ── Restaurant cards ─────────────────────────────────────────────
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (_, __) => _RestaurantCardSkeleton(isDark: isDark),
              childCount: 3,
            ),
          ),

          const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
        ],
      ),
    );
  }
}

class _MapSkeleton extends StatelessWidget {
  final bool isDark;

  const _MapSkeleton({required this.isDark});

  static const _pinOffsets = [
    Offset(-80, -60),
    Offset(60, -80),
    Offset(-120, 10),
    Offset(100, 20),
    Offset(-40, 70),
    Offset(130, -30),
    Offset(20, -110),
    Offset(-160, -20),
    Offset(80, 90),
  ];

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    return SizedBox(
      height: 310,
      child: Stack(
        children: [
          // Tile placeholder
          Container(
            color: isDark ? const Color(0xFF1A2A1A) : const Color(0xFFD4E4D4),
          ),
          // Grid lines for a map feel
          CustomPaint(
            size: Size(w, 310),
            painter: _GridPainter(isDark: isDark),
          ),
          // Fake restaurant pins
          ..._pinOffsets.map(
            (o) => Positioned(
              left: w / 2 + o.dx - 13,
              top: 155 + o.dy - 13,
              child: _bone(width: 26, height: 26, radius: 13, isDark: isDark),
            ),
          ),
          // Centre location pulse (not inside shimmer — it animates independently)
          const Positioned.fill(child: Center(child: _PulsingLocationDot())),
          // Search bar overlay
          Positioned(
            top: 14,
            left: 16,
            right: 16,
            child: Container(
              height: 46,
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF2A2A2A)
                    : const Color(0xFFCCCCCC),
                borderRadius: BorderRadius.circular(14),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                children: [
                  _bone(width: 18, height: 18, radius: 9, isDark: isDark),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _bone(
                      width: double.infinity,
                      height: 12,
                      isDark: isDark,
                    ),
                  ),
                  const SizedBox(width: 10),
                  _bone(width: 30, height: 30, radius: 8, isDark: isDark),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  final bool isDark;

  const _GridPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = isDark
          ? Colors.white.withOpacity(0.04)
          : Colors.black.withOpacity(0.06)
      ..strokeWidth = 1;
    for (double y = 0; y < size.height; y += 40) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    }
    for (double x = 0; x < size.width; x += 60) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), p);
    }
  }

  @override
  bool shouldRepaint(_) => false;
}

// Pulsing dot runs its own animation — outside the shimmer so it always moves
class _PulsingLocationDot extends StatefulWidget {
  const _PulsingLocationDot();

  @override
  State<_PulsingLocationDot> createState() => _PulsingLocationDotState();
}

class _PulsingLocationDotState extends State<_PulsingLocationDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _ring;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _ring = Tween<double>(
      begin: 14,
      end: 34,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _ring,
    builder: (_, __) => Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: _ring.value,
          height: _ring.value,
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.06),
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.black.withOpacity(0.15),
              width: 1.5,
            ),
          ),
        ),
        Container(
          width: 14,
          height: 14,
          decoration: const BoxDecoration(
            color: Color(0xFF555555),
            shape: BoxShape.circle,
          ),
        ),
      ],
    ),
  );
}

// Full-bleed restaurant card skeleton — mirrors _PickupRestaurantCard
class _RestaurantCardSkeleton extends StatelessWidget {
  final bool isDark;

  const _RestaurantCardSkeleton({required this.isDark});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _bone(width: double.infinity, height: 200, radius: 0, isDark: isDark),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _bone(width: 160, height: 15, isDark: isDark),
                  const SizedBox(height: 6),
                  _bone(width: 220, height: 12, isDark: isDark),
                ],
              ),
            ),
            const SizedBox(width: 12),
            _bone(width: 36, height: 14, isDark: isDark),
          ],
        ),
      ),
      Container(
        height: 1,
        color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFEEEEEE),
      ),
    ],
  );
}

// ══════════════════════════════════════════════════════════════════════════════
// 2. EMPTY STATE
// ══════════════════════════════════════════════════════════════════════════════
class PickUpEmptyState extends StatelessWidget {
  final VoidCallback? onRefresh;

  const PickUpEmptyState({super.key, this.onRefresh});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A1A);
    final subColor = isDark ? const Color(0xFF888888) : const Color(0xFF666666);

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Illustration
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 500),
              curve: Curves.elasticOut,
              builder: (_, v, child) => Transform.scale(scale: v, child: child),
              child: Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF1C2A1C)
                      : const Color(0xFFE8F5E9),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Text('🍽️', style: TextStyle(fontSize: 44)),
                ),
              ),
            ),

            const SizedBox(height: 24),

            Text(
              'No restaurants nearby',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: textColor,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 8),

            Text(
              'We couldn\'t find any pickup spots in your area.\nTry moving the map or expand your search.',
              style: TextStyle(fontSize: 13, color: subColor, height: 1.5),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 28),

            if (onRefresh != null)
              OutlinedButton.icon(
                onPressed: onRefresh,
                icon: const Icon(Icons.my_location_rounded, size: 16),
                label: const Text(
                  'Search this area',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// 3. ERROR STATE
// ══════════════════════════════════════════════════════════════════════════════
class PickUpErrorState extends StatelessWidget {
  final String? message;
  final VoidCallback? onRetry;

  const PickUpErrorState({super.key, this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A1A);
    final subColor = isDark ? const Color(0xFF888888) : const Color(0xFF666666);
    final errColor = isDark ? const Color(0xFFEF5350) : const Color(0xFFE53935);

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.6, end: 1.0),
              duration: const Duration(milliseconds: 600),
              curve: Curves.elasticOut,
              builder: (_, v, child) => Transform.scale(scale: v, child: child),
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: errColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                  border: Border.all(color: errColor.withOpacity(0.3)),
                ),
                child: Icon(Icons.wifi_off_rounded, size: 36, color: errColor),
              ),
            ),

            const SizedBox(height: 24),

            Text(
              'Something went wrong',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: textColor,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 8),

            Text(
              message ??
                  'We couldn\'t load pickup restaurants.\nPlease check your connection and try again.',
              style: TextStyle(fontSize: 13, color: subColor, height: 1.5),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 28),

            if (onRetry != null)
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text(
                  'Try again',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: errColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 13,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
