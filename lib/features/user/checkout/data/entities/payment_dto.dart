import 'package:equatable/equatable.dart';

class PaymentDto extends Equatable {
  final String id;
  final String orderId;
  final String customerId;
  final int gatewayId;
  final int statusId;
  final String status;
  final double amount;
  final String currency;
  final int amountInKobo;
  final String gatewayReference;
  final String? clientSecret;
  final String? gatewayCustomerId;
  final String? failureCode;
  final String? failureMessage;
  final bool orderCreationFailed;
  final String? customerNotes;
  final String? refundReference;
  final double? refundAmount;
  final DateTime? refundedAt;
  final DateTime createdAt;
  final String? createdBy;
  final DateTime? updatedAt;
  final String? updatedBy;

  const PaymentDto({
    required this.id,
    required this.orderId,
    required this.customerId,
    required this.gatewayId,
    required this.statusId,
    required this.status,
    required this.amount,
    required this.currency,
    required this.amountInKobo,
    required this.gatewayReference,
    this.clientSecret,
    this.gatewayCustomerId,
    this.failureCode,
    this.failureMessage,
    required this.orderCreationFailed,
    this.customerNotes,
    this.refundReference,
    this.refundAmount,
    this.refundedAt,
    required this.createdAt,
    this.createdBy,
    this.updatedAt,
    this.updatedBy,
  });

  factory PaymentDto.fromJson(Map<String, dynamic> json) {
    return PaymentDto(
      id: json['id'] as String,
      orderId: json['orderId'] as String,
      customerId: json['customerId'] as String,
      gatewayId: json['gatewayId'] as int,
      statusId: json['statusId'] as int,
      status: json['status'] as String,
      amount: (json['amount'] as num).toDouble(),
      currency: json['currency'] as String,
      amountInKobo: json['amountInKobo'] as int,
      gatewayReference: json['gatewayReference'] as String,
      clientSecret: json['clientSecret'] as String?,
      gatewayCustomerId: json['gatewayCustomerId'] as String?,
      failureCode: json['failureCode'] as String?,
      failureMessage: json['failureMessage'] as String?,
      orderCreationFailed: json['orderCreationFailed'] as bool,
      customerNotes: json['customerNotes'] as String?,
      refundReference: json['refundReference'] as String?,
      refundAmount: json['refundAmount'] != null
          ? (json['refundAmount'] as num).toDouble()
          : null,
      refundedAt: json['refundedAt'] != null
          ? DateTime.parse(json['refundedAt'] as String)
          : null,
      createdAt: DateTime.parse(json['createdAt'] as String),
      createdBy: json['createdBy'] as String?,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
      updatedBy: json['updatedBy'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'orderId': orderId,
      'customerId': customerId,
      'gatewayId': gatewayId,
      'statusId': statusId,
      'status': status,
      'amount': amount,
      'currency': currency,
      'amountInKobo': amountInKobo,
      'gatewayReference': gatewayReference,
      'clientSecret': clientSecret,
      'gatewayCustomerId': gatewayCustomerId,
      'failureCode': failureCode,
      'failureMessage': failureMessage,
      'orderCreationFailed': orderCreationFailed,
      'customerNotes': customerNotes,
      'refundReference': refundReference,
      'refundAmount': refundAmount,
      'refundedAt': refundedAt?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'createdBy': createdBy,
      'updatedAt': updatedAt?.toIso8601String(),
      'updatedBy': updatedBy,
    };
  }

  PaymentDto copyWith({
    String? id,
    String? orderId,
    String? customerId,
    int? gatewayId,
    int? statusId,
    String? status,
    double? amount,
    String? currency,
    int? amountInKobo,
    String? gatewayReference,
    String? clientSecret,
    String? gatewayCustomerId,
    String? failureCode,
    String? failureMessage,
    bool? orderCreationFailed,
    String? customerNotes,
    String? refundReference,
    double? refundAmount,
    DateTime? refundedAt,
    DateTime? createdAt,
    String? createdBy,
    DateTime? updatedAt,
    String? updatedBy,
  }) {
    return PaymentDto(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      customerId: customerId ?? this.customerId,
      gatewayId: gatewayId ?? this.gatewayId,
      statusId: statusId ?? this.statusId,
      status: status ?? this.status,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      amountInKobo: amountInKobo ?? this.amountInKobo,
      gatewayReference: gatewayReference ?? this.gatewayReference,
      clientSecret: clientSecret ?? this.clientSecret,
      gatewayCustomerId: gatewayCustomerId ?? this.gatewayCustomerId,
      failureCode: failureCode ?? this.failureCode,
      failureMessage: failureMessage ?? this.failureMessage,
      orderCreationFailed: orderCreationFailed ?? this.orderCreationFailed,
      customerNotes: customerNotes ?? this.customerNotes,
      refundReference: refundReference ?? this.refundReference,
      refundAmount: refundAmount ?? this.refundAmount,
      refundedAt: refundedAt ?? this.refundedAt,
      createdAt: createdAt ?? this.createdAt,
      createdBy: createdBy ?? this.createdBy,
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
    );
  }

  @override
  List<Object?> get props => [
    id,
    orderId,
    customerId,
    gatewayId,
    statusId,
    status,
    amount,
    currency,
    amountInKobo,
    gatewayReference,
    clientSecret,
    gatewayCustomerId,
    failureCode,
    failureMessage,
    orderCreationFailed,
    customerNotes,
    refundReference,
    refundAmount,
    refundedAt,
    createdAt,
    createdBy,
    updatedAt,
    updatedBy,
  ];
}