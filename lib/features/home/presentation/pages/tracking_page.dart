import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
// import 'package:flutter_map_cancellable_tile_provider/flutter_map_cancellable_tile_provider.dart';
import 'package:latlong2/latlong.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';

class TrackingPage extends StatefulWidget {
  const TrackingPage({super.key});
  @override
  State<TrackingPage> createState() => _TrackingPageState();
}

class _TrackingPageState extends State<TrackingPage>
    with TickerProviderStateMixin {
  final MapController _mapController = MapController();

  // Naperville, IL coordinates
  static const LatLng _restaurant = LatLng(41.7732, -88.1470);
  static const LatLng _customer   = LatLng(41.7852, -88.1520);
  LatLng _riderPos                = const LatLng(41.7780, -88.1490);

  int    _currentStep = 0;
  int    _eta         = 23;
  double _riderBearing = 0;

  Timer? _moveTimer;
  Timer? _etaTimer;

  late AnimationController _pulseCtrl;
  late Animation<double>   _pulse;

  final List<_Step> _steps = [
    _Step(icon: Icons.receipt_outlined,        label: 'Order accepted',   time: '06:20 PM', done: true),
    _Step(icon: Icons.restaurant_outlined,     label: 'Cooking food',     time: '06:25 PM', done: true),
    _Step(icon: Icons.delivery_dining_outlined,label: "Food's on the way",time: '06:40 PM', done: false),
    _Step(icon: Icons.home_outlined,           label: 'Delivered to you', time: '06:50 PM', done: false),
  ];

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))
      ..repeat(reverse: true);
    _pulse = Tween<double>(begin: 0.4, end: 1.0).animate(
        CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
    _startSimulation();
  }

  void _startSimulation() {
    _moveTimer = Timer.periodic(const Duration(milliseconds: 2500), (_) {
      if (!mounted) return;
      final newLat = _riderPos.latitude  + (_customer.latitude  - _riderPos.latitude)  * 0.06;
      final newLng = _riderPos.longitude + (_customer.longitude - _riderPos.longitude) * 0.06;
      final bearing = math.atan2(newLng - _riderPos.longitude, newLat - _riderPos.latitude);
      setState(() {
        _riderBearing = bearing;
        _riderPos = LatLng(newLat, newLng);
        if (_currentStep < _steps.length - 1) _currentStep++;
      });
      _mapController.move(_riderPos, _mapController.camera.zoom);
    });

    _etaTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted) return;
      setState(() { if (_eta > 0) _eta--; });
    });
  }

  @override
  void dispose() {
    _moveTimer?.cancel();
    _etaTimer?.cancel();
    _pulseCtrl.dispose();
    _mapController.dispose();
    super.dispose();
  }

  String get _statusLabel => switch (_currentStep) {
    0 => 'Order Accepted',  1 => 'Cooking food',
    2 => 'Delivery',        _ => 'Delivered! 🎉',
  };

  String get _statusSub => switch (_currentStep) {
    0 => 'Restaurant received your order',
    1 => 'Preparing your delicious meal',
    2 => 'The courier is on the way',
    _ => 'Enjoy your meal!',
  };

  List<LatLng> get _fullRoute {
    final midLat = (_restaurant.latitude  + _customer.latitude)  / 2 + 0.004;
    final midLng = (_restaurant.longitude + _customer.longitude) / 2 - 0.002;
    return [_restaurant, LatLng(midLat, midLng), _customer];
  }

  @override
  Widget build(BuildContext context) {
    final size   = MediaQuery.of(context).size;
    final bottom = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: Stack(children: [

        // ── Flutter Map ──────────────────────────────────────────────────
        Positioned(
          top: 0, left: 0, right: 0,
          height: size.height * 0.56,
          child: FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: const LatLng(41.7800, -88.1495),
              initialZoom: 14.2,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.pinchZoom | InteractiveFlag.drag,
              ),
            ),
            children: [

              // CartoDB dark tiles — no API key required
              TileLayer(
                urlTemplate: 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png',
                subdomains: const ['a', 'b', 'c', 'd'],
                userAgentPackageName: 'com.example.uber_eats_clone',
                retinaMode: true,
              ),

              // Full route — subtle grey dashes
              PolylineLayer(polylines: [
                Polyline(
                  points: _fullRoute,
                  color: Colors.white12,
                  strokeWidth: 3,
                  pattern: StrokePattern.dashed(segments: [10, 6]),
                ),
              ]),

              // Remaining route ahead — green dashes
              PolylineLayer(polylines: [
                Polyline(
                  points: [_riderPos, _customer],
                  color: AppColors.primary,
                  strokeWidth: 4,
                  pattern: StrokePattern.dashed(segments: [14, 7]),
                ),
              ]),

              // Restaurant pin
              MarkerLayer(markers: [
                Marker(
                  point: _restaurant,
                  width: 40, height: 46,
                  child: _MapPin(icon: Icons.storefront_rounded, color: const Color(0xFF4CAF50)),
                ),
              ]),

              // Customer / destination pin
              MarkerLayer(markers: [
                Marker(
                  point: _customer,
                  width: 40, height: 46,
                  child: _MapPin(icon: Icons.home_rounded, color: const Color(0xFF2196F3)),
                ),
              ]),

              // Rider pulse rings
              AnimatedBuilder(
                animation: _pulse,
                builder: (_, __) => CircleLayer(circles: [
                  CircleMarker(
                    point: _riderPos,
                    radius: 26 + (_pulse.value * 20),
                    color: AppColors.primary.withOpacity(0.05 * _pulse.value),
                    borderColor: AppColors.primary.withOpacity(0.30 * _pulse.value),
                    borderStrokeWidth: 1.5,
                    useRadiusInMeter: false,
                  ),
                  CircleMarker(
                    point: _riderPos,
                    radius: 13,
                    color: AppColors.primary.withOpacity(0.18),
                    borderColor: AppColors.primary,
                    borderStrokeWidth: 2,
                    useRadiusInMeter: false,
                  ),
                ]),
              ),

              // Rider arrow marker (rotates with movement)
              MarkerLayer(markers: [
                Marker(
                  point: _riderPos,
                  width: 44, height: 44,
                  child: Transform.rotate(
                    angle: _riderBearing,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.55),
                            blurRadius: 12, spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: const Icon(Icons.navigation_rounded,
                          color: Colors.black, size: 22),
                    ),
                  ),
                ),
              ]),

            ],
          ),
        ),

        // Top fade
        Positioned(
          top: 0, left: 0, right: 0,
          height: MediaQuery.of(context).padding.top + 68,
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter, end: Alignment.bottomCenter,
                colors: [Colors.black54, Colors.transparent],
              ),
            ),
          ),
        ),

        // AppBar overlay
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(children: [
              _CircleBtn(onTap: () => context.pop(),
                  child: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 16)),
              const Expanded(child: Center(
                child: Text('Tracking',
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
              )),
              _CircleBtn(onTap: () {},
                  child: const Icon(Icons.notifications_outlined, color: Colors.white, size: 18)),
            ]),
          ),
        ),

        // Bottom sheet
        Positioned(
          bottom: 0, left: 0, right: 0,
          child: Container(
            decoration: const BoxDecoration(
              color: AppColors.darkBg,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const SizedBox(height: 10),
              Container(width: 40, height: 4,
                  decoration: BoxDecoration(color: AppColors.darkBorder, borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 16),

              // ETA + status card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Row(children: [
                    AnimatedBuilder(
                      animation: _pulse,
                      builder: (_, __) => Container(
                        width: 58, height: 58,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withOpacity(0.6 + 0.4 * _pulse.value),
                            width: 3,
                          ),
                          color: Colors.white.withOpacity(0.12 * _pulse.value),
                        ),
                        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Text('$_eta', style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 18, height: 1)),
                          const Text('min', style: TextStyle(color: Colors.black87, fontSize: 10, height: 1.2)),
                        ]),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(_statusLabel, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w800, fontSize: 17)),
                      const SizedBox(height: 2),
                      Text(_statusSub, style: const TextStyle(color: Colors.black87, fontSize: 12)),
                    ])),
                    const Icon(Icons.delivery_dining_rounded, color: Colors.black87, size: 38),
                  ]),
                ),
              ),
              const SizedBox(height: 12),

              // Rider card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(color: AppColors.darkCard, borderRadius: BorderRadius.circular(18)),
                  child: Row(children: [
                    Container(
                      width: 44, height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.primary, shape: BoxShape.circle,
                        border: Border.all(color: AppColors.primary.withOpacity(0.4), width: 2),
                      ),
                      child: const Center(child: Text('R',
                          style: TextStyle(color: Colors.black, fontSize: 20, fontWeight: FontWeight.bold))),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('Robert Fox', style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white, fontSize: 15)),
                      Row(children: [
                        const Text('Rider  ', style: TextStyle(color: AppColors.textGrey, fontSize: 12)),
                        const Icon(Icons.star_rounded, color: AppColors.primary, size: 14),
                        const Text(' 4.6', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 12)),
                      ]),
                    ])),
                    Row(children: [
                      _ActionBtn(icon: Icons.phone_outlined, onTap: () {}),
                      const SizedBox(width: 8),
                      _ActionBtn(icon: Icons.message_outlined, color: AppColors.primary, iconColor: Colors.black, onTap: () {}),
                    ]),
                  ]),
                ),
              ),
              const SizedBox(height: 14),

              // Timeline
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(children: List.generate(_steps.length, (i) => _TimelineRow(
                  step: _steps[i],
                  isDone: i < _currentStep || _steps[i].done,
                  isActive: i == _currentStep,
                  isLast: i == _steps.length - 1,
                ))),
              ),

              SizedBox(height: bottom + 16),
            ]),
          ),
        ),
      ]),
    );
  }
}

// ── Map pin ────────────────────────────────────────────────────────────────────
class _MapPin extends StatelessWidget {
  final IconData icon;
  final Color color;
  const _MapPin({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Container(
        width: 34, height: 34,
        decoration: BoxDecoration(
          color: color, shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: color.withOpacity(0.5), blurRadius: 8)],
        ),
        child: Icon(icon, color: Colors.white, size: 17),
      ),
      CustomPaint(size: const Size(10, 7), painter: _TailPainter(color: color)),
    ]);
  }
}

class _TailPainter extends CustomPainter {
  final Color color;
  const _TailPainter({required this.color});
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
  @override bool shouldRepaint(_) => false;
}

// ── Buttons ────────────────────────────────────────────────────────────────────
class _CircleBtn extends StatelessWidget {
  final VoidCallback onTap;
  final Widget child;
  const _CircleBtn({required this.onTap, required this.child});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 36, height: 36,
      decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
      child: Center(child: child),
    ),
  );
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final Color? color, iconColor;
  final VoidCallback onTap;
  const _ActionBtn({required this.icon, required this.onTap, this.color, this.iconColor});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 36, height: 36,
      decoration: BoxDecoration(color: color ?? AppColors.darkSurface, shape: BoxShape.circle),
      child: Icon(icon, size: 17, color: iconColor ?? Colors.white),
    ),
  );
}

// ── Step data ──────────────────────────────────────────────────────────────────
class _Step {
  final IconData icon;
  final String   label, time;
  final bool     done;
  const _Step({required this.icon, required this.label, required this.time, required this.done});
}

// ── Timeline row ───────────────────────────────────────────────────────────────
class _TimelineRow extends StatelessWidget {
  final _Step step;
  final bool  isDone, isActive, isLast;
  const _TimelineRow({required this.step, required this.isDone, required this.isActive, required this.isLast});

  @override
  Widget build(BuildContext context) {
    final nodeColor = isDone || isActive ? AppColors.primary : AppColors.darkCard;
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Column(children: [
        Container(
          width: 28, height: 28,
          decoration: BoxDecoration(color: nodeColor, shape: BoxShape.circle),
          child: Icon(step.icon, size: 14, color: isDone || isActive ? Colors.black : AppColors.textGrey),
        ),
        if (!isLast) Container(width: 2, height: 28, color: isDone ? AppColors.primary : AppColors.darkBorder),
      ]),
      const SizedBox(width: 12),
      Expanded(
        child: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Row(children: [
            Text(step.label, style: TextStyle(
              color: isActive ? AppColors.primary : (isDone ? Colors.white : AppColors.textGrey),
              fontWeight: isActive || isDone ? FontWeight.w600 : FontWeight.normal,
              fontSize: 13,
            )),
            const Spacer(),
            Text(step.time, style: const TextStyle(color: AppColors.textGrey, fontSize: 11)),
          ]),
        ),
      ),
    ]);
  }
}
