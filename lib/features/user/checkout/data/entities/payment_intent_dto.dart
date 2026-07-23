import 'package:equatable/equatable.dart';

class PaymentIntentDto extends Equatable {
  final String paymentId;
  final String gatewayReference;
  final String? clientSecret;
  final double amount;
  final String currency;
  final String gateway;
  final String? checkoutLink;

  const PaymentIntentDto({
    required this.paymentId,
    required this.gatewayReference,
    this.clientSecret,
    required this.amount,
    required this.currency,
    required this.gateway,
    this.checkoutLink,
  });

  factory PaymentIntentDto.fromJson(Map<String, dynamic> json) {
    return PaymentIntentDto(
      paymentId: json['paymentId'] as String,
      gatewayReference: json['gatewayReference'] as String,
      clientSecret: json['clientSecret'] as String?,
      amount: (json['amount'] as num).toDouble(),
      currency: json['currency'] as String,
      gateway: json['gateway'] as String,
      checkoutLink: json['checkoutLink'] as String?,
    );
  }

  @override
  List<Object?> get props => [
    paymentId,
    gatewayReference,
    clientSecret,
    amount,
    currency,
    gateway,
    checkoutLink,
  ];
}