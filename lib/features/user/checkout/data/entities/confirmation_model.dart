import 'package:equatable/equatable.dart';

class ConfirmationModel extends Equatable {
  final String orderId;
  final String paymentId;

  const ConfirmationModel({
    required this.orderId,
    required this.paymentId,
  });

  factory ConfirmationModel.fromJson(Map<String, dynamic> json) {
    return ConfirmationModel(
      orderId: json['orderId'] as String? ?? '',
      paymentId: json['paymentId'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'orderId': orderId,
      'paymentId': paymentId,
    };
  }

  ConfirmationModel copyWith({
    String? orderId,
    String? paymentId,
  }) {
    return ConfirmationModel(
      orderId: orderId ?? this.orderId,
      paymentId: paymentId ?? this.paymentId,
    );
  }

  @override
  List<Object?> get props => [orderId, paymentId];
}