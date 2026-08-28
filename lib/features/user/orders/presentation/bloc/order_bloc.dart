import 'dart:async';
import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uber_eats/core/constants/app_constants.dart';
import 'package:uber_eats/features/user/orders/data/datasource/order_hub_datasource.dart';
import 'package:uber_eats/features/user/orders/data/datasource/tracking_hub_data_source.dart';
import 'package:uber_eats/features/user/orders/data/entities/created_order_response_dto.dart';
import 'package:uber_eats/features/user/orders/data/entities/order_summary_dto.dart';
import 'package:uber_eats/features/user/orders/data/entities/order_tracking_snapshot_dto.dart';
import 'package:uber_eats/features/user/orders/data/entities/rider_location_updated_payload.dart';
import 'package:uber_eats/features/user/orders/data/repositories/order_repository.dart';

import '../../data/entities/order_tracking_dto.dart';

abstract class OrderEvent extends Equatable {
  const OrderEvent();

  @override
  List<Object?> get props => [];
}

class GetAllOrderHistoryEvent extends OrderEvent {
  final int page;
  final int pageSize;
  final DateTime? dateFrom;
  final DateTime? dateTo;

  const GetAllOrderHistoryEvent({
    this.page = 1,
    this.pageSize = 20,
    this.dateFrom,
    this.dateTo,
  });

  @override
  List<Object?> get props => [page, pageSize, dateFrom, dateTo];
}

class GetOrderInfoEvent extends OrderEvent {
  final String id;

  const GetOrderInfoEvent(this.id);

  @override
  List<Object?> get props => [id];
}

class OrderCreateEvent extends OrderEvent {
  final String addressId;
  final String? contactEmail;
  final String? contactName;
  final String? contactPhone;
  final String? customerNotes;

  const OrderCreateEvent({
    required this.addressId,
    this.contactEmail,
    this.contactName,
    this.contactPhone,
    this.customerNotes,
  });

  @override
  List<Object?> get props => [
    addressId,
    contactEmail,
    contactName,
    contactPhone,
    customerNotes,
  ];
}

class OrderStatusChangedEvent extends OrderEvent {
  final String orderId;
  final String newStatus;
  final String updatedAt;
  final String? riderId;

  const OrderStatusChangedEvent({
    required this.orderId,
    required this.newStatus,
    required this.updatedAt,
    this.riderId,
  });

  factory OrderStatusChangedEvent.fromJson(Map<String, dynamic> j) =>
      OrderStatusChangedEvent(
        orderId: j['orderId'] as String,
        newStatus: j['newStatus'] as String,
        updatedAt: j['updatedAt'] as String,
        riderId: j['riderId'] as String?,
      );

  // ── Computed helpers ───────────────────────────────────────────────────────

  bool get isConfirmed => newStatus == 'Confirmed';

  bool get isPreparing => newStatus == 'Preparing';

  bool get isReadyForPickup => newStatus == 'ReadyForPickup';

  bool get isOutForDelivery => newStatus == 'OutForDelivery';

  bool get isDelivered => newStatus == 'Delivered';

  bool get isCancelled => newStatus == 'Cancelled';

  bool get isTerminal => isDelivered || isCancelled;

  /// True when rider should now be visible on the tracking map
  bool get showRiderOnMap => isOutForDelivery;

  String get emoji => switch (newStatus) {
    'Confirmed' => '🎉',
    'Preparing' => '👨‍🍳',
    'ReadyForPickup' => '📦',
    'OutForDelivery' => '🛵',
    'Delivered' => '✅',
    'Cancelled' => '❌',
    _ => '📋',
  };

  @override
  String toString() =>
      'OrderStatusChangedEvent(orderId: $orderId, status: $newStatus)';

  @override
  List<Object?> get props => [orderId, newStatus, updatedAt, riderId];
}

class OrderAssignedEvent extends OrderEvent {
  final String orderId;
  final String restaurantName;
  final double restaurantLat;
  final double restaurantLng;
  final double deliveryLat;
  final double deliveryLng;
  final double total;
  final int itemCount;
  final int estimatedEta;

  const OrderAssignedEvent({
    required this.orderId,
    required this.restaurantName,
    required this.restaurantLat,
    required this.restaurantLng,
    required this.deliveryLat,
    required this.deliveryLng,
    required this.total,
    required this.itemCount,
    required this.estimatedEta,
  });

  factory OrderAssignedEvent.fromJson(Map<String, dynamic> j) =>
      OrderAssignedEvent(
        orderId: j['orderId'] as String,
        restaurantName: j['restaurantName'] as String,
        restaurantLat: (j['restaurantLat'] as num).toDouble(),
        restaurantLng: (j['restaurantLng'] as num).toDouble(),
        deliveryLat: (j['deliveryLat'] as num).toDouble(),
        deliveryLng: (j['deliveryLng'] as num).toDouble(),
        total: (j['total'] as num).toDouble(),
        itemCount: j['itemCount'] as int,
        estimatedEta: j['estimatedEta'] as int,
      );

  double get straightLineDistanceKm {
    const earthRadius = 6371.0;
    final dLat = _toRad(deliveryLat - restaurantLat);
    final dLng = _toRad(deliveryLng - restaurantLng);
    final a =
        math.pow(math.sin(dLat / 2), 2) +
        math.cos(_toRad(restaurantLat)) *
            math.cos(_toRad(deliveryLat)) *
            math.pow(math.sin(dLng / 2), 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadius * c;
  }

  static double _toRad(double deg) => deg * math.pi / 180;

  String get formattedTotal =>
      '₦${total.toStringAsFixed(0).replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',')}';

  String get etaLabel => '$estimatedEta min';

  String get distanceLabel => '${straightLineDistanceKm.toStringAsFixed(1)} km';

  @override
  String toString() =>
      'OrderAssignedEvent(orderId: $orderId, restaurant: $restaurantName)';

  @override
  List<Object?> get props => [
    orderId,
    restaurantName,
    restaurantLat,
    restaurantLng,
    deliveryLat,
    deliveryLng,
    total,
    itemCount,
    estimatedEta,
  ];
}

class RiderLocationEvent extends OrderEvent {
  final String orderId;
  final String riderId;
  final double latitude;
  final double longitude;
  final double? heading;
  final double? speed;
  final String recordedAt;

  const RiderLocationEvent({
    required this.orderId,
    required this.riderId,
    required this.latitude,
    required this.longitude,
    this.heading,
    this.speed,
    required this.recordedAt,
  });

  factory RiderLocationEvent.fromJson(Map<String, dynamic> j) =>
      RiderLocationEvent(
        orderId: j['orderId'] as String,
        riderId: j['riderId'] as String,
        latitude: (j['latitude'] as num).toDouble(),
        longitude: (j['longitude'] as num).toDouble(),
        heading: (j['heading'] as num?)?.toDouble(),
        speed: (j['speed'] as num?)?.toDouble(),
        recordedAt: j['recordedAt'] as String,
      );

  /// Heading in radians — used by flutter_map marker rotation
  double get headingRadians => (heading ?? 0) * 3.141592653589793 / 180;

  /// True when speed suggests the rider is moving
  bool get isMoving => (speed ?? 0) > 2.0;

  /// Human-readable speed string
  String get speedLabel =>
      speed != null ? '${speed!.toStringAsFixed(0)} km/h' : '';

  /// Age of this ping in seconds — used to dim stale markers
  int get ageSeconds {
    final parsed = DateTime.tryParse(recordedAt);
    if (parsed == null) return 0;
    return DateTime.now().toUtc().difference(parsed).inSeconds;
  }

  bool get isStale => ageSeconds > 30;

  @override
  String toString() =>
      'RiderLocationEvent(rider: $riderId, lat: $latitude, lng: $longitude, '
      'heading: $heading°, speed: ${speedLabel.isNotEmpty ? speedLabel : "—"})';

  @override
  List<Object?> get props => [
    orderId,
    riderId,
    latitude,
    longitude,
    heading,
    speed,
    recordedAt,
  ];
}

class SubscribeOrderEvent extends OrderEvent {
  final String orderId;

  const SubscribeOrderEvent(this.orderId);

  @override
  List<Object?> get props => [orderId];
}

class UnsubscribeOrderEvent extends OrderEvent {
  const UnsubscribeOrderEvent();
}

class GetOrderTrackInfoEvent extends OrderEvent {
  final String orderId;

  const GetOrderTrackInfoEvent(this.orderId);

  @override
  List<Object?> get props => [orderId];
}

class SubscribeOrderTrackingEvent extends OrderEvent {
  final String orderId;

  const SubscribeOrderTrackingEvent(this.orderId);

  @override
  List<Object?> get props => [orderId];
}

class UnsubscribeOrderTrackingEvent extends OrderEvent {
  final String orderId;

  const UnsubscribeOrderTrackingEvent(this.orderId);

  @override
  List<Object?> get props => [orderId];
}

class RiderLocationUpdatedEvent extends OrderEvent {
  final RiderLocationUpdatedPayload payload;

  const RiderLocationUpdatedEvent(this.payload);

  @override
  List<Object?> get props => [payload];
}

class TrackingSnapshotReceivedEvent extends OrderEvent {
  final OrderTrackingSnapshotDto snapshot;

  const TrackingSnapshotReceivedEvent(this.snapshot);

  @override
  List<Object?> get props => [snapshot];
}

enum OrderSubmissionStatus {
  initial,
  pageLoading,
  creating,
  orderCreated,
  checkoutLoaded,
  loading,
  success,
  failure,
}

class OrderState extends Equatable {
  final OrderSubmissionStatus status;
  final CreatedOrderResponseDto? createdOrder;
  final List<OrderSummaryDto>? orderHistory;
  final double? riderLatitude;
  final double? riderLongitude;
  final OrderTrackingDto? orderTrackingDto;

  final String? errorMessage;

  List<OrderSummaryDto> get unpaidOrders {
    if (orderHistory == null) return [];
    return orderHistory!.where((o) => _isAwaitingPayment(o)).toList();
  }

  List<OrderSummaryDto> get activeOrders {
    if (orderHistory == null) return [];
    return orderHistory!.where((o) => _isActiveOrder(o)).toList();
  }

  List<OrderSummaryDto> get pastOrders {
    if (orderHistory == null) return [];
    return orderHistory!.where((o) => _isPastOrder(o)).toList();
  }

  bool _isAwaitingPayment(OrderSummaryDto order) {
    return order.statusId == 1 ||
        order.status.toLowerCase() == 'awaiting_payment';
  }

  bool _isActiveOrder(OrderSummaryDto order) {
    // statusId 2 to 6 are in progress
    if (order.statusId != null) {
      return order.statusId! >= 2 && order.statusId! <= 6;
    }

    // Fallback String matching
    final s = order.status.toLowerCase();
    return s == 'pending' ||
        s == 'accepted' ||
        s == 'preparing' ||
        s == 'ready_for_pickup' ||
        s == 'in_transit';
  }

  bool _isPastOrder(OrderSummaryDto order) {
    if (order.statusId != null) {
      return order.statusId! >= 7;
    }

    final s = order.status.toLowerCase();
    return s == 'delivered' || s == 'cancelled' || s == 'refunded';
  }

  const OrderState({
    this.status = OrderSubmissionStatus.initial,
    this.errorMessage,
    this.createdOrder,
    this.orderHistory,
    this.riderLatitude,
    this.riderLongitude,
    this.orderTrackingDto,
  });

  OrderState copyWith({
    OrderSubmissionStatus? status,
    String? errorMessage,
    CreatedOrderResponseDto? createdOrder,
    List<OrderSummaryDto>? orderHistory,
    double? riderLatitude,
    double? riderLongitude,
    OrderTrackingDto? orderTrackingDto,
  }) {
    return OrderState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      createdOrder: createdOrder ?? this.createdOrder,
      orderHistory: orderHistory ?? this.orderHistory,
      riderLatitude: riderLatitude ?? this.riderLatitude,
      riderLongitude: riderLongitude ?? this.riderLongitude,
      orderTrackingDto: orderTrackingDto ?? this.orderTrackingDto,
    );
  }

  @override
  List<Object?> get props => [
    status,
    errorMessage,
    createdOrder,
    orderHistory,
    riderLatitude,
    riderLongitude,
    orderTrackingDto,
  ];
}

class OrderBloc extends Bloc<OrderEvent, OrderState> {
  final OrderRepository _orderRepository;
  final OrderHubDataSource _orderHub;
  final TrackingHubDatasource _trackingHub;
  final FlutterSecureStorage _storage;

  StreamSubscription<OrderStatusChangedEvent>? _statusSubscription;
  StreamSubscription<OrderAssignedEvent>? _assignmentSubscription;
  StreamSubscription<RiderLocationUpdatedPayload>? _locationSubscription;
  StreamSubscription<OrderTrackingSnapshotDto>? _snapshotSubscription;

  OrderBloc(
    this._orderRepository,
    this._orderHub,
    this._storage, {
    required TrackingHubDatasource trackingHub,
  }) : _trackingHub = trackingHub,
       super(const OrderState()) {
    on<OrderCreateEvent>(_onCreateOrder);
    on<GetAllOrderHistoryEvent>(_getUserOrderHistory);
    on<GetOrderInfoEvent>(_onGetOrderInfo);

    on<SubscribeOrderEvent>(_onSubscribeOrder);
    on<UnsubscribeOrderEvent>(_onUnsubscribeOrder);
    on<GetOrderTrackInfoEvent>(_onGetOrderTrackInfo);

    on<OrderStatusChangedEvent>(_onOrderStatusChanged);
    on<OrderAssignedEvent>(_onOrderAssigned);
    on<RiderLocationEvent>(_onRiderLocationChanged);
    on<SubscribeOrderTrackingEvent>(_onSubscribeOrderTracking);

    on<RiderLocationUpdatedEvent>(_onRiderLocationUpdated);
    on<TrackingSnapshotReceivedEvent>(_onTrackingSnapshotReceived);
  }

  @override
  void onEvent(OrderEvent event) {
    super.onEvent(event);
    print("ORDER EVENT => ${event.runtimeType}");
  }

  @override
  Future<void> close() async {
    await _statusSubscription?.cancel();
    await _assignmentSubscription?.cancel();
    await _locationSubscription?.cancel();
    await _snapshotSubscription?.cancel();

    return super.close();
  }

  Future<void> _onCreateOrder(
    OrderCreateEvent event,
    Emitter<OrderState> emit,
  ) async {
    emit(state.copyWith(status: OrderSubmissionStatus.creating));
    final result = await _orderRepository.createOrder(
      addressId: event.addressId,
      contactEmail: event.contactEmail,
      contactName: event.contactName,
      contactPhone: event.contactPhone,
      customerNotes: event.customerNotes,
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: OrderSubmissionStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (order) {
        print(order.id);
        emit(
          state.copyWith(
            status: OrderSubmissionStatus.orderCreated,
            createdOrder: order,
          ),
        );
      },
    );
  }

  Future<void> _getUserOrderHistory(
    GetAllOrderHistoryEvent event,
    Emitter<OrderState> emit,
  ) async {
    emit(state.copyWith(status: OrderSubmissionStatus.loading));
    final result = await _orderRepository.getOrderHistory(
      page: event.page,
      pageSize: event.pageSize,
      from: event.dateFrom,
      to: event.dateTo,
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: OrderSubmissionStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (paginated) => emit(
        state.copyWith(
          status: OrderSubmissionStatus.success,
          orderHistory: paginated.Data,
        ),
      ),
    );
  }

  Future<void> _onGetOrderInfo(
    GetOrderInfoEvent event,
    Emitter<OrderState> emit,
  ) async {
    emit(state.copyWith(status: OrderSubmissionStatus.pageLoading));
    final result = await _orderRepository.getOrderInfo(Id: event.id);

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: OrderSubmissionStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (order) {
        print(order.id);
        emit(
          state.copyWith(
            status: OrderSubmissionStatus.checkoutLoaded,
            createdOrder: order,
          ),
        );
      },
    );
  }

  Future<void> _onOrderStatusChanged(
    OrderStatusChangedEvent event,
    Emitter<OrderState> emit,
  ) async {
    print('BLOC RECEIVED STATUS: ${event.orderId} -> ${event.newStatus}');

    final orders = state.orderHistory;

    if (orders == null || orders.isEmpty) {
      print('No order history in state');
      return;
    }

    final index = orders.indexWhere((order) => order.id == event.orderId);

    if (index == -1) {
      print('Order ${event.orderId} not found in order history');
      return;
    }

    final currentOrder = orders[index];

    final updatedOrder = currentOrder.copyWith(status: event.newStatus);

    final updatedOrders = List<OrderSummaryDto>.from(orders);
    updatedOrders[index] = updatedOrder;

    emit(state.copyWith(orderHistory: updatedOrders));
  }

  void _onOrderAssigned(OrderAssignedEvent event, Emitter<OrderState> emit) {
    final order = state.createdOrder;

    if (order == null) return;

    if (order.id != event.orderId) return;

    emit(
      state.copyWith(
        createdOrder: order.copyWith(
          // riderId: event.riderId,
          // riderName: event.riderName,
        ),
      ),
    );
  }

  void _onRiderLocationChanged(
    RiderLocationEvent event,
    Emitter<OrderState> emit,
  ) {
    emit(
      state.copyWith(
        riderLatitude: event.latitude,
        riderLongitude: event.longitude,
      ),
    );
  }

  Future<void> _onSubscribeOrder(
    SubscribeOrderEvent event,
    Emitter<OrderState> emit,
  ) async {
    try {
      // Cancel previous listeners first
      await _statusSubscription?.cancel();
      await _assignmentSubscription?.cancel();
      await _locationSubscription?.cancel();

      // Start listening BEFORE subscribing to the SignalR group
      _statusSubscription = _orderHub.orderStatusStream.listen(
        (event) {
          print(
            'BLOC SIGNALR STATUS: '
            '${event.orderId} -> ${event.newStatus}',
          );

          add(event);
        },
        onError: (error, stackTrace) {
          print('STATUS STREAM ERROR: $error');
          print(stackTrace);
        },
      );

      _assignmentSubscription = _orderHub.assignmentStream.listen(
        (event) {
          print(
            'BLOC SIGNALR ASSIGNMENT: '
            '${event.orderId}',
          );

          add(event);
        },
        onError: (error, stackTrace) {
          print('ASSIGNMENT STREAM ERROR: $error');
          print(stackTrace);
        },
      );

      // _locationSubscription = _trackingHub.riderLocationStream.listen(
      //   (payload) {
      //     print(
      //       'RIDER LOCATION: '
      //       '${payload.latitude}, ${payload.longitude}',
      //     );
      //
      //     add(RiderLocationUpdatedEvent(payload));
      //   },
      //   onError: (error, stackTrace) {
      //     print('LOCATION STREAM ERROR: $error');
      //     print(stackTrace);
      //   },
      // );

      print(event.orderId);
      // Now subscribe to the server-side SignalR group
      await _orderHub.subscribeToOrder(event.orderId);

      print('Successfully subscribed to order ${event.orderId}');
    } catch (e, stackTrace) {
      print('Subscribe order error: $e');
      print(stackTrace);

      emit(
        state.copyWith(
          status: OrderSubmissionStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onUnsubscribeOrder(
    UnsubscribeOrderEvent event,
    Emitter<OrderState> emit,
  ) async {
    if (state.createdOrder != null) {
      await _orderHub.unsubscribeFromOrder(state.createdOrder!.id);
    }

    await _statusSubscription?.cancel();
    await _assignmentSubscription?.cancel();
    await _locationSubscription?.cancel();

    _statusSubscription = null;
    _assignmentSubscription = null;
    _locationSubscription = null;
  }

  Future<void> _onGetOrderTrackInfo(
    GetOrderTrackInfoEvent event,
    Emitter<OrderState> emit,
  ) async {
    emit(state.copyWith(status: OrderSubmissionStatus.pageLoading));

    try {
      final result = await _orderRepository.getOrderTrackInfo(
        Id: event.orderId,
      );

      result.fold(
        (failure) => emit(
          state.copyWith(
            status: OrderSubmissionStatus.failure,
            errorMessage: failure.message,
          ),
        ),
        (order) {
          print(order.orderId);
          emit(
            state.copyWith(
              status: OrderSubmissionStatus.success,
              orderTrackingDto: order,
            ),
          );
        },
      );
    } catch (e, stackTrace) {
      print('Subscribe order error: $e');
      print(stackTrace);

      emit(
        state.copyWith(
          status: OrderSubmissionStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onSubscribeOrderTracking(
    SubscribeOrderTrackingEvent event,
    Emitter<OrderState> emit,
  ) async {
    try {
      await _snapshotSubscription?.cancel();
      await _locationSubscription?.cancel();

      final accessToken = await _getAccessToken();

      if (accessToken == null || accessToken.isEmpty) {
        emit(
          state.copyWith(
            status: OrderSubmissionStatus.failure,
            errorMessage: 'Authentication token is unavailable.',
          ),
        );
        return;
      }

      await _trackingHub.connect(
        baseUrl: AppConstants.actualUrl,
        token: accessToken,
      );

      _snapshotSubscription = _trackingHub.snapshotStream.listen(
        (snapshot) {
          print(
            'TRACKING SNAPSHOT RECEIVED: '
            '${snapshot.orderId}',
          );

          add(TrackingSnapshotReceivedEvent(snapshot));
        },
        onError: (error, stackTrace) {
          print('TRACKING SNAPSHOT ERROR: $error');
          print(stackTrace);
        },
      );

      _locationSubscription = _trackingHub.riderLocationStream.listen(
        (payload) {
          print(
            'RIDER LOCATION: '
            '${payload.latitude}, '
            '${payload.longitude}',
          );

          add(RiderLocationUpdatedEvent(payload));
        },
        onError: (error, stackTrace) {
          print('RIDER LOCATION ERROR: $error');
          print(stackTrace);
        },
      );

      // Now invoke SubscribeOrder on the TrackingHub.
      await _trackingHub.subscribeOrder(event.orderId);

      print(
        'Successfully subscribed to tracking '
        '${event.orderId}',
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: OrderSubmissionStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  void _onTrackingSnapshotReceived(
    TrackingSnapshotReceivedEvent event,
    Emitter<OrderState> emit,
  ) {
    final snapshot = event.snapshot;

    emit(
      state.copyWith(
        status: OrderSubmissionStatus.success,
        // orderTrackingDto: snapshot,
        riderLatitude: snapshot.riderLocation?.latitude,
        riderLongitude: snapshot.riderLocation?.longitude,
      ),
    );
  }

  void _onRiderLocationUpdated(
    RiderLocationUpdatedEvent event,
    Emitter<OrderState> emit,
  ) {
    final payload = event.payload;

    emit(
      state.copyWith(
        riderLatitude: payload.latitude,
        riderLongitude: payload.longitude,
      ),
    );
  }

  Future<String?> _getAccessToken() async {
    return await _storage.read(key: 'access_token');
  }
}
