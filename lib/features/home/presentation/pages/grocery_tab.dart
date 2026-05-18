// ─── GROCERY TAB ──────────────────────────────────────────────────────────────
import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

class GroceryTab extends StatelessWidget {
  const GroceryTab();

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.local_grocery_store_outlined,
          size: 64,
          color: AppColors.textGrey,
        ),
        const SizedBox(height: 16),
        const Text(
          'Grocery',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        const Text('Coming soon!', style: TextStyle(color: AppColors.textGrey)),
      ],
    ),
  );
}