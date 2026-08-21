import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:uber_eats/core/theme/app_theme.dart';
import 'package:uber_eats/core/utils/extension.dart';
import 'package:uber_eats/features/user/orders/data/entities/order_step.dart';
import 'package:uber_eats/features/user/orders/data/entities/order_summary_dto.dart';
import 'package:uber_eats/features/user/orders/presentation/bloc/order_bloc.dart';
import 'package:uber_eats/features/user/orders/presentation/widgets/empty_order_view.dart';
import 'package:uber_eats/features/user/orders/presentation/widgets/order_shimmer_loading.dart';

// ════════════════════════════════════════════════════════════════════════════
// MODELS
// ════════════════════════════════════════════════════════════════════════════

enum OrderStatus { confirmed, preparing, onTheWay, delivered, cancelled }

extension OrderStatusX on OrderStatus {
  String get label => switch (this) {
    OrderStatus.confirmed => 'Confirmed',
    OrderStatus.preparing => 'Preparing your order',
    OrderStatus.onTheWay => 'Out for delivery',
    OrderStatus.delivered => 'Delivered',
    OrderStatus.cancelled => 'Cancelled',
  };

  Color get dotColor => switch (this) {
    OrderStatus.confirmed => const Color(0xFF4CAF50),
    OrderStatus.preparing => const Color(0xFF4CAF50),
    OrderStatus.onTheWay => const Color(0xFF4CAF50),
    OrderStatus.delivered => const Color(0xFF4CAF50),
    OrderStatus.cancelled => Colors.red,
  };

  // Which step index is currently active (0-based)
  int get activeStep => switch (this) {
    OrderStatus.confirmed => 0,
    OrderStatus.preparing => 1,
    OrderStatus.onTheWay => 2,
    OrderStatus.delivered => 3,
    OrderStatus.cancelled => 0,
  };
}

class ActiveOrder {
  final String id;
  final String orderNumber;
  final String restaurantName;
  final String? restaurantLogoUrl;
  final OrderStatus status;
  final int? statusId;
  final int etaMinutes;
  final List<StepTime> timeline;
  final int itemCount;
  final double total;

  const ActiveOrder({
    required this.id,
    required this.orderNumber,
    required this.restaurantName,
    this.restaurantLogoUrl,
    required this.status,
    required this.etaMinutes,
    required this.timeline,
    required this.itemCount,
    required this.total,
    this.statusId,
  });
}

class PastOrder {
  final String id;
  final String orderNumber;
  final String restaurantName;
  final String? restaurantLogoUrl;
  final String deliveredAt; // e.g. "12 Jul, 7:45 PM"
  final double total;

  const PastOrder({
    required this.id,
    required this.orderNumber,
    required this.restaurantName,
    this.restaurantLogoUrl,
    required this.deliveredAt,
    required this.total,
  });
}

// ════════════════════════════════════════════════════════════════════════════
// MOCK DATA
// ════════════════════════════════════════════════════════════════════════════

const _activeOrders = [
  ActiveOrder(
    id: 'ord1',
    orderNumber: '#CH12345678',
    restaurantName: 'Burger Palace',
    restaurantLogoUrl:
        'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=200',
    status: OrderStatus.preparing,
    etaMinutes: 18,
    timeline: [
      StepTime('Confirmed', '9:20 AM'),
      StepTime('Preparing', '9:25 AM'),
      StepTime('On the way'),
      StepTime('Delivered'),
    ],
    itemCount: 3,
    total: 15250,
  ),
  ActiveOrder(
    id: 'ord2',
    orderNumber: '#CH12345677',
    restaurantName: 'Pizza Hub',
    restaurantLogoUrl:
        'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=200',
    status: OrderStatus.onTheWay,
    etaMinutes: 6,
    timeline: [
      StepTime('Confirmed'),
      StepTime('Preparing'),
      StepTime('On the way'),
      StepTime('Delivered'),
    ],
    itemCount: 2,
    total: 9800,
  ),
];

const _pastOrders = [
  PastOrder(
    id: 'past1',
    orderNumber: '#CH12345676',
    restaurantName: 'Chicken Republic',
    restaurantLogoUrl:
        'https://images.unsplash.com/photo-1527477396000-e27163b481c2?w=200',
    deliveredAt: '12 Jul, 7:45 PM',
    total: 6200,
  ),
  PastOrder(
    id: 'past2',
    orderNumber: '#CH12345675',
    restaurantName: 'Sushi Master',
    restaurantLogoUrl:
        'https://images.unsplash.com/photo-1569050467447-ce54b3bbc37d?w=200',
    deliveredAt: '10 Jul, 8:30 PM',
    total: 12500,
  ),
];

final List<_TabItem> _orderTabs = const [
  _TabItem(icon: Icons.shopping_bag_outlined, label: 'Active'),
  _TabItem(icon: Icons.history_rounded, label: 'Past'),
];

// ════════════════════════════════════════════════════════════════════════════
// ORDERS PAGE
// ════════════════════════════════════════════════════════════════════════════

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  // Design constants
  static const _bg = Color(0xFF0A0A0A);
  static const _card = Color(0xFF1A1A1A);
  static const _border = Color(0xFF2A2A2A);
  static const _green = Color(0xFF4CAF50);
  static const _textPri = Colors.white;
  static const _textSec = Color(0xFF888888);

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    _tabCtrl.addListener(() => setState(() {}));

    context.read<OrderBloc>().add(GetAllOrderHistoryEvent());
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  Future<void> _refreshOrders() async {
    context.read<OrderBloc>().add(const GetAllOrderHistoryEvent());

    // Wait until loading finishes
    await context.read<OrderBloc>().stream.firstWhere(
      (state) => state.status != OrderSubmissionStatus.loading,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocConsumer<OrderBloc, OrderState>(
      listener: (context, state) {
        if (state.status == OrderSubmissionStatus.success &&
            state.orderHistory != null) {
          final activeOrders = state.activeOrders;

          for (final order in activeOrders) {
            context.read<OrderBloc>().add(SubscribeOrderEvent(order.id));
          }
        }
      },
      builder: (context, state) {
        if (state.status == OrderSubmissionStatus.loading) {
          return OrdersShimmerLoading(isDark: isDark);
        }

        if (state.status == OrderSubmissionStatus.failure ||
            state.orderHistory == null) {
          return EmptyOrdersView(
            onViewMoreRestaurants: () => context.push("/home"),
            isDark: isDark,
          );
        }

        final active = state.activeOrders;
        final unpaid = state.unpaidOrders;
        final past = state.pastOrders;

        return Scaffold(
          backgroundColor: _bg,
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'Orders',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                                color: _textPri,
                              ),
                            ),
                            SizedBox(height: 3),
                            Text(
                              'Track, manage and reorder your meals',
                              style: TextStyle(fontSize: 13, color: _textSec),
                            ),
                          ],
                        ),
                      ),
                      // Bell icon with green dot
                      Stack(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: _card,
                              shape: BoxShape.circle,
                              border: Border.all(color: _border),
                            ),
                            child: const Icon(
                              Icons.notifications_outlined,
                              color: _textPri,
                              size: 22,
                            ),
                          ),
                          Positioned(
                            right: 8,
                            top: 8,
                            child: Container(
                              width: 9,
                              height: 9,
                              decoration: const BoxDecoration(
                                color: _green,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // ── Tab bar ──────────────────────────────────────────────────
                AnimatedSize(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                  child: _TabBar(
                    tabCtrl: _tabCtrl,
                    tabs: _orderTabs,
                    isDark: isDark,
                  ),
                ),

                const SizedBox(height: 4),

                // ── Tab bodies ────────────────────────────────────────────────
                Expanded(
                  child: TabBarView(
                    controller: _tabCtrl,
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      // ── Active tab ─────────────────────────────────────────
                      RefreshIndicator(
                        color: _green,
                        backgroundColor: _card,
                        onRefresh: _refreshOrders,
                        child: ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                          children: [
                            if (unpaid.isNotEmpty) ...[
                              const Text(
                                'Action Required',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.orange,
                                ),
                              ),
                              const SizedBox(height: 8),
                              ...unpaid.map(
                                (order) => _ActiveOrderCard(order: order),
                              ),
                              const SizedBox(height: 16),
                            ],

                            // Active orders header
                            if (active.isNotEmpty) ...[
                              const Text(
                                'Active Orders',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: _textPri,
                                ),
                              ),
                              const SizedBox(height: 12),

                              ...active.map(
                                (order) => Padding(
                                  padding: const EdgeInsets.only(bottom: 16),
                                  child: _ActiveOrderCard(order: order),
                                ),
                              ),

                              const SizedBox(height: 8),
                            ],

                            // Past orders header
                            Row(
                              children: [
                                const Text(
                                  'Past Orders',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    color: _textPri,
                                  ),
                                ),
                                const Spacer(),
                                GestureDetector(
                                  onTap: () => _tabCtrl.animateTo(1),
                                  child: const Row(
                                    children: [
                                      Text(
                                        'View all',
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: _green,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      SizedBox(width: 2),
                                      Icon(
                                        Icons.chevron_right,
                                        color: _green,
                                        size: 16,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 12),

                            ...past.map(
                              (order) => Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: _PastOrderCard(order: order),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // ── Past tab ────────────────────────────────────────────
                      RefreshIndicator(
                        onRefresh: _refreshOrders,
                        color: _green,
                        backgroundColor: _card,
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                          children: [
                            if (past.isNotEmpty) ...[
                              const Text(
                                'Past Orders',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: _textPri,
                                ),
                              ),
                              const SizedBox(height: 12),
                              ...past.map(
                                (order) => Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: _PastOrderCard(order: order),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ── Segmented tab button ───────────────────────────────────────────────────────
class _Tab extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  static const _green = Color(0xFF4CAF50);
  static const _textSec = Color(0xFF888888);

  const _Tab({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 18, color: active ? _green : _textSec),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: active ? FontWeight.w700 : FontWeight.normal,
                    color: active ? _green : _textSec,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            // Green underline
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 2,
              width: active ? 60 : 0,
              decoration: BoxDecoration(
                color: _green,
                borderRadius: BorderRadius.circular(1),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabItem {
  final IconData icon;
  final String label;

  const _TabItem({required this.icon, required this.label});
}

class _TabBar extends StatelessWidget {
  final TabController tabCtrl;
  final List<_TabItem> tabs;
  final bool isDark;

  const _TabBar({
    required this.tabCtrl,
    required this.tabs,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: isDark ? AppColors.darkSurface : Colors.white,
      child: TabBar(
        controller: tabCtrl,
        indicatorColor: AppColors.primary,
        indicatorWeight: 2.5,
        indicatorSize: TabBarIndicatorSize.tab,
        labelColor: AppColors.primary,
        unselectedLabelColor: AppColors.textGrey,
        labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
        unselectedLabelStyle: const TextStyle(fontSize: 12),
        tabs: tabs
            .map(
              (t) => Tab(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(t.icon, size: 16),
                    const SizedBox(width: 5),
                    Text(t.label),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// ACTIVE ORDER CARD
// ════════════════════════════════════════════════════════════════════════════

class _ActiveOrderCard extends StatelessWidget {
  final OrderSummaryDto order;

  static const _card = Color(0xFF1A1A1A);
  static const _border = Color(0xFF2A2A2A);
  static const _green = Color(0xFF4CAF50);
  static const _amber = Color(0xFFFFB74D);
  static const _amberBg = Color(0xFF2C2210);
  static const _blue = Color(0xFF60A5FA);
  static const _blueBg = Color(0xFF101F33);
  static const _red = Color(0xFFEF4444);
  static const _redBg = Color(0xFF2C1010);
  static const _textPri = Colors.white;
  static const _textSec = Color(0xFF888888);

  const _ActiveOrderCard({required this.order});

  // 1. Payment Needed / Unpaid States
  bool get _isAwaitingPayment =>
      order.status.toLowerCase() == 'awaiting_payment' || order.statusId == 1;

  bool get _isPaymentFailed =>
      order.status.toLowerCase() == 'payment_failed' ||
      order.status.toLowerCase() == 'failed';

  bool get _needsPayment => _isAwaitingPayment || _isPaymentFailed;

  // 2. Paid, waiting for restaurant acceptance
  bool get _isPendingRestaurantAcceptance =>
      order.status.toLowerCase() == 'pending' ||
      order.status.toLowerCase() == 'placed';

  @override
  Widget build(BuildContext context) {
    // Determine status color
    final Color statusColor;
    final String statusText;

    if (_isPaymentFailed) {
      statusColor = _red;
      statusText = 'Payment Failed';
    } else if (_isAwaitingPayment) {
      statusColor = _amber;
      statusText = 'Awaiting Payment';
    } else if (_isPendingRestaurantAcceptance) {
      statusColor = _blue;
      statusText = 'Waiting on Restaurant';
    } else {
      statusColor = _green;
      statusText = order.status;
    }

    return Container(
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _needsPayment
              ? statusColor.withOpacity(0.4)
              : (_isPendingRestaurantAcceptance
                    ? _blue.withOpacity(0.3)
                    : _border),
        ),
      ),
      child: Column(
        children: [
          // ── Top row: logo + name + status ──────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: order.restaurantImgLink.isNotNullOrEmpty
                      ? CachedNetworkImage(
                          imageUrl: order.restaurantImgLink!,
                          width: 64,
                          height: 64,
                          fit: BoxFit.cover,
                          errorWidget: (_, __, ___) =>
                              _LogoPlaceholder(name: order.restaurantName),
                        )
                      : _LogoPlaceholder(name: order.restaurantName),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.restaurantName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: _textPri,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Order ${order.orderCode}',
                        style: const TextStyle(fontSize: 12, color: _textSec),
                      ),
                      const SizedBox(height: 6),

                      // Dynamic Status Dot/Text
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: statusColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            statusText.replaceAll("_", " "),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: statusColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Active orders ETA (only when order is accepted/active)
                if (!_needsPayment && !_isPendingRestaurantAcceptance)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${order.etaMinutes} min',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: _green,
                        ),
                      ),
                      const Text(
                        'ETA',
                        style: TextStyle(fontSize: 12, color: _textSec),
                      ),
                    ],
                  ),
              ],
            ),
          ),

          // ── Middle Banner: Payment Actions vs Restaurant Acceptance vs Stepper ──
          if (_needsPayment) ...[
            Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _isPaymentFailed ? _redBg : _amberBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: statusColor.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(
                    _isPaymentFailed ? Icons.error_outline : Icons.info_outline,
                    size: 18,
                    color: statusColor,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _isPaymentFailed
                          ? 'Your payment failed. Tap below to retry payment.'
                          : 'Payment is required to place your order with the restaurant.',
                      style: TextStyle(
                        fontSize: 12,
                        color: _isPaymentFailed
                            ? const Color(0xFFFECDD3)
                            : const Color(0xFFFFE0B2),
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ] else if (_isPendingRestaurantAcceptance) ...[
            // 🔵 Info banner for Pending restaurant acceptance
            Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _blueBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _blue.withOpacity(0.3)),
              ),
              child: const Row(
                children: [
                  SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: _blue,
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Payment received! Waiting for restaurant to accept your request...',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFFBFDBFE),
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            // Stepper for accepted/in-progress orders
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: _OrderStepper(status: order.status),
            ),
          ],

          Container(
            height: 1,
            color: _border,
            margin: const EdgeInsets.symmetric(vertical: 10),
          ),

          // ── Items + total row ─────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
            child: Row(
              children: [
                const Icon(
                  Icons.shopping_bag_outlined,
                  size: 16,
                  color: _textSec,
                ),
                const SizedBox(width: 6),
                Text(
                  '${order.itemCount} item${order.itemCount > 1 ? 's' : ''}',
                  style: const TextStyle(fontSize: 13, color: _textSec),
                ),
                const Spacer(),
                Text(
                  '₦${_fmt(order.total)}',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: _textPri,
                  ),
                ),
              ],
            ),
          ),

          // ── Bottom Action Button ────────────────────────────────────────
          GestureDetector(
            onTap: () {
              if (_needsPayment) {
                context.push('/checkout/payment/${order.id}');
              }
              if (_isPendingRestaurantAcceptance) {
              } else {
                context.push('/track-order/${order.id}');
              }
            },
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              padding: const EdgeInsets.symmetric(vertical: 13),
              decoration: BoxDecoration(
                color: _needsPayment
                    ? statusColor
                    : (_isPendingRestaurantAcceptance
                          ? _blue.withOpacity(0.15)
                          : const Color(0xFF0D2B0D)),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _needsPayment
                      ? statusColor
                      : (_isPendingRestaurantAcceptance
                            ? _blue.withOpacity(0.4)
                            : _green.withOpacity(0.3)),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _needsPayment
                        ? Icons.payment_outlined
                        : (_isPendingRestaurantAcceptance
                              ? Icons.hourglass_top_rounded
                              : Icons.location_on_outlined),
                    size: 18,
                    color: _needsPayment
                        ? Colors.black
                        : (_isPendingRestaurantAcceptance ? _blue : _green),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _isPaymentFailed
                        ? 'Retry Payment'
                        : (_isAwaitingPayment
                              ? 'Complete Payment'
                              : (_isPendingRestaurantAcceptance
                                    ? 'View Order Status'
                                    : 'Track order on map')),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: _needsPayment
                          ? Colors.black
                          : (_isPendingRestaurantAcceptance ? _blue : _green),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _fmt(double v) {
    final s = v.toStringAsFixed(0);
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return buf.toString();
  }
}

// ── Order progress stepper ─────────────────────────────────────────────────────
class _OrderStepper extends StatelessWidget {
  final String status;

  static const _green = Color(0xFF4CAF50);
  static const _grey = Color(0xFF3A3A3A);
  static const _textSec = Color(0xFF888888);
  static const _textPri = Colors.white;

  const _OrderStepper({required this.status});

  @override
  Widget build(BuildContext context) {
    final currentStep = _getStepIndex(status);

    final steps = const [
      OrderStep(label: 'Accepted', icon: Icons.restaurant_outlined),
      OrderStep(label: 'Preparing', icon: Icons.lunch_dining_outlined),
      OrderStep(label: 'Ready for pickup', icon: Icons.shopping_bag_outlined),
      OrderStep(label: 'In transit', icon: Icons.delivery_dining_outlined),
      OrderStep(label: 'Delivered', icon: Icons.check_rounded),
    ];

    return Row(
      children: List.generate(steps.length * 2 - 1, (idx) {
        if (idx.isOdd) {
          final lineStep = idx ~/ 2;

          final filled = lineStep < currentStep;

          return Expanded(
            child: Container(height: 2, color: filled ? _green : _grey),
          );
        }

        final stepIndex = idx ~/ 2;

        final completed = stepIndex <= currentStep;
        final active = stepIndex == currentStep;

        final step = steps[stepIndex];

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: completed ? _green : _grey,
                shape: BoxShape.circle,
                border: active
                    ? Border.all(color: _green.withOpacity(0.4), width: 3)
                    : null,
              ),
              child: Icon(
                step.icon,
                size: 16,
                color: completed ? Colors.white : _textSec,
              ),
            ),

            const SizedBox(height: 5),

            Text(
              step.label,
              style: TextStyle(
                fontSize: 10,
                color: completed ? _textPri : _textSec,
                fontWeight: completed ? FontWeight.w600 : FontWeight.normal,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        );
      }),
    );
  }

  int _getStepIndex(String status) {
    switch (status.toLowerCase()) {
      case 'accepted':
        return 0;

      case 'preparing':
        return 1;

      case 'ready_for_pickup':
      case 'ready-for-pickup':
      case 'ready for pickup':
        return 2;

      case 'in_transit':
      case 'in-transit':
      case 'in transit':
        return 3;

      case 'delivered':
        return 4;

      default:
        return 0;
    }
  }
}

// ════════════════════════════════════════════════════════════════════════════
// PAST ORDER CARD
// ════════════════════════════════════════════════════════════════════════════

class _PastOrderCard extends StatelessWidget {
  final OrderSummaryDto order;

  const _PastOrderCard({required this.order});

  bool get _isCancelled =>
      order.status.toLowerCase() == 'cancelled' ||
      order.status.toLowerCase() == 'canceled';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final cardBg = isDark ? AppColors.darkCard : AppColors.lightCard;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textPrimary = isDark ? AppColors.textWhite : AppColors.textDark;
    final textSecondary = AppColors.textGrey;

    // Status styling
    final statusColor = _isCancelled ? AppColors.error : AppColors.success;
    final statusLabel = _isCancelled ? 'Cancelled' : 'Delivered';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          // Restaurant Logo
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: order.restaurantImgLink.isNotNullOrEmpty
                ? CachedNetworkImage(
                    imageUrl: order.restaurantImgLink!,
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) =>
                        _LogoPlaceholder(name: order.restaurantName, size: 56),
                  )
                : _LogoPlaceholder(name: order.restaurantName, size: 56),
          ),

          const SizedBox(width: 12),

          // Name + Order Code + Status / Date
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order.restaurantName,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  'Order ${order.orderCode}',
                  style: TextStyle(fontSize: 12, color: textSecondary),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      statusLabel,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: statusColor,
                      ),
                    ),
                    if (order.createdAt != null) ...[
                      Text(
                        '  •  ',
                        style: TextStyle(fontSize: 12, color: textSecondary),
                      ),
                      Text(
                        order.createdAt.readableDate,
                        // Or formatted date string
                        style: TextStyle(fontSize: 12, color: textSecondary),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          // Total + Chevron
          Row(
            children: [
              Text(
                '₦${_fmt(order.total)}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                ),
              ),
              const SizedBox(width: 2),
              Icon(Icons.chevron_right, size: 18, color: textSecondary),
            ],
          ),
        ],
      ),
    );
  }

  String _fmt(double v) {
    final s = v.toStringAsFixed(0);
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return buf.toString();
  }
}

// ── Fallback logo placeholder ──────────────────────────────────────────────────
class _LogoPlaceholder extends StatelessWidget {
  final String name;
  final double size;

  const _LogoPlaceholder({required this.name, this.size = 70});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      color: const Color(0xFF2A2A2A),
      alignment: Alignment.center,
      child: Text(
        name.isNotEmpty ? name[0].toUpperCase() : '?',
        style: TextStyle(
          fontSize: size * 0.35,
          fontWeight: FontWeight.w900,
          color: const Color(0xFF4CAF50),
        ),
      ),
    );
  }
}
