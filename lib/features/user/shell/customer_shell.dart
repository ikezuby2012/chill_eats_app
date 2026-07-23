import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:uber_eats/core/theme/app_theme.dart';

class CustomerShell extends StatelessWidget {
  final Widget child;
  final String location;

  const CustomerShell({super.key, required this.child, required this.location});

  static const _tabs = [
    _Tab(
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
      label: 'Home',
      route: '/home',
    ),
    _Tab(
      icon: Icons.explore_outlined,
      activeIcon: Icons.explore,
      label: 'Explore',
      route: '/explore',
    ),
    _Tab(
      icon: Icons.shopping_bag_outlined,
      activeIcon: Icons.shopping_bag_rounded,
      label: 'Cart',
      route: '/cart', //cart /basket
    ),
    _Tab(
      icon: Icons.manage_search_outlined,
      activeIcon: Icons.manage_search_sharp,
      label: 'Browse',
      route: '/browse',
    ),
    _Tab(
      icon: Icons.sensor_occupied_outlined,
      activeIcon: Icons.sensor_occupied_sharp,
      label: 'Profile',
      route: '/profile',
    ),
  ];

  int get _currentIndex {
    for (var i = 0; i < _tabs.length; i++) {
      if (location.startsWith(_tabs[i].route)) return i;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: _AppBottomNav(
        tabs: _tabs,
        currentIndex: _currentIndex,
        accentColor: AppColors.primary,
        onTap: (i) => context.go(_tabs[i].route),
      ),
    );
  }
}

// ── Shared bottom nav (used by all shells with different tabs/colours) ─────────
class _AppBottomNav extends StatelessWidget {
  final List<_Tab> tabs;
  final int currentIndex;
  final Color accentColor;
  final ValueChanged<int> onTap;

  const _AppBottomNav({
    required this.tabs,
    required this.currentIndex,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.darkBg : AppColors.lightBg;

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        border: Border(top: BorderSide(color: Colors.grey.withOpacity(0.15))),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 12),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60,
          child: Row(
            children: List.generate(tabs.length, (i) {
              final active = i == currentIndex;
              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onTap(i),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        active ? tabs[i].activeIcon : tabs[i].icon,
                        color: active ? accentColor : Colors.grey,
                        size: 24,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        tabs[i].label,
                        style: TextStyle(
                          fontSize: 10,
                          color: active ? accentColor : Colors.grey,
                          fontWeight: active
                              ? FontWeight.w700
                              : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _Tab {
  final IconData icon, activeIcon;
  final String label, route;

  const _Tab({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.route,
  });
}
