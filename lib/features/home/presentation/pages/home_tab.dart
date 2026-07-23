// ─── HOME TAB ─────────────────────────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:uber_eats/core/theme/app_theme.dart';
import 'package:uber_eats/features/home/presentation/widgets/best_choice_row.dart';
import 'package:uber_eats/features/home/presentation/widgets/category_row.dart';
import 'package:uber_eats/features/home/presentation/widgets/food_carousel_card.dart';
import 'package:uber_eats/features/home/presentation/widgets/food_item_carousel.dart';
import 'package:uber_eats/features/home/presentation/widgets/promo_banner.dart';
import 'package:uber_eats/features/home/presentation/widgets/sushi_category_row.dart';

class HomeTab extends StatelessWidget {
  const HomeTab();

  Future<void> _refreshPage() async {

  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: AppColors.primary,
              ),
              child: const Text(
                'Menu',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            ListTile(
              leading: const Icon(Icons.home),
              title: const Text("Home"),
              onTap: () {},
            ),

            ListTile(
              leading: const Icon(Icons.favorite),
              title: const Text("Favorites"),
              onTap: () {},
            ),

            ListTile(
              leading: const Icon(Icons.shopping_cart),
              title: const Text("Orders"),
              onTap: () {},
            ),

            ListTile(
              leading: const Icon(Icons.person),
              title: const Text("Profile"),
              onTap: () {},
            ),

            const Divider(),

            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text("Settings"),
              onTap: () {},
            ),
          ],
        ),
      ),

      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refreshPage,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverAppBar(
                floating: true,
                backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
                automaticallyImplyLeading: false,
                title: Row(
                  children: [
                    Builder(
                      builder: (context) => GestureDetector(
                        onTap: () {
                          Scaffold.of(context).openDrawer();
                        },
                        child: const Icon(Icons.menu, size: 22),
                      ),
                    ),
                    const Spacer(),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Uber Eats',
                          style: TextStyle(color: AppColors.textGrey, fontSize: 11),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              color: AppColors.primary,
                              size: 14,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Naperville, Illinois',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                                color: isDark ? Colors.white : Colors.black,
                              ),
                            ),
                            const Icon(Icons.keyboard_arrow_down, size: 16),
                          ],
                        ),
                      ],
                    ),
                    const Spacer(),
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkCard : AppColors.lightCard,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.favorite_border, size: 18),
                    ),
                  ],
                ),
              ),
              // Promo banner
              SliverToBoxAdapter(child: PromoBanner()),
              // Category pills
              SliverToBoxAdapter(child: CategoryRow()),
              // Sushi subcategory
              SliverToBoxAdapter(child: SushiCategoryRow()),
              // Food carousel
              SliverToBoxAdapter(child: FoodCarousel()),
              // Best Choice section
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16, 20, 16, 8),
                  child: Text(
                    'Best Choice',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              // SliverToBoxAdapter(child: BestChoiceRow()),
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16, 20, 16, 8),
                  child: Text(
                    'Featured List',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              // SliverToBoxAdapter(child: FoodItemCarousel()),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          ),
        ),
      ),
    );
  }
}
