import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uber_eats/core/theme/app_theme.dart';
import 'package:uber_eats/features/user/grocery/domain/entities/grocery_entities.dart';
import 'package:uber_eats/features/user/grocery/presentation/bloc/grocery_bloc.dart';
import 'package:uber_eats/features/user/grocery/presentation/pages/grocery_note_screen.dart';

class GroceryItemDetailPage extends StatelessWidget {
  final GroceryProduct product;
  const GroceryItemDetailPage({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocBuilder<GroceryBloc, GroceryState>(
      builder: (context, state) {
        final qty  = state.itemCount(product.id);
        final bloc = context.read<GroceryBloc>();

        return Scaffold(
          backgroundColor: isDark ? AppColors.darkBg : Colors.white,
          appBar: AppBar(
            backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
            elevation:        0,
            leading: IconButton(
              icon: const Icon(Icons.close_rounded),
              onPressed: () => Navigator.of(context).pop(),
            ),
            actions: [
              Stack(children: [
                IconButton(
                  icon: const Icon(Icons.shopping_cart_outlined),
                  onPressed: () {},
                ),
                if (state.cartCount > 0)
                  Positioned(
                    right: 6, top: 6,
                    child: Container(
                      width: 14, height: 14,
                      decoration: const BoxDecoration(
                          color: AppColors.primary, shape: BoxShape.circle),
                      child: Center(
                        child: Text('${state.cartCount}',
                            style: const TextStyle(
                                color: Colors.black,
                                fontSize: 8, fontWeight: FontWeight.w900)),
                      ),
                    ),
                  ),
              ]),
            ],
          ),
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Hero image ────────────────────────────────────────────
                if (product.imageUrl != null)
                  CachedNetworkImage(
                    imageUrl: product.imageUrl!,
                    width: double.infinity,
                    height: 240,
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) => Container(
                        height: 240,
                        color: isDark
                            ? AppColors.darkCard
                            : const Color(0xFFF5F5F5),
                        child: const Icon(Icons.shopping_basket_outlined,
                            size: 64, color: AppColors.textGrey)),
                  )
                else
                  Container(
                    height: 240,
                    color: isDark ? AppColors.darkCard : const Color(0xFFF5F5F5),
                    child: const Center(
                        child: Icon(Icons.shopping_basket_outlined,
                            size: 64, color: AppColors.textGrey)),
                  ),

                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Name ────────────────────────────────────────────
                      if (product.isOrganic) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: const Text('Organic',
                              style: TextStyle(
                                  color: Colors.green,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700)),
                        ),
                        const SizedBox(height: 6),
                      ],
                      Text(product.name,
                          style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: isDark ? Colors.white : Colors.black87)),

                      const SizedBox(height: 20),

                      // ── Information table ────────────────────────────────
                      Text('Information',
                          style: TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w800,
                              color: isDark ? Colors.white : Colors.black87)),
                      const SizedBox(height: 10),
                      _InfoTable(product: product, isDark: isDark),

                      // ── Nutrition facts ──────────────────────────────────
                      if (product.nutrition != null) ...[
                        const SizedBox(height: 24),
                        _NutritionFacts(
                            nutrition: product.nutrition!, isDark: isDark),
                      ],

                      // ── Related products ─────────────────────────────────
                      const SizedBox(height: 24),
                      _RelatedProducts(product: product, isDark: isDark),

                      const SizedBox(height: 100), // space for bottom bar
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Bottom bar ───────────────────────────────────────────────────
          bottomNavigationBar: _DetailBottomBar(
            qty:     qty,
            product: product,
            isDark:  isDark,
            onAdd:   () => bloc.add(GroceryItemAdded(product)),
            onDec:   () => bloc.add(GroceryItemDecremented(product.id)),
            onNote:  () => _openNoteSheet(context, product, state, bloc),
          ),
        );
      },
    );
  }

  void _openNoteSheet(BuildContext context, GroceryProduct product,
      GroceryState state, GroceryBloc bloc) {
    final existing = state.cartItems
        .firstWhere((i) => i.product.id == product.id,
        orElse: () => GroceryCartItem(product: product))
        .note;
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: GroceryNoteScreen(product: product, existingNote: existing),
      ),
    ));
  }
}

class _InfoTable extends StatelessWidget {
  final GroceryProduct product;
  final bool isDark;
  const _InfoTable({required this.product, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final rows = [
      ('Price',           product.priceLabel),
      if (product.pricePerGround != null)
        ('Price per ground', '₦${product.pricePerGround!.toStringAsFixed(2)}/lb'),
      if (product.packageDesc != null)
        ('Package',         product.packageDesc!),
    ];
    return Container(
      decoration: BoxDecoration(
        border: Border.all(
            color: isDark ? AppColors.darkBorder : const Color(0xFFDDDDDD)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: rows.asMap().entries.map((entry) {
          final isLast = entry.key == rows.length - 1;
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              border: isLast
                  ? null
                  : Border(bottom: BorderSide(
                  color: isDark
                      ? AppColors.darkBorder
                      : const Color(0xFFEEEEEE))),
            ),
            child: Row(children: [
              Text(entry.value.$1,
                  style: TextStyle(
                      color: isDark ? Colors.white70 : Colors.black54,
                      fontSize: 13)),
              const Spacer(),
              Text(entry.value.$2,
                  style: TextStyle(
                      color: isDark ? Colors.white : Colors.black87,
                      fontWeight: FontWeight.w600, fontSize: 13)),
            ]),
          );
        }).toList(),
      ),
    );
  }
}

// ── Nutrition facts ────────────────────────────────────────────────────────────
class _NutritionFacts extends StatelessWidget {
  final NutritionFacts nutrition;
  final bool isDark;
  const _NutritionFacts({required this.nutrition, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final borderColor =
    isDark ? AppColors.darkBorder : const Color(0xFFCCCCCC);
    final textColor = isDark ? Colors.white : Colors.black87;
    final dimColor  = isDark ? Colors.white60 : Colors.black54;

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            width:   double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : const Color(0xFFF5F5F5),
              borderRadius:
              const BorderRadius.vertical(top: Radius.circular(9)),
            ),
            child: Text('Nutrition facts',
                style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.w800, fontSize: 14)),
          ),
          // Serving size
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 2),
            child: Text('Serving Size ${nutrition.servingSize}',
                style: TextStyle(color: dimColor, fontSize: 12)),
          ),
          // Calories
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 4, 14, 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Calories ${nutrition.calories}',
                    style: TextStyle(
                        color: textColor,
                        fontWeight: FontWeight.w900, fontSize: 15)),
                Text('% Daily Value',
                    style: TextStyle(
                        color: dimColor,
                        fontSize: 11, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          Divider(color: borderColor, height: 1),

          // Nutrient rows
          ...nutrition.nutrients.entries.map((entry) {
            final isBold = ['Total Fat', 'Sodium',
              'Total Carbohydrate', 'Protein'].contains(entry.key);
            return Column(children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 6),
                child: Row(children: [
                  if (!isBold) const SizedBox(width: 12),
                  Expanded(
                    child: Text(entry.key,
                        style: TextStyle(
                            color: textColor,
                            fontSize: 12,
                            fontWeight: isBold
                                ? FontWeight.w700
                                : FontWeight.normal)),
                  ),
                  Text(entry.value.amount,
                      style: TextStyle(color: dimColor, fontSize: 12)),
                  if (entry.value.dailyValue != null) ...[
                    const SizedBox(width: 8),
                    Text(entry.value.dailyValue!,
                        style: TextStyle(
                            color: textColor,
                            fontWeight: FontWeight.w600,
                            fontSize: 12)),
                  ],
                ]),
              ),
              Divider(
                  color: borderColor.withOpacity(0.5), height: 1,
                  indent: isBold ? 0 : 12),
            ]);
          }),

          // Footnote
          Padding(
            padding: const EdgeInsets.all(14),
            child: Text(
              '* The % Daily Value (DV) tells you how much a nutrient in a serving of food '
                  'contributes to a daily diet. 2,000 calories a day is used for general nutritional advice.',
              style: TextStyle(color: dimColor, fontSize: 10, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Related products horizontal strip ─────────────────────────────────────────
class _RelatedProducts extends StatelessWidget {
  final GroceryProduct product;
  final bool isDark;
  const _RelatedProducts({required this.product, required this.isDark});

  // Use some mock related items from common fruits
  static const _relatedImages = [
    'https://images.unsplash.com/photo-1582476578856-f72c1db5ef0e?w=200', // lemon
    'https://images.unsplash.com/photo-1543218024-57a70143c369?w=200',   // banana
    'https://images.unsplash.com/photo-1523049673857-eb18f1d7b578?w=200',// avocado
    'https://images.unsplash.com/photo-1464965911861-746a04b4bca6?w=200',// strawberry
  ];

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Related',
          style: TextStyle(
              fontSize: 15, fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : Colors.black87)),
      const SizedBox(height: 10),
      SizedBox(
        height: 64,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: _relatedImages.length,
          separatorBuilder: (_, __) => const SizedBox(width: 10),
          itemBuilder: (_, i) => ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: CachedNetworkImage(
              imageUrl: _relatedImages[i],
              width: 64, height: 64, fit: BoxFit.cover,
              errorWidget: (_, __, ___) => Container(
                  width: 64, height: 64,
                  color: isDark ? AppColors.darkCard : const Color(0xFFF0F0F0),
                  child: const Icon(Icons.image_not_supported_outlined,
                      color: AppColors.textGrey, size: 20)),
            ),
          ),
        ),
      ),
    ]);
  }
}

// ── Detail page bottom bar ─────────────────────────────────────────────────────
class _DetailBottomBar extends StatelessWidget {
  final int qty;
  final GroceryProduct product;
  final bool isDark;
  final VoidCallback onAdd, onDec, onNote;
  const _DetailBottomBar({
    required this.qty, required this.product, required this.isDark,
    required this.onAdd, required this.onDec, required this.onNote,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
          16, 12, 16, MediaQuery.of(context).padding.bottom + 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        border:
        Border(top: BorderSide(color: Colors.grey.withOpacity(0.15))),
      ),
      child: Row(children: [
        // Qty stepper
        Container(
          height: 40,
          decoration: BoxDecoration(
            border: Border.all(
                color: isDark ? AppColors.darkBorder : const Color(0xFFDDDDDD)),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            GestureDetector(
              onTap: qty > 0 ? onDec : null,
              child: Container(
                width: 40, height: 40,
                alignment: Alignment.center,
                child: Icon(Icons.remove_rounded,
                    size: 18,
                    color: qty > 0
                        ? (isDark ? Colors.white : Colors.black87)
                        : AppColors.textGrey),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('${qty}pc',
                  style: TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 14,
                      color: isDark ? Colors.white : Colors.black87)),
            ),
            GestureDetector(
              onTap: onAdd,
              child: Container(
                width: 40, height: 40,
                alignment: Alignment.center,
                child: Icon(Icons.add_rounded, size: 18,
                    color: isDark ? Colors.white : Colors.black87),
              ),
            ),
          ]),
        ),
        const SizedBox(width: 12),
        // Leave a note button
        Expanded(
          child: GestureDetector(
            onTap: onNote,
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                border: Border.all(
                    color: isDark
                        ? AppColors.darkBorder
                        : const Color(0xFFDDDDDD)),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.edit_outlined,
                        size: 15, color: AppColors.textGrey),
                    SizedBox(width: 6),
                    Text('Leave a note',
                        style: TextStyle(
                            color: AppColors.textGrey,
                            fontSize: 13,
                            fontWeight: FontWeight.w600)),
                  ]),
            ),
          ),
        ),
      ]),
    );
  }
}
