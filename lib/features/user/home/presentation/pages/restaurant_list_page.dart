import "package:cached_network_image/cached_network_image.dart";
import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:go_router/go_router.dart";
import "package:shimmer/shimmer.dart";
import "package:uber_eats/features/user/home/data/domain/restaurant_model.dart";
import "package:uber_eats/features/user/home/data/domain/restaurant_query_params.dart";
import "package:uber_eats/features/user/home/presentation/bloc/restaurant_bloc.dart";
import "package:uber_eats/features/user/home/presentation/bloc/restaurant_state.dart";

class RestaurantListPage extends StatefulWidget {
  const RestaurantListPage({super.key});

  @override
  State<RestaurantListPage> createState() => _RestaurantListPageState();
}

class _RestaurantListPageState extends State<RestaurantListPage> {
  final _searchCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  String _sortBy = 'distance';
  bool? _isOpen;
  bool? _uberOne;
  String? _category;

  final _categories = [
    'All',
    'Pizza',
    'Sushi',
    'Burgers',
    'Salads',
    'Desserts',
    'Drinks',
  ];

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
    context.read<RestaurantBloc>().add(const LoadRestaurants());
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollCtrl.position.pixels >=
        _scrollCtrl.position.maxScrollExtent - 300) {
      context.read<RestaurantBloc>().add(LoadMoreRestaurants());
    }
  }

  void _applyFilters() {
    final params = RestaurantQueryParams(
      search: _searchCtrl.text.isEmpty ? null : _searchCtrl.text,
      sortBy: _sortBy,
      isOpen: _isOpen,
      uberOne: _uberOne,
      category: _category == 'All' ? null : _category,
    );
    context.read<RestaurantBloc>().add(FilterRestaurants(params));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF111111) : const Color(0xFFF8F8F8);

    return Scaffold(
      backgroundColor: bg,
      body: RefreshIndicator(
        color: Colors.blue,
        onRefresh: () async =>
            context.read<RestaurantBloc>().add(RefreshRestaurants()),
        child: CustomScrollView(
          controller: _scrollCtrl,
          slivers: [
            // ── App bar ──────────────────────────────────────────────────
            SliverAppBar(
              floating: true,
              snap: true,
              backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
              title: Row(
                children: [
                  const Icon(
                    Icons.location_on_rounded,
                    color: Colors.blue,
                    size: 18,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Naperville, IL',
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black87,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: Colors.blue,
                    size: 18,
                  ),
                ],
              ),
              actions: [
                IconButton(
                  icon: const Icon(
                    Icons.filter_list_rounded,
                    color: Colors.blue,
                  ),
                  onPressed: _showFilterSheet,
                ),
              ],
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(100),
                child: Column(
                  children: [
                    // Search bar
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                      child: TextField(
                        controller: _searchCtrl,
                        onSubmitted: (_) => _applyFilters(),
                        decoration: InputDecoration(
                          hintText: 'Search restaurants or dishes...',
                          prefixIcon: const Icon(
                            Icons.search,
                            color: Colors.grey,
                            size: 20,
                          ),
                          suffixIcon: _searchCtrl.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear, size: 18),
                                  onPressed: () {
                                    _searchCtrl.clear();
                                    _applyFilters();
                                  },
                                )
                              : null,
                          filled: true,
                          fillColor: isDark
                              ? const Color(0xFF2A2A2A)
                              : const Color(0xFFF0F0F0),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 10,
                          ),
                        ),
                      ),
                    ),
                    // Category chips
                    SizedBox(
                      height: 40,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        itemCount: _categories.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (_, i) {
                          final cat = _categories[i];
                          final active = (_category ?? 'All') == cat;
                          return GestureDetector(
                            onTap: () {
                              setState(() => _category = cat);
                              _applyFilters();
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: active
                                    ? Colors.blue
                                    : (isDark
                                          ? const Color(0xFF2A2A2A)
                                          : Colors.white),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: active
                                      ? Colors.blue
                                      : Colors.grey.withOpacity(0.3),
                                ),
                              ),
                              child: Text(
                                cat,
                                style: TextStyle(
                                  color: active
                                      ? Colors.white
                                      : (isDark
                                            ? Colors.white70
                                            : Colors.black87),
                                  fontSize: 12,
                                  fontWeight: active
                                      ? FontWeight.w700
                                      : FontWeight.normal,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),

            // ── Body ─────────────────────────────────────────────────────
            BlocBuilder<RestaurantBloc, RestaurantState>(
              builder: (context, state) {
                if (state.status == RestaurantStatus.initial ||
                    state.status == RestaurantStatus.loading) {
                  return _buildShimmerList();
                }
                if (state.status == RestaurantStatus.failure) {
                  return SliverFillRemaining(
                    child: _ErrorView(
                      message: state.error ?? 'Could not load restaurants',
                      onRetry: () => context.read<RestaurantBloc>().add(
                        RefreshRestaurants(),
                      ),
                    ),
                  );
                }
                if (state.restaurants.isEmpty) {
                  return const SliverFillRemaining(child: _EmptyView());
                }

                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, i) {
                      // Featured strip before the list
                      if (i == 0 && state.featured.isNotEmpty) {
                        return _FeaturedStrip(items: state.featured);
                      }
                      final listIdx = state.featured.isNotEmpty ? i - 1 : i;

                      // "Load more" shimmer at the end
                      if (listIdx >= state.restaurants.length) {
                        return state.hasMore
                            ? const _LoadMoreIndicator()
                            : const _EndOfListLabel();
                      }

                      return _RestaurantCard(
                        restaurant: state.restaurants[listIdx],
                        onTap: () => context.push(
                          '/restaurant/${state.restaurants[listIdx].id}',
                        ),
                      );
                    },
                    childCount:
                        state.restaurants.length +
                        (state.featured.isNotEmpty ? 1 : 0) +
                        1, // trailing
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => StatefulBuilder(builder: (ctx, setBS) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Filter & Sort', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),

            const Text('Sort by', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Wrap(spacing: 8, children: ['distance', 'rating', 'deliveryTime'].map((s) {
              final labels = {'distance': 'Nearest', 'rating': 'Top Rated', 'deliveryTime': 'Fastest'};
              final active = _sortBy == s;
              return FilterChip(
                label: Text(labels[s]!),
                selected: active,
                onSelected: (_) => setBS(() => _sortBy = s),
                selectedColor: Colors.blue.withOpacity(0.2),
                checkmarkColor: Colors.blue,
              );
            }).toList()),

            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: CheckboxListTile(
                title: const Text('Open now', style: TextStyle(fontSize: 14)),
                value: _isOpen == true,
                onChanged: (v) => setBS(() => _isOpen = v! ? true : null),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
              )),
              Expanded(child: CheckboxListTile(
                title: const Text('Uber One', style: TextStyle(fontSize: 14)),
                value: _uberOne == true,
                onChanged: (v) => setBS(() => _uberOne = v! ? true : null),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
              )),
            ]),

            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  _applyFilters();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text('Apply Filters', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ]),
        );
      }),
    );
  }

  Widget _buildShimmerList() => SliverList(
    delegate: SliverChildBuilderDelegate(
          (_, i) => Shimmer.fromColors(
        baseColor: const Color(0xFF2A2A2A),
        highlightColor: const Color(0xFF3A3A3A),
        child: Container(
          height: 220,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          decoration: BoxDecoration(
              color: const Color(0xFF2A2A2A),
              borderRadius: BorderRadius.circular(20)),
        ),
      ),
      childCount: 4,
    ),
  );
}

class _RestaurantCard extends StatelessWidget {
  final RestaurantDto restaurant;
  final VoidCallback onTap;
  const _RestaurantCard({required this.restaurant, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1C1C1C) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.3 : 0.07),
              blurRadius: 12, offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Banner image
          Stack(children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              child: CachedNetworkImage(
                imageUrl: restaurant.bannerUrl ?? restaurant.logoUrl ?? '',
                width: double.infinity, height: 150, fit: BoxFit.cover,
                errorWidget: (_, __, ___) => Container(
                    height: 150, color: const Color(0xFF2A2A2A),
                    child: const Icon(Icons.restaurant, color: Colors.white38, size: 48)),
              ),
            ),
            // Status badge
            Positioned(
              top: 10, right: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: restaurant.isOpen ? Colors.green : Colors.red.shade700,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  restaurant.isOpen ? 'Open' : 'Closed',
                  style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                ),
              ),
            ),
            // Uber One badge
            if (restaurant.isCompanyPartner)
              Positioned(
                top: 10, left: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF8DC63F), Color(0xFF5DA020)]),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text('Uber One',
                      style: TextStyle(color: Colors.black, fontSize: 10, fontWeight: FontWeight.w800)),
                ),
              ),
          ]),
          // Info
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(restaurant.name,
                  style: TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white : Colors.black87)),
              const SizedBox(height: 4),
              Row(children: [
                const Icon(Icons.star_rounded, color: Colors.amber, size: 14),
                Text(' ${restaurant.rating.toStringAsFixed(1)} (${restaurant.totalReviews}+)',
                    style: TextStyle(fontSize: 12, color: isDark ? Colors.white70 : Colors.black54,
                        fontWeight: FontWeight.w600)),
                const SizedBox(width: 8),
                Container(width: 4, height: 4, decoration: const BoxDecoration(
                    color: Colors.grey, shape: BoxShape.circle)),
                const SizedBox(width: 8),
                Text(restaurant.addresses?.first.city ?? "",
                    style: TextStyle(fontSize: 12,
                        color: isDark ? Colors.white54 : Colors.black45)),
              ]),
              const SizedBox(height: 8),
              Row(children: [
                _PillInfo(
                    icon: Icons.local_shipping_outlined,
                    label: restaurant.deliveryFeeLabel,
                    color: restaurant.deliveryFeeMin == 0 ? Colors.green : Colors.blue),
                const SizedBox(width: 8),
                _PillInfo(
                    icon: Icons.access_time_rounded,
                    label: restaurant.deliveryTimeLabel,
                    color: Colors.orange),
                if (restaurant.distanceLabel.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  _PillInfo(
                      icon: Icons.near_me_rounded,
                      label: restaurant.distanceLabel,
                      color: Colors.purple),
                ],
              ]),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _PillInfo extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _PillInfo({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 11, color: color),
        const SizedBox(width: 3),
        Text(label, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600)),
      ]),
    );
  }
}

class _LoadMoreIndicator extends StatelessWidget {
  const _LoadMoreIndicator();
  @override
  Widget build(BuildContext context) => Shimmer.fromColors(
    baseColor: const Color(0xFF2A2A2A),
    highlightColor: const Color(0xFF3A3A3A),
    child: Container(
      height: 220, margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      decoration: BoxDecoration(color: const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(20)),
    ),
  );
}

class _EndOfListLabel extends StatelessWidget {
  const _EndOfListLabel();
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 24),
    child: Center(child: Text("You've seen all restaurants nearby!",
        style: TextStyle(color: Colors.grey.shade500, fontSize: 13))),
  );
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.wifi_off_rounded, size: 56, color: Colors.grey),
        const SizedBox(height: 16),
        Text(message, textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: onRetry,
          style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
          child: const Text('Try Again', style: TextStyle(color: Colors.white)),
        ),
      ]),
    ),
  );
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();
  @override
  Widget build(BuildContext context) => const Center(
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(Icons.search_off_rounded, size: 56, color: Colors.grey),
      SizedBox(height: 12),
      Text('No restaurants found', style: TextStyle(color: Colors.grey, fontSize: 16)),
      SizedBox(height: 4),
      Text('Try adjusting your filters', style: TextStyle(color: Colors.grey, fontSize: 13)),
    ]),
  );
}

class _FeaturedStrip extends StatelessWidget {
  final List<RestaurantDto> items;
  const _FeaturedStrip({required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
        child: Row(children: [
          const Text('⭐ Featured', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const Spacer(),
          TextButton(onPressed: () {}, child: const Text('See all', style: TextStyle(color: Colors.blue))),
        ]),
      ),
      SizedBox(
        height: 180,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (_, i) => _FeaturedCard(
            restaurant: items[i],
            onTap: () => context.push('/restaurant/${items[i].id}'),
          ),
        ),
      ),
      const SizedBox(height: 8),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: Text('Restaurants near you',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800,
                color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black87)),
      ),
    ]);
  }
}


class _FeaturedCard extends StatelessWidget {
  final RestaurantDto restaurant;
  final VoidCallback onTap;
  const _FeaturedCard({required this.restaurant, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 160,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: CachedNetworkImage(
              imageUrl: restaurant.bannerUrl ?? restaurant.logoUrl ?? '',
              width: 160, height: 110, fit: BoxFit.cover,
              errorWidget: (_, __, ___) => Container(
                  color: Colors.grey.shade800,
                  child: const Icon(Icons.restaurant, color: Colors.white38)),
            ),
          ),
          const SizedBox(height: 6),
          Text(restaurant.name,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              maxLines: 1, overflow: TextOverflow.ellipsis),
          Row(children: [
            const Icon(Icons.star_rounded, color: Colors.amber, size: 13),
            Text(' ${restaurant.rating.toStringAsFixed(1)}',
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
            const Text(' · ', style: TextStyle(color: Colors.grey)),
            Text(restaurant.deliveryTimeLabel,
                style: const TextStyle(fontSize: 11, color: Colors.grey)),
          ]),
        ]),
      ),
    );
  }
}
