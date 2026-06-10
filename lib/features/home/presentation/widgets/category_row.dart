import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uber_eats/core/theme/app_theme.dart';
import 'package:uber_eats/features/home/presentation/bloc/home_bloc.dart';
import 'package:uber_eats/features/home/presentation/widgets/sushi_category_row.dart';
import 'package:uber_eats/features/user/home/presentation/bloc/user_home_bloc.dart';

class CategoryRow extends StatelessWidget {

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BlocBuilder<UserHomeBloc, UserHomeState>(
      builder: (context, state) {
        final cats = state.categories.isEmpty
            ? MockCats.cats
            : state.categories;
        return SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemCount: cats.length,
            itemBuilder: (_, i) {
              final cat = cats[i];
              final selected = state.selectedCategory == cat;
              return GestureDetector(
                onTap: () =>
                    context.read<HomeBloc>().add(SelectCategoryEvent(cat)),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.primary
                        : (isDark ? AppColors.darkCard : AppColors.lightCard),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    cat,
                    style: TextStyle(
                      color: selected
                          ? Colors.black
                          : (isDark ? Colors.white : Colors.black),
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      fontSize: 13,
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}