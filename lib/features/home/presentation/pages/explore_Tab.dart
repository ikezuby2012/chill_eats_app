// ─── EXPLORE TAB ──────────────────────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:uber_eats/core/constants/app_constants.dart';
import 'package:uber_eats/core/theme/app_theme.dart';
import 'package:uber_eats/core/theme/theme_bloc.dart';
import 'package:uber_eats/core/widgets/app_search_bar.dart';
import 'package:uber_eats/features/home/presentation/bloc/home_bloc.dart';
import 'package:uber_eats/features/home/presentation/widgets/food_list_item.dart';

class ExploreTab extends StatelessWidget {
  const ExploreTab();

  @override
  Widget build(BuildContext context) => _ListPage();
}

// ─── LIST PAGE (matches 'List' screen) ────────────────────────────────────────
class _ListPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(child: AppSearchBar()),
                const SizedBox(width: 12),
                BlocBuilder<ThemeBloc, ThemeState>(
                  builder: (context, s) => GestureDetector(
                    onTap: () =>
                        context.read<ThemeBloc>().add(ToggleThemeEvent()),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkCard
                            : AppColors.lightCard,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        s.isDark ? Icons.light_mode : Icons.dark_mode,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Categories',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
              ),
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: const ['Featured', 'Picked', 'Pizzas', 'Fasfoods']
                  .map(
                    (c) => Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.darkCard,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    c,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              )
                  .toList(),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(
              children: [
                const Text(
                  'Picked for You',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => context.push(AppConstants.restaurantRoute),
                  child: const Text(
                    'See All >',
                    style: TextStyle(color: AppColors.primary, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: BlocBuilder<HomeBloc, HomeState>(
              builder: (context, state) => ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: state.foodItems.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, i) => FoodListItem(item: state.foodItems[i]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}