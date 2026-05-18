import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:uber_eats/core/widgets/app_divider.dart';
import 'package:uber_eats/core/widgets/app_search_bar.dart';
import '../../../../core/theme/app_theme.dart';

import '../../../home/data/repositories/mock_food_repository.dart';
import '../../../home/domain/entities/food_entity.dart';

class CountryPickerPage extends StatefulWidget {
  const CountryPickerPage({super.key});
  @override State<CountryPickerPage> createState() => _CountryPickerPageState();
}

class _CountryPickerPageState extends State<CountryPickerPage> {
  final _searchCtrl = TextEditingController();
  List<Country> _filtered = [];
  final List<Country> _all = MockFoodRepository.getCountries();
  String? _selectedCode;

  @override
  void initState() {
    super.initState();
    _filtered = _all;
    _searchCtrl.addListener(() {
      final q = _searchCtrl.text.toLowerCase();
      setState(() => _filtered = _all.where(
              (c) => c.name.toLowerCase().contains(q) || c.dialCode.contains(q)).toList());
    });
  }

  @override void dispose() { _searchCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        leading: GestureDetector(
          onTap: () => context.pop(),
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : AppColors.lightBorder,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.arrow_back_ios_new, size: 16),
          ),
        ),
        title: const Text('Choose'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: AppSearchBar(controller: _searchCtrl),
          ),
          Expanded(
            child: ListView.separated(
              itemCount: _filtered.length,
              separatorBuilder: (_, __) => const AppDivider(),
              itemBuilder: (_, i) {
                final c = _filtered[i];
                return ListTile(
                  leading: Text(c.flag, style: const TextStyle(fontSize: 24)),
                  title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.w500)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(c.dialCode, style: const TextStyle(color: AppColors.textGrey, fontSize: 13)),
                      const SizedBox(width: 12),
                      Container(
                        width: 22, height: 22,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _selectedCode == c.code ? AppColors.primary : AppColors.darkBorder,
                            width: _selectedCode == c.code ? 6 : 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                  onTap: () {
                    setState(() => _selectedCode = c.code);
                    Future.delayed(const Duration(milliseconds: 200), () => context.pop(c));
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
