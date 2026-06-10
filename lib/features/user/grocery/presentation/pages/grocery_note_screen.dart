import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uber_eats/core/theme/app_theme.dart';
import 'package:uber_eats/features/user/grocery/domain/entities/grocery_entities.dart';
import 'package:uber_eats/features/user/grocery/presentation/bloc/grocery_bloc.dart';

class GroceryNoteScreen extends StatefulWidget {
  final GroceryProduct product;
  final String? existingNote;
  const GroceryNoteScreen({super.key, required this.product, this.existingNote});

  @override State<GroceryNoteScreen> createState() => _GroceryNoteScreenState();
}

class _GroceryNoteScreenState extends State<GroceryNoteScreen> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.existingNote ?? '');
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  void _save() {
    context.read<GroceryBloc>().add(
        GroceryItemNoteUpdated(widget.product.id, _ctrl.text.trim()));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : Colors.white,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Leave a note',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
        // Cart count badge
        actions: [
          BlocBuilder<GroceryBloc, GroceryState>(
            builder: (_, state) => Stack(alignment: Alignment.center, children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart_outlined),
                onPressed: () {},
              ),
              if (state.cartCount > 0)
                Positioned(
                  right: 6, top: 8,
                  child: Container(
                    width: 14, height: 14,
                    decoration: const BoxDecoration(
                        color: AppColors.primary, shape: BoxShape.circle),
                    child: Center(child: Text('${state.cartCount}',
                        style: const TextStyle(color: Colors.black,
                            fontSize: 8, fontWeight: FontWeight.w900))),
                  ),
                ),
            ]),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Note text field
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkCard : const Color(0xFFF8F8F8),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isDark
                        ? AppColors.darkBorder
                        : const Color(0xFFE5E5E5),
                  ),
                ),
                child: TextField(
                  controller: _ctrl,
                  maxLines:   null,
                  expands:    true,
                  textAlignVertical: TextAlignVertical.top,
                  style: TextStyle(
                      color: isDark ? Colors.white : Colors.black87,
                      fontSize: 14, height: 1.5),
                  decoration: const InputDecoration(
                    hintText:       'Leave a note for your Shopper...',
                    hintStyle:      TextStyle(color: AppColors.textGrey),
                    border:         InputBorder.none,
                    isDense:        true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Helper text
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkCard : const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Icon(Icons.info_outline,
                    color: AppColors.textGrey, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    "Your Shopper will try their best to follow your notes and may contact you if they need your help making a decision.",
                    style: TextStyle(
                      color: isDark ? Colors.white60 : Colors.black54,
                      fontSize: 12, height: 1.4,
                    ),
                  ),
                ),
              ]),
            ),

            const SizedBox(height: 20),

            // Save button
            SizedBox(
              width:  double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDark ? Colors.white : Colors.black,
                  foregroundColor: isDark ? Colors.black : Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text('Save',
                    style: TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w800)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
