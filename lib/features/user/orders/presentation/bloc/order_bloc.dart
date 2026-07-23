import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uber_eats/features/user/orders/data/entities/created_order_response_dto.dart';
import 'package:uber_eats/features/user/orders/data/entities/order_summary_dto.dart';
import 'package:uber_eats/features/user/orders/data/repositories/order_repository.dart';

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

enum OrderSubmissionStatus { initial, loading, success, failure }

class OrderState extends Equatable {
  final OrderSubmissionStatus status;
  final CreatedOrderResponseDto? createdOrder;
  final List<OrderSummaryDto>? orderHistory;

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
  });

  OrderState copyWith({
    OrderSubmissionStatus? status,
    String? errorMessage,
    CreatedOrderResponseDto? createdOrder,
    List<OrderSummaryDto>? orderHistory,
  }) {
    return OrderState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      createdOrder: createdOrder ?? this.createdOrder,
      orderHistory: orderHistory ?? this.orderHistory,
    );
  }

  @override
  List<Object?> get props => [status, errorMessage, createdOrder, orderHistory];
}

class OrderBloc extends Bloc<OrderEvent, OrderState> {
  final OrderRepository _orderRepository;

  OrderBloc(this._orderRepository) : super(const OrderState()) {
    on<OrderCreateEvent>(_onCreateOrder);
    on<GetAllOrderHistoryEvent>(_getUserOrderHistory);
    on<GetOrderInfoEvent>(_onGetOrderInfo);
  }

  Future<void> _onCreateOrder(
    OrderCreateEvent event,
    Emitter<OrderState> emit,
  ) async {
    emit(state.copyWith(status: OrderSubmissionStatus.loading));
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
            status: OrderSubmissionStatus.success,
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
    emit(state.copyWith(status: OrderSubmissionStatus.loading));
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
            status: OrderSubmissionStatus.success,
            createdOrder: order,
          ),
        );
      },
    );
  }
}
