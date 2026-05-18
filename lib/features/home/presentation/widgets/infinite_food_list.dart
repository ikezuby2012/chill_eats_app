import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../domain/entities/food_entity.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';


class InfiniteFoodList extends StatefulWidget {
  final List<FoodItem> seedItems;
  final ValueChanged<FoodItem>? onItemTap;

  const InfiniteFoodList({
    super.key,
    required this.seedItems,
    this.onItemTap,
  });

  @override
  State<InfiniteFoodList> createState() => _InfiniteFoodListState();
}

class _InfiniteFoodListState extends State<InfiniteFoodList> {
  static const int _pageSize = 4;
  static const double _triggerOffset = 240;

  final ScrollController _scroll = ScrollController();
  final List<FoodItem> _items = [];
  bool _loading = false;
  int _page = 0;

  // Image pool for variety on generated pages
  static const _imagePool = [
    AppConstants.burgerUrl,
    AppConstants.pizzaUrl,
    AppConstants.saladUrl,
    AppConstants.sushiUrl,
    AppConstants.braurstUrl,
    AppConstants.pestoUrl,
    AppConstants.caesarUrl,
  ];

  @override
  void initState() {
    super.initState();
    _items.addAll(widget.seedItems);
    _page = 1;
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_loading) return;
    final max = _scroll.position.maxScrollExtent;
    final cur = _scroll.position.pixels;
    if (cur >= max - _triggerOffset) {
      _loadMore();
    }
  }

  Future<void> _loadMore() async {
    if (_loading) return;
    setState(() => _loading = true);

    // Simulate network latency
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;

    final seed = widget.seedItems;
    final newItems = List.generate(_pageSize, (i) {
      final base = seed[(_page * _pageSize + i) % seed.length];
      final imgIdx = (_page * _pageSize + i) % _imagePool.length;
      return FoodItem(
        id: 'inf_${_page}_$i',
        name: base.name,
        description: base.description,
        price: base.price + (_page * 0.5),
        imageUrl: _imagePool[imgIdx],
        rating: 4.0 + ((_page + i) % 10) * 0.1,
        calories: base.calories,
        prepTimeMin: base.prepTimeMin,
        category: base.category,
      );
    });

    setState(() {
      _items.addAll(newItems);
      _loading = false;
      _page++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 210,
      child: ListView.separated(
        controller: _scroll,
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _items.length + (_loading ? _pageSize : 0),
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          if (i >= _items.length) return const _ShimmerCard();
          return _FoodCard(
            item: _items[i],
            onTap: () => widget.onItemTap?.call(_items[i]),
          );
        },
      ),
    );
  }
}

// ── Single animated food card ──────────────────────────────────────────────────
class _FoodCard extends StatefulWidget {
  final FoodItem item;
  final VoidCallback onTap;
  const _FoodCard({required this.item, required this.onTap});

  @override
  State<_FoodCard> createState() => _FoodCardState();
}

class _FoodCardState extends State<_FoodCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      reverseDuration: const Duration(milliseconds: 180),
    );
    _scale = Tween<double>(begin: 1.0, end: 0.94).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _ctrl.forward(),
      onTapUp: (_) { _ctrl.reverse(); widget.onTap(); },
      onTapCancel: () => _ctrl.reverse(),
      child: ScaleTransition(
        scale: _scale,
        child: Container(
          width: 155,
          decoration: BoxDecoration(
            color: const Color(0xFF1C1C1C),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Stack(children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              // Food image
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                child: CachedNetworkImage(
                  imageUrl: widget.item.imageUrl,
                  width: 155, height: 115,
                  fit: BoxFit.cover,
                ),
              ),
              // Details
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(widget.item.name,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12),
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Row(children: [
                    const Icon(Icons.star_rounded, color: AppColors.primary, size: 13),
                    const SizedBox(width: 2),
                    Text(widget.item.rating.toStringAsFixed(1),
                        style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 11)),
                    const Spacer(),
                    Text('\$${widget.item.price.toStringAsFixed(2)}',
                        style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800, fontSize: 13)),
                  ]),
                  const SizedBox(height: 3),
                  Row(children: [
                    const Icon(Icons.access_time, size: 11, color: Colors.white38),
                    const SizedBox(width: 3),
                    Text('${widget.item.prepTimeMin} min',
                        style: const TextStyle(color: Colors.white38, fontSize: 10)),
                  ]),
                ]),
              ),
            ]),
            // Heart overlay
            Positioned(
              top: 8, right: 8,
              child: Container(
                width: 28, height: 28,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.52),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.favorite_border, color: Colors.white, size: 13),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

// ── Shimmer placeholder ─────────────────────────────────────────────────────────
class _ShimmerCard extends StatelessWidget {
  const _ShimmerCard();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: const Color(0xFF252525),
      highlightColor: const Color(0xFF383838),
      period: const Duration(milliseconds: 1100),
      child: Container(
        width: 155,
        decoration: BoxDecoration(
          color: const Color(0xFF252525),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 155, height: 115,
            decoration: const BoxDecoration(
              color: Color(0xFF252525),
              borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(height: 11, width: 100, decoration: BoxDecoration(color: const Color(0xFF303030), borderRadius: BorderRadius.circular(6))),
              const SizedBox(height: 8),
              Container(height: 10, width: 72, decoration: BoxDecoration(color: const Color(0xFF303030), borderRadius: BorderRadius.circular(6))),
              const SizedBox(height: 6),
              Container(height: 9, width: 50, decoration: BoxDecoration(color: const Color(0xFF303030), borderRadius: BorderRadius.circular(6))),
            ]),
          ),
        ]),
      ),
    );
  }
}
