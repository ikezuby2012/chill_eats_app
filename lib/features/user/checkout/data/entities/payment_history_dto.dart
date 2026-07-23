import 'package:equatable/equatable.dart';

class PaymentHistoryDto extends Equatable {
  final String id;
  final String orderId;
  final String paymentStatus;
  final String paymentGateway;
  final double amount;
  final String currency;
  final String? failureCode;
  final DateTime? createdAt;
  final String? createdBy;
  final DateTime? updatedAt;
  final String? updatedBy;

  const PaymentHistoryDto({
    required this.id,
    required this.orderId,
    required this.paymentStatus,
    required this.paymentGateway,
    required this.amount,
    required this.currency,
    this.failureCode,
    this.createdAt,
    this.createdBy,
    this.updatedAt,
    this.updatedBy,
  });

  factory PaymentHistoryDto.fromJson(Map<String, dynamic> json) {
    return PaymentHistoryDto(
      id: json['id'] as String,
      orderId: json['orderId'] as String,
      paymentStatus: json['paymentStatus'] as String,
      paymentGateway: json['paymentGateway'] as String,
      amount: (json['amount'] as num).toDouble(),
      currency: json['currency'] as String,
      failureCode: json['failureCode'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      createdBy: json['createdBy'] as String?,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
      updatedBy: json['updatedBy'] as String?,
    );
  }

  @override
  List<Object?> get props => [
    id,
    orderId,
    paymentStatus,
    paymentGateway,
    amount,
    currency,
    failureCode,
    createdAt,
    createdBy,
    updatedAt,
    updatedBy,
  ];
}