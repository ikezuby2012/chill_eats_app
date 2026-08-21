import 'package:equatable/equatable.dart';

abstract class PaymentEvent extends Equatable {
  const PaymentEvent();

  @override
  List<Object?> get props => [];
}

class PaymentCreateIntentEvent extends PaymentEvent {
  final String orderId;
  final int gatewayId;

  const PaymentCreateIntentEvent({
    required this.orderId,
    this.gatewayId = 2,
  });

  @override
  List<Object?> get props => [orderId, gatewayId];
}

class PaymentConfirmEvent extends PaymentEvent {
  final String paymentId;
  final String? customerNotes;

  const PaymentConfirmEvent({
    required this.paymentId,
    this.customerNotes,
  });

  @override
  List<Object?> get props => [paymentId, customerNotes];
}

class PaymentGetMethodsEvent extends PaymentEvent {
  final int gatewayId;

  const PaymentGetMethodsEvent({this.gatewayId = 2});

  @override
  List<Object?> get props => [gatewayId];
}

class PaymentAttachMethodEvent extends PaymentEvent {
  final String paymentMethodToken;
  final int gatewayId;

  const PaymentAttachMethodEvent({
    required this.paymentMethodToken,
    this.gatewayId = 2,
  });

  @override
  List<Object?> get props => [paymentMethodToken, gatewayId];
}

class PaymentDetachMethodEvent extends PaymentEvent {
  final String methodId;
  final int gatewayId;

  const PaymentDetachMethodEvent({
    required this.methodId,
    this.gatewayId = 2,
  });

  @override
  List<Object?> get props => [methodId, gatewayId];
}

class PaymentGetHistoryEvent extends PaymentEvent {
  final int page;
  final int pageSize;

  const PaymentGetHistoryEvent({
    this.page = 1,
    this.pageSize = 20,
  });

  @override
  List<Object?> get props => [page, pageSize];
}

class PaymentCallbackReceived extends PaymentEvent {
  final String url;
  const PaymentCallbackReceived(this.url);
}

class PaymentCancelled extends PaymentEvent {
  const PaymentCancelled();
}

class PaymentWebSocketSucceeded extends PaymentEvent {
  final String  orderId;
  final String  paymentId;
  final double  amount;
  final String? paymentRef;

  const PaymentWebSocketSucceeded({
    required this.orderId,
    required this.paymentId,
    required this.amount,
    this.paymentRef
  });
}

class PaymentWebSocketFailed extends PaymentEvent {
  final String reason;
  const PaymentWebSocketFailed({required this.reason});
}