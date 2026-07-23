import 'package:equatable/equatable.dart';

class PaymentConfirmationDto extends Equatable {
  final String paymentId;
  final String orderId;
  final String status;
  final double amount;
  final String currency;
  final DateTime paidAt;

  const PaymentConfirmationDto({
    required this.paymentId,
    required this.orderId,
    required this.status,
    required this.amount,
    required this.currency,
    required this.paidAt,
  });

  factory PaymentConfirmationDto.fromJson(Map<String, dynamic> json) {
    return PaymentConfirmationDto(
      paymentId: json['paymentId'] as String,
      orderId: json['orderId'] as String,
      status: json['status'] as String,
      amount: (json['amount'] as num).toDouble(),
      currency: json['currency'] as String,
      paidAt: DateTime.parse(json['paidAt'] as String),
    );
  }

  @override
  List<Object?> get props => [
    paymentId,
    orderId,
    status,
    amount,
    currency,
    paidAt,
  ];
}