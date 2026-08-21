import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:uber_eats/core/models/address_dto.dart';
import 'package:uber_eats/core/theme/app_theme.dart';
import 'package:uber_eats/features/user/cart/presentation/bloc/cart_bloc.dart';
import 'package:uber_eats/features/user/cart/presentation/bloc/cart_event.dart';
import 'package:uber_eats/features/user/home/presentation/bloc/address_bloc.dart';
import 'package:uber_eats/features/user/home/presentation/bloc/restaurant_bloc.dart';
import 'package:uber_eats/features/user/home/presentation/bloc/user_home_bloc.dart';
import 'package:uber_eats/features/user/home/presentation/tabs/change_address_sheet.dart';
import 'package:uber_eats/features/user/home/presentation/tabs/delivery_tab_content.dart';
import 'package:uber_eats/features/user/home/presentation/tabs/dinein_tab_content.dart';
import 'package:uber_eats/features/user/home/presentation/tabs/pickup_tab_content.dart';

class UserHome extends StatefulWidget {
  const UserHome();

  @override
  State<UserHome> createState() => _UserHomeState();
}

class _UserHomeState extends State<UserHome>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  String _sortBy = 'distance';
  bool? _isOpen;
  bool? _companyPartner;
  String? _category;

  Future<void> _refreshPage() async {}

  @override
  void initState() {
    super.initState();

    _tabCtrl = TabController(length: 3, vsync: this);
    _tabCtrl.addListener(() => setState(() {}));

    context.read<UserHomeBloc>()
      ..add(GetGeoCurrentAddressEvent())
      ..add(LoadPickupRestaurantsEvent())
      ..add(LoadDineInRestaurantsEvent());

    context.read<AddressBloc>().add(FetchUserAddressesEvent());
    context.read<RestaurantBloc>().add(LoadRestaurants());
    // context.read<UserHomeBloc>().add(LoadPickupRestaurantsEvent());

    context.read<CartBloc>().add(CartStarted());
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  void _applyFilters() {
    // final params = RestaurantQueryParams(
    //   search: _searchCtrl.text.isEmpty ? null : _searchCtrl.text,
    //   sortBy: _sortBy,
    //   isOpen: _isOpen,
    //   uberOne: _uberOne,
    //   category: _category == 'All' ? null : _category,
    // );
    // context.read<RestaurantBloc>().add(FilterRestaurants(params));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : const Color(0xFFF8F8F8),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: AppColors.primary),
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
              onTap: () => context.push('/favorites'),
            ),

            ListTile(
              leading: const Icon(Icons.shopping_cart),
              title: const Text("Orders"),
              onTap: () => context.push("/orders"),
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

      body: Column(
        children: [
          // ── Top tab bar (pinned, not inside a Sliver) ───────────────────────
          _HomeTabBar(
            ctrl: _tabCtrl,
            isDark: isDark,
            sortBy: _sortBy,
            isOpen: _isOpen,
            companyPartner: _companyPartner,
            onApplyFilters: (sortBy, isOpen, companyPartner) {
              setState(() {
                _sortBy = sortBy;
                _isOpen = isOpen;
                _companyPartner = companyPartner;
              });

              _applyFilters();
            },
          ),

          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              physics: const NeverScrollableScrollPhysics(),
              children: const [
                DeliveryTabContent(),
                PickupTabContent(),
                DineInTabContent(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeTabBar extends StatelessWidget {
  final TabController ctrl;
  final bool isDark;
  final String sortBy;
  final bool? isOpen;
  final bool? companyPartner;
  final Function(String sortBy, bool? isOpen, bool? companyPartner)
  onApplyFilters;

  const _HomeTabBar({
    required this.ctrl,
    required this.isDark,
    required this.sortBy,
    this.companyPartner,
    this.isOpen,
    required this.onApplyFilters,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Container(
        color: isDark ? AppColors.darkSurface : Colors.white,
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        child: Column(
          children: [
            Row(
              children: [
                Builder(
                  builder: (context) => GestureDetector(
                    onTap: () => Scaffold.of(context).openDrawer(),
                    child: Icon(
                      Icons.menu,
                      size: 22,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                ),
                const Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Chill Eats',
                      style: TextStyle(
                        color: AppColors.textGrey,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          color: AppColors.primary,
                          size: 14,
                        ),
                        const SizedBox(width: 4),

                        BlocBuilder<UserHomeBloc, UserHomeState>(
                          buildWhen: (previous, current) =>
                              previous.userState != current.userState ||
                              previous.userCountry != current.userCountry ||
                              previous.status != current.status ||
                              previous.userDistrict != current.userDistrict,
                          builder: (context, state) {
                            String locationText = 'Locating...';

                            if (state.userState.isNotEmpty) {
                              locationText =
                                  '${state.userDistrict}, ${state.userState}';
                            } else if (state.status == UserHomeStatus.failure) {
                              locationText = 'Location error';
                            }

                            return Text(
                              locationText,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                                color: isDark ? Colors.white : Colors.black,
                              ),
                            );
                          },
                        ),
                        Icon(
                          Icons.keyboard_arrow_down,
                          size: 16,
                          color: isDark ? Colors.white70 : Colors.black54,
                        ),
                      ],
                    ),
                  ],
                ),
                const Spacer(),
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkCard
                        : const Color(0xFFF0F0F0),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.notifications_none_outlined,
                    size: 18,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [_SegmentedTabs(ctrl: ctrl, isDark: isDark)],
            ),

            const SizedBox(height: 14),

            Row(
              children: [
                const Icon(
                  Icons.access_time_filled_rounded,
                  // Alternative sub-header status icon
                  color: AppColors.primary,
                  size: 16,
                ),
                const SizedBox(width: 4),
                GestureDetector(
                  onTap: () {
                    final addresses =
                        context.read<AddressBloc>().state.userAddresses ?? [];
                    showAddressSelectionSheet(context, addresses);
                  },
                  child: Row(
                    children: [
                      BlocBuilder<AddressBloc, AddressState>(
                        buildWhen: ((previous, current) =>
                            previous.props != current.props),
                        builder: (context, state) {
                          String defaultText = 'Searching...';

                          if (state.fetchStatus ==
                              AddressSubmissionStatus.success) {
                            final defaultAddress =
                                state.userAddresses?.isDefault;

                            if (defaultAddress == null) {
                              defaultText = "Create address";
                            } else {
                              defaultText = defaultAddress.city;
                            }
                          } else {
                            defaultText = "N/A";
                          }

                          return Text(
                            'Now • $defaultText',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                              color: isDark ? Colors.white70 : Colors.black54,
                            ),
                          );
                        },
                      ),

                      const SizedBox(width: 2),
                      const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 16,
                        color: AppColors.primary,
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => _showFilterSheet(context),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkCard
                          : const Color(0xFFF0F0F0),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.tune_rounded,
                      size: 18,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Divider(
              height: 1,
              color: isDark ? AppColors.darkBorder : const Color(0xFFEEEEEE),
            ),
          ],
        ),
      ),
    );
  }

  void _showFilterSheet(BuildContext context) {
    String localSortBy = sortBy;
    bool? localIsOpen = isOpen;
    bool? localCompanyPartner = companyPartner;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setBS) {
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Filter & Sort',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 16),

                const Text(
                  'Sort by',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: ['distance', 'rating', 'deliveryTime'].map((s) {
                    final labels = {
                      'distance': 'Nearest',
                      'rating': 'Top Rated',
                      'deliveryTime': 'Fastest',
                    };
                    final active = localSortBy == s;
                    return FilterChip(
                      label: Text(labels[s]!),
                      selected: active,
                      onSelected: (_) => setBS(() => localSortBy = s),
                      selectedColor: AppColors.primary.withOpacity(0.2),
                      checkmarkColor:AppColors.primary,
                    );
                  }).toList(),
                ),

                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: CheckboxListTile(
                        title: const Text(
                          'Open now',
                          style: TextStyle(fontSize: 14),
                        ),
                        value: localIsOpen == true,
                        onChanged: (v) =>
                            setBS(() => localIsOpen = v == true ? true : null),
                        controlAffinity: ListTileControlAffinity.leading,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    Expanded(
                      child: CheckboxListTile(
                        title: const Text(
                          'Company Partner',
                          style: TextStyle(fontSize: 14),
                        ),
                        value: localCompanyPartner == true,
                        onChanged: (v) => setBS(
                          () => localCompanyPartner = v == true ? true : null,
                        ),
                        controlAffinity: ListTileControlAffinity.leading,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      onApplyFilters(
                        localSortBy,
                        localIsOpen,
                        localCompanyPartner,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Apply Filters',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void showAddressSelectionSheet(BuildContext context, List<AddressDto> userAddress) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ChangeAddressSheet(savedAddresses: userAddress),
    );
  }
}

class _SegmentedTabs extends StatelessWidget {
  final TabController ctrl;
  final bool isDark;

  const _SegmentedTabs({required this.ctrl, required this.isDark});

  static const _labels = ['Delivery', 'Pickup', 'Dine-in'];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : const Color(0xFFF0F0F0),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(_labels.length, (i) {
          final active = ctrl.index == i;
          return GestureDetector(
            onTap: () => ctrl.animateTo(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 5),
              decoration: BoxDecoration(
                color: active
                    ? (isDark ? Colors.white : Colors.black)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Text(
                _labels[i],
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: active ? FontWeight.w700 : FontWeight.normal,
                  color: active
                      ? (isDark ? Colors.black : Colors.white)
                      : (isDark ? Colors.white60 : Colors.black54),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
