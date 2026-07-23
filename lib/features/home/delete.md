Write all shimmer skeletons for delivery and pickup tabs
Write all shimmer skeletons for delivery and pickup tabs

Write all shimmer skeletons for delivery and pickup tabs
bash

cat > /home/claude/shimmer_loading.dart << 'DART'
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

// ══════════════════════════════════════════════════════════════════════════════
// Shared shimmer palette helper
// ══════════════════════════════════════════════════════════════════════════════
class _Shimmer extends StatelessWidget {
final Widget child;
final bool isDark;

const _Shimmer({required this.child, required this.isDark});

@override
Widget build(BuildContext context) {
return Shimmer.fromColors(
baseColor:      isDark ? const Color(0xFF252525) : const Color(0xFFE8E8E8),
highlightColor: isDark ? const Color(0xFF3A3A3A) : const Color(0xFFF5F5F5),
period:         const Duration(milliseconds: 1100),
child:          child,
);
}
}

// Solid colour block used as the shimmer "bone"
Widget _bone({
required double width,
required double height,
double radius = 8,
bool isDark = true,
}) =>
Container(
width:  width,
height: height,
decoration: BoxDecoration(
color:         isDark ? const Color(0xFF2E2E2E) : const Color(0xFFDDDDDD),
borderRadius: BorderRadius.circular(radius),
),
);

// ══════════════════════════════════════════════════════════════════════════════
// DELIVERY TAB SHIMMER
// Drop this in place of DeliveryTabContent while data loads
// ══════════════════════════════════════════════════════════════════════════════
class DeliveryTabShimmer extends StatelessWidget {
final bool isDark;
const DeliveryTabShimmer({super.key, required this.isDark});

@override
Widget build(BuildContext context) {
return _Shimmer(
isDark: isDark,
child: CustomScrollView(
physics: const NeverScrollableScrollPhysics(),
slivers: [
// ── Filter chips ─────────────────────────────────────────────────
SliverToBoxAdapter(child: _FilterChipsShimmer(isDark: isDark)),
const SliverToBoxAdapter(child: SizedBox(height: 10)),

          // ── Promo carousel ────────────────────────────────────────────────
          SliverToBoxAdapter(child: _PromoCarouselShimmer(isDark: isDark)),
          const SliverToBoxAdapter(child: SizedBox(height: 16)),

          // ── Featured ──────────────────────────────────────────────────────
          SliverToBoxAdapter(child: _SectionHeaderShimmer(isDark: isDark)),
          SliverToBoxAdapter(child: _HorizontalCardListShimmer(
              isDark: isDark, cardWidth: 220, cardHeight: 195)),
          const SliverToBoxAdapter(child: SizedBox(height: 8)),

          // ── Popular near you ──────────────────────────────────────────────
          SliverToBoxAdapter(child: _SectionHeaderShimmer(isDark: isDark)),
          SliverToBoxAdapter(child: _PopularListShimmer(isDark: isDark)),

          // ── Today's offers ────────────────────────────────────────────────
          SliverToBoxAdapter(child: _SectionHeaderShimmer(isDark: isDark)),
          SliverToBoxAdapter(child: _OffersStripShimmer(isDark: isDark)),

          // ── Quick eats ────────────────────────────────────────────────────
          SliverToBoxAdapter(child: _SectionHeaderShimmer(isDark: isDark)),
          SliverToBoxAdapter(child: _QuickEatsShimmer(isDark: isDark)),

          // ── Rewards ───────────────────────────────────────────────────────
          SliverToBoxAdapter(child: _RewardsShimmer(isDark: isDark)),

          // ── Fresh groceries ───────────────────────────────────────────────
          SliverToBoxAdapter(child: _SectionHeaderShimmer(isDark: isDark)),
          SliverToBoxAdapter(child: _GroceriesShimmer(isDark: isDark)),

          // ── Sweet treats + Pick up free (same card shape) ─────────────────
          SliverToBoxAdapter(child: _SectionHeaderShimmer(isDark: isDark)),
          SliverToBoxAdapter(child: _HorizontalCardListShimmer(
              isDark: isDark, cardWidth: 200, cardHeight: 195)),
          SliverToBoxAdapter(child: _SectionHeaderShimmer(isDark: isDark)),
          SliverToBoxAdapter(child: _HorizontalCardListShimmer(
              isDark: isDark, cardWidth: 200, cardHeight: 195)),

          // ── Latest stories ────────────────────────────────────────────────
          SliverToBoxAdapter(child: _SectionHeaderShimmer(isDark: isDark)),
          SliverToBoxAdapter(child: _StoriesShimmer(isDark: isDark)),

          // ── Bottom banner ─────────────────────────────────────────────────
          SliverToBoxAdapter(child: _BottomBannerShimmer(isDark: isDark)),
          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      ),
    );
}
}

// ── Filter chips ──────────────────────────────────────────────────────────────
class _FilterChipsShimmer extends StatelessWidget {
final bool isDark;
const _FilterChipsShimmer({required this.isDark});
@override
Widget build(BuildContext context) => SizedBox(
height: 44,
child: ListView.separated(
scrollDirection:  Axis.horizontal,
padding:          const EdgeInsets.symmetric(horizontal: 16),
itemCount:        6,
separatorBuilder: (_, __) => const SizedBox(width: 8),
itemBuilder: (_, i) => _bone(
width:  [72, 60, 90, 55, 52, 65][i % 6].toDouble(),
height: 36,
radius: 20,
isDark: isDark,
),
),
);
}

// ── Promo carousel ────────────────────────────────────────────────────────────
class _PromoCarouselShimmer extends StatelessWidget {
final bool isDark;
const _PromoCarouselShimmer({required this.isDark});
@override
Widget build(BuildContext context) => Column(children: [
const SizedBox(height: 12),
Padding(
padding: const EdgeInsets.symmetric(horizontal: 16),
child: _bone(
width: double.infinity, height: 160, radius: 18, isDark: isDark),
),
const SizedBox(height: 10),
// Dot indicators
Row(mainAxisAlignment: MainAxisAlignment.center, children: [
_bone(width: 20, height: 6, radius: 3, isDark: isDark),
const SizedBox(width: 4),
_bone(width: 6,  height: 6, radius: 3, isDark: isDark),
const SizedBox(width: 4),
_bone(width: 6,  height: 6, radius: 3, isDark: isDark),
]),
]);
}

// ── Section header ─────────────────────────────────────────────────────────────
class _SectionHeaderShimmer extends StatelessWidget {
final bool isDark;
const _SectionHeaderShimmer({required this.isDark});
@override
Widget build(BuildContext context) => Padding(
padding: const EdgeInsets.fromLTRB(16, 22, 16, 10),
child: Row(children: [
_bone(width: 140, height: 18, isDark: isDark),
const Spacer(),
_bone(width: 50,  height: 14, isDark: isDark),
]),
);
}

// ── Generic horizontal card list (Featured, Sweet Treats, Pick Up Free) ────────
class _HorizontalCardListShimmer extends StatelessWidget {
final bool isDark;
final double cardWidth, cardHeight;
const _HorizontalCardListShimmer({
required this.isDark,
required this.cardWidth,
required this.cardHeight,
});
@override
Widget build(BuildContext context) => SizedBox(
height: cardHeight,
child: ListView.separated(
scrollDirection:  Axis.horizontal,
padding:          const EdgeInsets.symmetric(horizontal: 16),
itemCount:        4,
separatorBuilder: (_, __) => const SizedBox(width: 12),
itemBuilder: (_, __) => SizedBox(
width: cardWidth,
child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
// Image
_bone(width: cardWidth, height: 140, radius: 14, isDark: isDark),
const SizedBox(height: 8),
// Title
_bone(width: cardWidth * 0.7, height: 13, isDark: isDark),
const SizedBox(height: 6),
// Meta row
Row(children: [
_bone(width: 80, height: 11, isDark: isDark),
const SizedBox(width: 8),
_bone(width: 60, height: 11, isDark: isDark),
]),
const SizedBox(height: 4),
_bone(width: cardWidth * 0.5, height: 11, isDark: isDark),
]),
),
),
);
}

// ── Popular near you ───────────────────────────────────────────────────────────
class _PopularListShimmer extends StatelessWidget {
final bool isDark;
const _PopularListShimmer({required this.isDark});
@override
Widget build(BuildContext context) {
final screenW = MediaQuery.of(context).size.width;
final cardW   = screenW * 0.78;
return SizedBox(
height: 210,
child: ListView.separated(
scrollDirection:  Axis.horizontal,
padding:          const EdgeInsets.symmetric(horizontal: 16),
itemCount:        3,
separatorBuilder: (_, __) => const SizedBox(width: 12),
itemBuilder: (_, __) => SizedBox(
width: cardW,
child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
_bone(width: cardW, height: 150, radius: 16, isDark: isDark),
const SizedBox(height: 8),
Row(children: [
_bone(width: cardW * 0.6, height: 15, isDark: isDark),
const Spacer(),
_bone(width: 36, height: 14, isDark: isDark),
]),
const SizedBox(height: 6),
_bone(width: cardW * 0.75, height: 12, isDark: isDark),
]),
),
),
);
}
}

// ── Today's offers ─────────────────────────────────────────────────────────────
class _OffersStripShimmer extends StatelessWidget {
final bool isDark;
const _OffersStripShimmer({required this.isDark});
@override
Widget build(BuildContext context) => SizedBox(
height: 180,
child: ListView.separated(
scrollDirection:  Axis.horizontal,
padding:          const EdgeInsets.symmetric(horizontal: 16),
itemCount:        4,
separatorBuilder: (_, __) => const SizedBox(width: 10),
itemBuilder: (_, __) => SizedBox(
width: 140,
child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
_bone(width: 140, height: 110, radius: 14, isDark: isDark),
const SizedBox(height: 6),
_bone(width: 100, height: 13, isDark: isDark),
const SizedBox(height: 4),
_bone(width: 70,  height: 11, isDark: isDark),
]),
),
),
);
}

// ── Quick eats ─────────────────────────────────────────────────────────────────
class _QuickEatsShimmer extends StatelessWidget {
final bool isDark;
const _QuickEatsShimmer({required this.isDark});
@override
Widget build(BuildContext context) => SizedBox(
height: 100,
child: ListView.separated(
scrollDirection:  Axis.horizontal,
padding:          const EdgeInsets.symmetric(horizontal: 16),
itemCount:        4,
separatorBuilder: (_, __) => const SizedBox(width: 10),
itemBuilder: (_, __) => Container(
width: 200,
padding: const EdgeInsets.all(10),
decoration: BoxDecoration(
color:  isDark ? const Color(0xFF1C1C1C) : const Color(0xFFF0F0F0),
borderRadius: BorderRadius.circular(14),
),
child: Row(children: [
_bone(width: 60, height: 60, radius: 10, isDark: isDark),
const SizedBox(width: 10),
Expanded(child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
mainAxisAlignment: MainAxisAlignment.center,
children: [
_bone(width: 110, height: 12, isDark: isDark),
const SizedBox(height: 6),
_bone(width: 80,  height: 10, isDark: isDark),
const SizedBox(height: 6),
_bone(width: 60,  height: 10, isDark: isDark),
],
)),
]),
),
),
);
}

// ── Rewards ────────────────────────────────────────────────────────────────────
class _RewardsShimmer extends StatelessWidget {
final bool isDark;
const _RewardsShimmer({required this.isDark});
@override
Widget build(BuildContext context) => Container(
margin:  const EdgeInsets.fromLTRB(16, 20, 16, 0),
padding: const EdgeInsets.all(16),
decoration: BoxDecoration(
color:        isDark ? const Color(0xFF1C2E1C) : const Color(0xFFE8F5E9),
borderRadius: BorderRadius.circular(18),
),
child: Row(children: [
Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
children: [
_bone(width: 60,  height: 20, radius: 6, isDark: isDark),
const SizedBox(height: 10),
_bone(width: 150, height: 20, isDark: isDark),
const SizedBox(height: 8),
_bone(width: double.infinity, height: 11, isDark: isDark),
const SizedBox(height: 4),
_bone(width: 200, height: 11, isDark: isDark),
const SizedBox(height: 14),
_bone(width: 110, height: 32, radius: 20, isDark: isDark),
])),
const SizedBox(width: 16),
_bone(width: 56, height: 56, radius: 28, isDark: isDark),
]),
);
}

// ── Fresh groceries ────────────────────────────────────────────────────────────
class _GroceriesShimmer extends StatelessWidget {
final bool isDark;
const _GroceriesShimmer({required this.isDark});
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

// ── Latest stories ─────────────────────────────────────────────────────────────
class _StoriesShimmer extends StatelessWidget {
final bool isDark;
const _StoriesShimmer({required this.isDark});
@override
Widget build(BuildContext context) => SizedBox(
height: 175,
child: ListView.separated(
scrollDirection:  Axis.horizontal,
padding:          const EdgeInsets.symmetric(horizontal: 16),
itemCount:        3,
separatorBuilder: (_, __) => const SizedBox(width: 12),
itemBuilder: (_, __) => SizedBox(
width: 200,
child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
_bone(width: 200, height: 115, radius: 14, isDark: isDark),
const SizedBox(height: 6),
_bone(width: 60,  height: 10,  isDark: isDark),
const SizedBox(height: 5),
_bone(width: 180, height: 13,  isDark: isDark),
const SizedBox(height: 4),
_bone(width: 130, height: 13,  isDark: isDark),
]),
),
),
);
}

// ── Bottom banner ──────────────────────────────────────────────────────────────
class _BottomBannerShimmer extends StatelessWidget {
final bool isDark;
const _BottomBannerShimmer({required this.isDark});
@override
Widget build(BuildContext context) => Container(
margin:  const EdgeInsets.fromLTRB(16, 24, 16, 0),
height:  100,
decoration: BoxDecoration(
color:        isDark ? const Color(0xFF1C1C1C) : const Color(0xFFE0E0E0),
borderRadius: BorderRadius.circular(18),
),
padding: const EdgeInsets.symmetric(horizontal: 18),
child: Column(mainAxisAlignment: MainAxisAlignment.center,
crossAxisAlignment: CrossAxisAlignment.start, children: [
_bone(width: 220, height: 16, isDark: isDark),
const SizedBox(height: 10),
_bone(width: 90,  height: 28, radius: 20, isDark: isDark),
]),
);
}

// ══════════════════════════════════════════════════════════════════════════════
// PICKUP TAB SHIMMER
// Drop this in place of PickupTabContent while data loads
// ══════════════════════════════════════════════════════════════════════════════
class PickupTabShimmer extends StatelessWidget {
final bool isDark;
const PickupTabShimmer({super.key, required this.isDark});

@override
Widget build(BuildContext context) {
return _Shimmer(
isDark: isDark,
child: CustomScrollView(
physics: const NeverScrollableScrollPhysics(),
slivers: [
// ── Map section placeholder ───────────────────────────────────────
SliverToBoxAdapter(child: _MapSectionShimmer(isDark: isDark)),

          // ── Category chips ────────────────────────────────────────────────
          SliverToBoxAdapter(child: _PickupCategoryShimmer(isDark: isDark)),

          // ── Restaurant cards (full bleed) ─────────────────────────────────
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (_, __) => _PickupRestaurantCardShimmer(isDark: isDark),
              childCount: 3,
            ),
          ),
          const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
        ],
      ),
    );
}
}

// ── Map section skeleton (matches the 310px SizedBox + overlaid search bar) ───
class _MapSectionShimmer extends StatelessWidget {
final bool isDark;
const _MapSectionShimmer({required this.isDark});

@override
Widget build(BuildContext context) {
return SizedBox(
height: 310,
child: Stack(children: [
// Map tile placeholder — full bleed rect
Container(
color: isDark ? const Color(0xFF1E2A1E) : const Color(0xFFD8E8D8),
),

        // Fake map grid lines (gives map feel without tiles)
        CustomPaint(
          size: Size(MediaQuery.of(context).size.width, 310),
          painter: _FakeMapGridPainter(isDark: isDark),
        ),

        // Pulsing location dot in centre
        const Positioned.fill(
          child: Center(
            child: _PulsingDot(),
          ),
        ),

        // Fake restaurant pin dots scattered around
        ..._fakePinOffsets.map((offset) => Positioned(
          left:  MediaQuery.of(context).size.width / 2 + offset.dx,
          top:   155 + offset.dy,
          child: Container(
            width: 26, height: 26,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF2E2E2E) : const Color(0xFFCCCCCC),
              shape: BoxShape.circle,
            ),
          ),
        )),

        // Search bar skeleton overlaid at top
        Positioned(
          top: 14, left: 16, right: 16,
          child: Container(
            height: 46,
            decoration: BoxDecoration(
              color:        isDark ? const Color(0xFF2A2A2A) : const Color(0xFFDDDDDD),
              borderRadius: BorderRadius.circular(14),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(children: [
              Container(
                width: 18, height: 18,
                decoration: BoxDecoration(
                  color:  isDark ? const Color(0xFF3A3A3A) : const Color(0xFFCCCCCC),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  height: 12,
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF3A3A3A) : const Color(0xFFCCCCCC),
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                width: 30, height: 30,
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF3A3A3A) : const Color(0xFFCCCCCC),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ]),
          ),
        ),
      ]),
    );
}

static const _fakePinOffsets = [
Offset(-80, -60), Offset(60, -80),  Offset(-120, 10),
Offset(100, 20),  Offset(-40, 70),  Offset(130, -30),
Offset(20, -110), Offset(-160, -20),Offset(80, 90),
Offset(-60, -130),Offset(150, 70),  Offset(-100, 80),
];
}

// Animated pulsing dot for the user location
class _PulsingDot extends StatefulWidget {
const _PulsingDot();
@override State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
with SingleTickerProviderStateMixin {
late AnimationController _ctrl;
late Animation<double>   _anim;

@override
void initState() {
super.initState();
_ctrl = AnimationController(vsync: this,
duration: const Duration(milliseconds: 1200))..repeat(reverse: true);
_anim = Tween<double>(begin: 16, end: 36)
.animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
}

@override
void dispose() { _ctrl.dispose(); super.dispose(); }

@override
Widget build(BuildContext context) => AnimatedBuilder(
animation: _anim,
builder: (_, __) => Stack(alignment: Alignment.center, children: [
Container(
width: _anim.value, height: _anim.value,
decoration: BoxDecoration(
color:  Colors.black.withOpacity(0.06),
shape: BoxShape.circle,
border: Border.all(
color: Colors.black.withOpacity(0.15), width: 1.5),
),
),
Container(
width: 16, height: 16,
decoration: const BoxDecoration(
color: Color(0xFF555555), shape: BoxShape.circle),
),
]),
);
}

// Custom painter for the subtle grid lines on the map skeleton
class _FakeMapGridPainter extends CustomPainter {
final bool isDark;
const _FakeMapGridPainter({required this.isDark});

@override
void paint(Canvas canvas, Size size) {
final paint = Paint()
..color = isDark
? Colors.white.withOpacity(0.04)
: Colors.black.withOpacity(0.06)
..strokeWidth = 1;

    // Horizontal lines
    for (double y = 0; y < size.height; y += 40) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
    // Vertical lines
    for (double x = 0; x < size.width; x += 60) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
}

@override
bool shouldRepaint(covariant CustomPainter old) => false;
}

// ── Pickup category chips ─────────────────────────────────────────────────────
class _PickupCategoryShimmer extends StatelessWidget {
final bool isDark;
const _PickupCategoryShimmer({required this.isDark});
@override
Widget build(BuildContext context) => SizedBox(
height: 52,
child: ListView.separated(
scrollDirection:  Axis.horizontal,
padding:          const EdgeInsets.fromLTRB(16, 8, 16, 8),
itemCount:        6,
separatorBuilder: (_, __) => const SizedBox(width: 8),
itemBuilder: (_, i) => _bone(
width:  [90, 100, 80, 72, 80, 68][i].toDouble(),
height: 36,
radius: 20,
isDark: isDark,
),
),
);
}

// ── Pickup restaurant card (full bleed) ───────────────────────────────────────
class _PickupRestaurantCardShimmer extends StatelessWidget {
final bool isDark;
const _PickupRestaurantCardShimmer({required this.isDark});
@override
Widget build(BuildContext context) => Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
// Full bleed image
_bone(
width:  double.infinity,
height: 200,
radius: 0,
isDark: isDark,
),
// Name + rating row
Padding(
padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
child: Row(children: [
Expanded(child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
_bone(width: 160, height: 15, isDark: isDark),
const SizedBox(height: 5),
_bone(width: 220, height: 12, isDark: isDark),
],
)),
_bone(width: 36, height: 14, isDark: isDark),
]),
),
Container(height: 1,
color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFEEEEEE)),
],
);
}
DART
echo "shimmer done — $(wc -l < /home/claude/shimmer_loading.dart) lines"
cp /home/claude/shimmer_loading.dart /mnt/user-data/outputs/shimmer_loading.dart