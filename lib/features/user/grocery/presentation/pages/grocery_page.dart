import "package:cached_network_image/cached_network_image.dart";
import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:uber_eats/core/theme/app_theme.dart";
import "package:uber_eats/features/user/grocery/domain/entities/grocery_entities.dart";
import "package:uber_eats/features/user/grocery/presentation/bloc/grocery_bloc.dart";
import "package:uber_eats/features/user/grocery/presentation/pages/grocery_item_detail_page.dart";
import "package:uber_eats/features/user/grocery/presentation/pages/grocery_order_detail_page.dart";

class GroceryPage extends StatelessWidget {
  const GroceryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => GroceryBloc(),
      child: const _GroceryBody(),
    );
  }
}

class _GroceryBody extends StatefulWidget {
  const _GroceryBody();
  @override State<_GroceryBody> createState() => _GroceryBodyState();
}

class _GroceryBodyState extends State<_GroceryBody> {
  // Map category id → ScrollController for the "See all" nav
  final _scrollCtrl = ScrollController();

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocBuilder<GroceryBloc, GroceryState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor:
          isDark ? AppColors.darkBg : const Color(0xFFF8F8F8),
          body: CustomScrollView(
            controller: _scrollCtrl,
            slivers: [
              // ── App bar ──────────────────────────────────────────────────
              SliverAppBar(
                pinned: true,
                backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
                title: _GroceryAppBar(state: state, isDark: isDark),
                titleSpacing: 0,
                toolbarHeight: 112,
              ),

              // ── Store picker grid ────────────────────────────────────────
              SliverToBoxAdapter(
                child: _StorePicker(stores: state.stores, selected: state.selectedStore, isDark: isDark),
              ),

              // ── Category sections ────────────────────────────────────────
              ...state.categories.map((cat) => _CategorySection(
                category: cat,
                isDark:   isDark,
              )),

              const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
            ],
          ),

          // ── Bottom cart bar ──────────────────────────────────────────────
          bottomNavigationBar: state.cartCount > 0
              ? _CartBar(state: state, isDark: isDark)
              : null,
        );
      },
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// App bar with search + tabs
// ══════════════════════════════════════════════════════════════════════════════
class _GroceryAppBar extends StatelessWidget {
  final GroceryState state;
  final bool isDark;
  const _GroceryAppBar({required this.state, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      // Location + cart
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: Row(children: [
          Icon(Icons.location_on_rounded,
              color: AppColors.primary, size: 16),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              state.selectedStore?.name ?? 'Grocery',
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : Colors.black87),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          // Cart icon with badge
          Stack(children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkCard : const Color(0xFFF0F0F0),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.shopping_cart_outlined,
                  color: isDark ? Colors.white : Colors.black87, size: 18),
            ),
            if (state.cartCount > 0)
              Positioned(
                right: 0, top: 0,
                child: Container(
                  width: 16, height: 16,
                  decoration: const BoxDecoration(
                      color: AppColors.primary, shape: BoxShape.circle),
                  child: Center(
                    child: Text('${state.cartCount}',
                        style: const TextStyle(
                            color: Colors.black,
                            fontSize: 9, fontWeight: FontWeight.w900)),
                  ),
                ),
              ),
          ]),
        ]),
      ),

      // Search bar
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
        child: Container(
          height: 42,
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCard : const Color(0xFFF0F0F0),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(children: [
            const SizedBox(width: 12),
            const Icon(Icons.search_rounded,
                color: AppColors.textGrey, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                decoration: InputDecoration(
                  hintText:         'Search stores and products',
                  hintStyle: const TextStyle(
                      color: AppColors.textGrey, fontSize: 13),
                  border:           InputBorder.none,
                  isDense:          true,
                  contentPadding:   EdgeInsets.zero,
                ),
                style: TextStyle(
                    color: isDark ? Colors.white : Colors.black87,
                    fontSize: 13),
              ),
            ),
            // "Pickup & Today" filter pill
            Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkBorder : Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(mainAxisSize: MainAxisSize.min, children: [
                Text('Pickup & Today',
                    style: TextStyle(
                        fontSize: 10, color: AppColors.textGrey,
                        fontWeight: FontWeight.w600)),
                SizedBox(width: 2),
                Icon(Icons.keyboard_arrow_down_rounded,
                    size: 12, color: AppColors.textGrey),
              ]),
            ),
          ]),
        ),
      ),

      const SizedBox(height: 8),
    ]);
  }
}

class _StorePicker extends StatelessWidget {
  final List<GroceryStore> stores;
  final GroceryStore? selected;
  final bool isDark;
  const _StorePicker({required this.stores, this.selected, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: GridView.builder(
        shrinkWrap:   true,
        physics:      const NeverScrollableScrollPhysics(),
        itemCount:    stores.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount:   3,
          childAspectRatio: 1.6,
          crossAxisSpacing: 10,
          mainAxisSpacing:  10,
        ),
        itemBuilder: (context, i) {
          final store    = stores[i];
          final isActive = selected?.id == store.id;
          return GestureDetector(
            onTap: () => context.read<GroceryBloc>()
                .add(GroceryStoreSelected(store.id)),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              decoration: BoxDecoration(
                color: store.brandColor?.withOpacity(isActive ? 0.9 : 0.75) ??
                    (isDark ? AppColors.darkCard : Colors.white),
                borderRadius: BorderRadius.circular(14),
                border: isActive
                    ? Border.all(
                    color: Colors.white.withOpacity(0.6), width: 2)
                    : null,
                boxShadow: isActive ? [
                  BoxShadow(
                      color: store.brandColor?.withOpacity(0.35) ??
                          Colors.black26,
                      blurRadius: 10, offset: const Offset(0, 3)),
                ] : [],
              ),
              alignment: Alignment.center,
              child: Text(store.name,
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 13),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis),
            ),
          );
        },
      ),
    );
  }
}

class _CategorySection extends StatelessWidget {
  final GroceryCategory category;
  final bool isDark;
  const _CategorySection({required this.category, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Section header
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
          child: Row(children: [
            Text(category.emoji, style: const TextStyle(fontSize: 18)),
            const SizedBox(width: 6),
            Expanded(
              child: Text(category.name,
                  style: TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white : Colors.black87)),
            ),
            GestureDetector(
              onTap: () => _showCategoryDetail(context),
              child: const Text('see all',
                  style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 13)),
            ),
          ]),
        ),

        // Horizontal product list
        SizedBox(
          height: 190,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: category.products.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, i) => _ProductCard(
              product: category.products[i],
              isDark:  isDark,
            ),
          ),
        ),
      ]),
    );
  }

  void _showCategoryDetail(BuildContext context) {
    // Navigate or expand — wired to router in full implementation
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// Product card — matches the small card in the design
// ══════════════════════════════════════════════════════════════════════════════
class _ProductCard extends StatelessWidget {
  final GroceryProduct product;
  final bool isDark;
  const _ProductCard({required this.product, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GroceryBloc, GroceryState>(
      builder: (context, state) {
        final qty  = state.itemCount(product.id);
        final bloc = context.read<GroceryBloc>();

        return GestureDetector(
          onTap: () => _showItemDetail(context, product, state),
          child: Container(
            width: 115,
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                  color: isDark
                      ? AppColors.darkBorder
                      : const Color(0xFFEEEEEE)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product image
                ClipRRect(
                  borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(14)),
                  child: product.imageUrl != null
                      ? CachedNetworkImage(
                    imageUrl: product.imageUrl!,
                    width: 115, height: 100, fit: BoxFit.cover,
                    errorWidget: (_, __, ___) =>
                        _ProductImagePlaceholder(isDark: isDark),
                  )
                      : _ProductImagePlaceholder(isDark: isDark),
                ),

                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(0.5),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Organic badge
                        if (product.isOrganic)
                          Container(
                            margin: const EdgeInsets.only(bottom: 2),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 5, vertical: 1),
                            decoration: BoxDecoration(
                              color: Colors.green.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text('Organic',
                                style: TextStyle(
                                    color: Colors.green,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700)),
                          ),
                        Text(product.name,
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? Colors.white
                                    : Colors.black87),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 2),
                        Text(product.priceLabel,
                            style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textGrey)),
                      ],
                    ),
                  ),
                ),

                // const Spacer(),

                // Add / stepper button
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                  child: qty == 0
                      ? _AddButton(
                      onTap: () => bloc.add(GroceryItemAdded(product)))
                      : _Stepper(
                    qty:    qty,
                    onAdd:  () => bloc.add(GroceryItemAdded(product)),
                    onDec:  () => bloc.add(
                        GroceryItemDecremented(product.id)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showItemDetail(
      BuildContext context, GroceryProduct product, GroceryState state) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => BlocProvider.value(
        value: context.read<GroceryBloc>(),
        child: GroceryItemDetailPage(product: product),
      ),
    ));
  }
}

class _ProductImagePlaceholder extends StatelessWidget {
  final bool isDark;
  const _ProductImagePlaceholder({required this.isDark});
  @override
  Widget build(BuildContext context) => Container(
    width: 115, height: 100,
    color: isDark ? AppColors.darkBorder : const Color(0xFFF0F0F0),
    child: const Icon(Icons.shopping_basket_outlined,
        color: AppColors.textGrey, size: 28),
  );
}

class _AddButton extends StatelessWidget {
  final VoidCallback onTap;
  const _AddButton({required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      height: 28,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Center(
        child: Icon(Icons.add_rounded, color: Colors.black, size: 18),
      ),
    ),
  );
}

class _Stepper extends StatelessWidget {
  final int qty;
  final VoidCallback onAdd, onDec;
  const _Stepper({required this.qty, required this.onAdd, required this.onDec});

  @override
  Widget build(BuildContext context) => Container(
    height: 28,
    decoration: BoxDecoration(
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      GestureDetector(onTap: onDec,
          child: const SizedBox(width: 28,
              child: Icon(Icons.remove_rounded, color: Colors.black, size: 16))),
      Text('$qty', style: const TextStyle(
          color: Colors.black, fontWeight: FontWeight.w900, fontSize: 13)),
      GestureDetector(onTap: onAdd,
          child: const SizedBox(width: 28,
              child: Icon(Icons.add_rounded, color: Colors.black, size: 16))),
    ]),
  );
}

// ══════════════════════════════════════════════════════════════════════════════
// Bottom cart bar
// ══════════════════════════════════════════════════════════════════════════════
class _CartBar extends StatelessWidget {
  final GroceryState state;
  final bool isDark;
  const _CartBar({required this.state, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
          16, 12, 16, MediaQuery.of(context).padding.bottom + 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        border: Border(
            top: BorderSide(color: Colors.grey.withOpacity(0.15))),
      ),
      child: Row(children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('${state.cartCount} item${state.cartCount > 1 ? 's' : ''} · '
                  '₦${state.cartTotal.toStringAsFixed(2)}',
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 14)),
              if (!state.meetsMinimum)
                Text(
                  'Add \$${state.shortfall.toStringAsFixed(2)} more for free delivery',
                  style: const TextStyle(
                      color: AppColors.textGrey, fontSize: 11),
                ),
            ],
          ),
        ),
        GestureDetector(
          onTap: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => BlocProvider.value(
              value: context.read<GroceryBloc>(),
              child: const GroceryOrderDetailPage(),
            ),
          )),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: isDark ? Colors.white : Colors.black,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text('Your order',
                style: TextStyle(
                    color: isDark ? Colors.black : Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 13)),
          ),
        ),
      ]),
    );
  }
}
