import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shimmer/shimmer.dart';
import 'package:uber_eats/core/theme/app_theme.dart';
import 'package:uber_eats/features/user/search/domain/entities/search_entities.dart';
import 'package:uber_eats/features/user/search/presentation/bloc/search_bloc.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage>
    with SingleTickerProviderStateMixin {
  final _searchCtrl = TextEditingController();
  final _focusNode = FocusNode();
  late TabController _tabCtrl;
  Timer? _debounce;
  bool _focused = false;

  static const _tabs = [
    _TabItem(icon: Icons.search, label: 'Search'),
    _TabItem(icon: Icons.local_offer_outlined, label: 'Deals'),
    _TabItem(icon: Icons.card_giftcard_outlined, label: 'Rewards'),
    _TabItem(icon: Icons.percent_rounded, label: 'Offers'),
  ];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: _tabs.length, vsync: this);
    _focusNode.addListener(
      () => setState(() => _focused = _focusNode.hasFocus),
    );
    _tabCtrl.addListener(() {
      if (!_tabCtrl.indexIsChanging) return;
      context.read<SearchBloc>().add(
        SearchTabChanged(SearchTab.values[_tabCtrl.index]),
      );
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _focusNode.dispose();
    _tabCtrl.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    context.read<SearchBloc>().add(SearchQueryChanged(value));
    if (value.isEmpty) return;
    _debounce = Timer(const Duration(milliseconds: 400), () {
      context.read<SearchBloc>().add(SearchSubmitted(value));
    });
  }

  void _clearSearch() {
    _searchCtrl.clear();
    _focusNode.unfocus();
    context.read<SearchBloc>().add(SearchCleared());
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocProvider(
      create: (_) => SearchBloc(),
      child: Builder(
        builder: (context) {
          return Scaffold(
            backgroundColor: isDark
                ? AppColors.darkBg
                : const Color(0xFFF8F8F8),
            body: SafeArea(
              child: Column(
                children: [
                  // ── Search bar ─────────────────────────────────────────────────
                  _SearchBar(
                    ctrl: _searchCtrl,
                    focusNode: _focusNode,
                    focused: _focused,
                    isDark: isDark,
                    onChanged: _onSearchChanged,
                    onClear: _clearSearch,
                  ),

                  // ── Tab bar (only visible when not actively typing) ────────────
                  AnimatedSize(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOut,
                    child: _focused && _searchCtrl.text.isNotEmpty
                        ? const SizedBox.shrink()
                        : _TabBar(
                            tabCtrl: _tabCtrl,
                            tabs: _tabs,
                            isDark: isDark,
                          ),
                  ),

                  // ── Body ───────────────────────────────────────────────────────
                  Expanded(
                    child: BlocBuilder<SearchBloc, SearchState>(
                      builder: (context, state) {
                        // Loading shimmer
                        if (state.status == SearchStatus.loading) {
                          return _ResultsShimmer(isDark: isDark);
                        }

                        // Idle: show category browse
                        if (state.isIdle) {
                          return _BrowseView(
                            topCategories: state.topCategories,
                            allCategories: state.allCategories,
                            isDark: isDark,
                            onCategoryTap: (cat) {
                              _searchCtrl.text = cat.name;
                              context.read<SearchBloc>().add(
                                SearchSubmitted(cat.name),
                              );
                            },
                          );
                        }

                        // Results
                        return _ResultsView(
                          state: state,
                          isDark: isDark,
                          onFilterTap: (id) => context.read<SearchBloc>().add(
                            SearchFilterToggled(id),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// Search bar
// ══════════════════════════════════════════════════════════════════════════════
class _SearchBar extends StatelessWidget {
  final TextEditingController ctrl;
  final FocusNode focusNode;
  final bool focused, isDark;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const _SearchBar({
    required this.ctrl,
    required this.focusNode,
    required this.focused,
    required this.isDark,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkCard : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: focused
                      ? AppColors.primary
                      : (isDark
                            ? AppColors.darkBorder
                            : const Color(0xFFE5E5E5)),
                  width: focused ? 1.5 : 1,
                ),
                boxShadow: focused
                    ? [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.15),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : [],
              ),
              child: Row(
                children: [
                  const SizedBox(width: 14),
                  Icon(
                    Icons.search_rounded,
                    color: focused ? AppColors.primary : AppColors.textGrey,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: ctrl,
                      focusNode: focusNode,
                      onChanged: onChanged,
                      style: TextStyle(
                        color: isDark ? Colors.white : Colors.black87,
                        fontSize: 14,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Search restaurants and dishes',
                        hintStyle: TextStyle(
                          color: AppColors.textGrey,
                          fontSize: 14,
                        ),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                  if (ctrl.text.isNotEmpty) ...[
                    GestureDetector(
                      onTap: onClear,
                      child: Container(
                        width: 22,
                        height: 22,
                        margin: const EdgeInsets.only(right: 10),
                        decoration: BoxDecoration(
                          color: AppColors.textGrey.withOpacity(0.3),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close,
                          size: 13,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ] else
                    const SizedBox(width: 14),
                ],
              ),
            ),
          ),
          // Cancel button fades in when focused
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            child: focused
                ? GestureDetector(
                    onTap: onClear,
                    child: const Padding(
                      padding: EdgeInsets.only(left: 12),
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// Tab bar
// ══════════════════════════════════════════════════════════════════════════════
class _TabItem {
  final IconData icon;
  final String label;

  const _TabItem({required this.icon, required this.label});
}

class _TabBar extends StatelessWidget {
  final TabController tabCtrl;
  final List<_TabItem> tabs;
  final bool isDark;

  const _TabBar({
    required this.tabCtrl,
    required this.tabs,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: isDark ? AppColors.darkSurface : Colors.white,
      child: TabBar(
        controller: tabCtrl,
        indicatorColor: AppColors.primary,
        indicatorWeight: 2.5,
        indicatorSize: TabBarIndicatorSize.tab,
        labelColor: AppColors.primary,
        unselectedLabelColor: AppColors.textGrey,
        labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
        unselectedLabelStyle: const TextStyle(fontSize: 12),
        tabs: tabs
            .map(
              (t) => Tab(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(t.icon, size: 16),
                    const SizedBox(width: 5),
                    Text(t.label),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// Browse view (idle state) — top categories + all categories grid
// ══════════════════════════════════════════════════════════════════════════════
class _BrowseView extends StatelessWidget {
  final List<SearchCategory> topCategories;
  final List<SearchCategory> allCategories;
  final bool isDark;
  final ValueChanged<SearchCategory> onCategoryTap;

  const _BrowseView({
    required this.topCategories,
    required this.allCategories,
    required this.isDark,
    required this.onCategoryTap,
  });

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        // ── Top categories horizontal strip ───────────────────────────────
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                child: Text(
                  'Top categories',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
              ),
              SizedBox(
                height: 90,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: topCategories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (_, i) => _TopCategoryChip(
                    category: topCategories[i],
                    isDark: isDark,
                    onTap: () => onCategoryTap(topCategories[i]),
                  ),
                ),
              ),
            ],
          ),
        ),

        // ── All categories header ─────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
            child: Text(
              'All categories',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
          ),
        ),

        // ── 3-column category grid ────────────────────────────────────────
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverGrid(
            delegate: SliverChildBuilderDelegate(
              (_, i) => _CategoryGridTile(
                category: allCategories[i],
                isDark: isDark,
                onTap: () => onCategoryTap(allCategories[i]),
              ),
              childCount: allCategories.length,
            ),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 1.1,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
          ),
        ),
        const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
      ],
    );
  }
}

class _TopCategoryChip extends StatelessWidget {
  final SearchCategory category;
  final bool isDark;
  final VoidCallback onTap;

  const _TopCategoryChip({
    required this.category,
    required this.isDark,
    required this.onTap,
  });

  // Pastel background per category
  static const _colors = [
    Color(0xFFFFE0B2),
    Color(0xFFC8E6C9),
    Color(0xFFBBDEFB),
    Color(0xFFF8BBD9),
    Color(0xFFE1BEE7),
    Color(0xFFFFF9C4),
  ];

  static const _ids = [
    'food',
    'grocery',
    'alcohol',
    'retail',
    'beauty',
    'flowers',
  ];

  @override
  Widget build(BuildContext context) {
    final idx = _ids.indexOf(category.id);
    final bg = idx >= 0 ? _colors[idx] : const Color(0xFFEEEEEE);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 80,
        decoration: BoxDecoration(
          color: bg.withOpacity(isDark ? 0.25 : 1.0),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: bg.withOpacity(isDark ? 0.4 : 0.6)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(category.emoji, style: const TextStyle(fontSize: 28)),
            const SizedBox(height: 4),
            Text(
              category.name,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white70 : Colors.black87,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryGridTile extends StatelessWidget {
  final SearchCategory category;
  final bool isDark;
  final VoidCallback onTap;

  const _CategoryGridTile({
    required this.category,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark ? AppColors.darkBorder : const Color(0xFFEEEEEE),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(category.emoji, style: const TextStyle(fontSize: 32)),
            const SizedBox(height: 4),
            Text(
              category.name,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white70 : Colors.black87,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// Results view — filter chips + result list
// ══════════════════════════════════════════════════════════════════════════════
class _ResultsView extends StatelessWidget {
  final SearchState state;
  final bool isDark;
  final ValueChanged<String> onFilterTap;

  const _ResultsView({
    required this.state,
    required this.isDark,
    required this.onFilterTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // ── Filter chips row ──────────────────────────────────────────────────
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: state.filters.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final f = state.filters[i];
              return _FilterChip(
                filter: f,
                isDark: isDark,
                onTap: () => onFilterTap(f.id),
              );
            },
          ),
        ),
        const SizedBox(height: 4),

        // ── Result count ──────────────────────────────────────────────────────
        if (state.query.isNotEmpty && state.hasResults)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: Row(
              children: [
                Text(
                  '"${state.query}" — ${state.results.length} results',
                  style: const TextStyle(
                    color: AppColors.textGrey,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

        // ── Restaurant result list ─────────────────────────────────────────
        Expanded(
          child: state.hasResults
              ? ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: state.results.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, i) =>
                      _ResultCard(result: state.results[i], isDark: isDark),
                )
              : _EmptyResults(isDark: isDark),
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  final SearchFilter filter;
  final bool isDark;
  final VoidCallback onTap;

  const _FilterChip({
    required this.filter,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final active = filter.isSelected;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: active
              ? AppColors.primary
              : (isDark ? AppColors.darkCard : Colors.white),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: active
                ? AppColors.primary
                : (isDark ? AppColors.darkBorder : const Color(0xFFDDDDDD)),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              filter.label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                color: active
                    ? Colors.black
                    : (isDark ? Colors.white70 : Colors.black87),
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 16,
              color: active ? Colors.black : AppColors.textGrey,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Result card matching the Figma list layout ─────────────────────────────────
class _ResultCard extends StatelessWidget {
  final SearchResult result;
  final bool isDark;

  const _ResultCard({required this.result, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {},
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Thumbnail
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: result.imageUrl != null
                    ? CachedNetworkImage(
                        imageUrl: result.imageUrl!,
                        width: 90,
                        height: 90,
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) =>
                            _PlaceholderThumb(isDark: isDark),
                      )
                    : _PlaceholderThumb(isDark: isDark),
              ),
              // Badge
              if (result.badgeLabel != null)
                Positioned(
                  top: 6,
                  left: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color:
                          result.badgeColor ??
                          AppColors.darkSurface.withOpacity(0.85),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      result.badgeLabel!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              // Heart
              Positioned(
                bottom: 6,
                right: 6,
                child: Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.45),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.favorite_border,
                    color: Colors.white,
                    size: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (result.isSponsored)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: Text(
                      'Sponsored',
                      style: TextStyle(
                        fontSize: 10,
                        color: AppColors.textGrey,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                Text(
                  result.name,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  result.subtitle,
                  style: const TextStyle(
                    color: AppColors.textGrey,
                    fontSize: 12,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                // Meta row
                Row(
                  children: [
                    if (result.rating != null) ...[
                      const Icon(
                        Icons.star_rounded,
                        color: Colors.amber,
                        size: 13,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        '${result.rating}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.amber,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '(${result.reviewCount})',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textGrey,
                        ),
                      ),
                      _Dot(),
                    ],
                    if (result.deliveryTime != null) ...[
                      const Icon(
                        Icons.access_time_rounded,
                        size: 12,
                        color: AppColors.textGrey,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        result.deliveryTime!,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textGrey,
                        ),
                      ),
                      _Dot(),
                    ],
                    if (result.deliveryFee != null)
                      Text(
                        result.deliveryFee!,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: result.deliveryFee == 'Free'
                              ? AppColors.primary
                              : AppColors.textGrey,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(horizontal: 4),
    child: Text('·', style: TextStyle(color: AppColors.textGrey)),
  );
}

class _PlaceholderThumb extends StatelessWidget {
  final bool isDark;

  const _PlaceholderThumb({required this.isDark});

  @override
  Widget build(BuildContext context) => Container(
    width: 90,
    height: 90,
    decoration: BoxDecoration(
      color: isDark ? AppColors.darkCard : const Color(0xFFEEEEEE),
      borderRadius: BorderRadius.circular(12),
    ),
    child: const Icon(Icons.restaurant, color: AppColors.textGrey, size: 32),
  );
}

class _EmptyResults extends StatelessWidget {
  final bool isDark;

  const _EmptyResults({required this.isDark});

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text('🔍', style: TextStyle(fontSize: 48)),
        const SizedBox(height: 12),
        Text(
          'No results found',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Try a different search term',
          style: TextStyle(color: AppColors.textGrey, fontSize: 13),
        ),
      ],
    ),
  );
}

// ══════════════════════════════════════════════════════════════════════════════
// Shimmer skeleton while loading
// ══════════════════════════════════════════════════════════════════════════════
class _ResultsShimmer extends StatelessWidget {
  final bool isDark;

  const _ResultsShimmer({required this.isDark});

  @override
  Widget build(BuildContext context) {
    final base = isDark ? const Color(0xFF252525) : const Color(0xFFEEEEEE);
    final highlight = isDark
        ? const Color(0xFF353535)
        : const Color(0xFFF8F8F8);

    return Shimmer.fromColors(
      baseColor: base,
      highlightColor: highlight,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: 5,
        separatorBuilder: (_, __) => const SizedBox(height: 14),
        itemBuilder: (_, __) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                color: base,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 14,
                    width: 180,
                    color: base,
                    margin: const EdgeInsets.only(bottom: 8),
                  ),
                  Container(
                    height: 11,
                    width: 130,
                    color: base,
                    margin: const EdgeInsets.only(bottom: 10),
                  ),
                  Container(height: 11, width: 160, color: base),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
