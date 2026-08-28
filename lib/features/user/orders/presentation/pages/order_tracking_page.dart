import 'dart:async';
import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:shimmer/shimmer.dart';
import 'package:uber_eats/core/theme/app_theme.dart';
import 'package:intl/intl.dart';
import 'package:uber_eats/core/utils/extension.dart';
import 'package:uber_eats/features/user/orders/data/entities/order_tracking_dto.dart';
import 'package:uber_eats/features/user/orders/presentation/bloc/order_bloc.dart';

enum TrackingStatus {
  orderPlaced, // order accepted, restaurant not yet cooking
  preparing, // restaurant is cooking — shows cooking animation
  readyForPickup, // order is done preparing - waiting for rider
  almostThere, // rider is en-route — shows live map + rider card
  delivered,
}

// class TrackingData {
//   final TrackingStatus status;
//   final String arrivalTime; // e.g. "10:15"
//   final String latestArrivalTime; // e.g. "10:40"
//   final int progressStep; // 0-4 for the step bar
//   final LatLng? riderPosition;
//   final LatLng deliveryPosition;
//   final String? riderName;
//   final String? riderPlate;
//   final String? riderVehicle;
//   final String? riderAvatarUrl;
//   final double? riderRating;
//   final int? minutesAway;
//   final String address;
//   final String deliveryType;
//   final String instructions;
//   final String serviceType;
//   final String restaurantName;
//   final List<OrderItem> items;
//   final double total;
//
//   const TrackingData({
//     required this.status,
//     required this.arrivalTime,
//     required this.latestArrivalTime,
//     required this.progressStep,
//     this.riderPosition,
//     required this.deliveryPosition,
//     this.riderName,
//     this.riderPlate,
//     this.riderVehicle,
//     this.riderAvatarUrl,
//     this.riderRating,
//     this.minutesAway,
//     required this.address,
//     required this.deliveryType,
//     required this.instructions,
//     required this.serviceType,
//     required this.restaurantName,
//     required this.items,
//     required this.total,
//   });
// }
//
// class OrderItem {
//   final int qty;
//   final String name;
//
//   const OrderItem({required this.qty, required this.name});
// }

class OrderTrackingPage extends StatefulWidget {
  final String orderId;

  const OrderTrackingPage({super.key, required this.orderId});

  @override
  State<OrderTrackingPage> createState() => _OrderTrackingPageState();
}

class _OrderTrackingPageState extends State<OrderTrackingPage> {
  // late TrackingData _data;
  //
  // final List<TrackingData> _demoStages = const [
  //   // 1. Order Placed
  //   TrackingData(
  //     status: TrackingStatus.orderPlaced,
  //     arrivalTime: '10:25',
  //     latestArrivalTime: '10:50',
  //     progressStep: 0,
  //     deliveryPosition: LatLng(37.8371, -122.2478),
  //     address: 'Bay Area, San Francisco, California, USA',
  //     deliveryType: 'Leave at door',
  //     instructions:
  //         'Please knock to let me know it has arrived and then leave it at the doorstep',
  //     serviceType: 'Standard',
  //     restaurantName: 'Subway, Warriors Arena Road',
  //     items: [OrderItem(qty: 1, name: 'Cantina Crispy Chicken')],
  //     total: 13.18,
  //   ),
  //
  //   // 2. Preparing
  //   TrackingData(
  //     status: TrackingStatus.preparing,
  //     arrivalTime: '10:20',
  //     latestArrivalTime: '10:45',
  //     progressStep: 1,
  //     deliveryPosition: LatLng(37.8371, -122.2478),
  //     address: 'Bay Area, San Francisco, California, USA',
  //     deliveryType: 'Leave at door',
  //     instructions:
  //         'Please knock to let me know it has arrived and then leave it at the doorstep',
  //     serviceType: 'Standard',
  //     restaurantName: 'Subway, Warriors Arena Road',
  //     items: [OrderItem(qty: 1, name: 'Cantina Crispy Chicken')],
  //     total: 13.18,
  //   ),
  //
  //   // 3. Ready For Pickup
  //   TrackingData(
  //     status: TrackingStatus.readyForPickup,
  //     arrivalTime: '10:15',
  //     latestArrivalTime: '10:40',
  //     progressStep: 3,
  //     riderPosition: LatLng(37.8600, -122.2750),
  //     deliveryPosition: LatLng(37.8371, -122.2478),
  //     riderName: 'Jonathan',
  //     riderPlate: '7EL005',
  //     riderVehicle: 'White Honda Civic',
  //     riderRating: 0.95,
  //     minutesAway: 2,
  //     address: 'Bay Area, San Francisco, California, USA',
  //     deliveryType: 'Leave at door',
  //     instructions:
  //         'Please knock to let me know it has arrived and then leave it at the doorstep',
  //     serviceType: 'Standard',
  //     restaurantName: 'Subway, Warriors Arena Road',
  //     items: [OrderItem(qty: 1, name: 'Cantina Crispy Chicken')],
  //     total: 13.18,
  //   ),
  //
  //   TrackingData(
  //     status: TrackingStatus.almostThere,
  //     arrivalTime: '10:12',
  //     latestArrivalTime: '10:40',
  //     progressStep: 3,
  //     riderPosition: LatLng(37.8420, -122.2520),
  //     deliveryPosition: LatLng(37.8371, -122.2478),
  //     riderName: 'Jonathan',
  //     riderPlate: '7EL005',
  //     riderVehicle: 'White Honda Civic',
  //     riderRating: 0.95,
  //     minutesAway: 2,
  //     address: 'Bay Area, San Francisco, California, USA',
  //     deliveryType: 'Leave at door',
  //     instructions:
  //         'Please knock to let me know it has arrived and then leave it at the doorstep',
  //     serviceType: 'Standard',
  //     restaurantName: 'Subway, Warriors Arena Road',
  //     items: [OrderItem(qty: 1, name: 'Cantina Crispy Chicken')],
  //     total: 13.18,
  //   ),
  //
  //   // 4. Delivered
  //   TrackingData(
  //     status: TrackingStatus.delivered,
  //     arrivalTime: '10:12',
  //     latestArrivalTime: '10:40',
  //     progressStep: 5,
  //     deliveryPosition: LatLng(37.8371, -122.2478),
  //     address: 'Bay Area, San Francisco, California, USA',
  //     deliveryType: 'Leave at door',
  //     instructions:
  //         'Please knock to let me know it has arrived and then leave it at the doorstep',
  //     serviceType: 'Standard',
  //     restaurantName: 'Subway, Warriors Arena Road',
  //     items: [OrderItem(qty: 1, name: 'Cantina Crispy Chicken')],
  //     total: 13.18,
  //   ),
  // ];

  // Timer? _simulationTimer;
  bool _itemsExpanded = false;

  // int _currentStageIndex = 0;

  @override
  void initState() {
    super.initState();
    // Simulate rider arriving after 5 seconds for demo purposes
    // _data = _demoStages[0];
    //
    // // Periodically transition to next status every 4 seconds
    // _simulationTimer = Timer.periodic(const Duration(seconds: 8), (timer) {
    //   if (!mounted) return;
    //
    //   if (_currentStageIndex < _demoStages.length - 1) {
    //     setState(() {
    //       _currentStageIndex++;
    //       _data = _demoStages[_currentStageIndex];
    //     });
    //   } else {
    //     // Stop timer once final status (Delivered) is reached
    //     timer.cancel();
    //   }
    // });

    context.read<OrderBloc>()
      ..add(SubscribeOrderTrackingEvent(widget.orderId))
      ..add(GetOrderTrackInfoEvent(widget.orderId));
  }

  @override
  void dispose() {
    // _simulationTimer?.cancel();
    super.dispose();
  }

  TrackingStatus _trackingStatusFromOrder(OrderTrackingDto? tracking) {
    if (tracking == null) {
      return TrackingStatus.orderPlaced;
    }

    print(tracking.status.toLowerCase().replaceAll('_', ' '));

    switch (tracking.status.toLowerCase().replaceAll('_', ' ')) {
      case 'pending':
      case 'awaiting payment':
      case 'order placed':
        return TrackingStatus.orderPlaced;

      case 'preparing':
        return TrackingStatus.preparing;

      case 'ready for pickup':
      case 'readyforpickup':
        return TrackingStatus.readyForPickup;

      case 'in transit':
      case 'in_transit':
      case 'out for delivery':
        return TrackingStatus.almostThere;

      case 'delivered':
        return TrackingStatus.delivered;

      default:
        return TrackingStatus.orderPlaced;
    }
  }

  String _headline(OrderTrackingDto? tracking) {
    final status = _trackingStatusFromOrder(tracking);

    return switch (status) {
      TrackingStatus.orderPlaced => 'Order placed...',
      TrackingStatus.preparing => 'Preparing your order...',
      TrackingStatus.readyForPickup => 'Rider on the Way...',
      TrackingStatus.almostThere => 'Almost there...',
      TrackingStatus.delivered => 'Delivered!',
    };
  }

  Widget _buildAnimationSection(OrderState state) {
    final tracking = state.orderTrackingDto;

    final status = _trackingStatusFromOrder(tracking);

    print(status.name);

    switch (status) {
      case TrackingStatus.orderPlaced:
        return const _OrderPlacedAnimationSection();

      case TrackingStatus.preparing:
        return const _CookingAnimationSection();

      case TrackingStatus.readyForPickup:
        return const _ReadyForPickupAnimationSection();

      case TrackingStatus.delivered:
        return const _DeliveredViewSection();

      case TrackingStatus.almostThere:
        return _buildLiveMap(state);
    }
  }

  Widget _buildLiveMap(OrderState state) {
    final tracking = state.orderTrackingDto;

    if (tracking == null) {
      return const _ReadyForPickupAnimationSection();
    }

    final latitude = tracking.riderLatitude;
    final longitude = tracking.riderLongitude;

    if (latitude == null || longitude == null) {
      return const _ReadyForPickupAnimationSection();
    }

    print("$latitude, $longitude");

    return _LiveMapSection(
      riderPosition: LatLng(latitude, longitude),
      deliveryPosition: LatLng(
        tracking.deliveryLatitude,
        tracking.deliveryLongitude,
      ),
    );
  }

  Future<void> _refreshTracking() async {
    final bloc = context.read<OrderBloc>();

    bloc.add(GetOrderTrackInfoEvent(widget.orderId));

    // Wait until the bloc finishes loading.
    await bloc.stream.firstWhere(
      (state) =>
          state.status == OrderSubmissionStatus.success ||
          state.status == OrderSubmissionStatus.failure,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final backgroundColor = isDark ? AppColors.darkBg : AppColors.lightBg;
    final textPrimary = isDark ? AppColors.textWhite : AppColors.textDark;
    final textSecondary = isDark
        ? AppColors.textGreyDark
        : AppColors.textGreyLight;

    return BlocConsumer<OrderBloc, OrderState>(
      listenWhen: (previous, current) =>
          previous.status != current.status ||
          previous.orderTrackingDto != current.orderTrackingDto,
      listener: (context, state) {
        if (state.status == OrderSubmissionStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Tracking connection failed'),
            ),
          );
        }

        if (state.orderTrackingDto != null) {
          final tracking = state.orderTrackingDto!;

          // Update other tracking information here if necessary.
        }
      },
      buildWhen: (previous, current) =>
          previous.riderLatitude != current.riderLatitude ||
          previous.riderLongitude != current.riderLongitude ||
          previous.orderTrackingDto != current.orderTrackingDto ||
          previous.status != current.status,
      builder: (context, state) {
        final tracking = state.orderTrackingDto;

        if (tracking == null) {
          if (state.status == OrderSubmissionStatus.loading ||
              state.status == OrderSubmissionStatus.pageLoading) {
            return _buildLoadingScreen(backgroundColor, isDark);
          }

          if (state.status == OrderSubmissionStatus.failure) {
            return _buildErrorScreen(
              backgroundColor: backgroundColor,
              message: state.errorMessage,
              onRetry: () {
                context.read<OrderBloc>().add(
                  GetOrderTrackInfoEvent(widget.orderId),
                );
              },
              isDark: isDark,
            );
          }
          return _buildLoadingScreen(backgroundColor, isDark);
        }
        final status = _trackingStatusFromOrder(tracking);

        // final riderPosition =
        // state.riderLatitude != null && state.riderLongitude != null
        //     ? LatLng(state.riderLatitude!, state.riderLongitude!)
        //     : null;


        print(tracking?.orderId ?? "tracking still null");

        return Scaffold(
          backgroundColor: backgroundColor,
          body: SafeArea(
            child: Column(
              children: [
                // ── App bar ──────────────────────────────────────────────────
                _AppBar(
                  onClose: () {
                    context.read<OrderBloc>().add(
                      UnsubscribeOrderTrackingEvent(widget.orderId),
                    );

                    Navigator.of(context).pop();
                  },
                ),

                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _refreshTracking,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ── Status headline + arrival time ──────────────────
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _headline(tracking),
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w900,
                                    color: textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Text(
                                      'Arriving at  ',
                                      style: TextStyle(
                                        fontSize: 15,
                                        color: textSecondary,
                                      ),
                                    ),
                                    Text(
                                      tracking?.arrivalTime ?? "",
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w900,
                                        color: textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                // Progress step bar
                                _ProgressBar(
                                  step: tracking?.progressStep ?? 0,
                                  total: 5,
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Text(
                                      'Latest arrival by ${tracking?.arrivalTime ?? ""}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: textSecondary,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Icon(
                                      Icons.info_outline_rounded,
                                      size: 14,
                                      color: textSecondary,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          // ── Map OR cooking animation ────────────────────────
                          _buildAnimationSection(state),

                          const SizedBox(height: 8),

                          // ── Rider card (only when en-route) ─────────────────
                          if (status == TrackingStatus.almostThere)
                            _RiderCard(data: tracking!),

                          _SectionDivider(backgroundColor),

                          _DeliveryDetailsSection(data: tracking!),

                          _SectionDivider(backgroundColor),

                          // ── Share this delivery ─────────────────────────────
                          _ShareSection(),

                          _SectionDivider(backgroundColor),

                          // ── Order summary ───────────────────────────────────
                          _OrderSummarySection(
                            data: tracking,
                            expanded: _itemsExpanded,
                            onToggle: () => setState(
                              () => _itemsExpanded = !_itemsExpanded,
                            ),
                          ),

                          _SectionDivider(backgroundColor),

                          // ── Invite friends ──────────────────────────────────
                          const _InviteFriendsSection(),

                          const SizedBox(height: 32),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLoadingScreen(Color backgroundColor, bool isDark) {
    final baseColor = isDark ? const Color(0xFF2A2A2A) : Colors.grey.shade300;
    final highlightColor = isDark
        ? const Color(0xFF3A3A3A)
        : Colors.grey.shade100;

    Widget _box(double height, double width, {double radius = 4}) {
      return Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(radius),
        ),
      );
    }

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            _AppBar(
              onClose: () {
                context.read<OrderBloc>().add(
                  UnsubscribeOrderTrackingEvent(widget.orderId),
                );
                Navigator.of(context).pop();
              },
            ),
            Expanded(
              child: Shimmer.fromColors(
                baseColor: baseColor,
                highlightColor: highlightColor,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _box(28, 220), // "Preparing your order…"
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                _box(16, 80), // "Arriving at"
                                const SizedBox(width: 4),
                                _box(16, 60), // time value
                              ],
                            ),
                            const SizedBox(height: 10),
                            _box(8, double.infinity, radius: 4), // progress bar
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                _box(12, 180), // "Latest arrival by…"
                                const SizedBox(width: 4),
                                _box(14, 14, radius: 7), // info icon
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 8),

                      // ── Map / Animation section ───────────────────────────
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: _box(280, double.infinity, radius: 16),
                      ),

                      const SizedBox(height: 16),

                      // ── Rider card ────────────────────────────────────────
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Container(
                          height: 88,
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              _box(48, 48, radius: 24), // avatar
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _box(16, 120), // rider name
                                    const SizedBox(height: 8),
                                    _box(14, 180), // vehicle / plate
                                  ],
                                ),
                              ),
                              _box(40, 40, radius: 20), // call/chat icon
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // ── Divider ─────────────────────────────────────────
                      _box(8, double.infinity),

                      // ── Delivery details ──────────────────────────────────
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _box(16, 140), // section title
                            const SizedBox(height: 12),
                            _box(14, double.infinity), // address line 1
                            const SizedBox(height: 8),
                            _box(14, 200), // address line 2
                          ],
                        ),
                      ),

                      // ── Divider ─────────────────────────────────────────
                      _box(8, double.infinity),

                      // ── Share section ─────────────────────────────────────
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            _box(40, 40, radius: 20), // share icon
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _box(14, 160), // "Share this delivery"
                                  const SizedBox(height: 6),
                                  _box(12, 220), // subtitle
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      // ── Divider ─────────────────────────────────────────
                      _box(8, double.infinity),

                      // ── Order summary ─────────────────────────────────────
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _box(16, 100), // "Order summary"
                                _box(16, 16, radius: 8), // chevron
                              ],
                            ),
                            const SizedBox(height: 12),
                            ...List.generate(
                              3,
                              (index) => Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    _box(14, 140), // item name
                                    _box(14, 50), // price
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // ── Divider ─────────────────────────────────────────
                      _box(8, double.infinity),

                      // ── Invite friends ────────────────────────────────────
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: _box(80, double.infinity, radius: 12),
                      ),

                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorScreen({
    required Color backgroundColor,
    required String? message,
    required VoidCallback onRetry,
    required bool isDark,
  }) {
    final textPrimary = isDark ? AppColors.textWhite : AppColors.textDark;
    final textSecondary = isDark
        ? AppColors.textGreyDark
        : AppColors.textGreyLight;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            _AppBar(onClose: () => Navigator.of(context).pop()),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline_rounded,
                      size: 64,
                      color: AppColors.error,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Something went wrong',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      message ??
                          'We couldn\'t load your tracking details.\nPlease try again.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.4,
                        color: textSecondary,
                      ),
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: onRetry,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          'Retry',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// APP BAR  ×  Share  Help
// ════════════════════════════════════════════════════════════════════════════

class _AppBar extends StatelessWidget {
  final VoidCallback onClose;

  const _AppBar({required this.onClose});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final appBarColor = isDark ? AppColors.darkBg : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textPrimary = isDark ? AppColors.textWhite : AppColors.textDark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: onClose,
            child: Icon(Icons.close_rounded, size: 24, color: appBarColor),
          ),
          const Spacer(),
          // Share icon button
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              border: Border.all(color: borderColor),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(Icons.ios_share_rounded, size: 16, color: textPrimary),
          ),
          const SizedBox(width: 8),
          // Help pill button
          GestureDetector(
            onTap: () {},
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
              decoration: BoxDecoration(
                border: Border.all(color: borderColor),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Help',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: textPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  final int step, total;

  const _ProgressBar({required this.step, required this.total});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(total, (i) {
        final filled = i < step;
        return Expanded(
          child: Container(
            height: 4,
            margin: EdgeInsets.only(right: i < total - 1 ? 3 : 0),
            decoration: BoxDecoration(
              color: filled ? AppColors.primary : const Color(0xFFE0E0E0),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        );
      }),
    );
  }
}

class _CookingAnimationSection extends StatefulWidget {
  const _CookingAnimationSection();

  @override
  State<_CookingAnimationSection> createState() =>
      _CookingAnimationSectionState();
}

class _CookingAnimationSectionState extends State<_CookingAnimationSection>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _tilt;
  late Animation<double> _bob;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _tilt = Tween<double>(
      begin: -0.1,
      end: 0.15,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
    _bob = Tween<double>(
      begin: 0,
      end: -8,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 220,
      color: const Color(0xFFF5F5F5),
      child: Center(
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (_, __) => Transform.translate(
            offset: Offset(0, _bob.value),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Pot body
                const _PotSvg(),
                // Condiment shaker tilting
                Positioned(
                  top: 20,
                  right: 60,
                  child: Transform.rotate(
                    angle: _tilt.value,
                    alignment: Alignment.bottomCenter,
                    child: const _ShakerSvg(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Simple pot drawn with Flutter primitives
class _PotSvg extends StatelessWidget {
  const _PotSvg();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 120,
      height: 120,
      child: CustomPaint(painter: _PotPainter()),
    );
  }
}

class _PotPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final grey = const Color(0xFFBBBBBB);
    final dkGrey = Paint()..color = const Color(0xFF888888);
    final yellow = const Color(0xFFFDD835);
    final brown = const Color(0xFF6D4C41);

    // Pot body
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(20, 50, 80, 60),
        const Radius.circular(8),
      ),
      Paint()..color = grey,
    );

    // Pot rim
    canvas.drawRect(Rect.fromLTWH(15, 46, 90, 8), dkGrey);

    // Handles
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 54, 18, 10),
        const Radius.circular(5),
      ),
      dkGrey,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(102, 54, 18, 10),
        const Radius.circular(5),
      ),
      dkGrey,
    );

    final noodlePaint = Paint()
      ..color = yellow
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    final path = ui.Path()
      ..moveTo(35, 68)
      ..cubicTo(45, 60, 55, 76, 65, 68)
      ..cubicTo(75, 60, 85, 76, 95, 68);
    canvas.drawPath(path, noodlePaint);

    // Wooden spoon handle
    final spoon = Paint()
      ..color = brown
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(70, 20), const Offset(60, 55), spoon);
  }

  @override
  bool shouldRepaint(_) => false;
}

// Condiment shaker
class _ShakerSvg extends StatelessWidget {
  const _ShakerSvg();

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 28,
    height: 55,
    child: CustomPaint(painter: _ShakerPainter()),
  );
}

class _ShakerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final body = Paint()..color = const Color(0xFF795548);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(4, 10, 20, 40),
        const Radius.circular(4),
      ),
      body,
    );

    // Cap
    final cap = Paint()..color = const Color(0xFF5D4037);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(2, 0, 24, 14),
        const Radius.circular(4),
      ),
      cap,
    );

    // Shake dots
    final dot = Paint()..color = Colors.white.withOpacity(0.7);
    canvas.drawCircle(const Offset(10, 7), 2, dot);
    canvas.drawCircle(const Offset(18, 5), 2, dot);
    canvas.drawCircle(const Offset(14, 10), 1.5, dot);
  }

  @override
  bool shouldRepaint(_) => false;
}

// ════════════════════════════════════════════════════════════════════════════
// LIVE MAP SECTION — "Almost there" state
// ════════════════════════════════════════════════════════════════════════════

class _LiveMapSection extends StatefulWidget {
  final LatLng riderPosition;
  final LatLng deliveryPosition;
  final int? minutesAway;

  const _LiveMapSection({
    required this.riderPosition,
    required this.deliveryPosition,
    this.minutesAway,
  });

  @override
  State<_LiveMapSection> createState() => _LiveMapSectionState();
}

class _LiveMapSectionState extends State<_LiveMapSection>
    with SingleTickerProviderStateMixin {
  final MapController _mapCtrl = MapController();
  final Dio dio = Dio();

  late AnimationController _pulseCtrl;
  late Animation<double> _pulse;

  late LatLng _riderPos;

  List<LatLng> _routePoints = [];

  bool _loadingRoute = false;

  @override
  void initState() {
    super.initState();

    _riderPos = widget.riderPosition;

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _pulse = Tween<double>(
      begin: 0.4,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));

    _loadRoute();
  }

  @override
  void didUpdateWidget(covariant _LiveMapSection oldWidget) {
    super.didUpdateWidget(oldWidget);

    final newRiderPosition = widget.riderPosition;

    if (newRiderPosition != null && newRiderPosition != _riderPos) {
      _riderPos = newRiderPosition;
      _loadRoute();
    }
  }

  Future<void> _loadRoute() async {
    if (_loadingRoute) return;

    final destination = widget.deliveryPosition;

    setState(() {
      _loadingRoute = true;
    });

    try {
      final route = await _fetchRoute(
        start: _riderPos,
        destination: destination,
      );

      if (!mounted) return;

      setState(() {
        _routePoints = route;
      });

      _fitRoute();
    } catch (e) {
      debugPrint('Failed to load route: $e');

      if (!mounted) return;

      setState(() {
        // Fallback to straight line.
        _routePoints = [_riderPos, destination];
      });
    } finally {
      if (mounted) {
        setState(() {
          _loadingRoute = false;
        });
      }
    }
  }

  Future<List<LatLng>> _fetchRoute({
    required LatLng start,
    required LatLng destination,
  }) async {
    final response = await dio.get(
      'https://router.project-osrm.org/route/v1/driving/'
      '${start.longitude},${start.latitude};'
      '${destination.longitude},${destination.latitude}',
      queryParameters: {'overview': 'full', 'geometries': 'geojson'},
    );

    if (response.statusCode != 200) {
      throw Exception('Routing failed: ${response.statusCode}');
    }

    final data = response.data;

    if (data['code'] != 'Ok') {
      throw Exception('OSRM routing failed: ${data['code']}');
    }

    final coordinates = data['routes'][0]['geometry']['coordinates'] as List;

    return coordinates
        .map<LatLng>(
          (coordinate) => LatLng(
            (coordinate[1] as num).toDouble(),
            (coordinate[0] as num).toDouble(),
          ),
        )
        .toList();
  }

  void _fitRoute() {
    if (_routePoints.isEmpty) return;

    final bounds = LatLngBounds.fromPoints(_routePoints);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      _mapCtrl.fitCamera(
        CameraFit.bounds(bounds: bounds, padding: const EdgeInsets.all(50)),
      );
    });
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _mapCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final destination = widget.deliveryPosition;

    return SizedBox(
      height: 230,
      child: FlutterMap(
        mapController: _mapCtrl,
        options: MapOptions(
          initialCenter: LatLng(
            (_riderPos.latitude + destination.latitude) / 2,
            (_riderPos.longitude + destination.longitude) / 2,
          ),
          initialZoom: 13.5,
          interactionOptions: const InteractionOptions(
            flags:
                InteractiveFlag.pinchZoom |
                InteractiveFlag.drag |
                InteractiveFlag.doubleTapZoom,
          ),
        ),
        children: [
          TileLayer(
            urlTemplate:
                'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png',
            subdomains: const ['a', 'b', 'c', 'd'],
            userAgentPackageName: 'com.example.app',
            retinaMode: true,
          ),

          // Actual road route
          if (_routePoints.length >= 2)
            PolylineLayer(
              polylines: [
                Polyline(
                  points: _routePoints,
                  color: AppColors.primary,
                  strokeWidth: 5,
                  pattern: StrokePattern.dashed(segments: const [12, 6]),
                ),
              ],
            ),

          // Destination
          MarkerLayer(
            markers: [
              Marker(
                point: destination,
                width: 40,
                height: 46,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: const BoxDecoration(
                        color: Color(0xFF1A1A1A),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.home_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                    CustomPaint(
                      size: const Size(10, 7),
                      painter: _PinTailPainter(color: const Color(0xFF1A1A1A)),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Rider pulse
          AnimatedBuilder(
            animation: _pulse,
            builder: (_, __) {
              return CircleLayer(
                circles: [
                  CircleMarker(
                    point: _riderPos,
                    radius: 22 + (_pulse.value * 16),
                    color: Colors.green.withOpacity(0.06 * _pulse.value),
                    borderColor: Colors.green.withOpacity(0.3 * _pulse.value),
                    borderStrokeWidth: 1.5,
                    useRadiusInMeter: false,
                  ),
                ],
              );
            },
          ),

          // Rider
          MarkerLayer(
            markers: [
              Marker(
                point: _riderPos,
                width: 46,
                height: 46,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.green.withOpacity(0.4),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.navigation_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ),
            ],
          ),

          // ETA
          if (widget.minutesAway != null)
            MarkerLayer(
              markers: [
                Marker(
                  point: LatLng(
                    _riderPos.latitude + 0.008,
                    _riderPos.longitude - 0.010,
                  ),
                  width: 130,
                  height: 36,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: Text(
                      '${widget.minutesAway} Minute'
                      '${widget.minutesAway == 1 ? '' : 's'} away',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                  ),
                ),
              ],
            ),

          if (_loadingRoute) const RichAttributionWidget(attributions: []),
        ],
      ),
    );
  }
}

class _PinTailPainter extends CustomPainter {
  final Color color;

  const _PinTailPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      ui.Path()
        ..moveTo(0, 0)
        ..lineTo(size.width / 2, size.height)
        ..lineTo(size.width, 0)
        ..close(),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_) => false;
}

// ════════════════════════════════════════════════════════════════════════════
// RIDER CARD
// ════════════════════════════════════════════════════════════════════════════

class _RiderCard extends StatelessWidget {
  final OrderTrackingDto data;

  const _RiderCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final cardColor = isDark ? AppColors.darkCard : AppColors.lightCard;
    final textPrimary = isDark ? AppColors.textWhite : AppColors.textDark;
    final textSecondary = isDark
        ? AppColors.textGreyDark
        : AppColors.textGreyLight;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
      child: Column(
        children: [
          // Avatar + name + plate + vehicle row
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Avatar
              ClipOval(
                child: data.riderImg.isNotNullOrEmpty
                    ? CachedNetworkImage(
                        imageUrl: data.riderImg ?? "https://plus.unsplash.com/premium_vector-1780412293228-47d963476faf?q=80&w=2360&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D",
                        width: 52,
                        height: 52,
                        fit: BoxFit.cover,
                      )
                    : Container(
                        width: 52,
                        height: 52,
                        color: cardColor,
                        child: Icon(
                          Icons.person_rounded,
                          size: 28,
                          color: textSecondary,
                        ),
                      ),
              ),
              const SizedBox(width: 10),

              // Car icon
              Container(
                width: 56,
                height: 36,
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.directions_car_rounded,
                  color: textPrimary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),

              // Name + plate + vehicle
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        // Online dot
                        Container(
                          width: 10,
                          height: 10,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          data.riderName ?? '',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                        Text('  •  ', style: TextStyle(color: textSecondary)),
                        Text(
                          data.riderPlate ?? '',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: textSecondary,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      data.riderVehicle ?? '',
                      style: TextStyle(fontSize: 12, color: textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Rating
          if (data.riderRating != null) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                const SizedBox(width: 64), // align with name column
                Text(
                  '${(data.riderRating! * 100).toStringAsFixed(0)}%',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: textSecondary,
                  ),
                ),
                const SizedBox(width: 2),
                Icon(Icons.thumb_up_rounded, size: 13, color: textSecondary),
              ],
            ),
          ],

          const SizedBox(height: 14),

          // Action buttons: Call | Send a message | Tip
          Row(
            children: [
              // Call
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  border: Border.all(color: cardColor),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Icon(
                  Icons.phone_outlined,
                  size: 20,
                  color: textSecondary,
                ),
              ),
              const SizedBox(width: 8),
              // Send a message
              Expanded(
                child: GestureDetector(
                  onTap: () {},
                  child: Container(
                    height: 44,
                    decoration: BoxDecoration(
                      border: Border.all(color: cardColor),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Send a message',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Tip
              GestureDetector(
                onTap: () {},
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    border: Border.all(color: cardColor),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.add_circle_outline_rounded,
                        size: 16,
                        color: textSecondary,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Tip',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// DELIVERY DETAILS SECTION
// ════════════════════════════════════════════════════════════════════════════

class _DeliveryDetailsSection extends StatelessWidget {
  final OrderTrackingDto data;

  const _DeliveryDetailsSection({required this.data});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final textPrimary = isDark ? AppColors.textWhite : AppColors.textDark;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Delivery details',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          _DetailRow(label: 'Address', value: data.deliveryAddress),
          _DetailRow(label: 'Type', value: data.deliveryType),
          _DetailRow(label: 'Instructions', value: data.instructions),
          _DetailRow(label: 'Service', value: data.serviceType, isLast: true),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label, value;
  final bool isLast;

  const _DetailRow({
    required this.label,
    required this.value,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final textPrimary = isDark ? AppColors.textWhite : AppColors.textDark;
    final textSecondary = isDark
        ? AppColors.textGreyDark
        : AppColors.textGreyLight;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 12, color: textPrimary)),
        const SizedBox(height: 2),
        Text(value, style: TextStyle(fontSize: 14, color: textPrimary)),
        if (!isLast) ...[
          const SizedBox(height: 10),
          Container(height: 1, color: textSecondary),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// SHARE SECTION
// ════════════════════════════════════════════════════════════════════════════

class _ShareSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final textPrimary = isDark ? AppColors.textWhite : AppColors.textDark;
    final textSecondary = isDark
        ? AppColors.textGreyDark
        : AppColors.textGreyLight;
    final cardColor = isDark ? AppColors.darkCard : AppColors.lightCard;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Share this delivery',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: textPrimary,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Let someone follow along',
                  style: TextStyle(fontSize: 12, color: textPrimary),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () {},
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Row(
                children: [
                  Icon(Icons.ios_share_rounded, size: 16, color: textSecondary),
                  SizedBox(width: 6),
                  Text(
                    'Share',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: textSecondary,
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
}

// ════════════════════════════════════════════════════════════════════════════
// ORDER SUMMARY SECTION
// ════════════════════════════════════════════════════════════════════════════

class _OrderSummarySection extends StatelessWidget {
  final OrderTrackingDto data;
  final bool expanded;
  final VoidCallback onToggle;

  const _OrderSummarySection({
    required this.data,
    required this.expanded,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final textPrimary = isDark ? AppColors.textWhite : AppColors.textDark;
    final textSecondary = isDark
        ? AppColors.textGreyDark
        : AppColors.textGreyLight;
    final cardColor = isDark ? AppColors.darkCard : AppColors.lightCard;
    final bgColor = isDark ? AppColors.darkBg : AppColors.lightSurface;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Order summary',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: textPrimary,
                      ),
                    ),
                    Text(
                      data.restaurantName,
                      style: TextStyle(fontSize: 12, color: textSecondary),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () {},
                child: const Text(
                  'view receipt',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Item rows
          ...data.items
              .take(expanded ? data.items.length : 1)
              .map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          border: Border.all(color: cardColor),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '${item.qty}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        item.name,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

          // Show more toggle
          if (data.items.length > 1)
            GestureDetector(
              onTap: onToggle,
              child: Row(
                children: [
                  Text(
                    expanded ? 'Show less' : 'Show more',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: textPrimary,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    expanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    size: 18,
                    color: textPrimary,
                  ),
                ],
              ),
            ),

          const SizedBox(height: 12),
          Container(height: 1, color: bgColor),
          const SizedBox(height: 10),

          // Total
          Row(
            children: [
              Text(
                'Total',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                ),
              ),
              const Spacer(),
              Text(
                NumberFormat.currency(
                  locale: 'en_NG',
                  symbol: '₦',
                  decimalDigits: 2,
                ).format(data.total),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// INVITE FRIENDS SECTION
// ════════════════════════════════════════════════════════════════════════════

class _InviteFriendsSection extends StatelessWidget {
  const _InviteFriendsSection();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? AppColors.textWhite : AppColors.textDark;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Invite friends',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              // Burger emoji illustration
              Text('🍔', style: TextStyle(fontSize: 36)),
              const SizedBox(width: 14),
              Expanded(
                child: GestureDetector(
                  onTap: () {},
                  child: Text(
                    'Invite a friend, get 5% off',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OrderPlacedAnimationSection extends StatefulWidget {
  const _OrderPlacedAnimationSection();

  @override
  State<_OrderPlacedAnimationSection> createState() =>
      _OrderPlacedAnimationSectionState();
}

class _OrderPlacedAnimationSectionState
    extends State<_OrderPlacedAnimationSection>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;
  late Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _scale = Tween<double>(
      begin: 0.92,
      end: 1.08,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
    _pulse = Tween<double>(
      begin: 0.3,
      end: 0.8,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkCard : AppColors.lightCard;

    final textPrimary = isDark ? AppColors.textWhite : AppColors.textDark;

    return Container(
      width: double.infinity,
      height: 220,
      color: bg,
      child: Center(
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (_, __) => Stack(
            alignment: Alignment.center,
            children: [
              // Ripple effect
              Container(
                width: 140 * _scale.value,
                height: 140 * _scale.value,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary.withOpacity(0.15 * _pulse.value),
                ),
              ),
              Container(
                width: 100 * _scale.value,
                height: 100 * _scale.value,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary.withOpacity(0.25 * _pulse.value),
                ),
              ),
              // Main Icon Container
              Container(
                width: 72,
                height: 72,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary,
                ),
                child: Icon(
                  Icons.receipt_long_rounded,
                  size: 36,
                  color: textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DeliveredViewSection extends StatelessWidget {
  const _DeliveredViewSection();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkCard : AppColors.lightCard;
    final textPrimary = isDark ? AppColors.textWhite : AppColors.textDark;
    final textSecondary = isDark
        ? AppColors.textGreyDark
        : AppColors.textGreyLight;

    return Container(
      width: double.infinity,
      height: 220,
      color: bg,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.success.withOpacity(0.15),
              border: Border.all(color: AppColors.success, width: 2),
            ),
            child: const Icon(
              Icons.check_circle_rounded,
              size: 48,
              color: AppColors.success,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Enjoy your meal!',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Your order has been safely delivered.',
            style: TextStyle(fontSize: 13, color: textSecondary),
          ),
        ],
      ),
    );
  }
}

class _ReadyForPickupAnimationSection extends StatefulWidget {
  const _ReadyForPickupAnimationSection();

  @override
  State<_ReadyForPickupAnimationSection> createState() =>
      _ReadyForPickupAnimationSectionState();
}

class _ReadyForPickupAnimationSectionState
    extends State<_ReadyForPickupAnimationSection>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _bounce;
  late Animation<double> _glow;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _bounce = Tween<double>(
      begin: 0,
      end: -10,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));

    _glow = Tween<double>(
      begin: 0.2,
      end: 0.6,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkCard : AppColors.lightCard;
    final textPrimary = isDark ? AppColors.textWhite : AppColors.textDark;
    final textSecondary = isDark
        ? AppColors.textGreyDark
        : AppColors.textGreyLight;

    return Container(
      width: double.infinity,
      height: 220,
      color: bg,
      child: Center(
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (_, __) => Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  // Outer Pulsing Aura
                  Container(
                    width: 110,
                    height: 110,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primary.withOpacity(_glow.value * 0.3),
                    ),
                  ),

                  // Bouncing Pickup Bag Icon
                  Transform.translate(
                    offset: Offset(0, _bounce.value),
                    child: Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primary,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.4),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.shopping_bag_rounded,
                        size: 38,
                        color: Colors.white,
                      ),
                    ),
                  ),

                  // Ready Alert Badge
                  Positioned(
                    top: 4,
                    right: 4,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppColors.success,
                        shape: BoxShape.circle,
                        border: Border.all(color: bg, width: 2.5),
                      ),
                      child: const Icon(
                        Icons.done_rounded,
                        size: 14,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                'Your order is packed and waiting!',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Head over to the counter for pickup',
                style: TextStyle(fontSize: 12, color: textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Shared divider ─────────────────────────────────────────────────────────────
class _SectionDivider extends StatelessWidget {
  final Color lineColor;

  const _SectionDivider(this.lineColor);

  @override
  Widget build(BuildContext context) => Container(height: 8, color: lineColor);
}
