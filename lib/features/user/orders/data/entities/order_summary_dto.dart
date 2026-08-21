import 'package:equatable/equatable.dart';

class OrderSummaryDto extends Equatable {
  final String id;
  final String orderCode;
  final String restaurantId;
  final String restaurantName;
  final String restaurantImgLink;
  final int statusId;
  final int etaMinutes;
  final String status;
  final double total;
  final int itemCount;
  final DateTime createdAt;

  const OrderSummaryDto({
    required this.id,
    required this.orderCode,
    required this.restaurantId,
    required this.restaurantName,
    required this.restaurantImgLink,
    required this.statusId,
    required this.etaMinutes,
    required this.status,
    required this.total,
    required this.itemCount,
    required this.createdAt,
    // required this.timeline,
  });

  factory OrderSummaryDto.fromJson(Map<String, dynamic> json) {
    return OrderSummaryDto(
      id: json['id'] as String,
      orderCode: json['orderCode'] as String,
      restaurantId: json['restaurantId'] as String,
      restaurantName: json['restaurantName'] as String,
      restaurantImgLink: json['restaurantImgLink'] as String,
      statusId: json['statusId'] as int,
      etaMinutes: json['etaMinutes'] as int,
      status: json['status'] as String,
      total: (json['total'] as num).toDouble(),
      itemCount: json['itemCount'] as int,
      createdAt: DateTime.parse(json['createdAt'] as String),
      // timeline: [
      //   StepTime('Confirmed'),
      //   StepTime('Preparing'),
      //   StepTime('On the way'),
      //   StepTime('Delivered'),
      // ],
    );
  }

  @override
  List<Object?> get props => [
    id,
    orderCode,
    restaurantId,
    restaurantName,
    restaurantImgLink,
    statusId,
    etaMinutes,
    status,
    total,
    itemCount,
    createdAt,
  ];

  OrderSummaryDto copyWith({
    String? id,
    String? orderCode,
    String? restaurantId,
    String? restaurantName,
    String? restaurantImgLink,
    int? statusId,
    int? etaMinutes,
    String? status,
    double? total,
    int? itemCount,
    DateTime? createdAt,
  }) {
    return OrderSummaryDto(
      id: id ?? this.id,
      orderCode: orderCode ?? this.orderCode,
      restaurantId: restaurantId ?? this.restaurantId,
      restaurantName: restaurantName ?? this.restaurantName,
      restaurantImgLink: restaurantImgLink ?? this.restaurantImgLink,
      statusId: statusId ?? this.statusId,
      etaMinutes: etaMinutes ?? this.etaMinutes,
      status: status ?? this.status,
      total: total ?? this.total,
      itemCount: itemCount ?? this.itemCount,
      createdAt: createdAt ?? this.createdAt,
      // timeline: [],
    );
  }
}

class StepTime {
  final String label;
  final String? time;

  const StepTime(this.label, [this.time]);
}

extension OrderSummaryUIX on OrderSummaryDto {
  String get displayStatus {
    switch (statusId) {
      case 1:
        return 'Awaiting Payment';
      case 2:
        return 'Pending Acceptance';
      case 3:
        return 'Confirmed';
      case 4:
        return 'Preparing your order';
      case 5:
        return 'Ready for Pickup';
      case 6:
        return 'Out for delivery';
      case 7:
        return 'Delivered';
      case 8:
        return 'Cancelled';
      case 9:
        return 'Refunded';
      default:
        return status;
    }
  }

  int get activeStepIndex {
    switch (statusId) {
      case 2:
      case 3:
        return 0; // Confirmed / Accepted
      case 4:
      case 5:
        return 1; // Preparing / Ready
      case 6:
        return 2; // On the way
      default:
        return 0;
    }
  }
}