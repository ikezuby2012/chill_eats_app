import 'dart:convert';

class OrderTrackingDto {
  final String orderId;
  final String status;
  final String statusLabel;
  final int progressStep;
  final String arrivalTime;
  final String latestArrivalTime;
  final String restaurantName;
  final String restaurantAddress;
  final double? riderLatitude;
  final double? riderLongitude;
  final double? riderHeading;
  final String? riderName;
  final String? riderPlate;
  final String? riderVehicle;
  final String? riderVehicleImg;
  final double? riderRating;
  final String? riderImg;
  final double deliveryLatitude;
  final double deliveryLongitude;
  final String deliveryAddress;
  final String deliveryType;
  final String instructions;
  final String serviceType;
  final double total;
  final List<OrderItemDto> items;

  const OrderTrackingDto({
    required this.orderId,
    required this.status,
    required this.statusLabel,
    required this.progressStep,
    required this.arrivalTime,
    required this.latestArrivalTime,
    required this.restaurantName,
    required this.restaurantAddress,
    this.riderLatitude,
    this.riderLongitude,
    this.riderHeading,
    this.riderName,
    this.riderPlate,
    this.riderVehicle,
    this.riderVehicleImg,
    this.riderRating,
    this.riderImg,
    required this.deliveryLatitude,
    required this.deliveryLongitude,
    required this.deliveryAddress,
    required this.deliveryType,
    required this.instructions,
    required this.serviceType,
    required this.total,
    required this.items,
  });

  factory OrderTrackingDto.fromJson(Map<String, dynamic> json) {
    return OrderTrackingDto(
      orderId: json['orderId'] as String,
      status: json['status'] as String,
      statusLabel: json['statusLabel'] as String,
      progressStep: (json['progressStep'] as num).toInt(),
      arrivalTime: json['arrivalTime'] as String,
      latestArrivalTime: json['latestArrivalTime'] as String,
      restaurantName: json['restaurantName'] as String,
      restaurantAddress: json['restaurantAddress'] as String,
      riderLatitude: json['riderLatitude'] != null
          ? (json['riderLatitude'] as num).toDouble()
          : null,
      riderLongitude: json['riderLongitude'] != null
          ? (json['riderLongitude'] as num).toDouble()
          : null,
      riderHeading: json['riderHeading'] != null
          ? (json['riderHeading'] as num).toDouble()
          : null,
      riderName: json['riderName'] != null ? json['riderName'] as String : "",
      riderPlate: json['riderPlate'] != null
          ? json['riderPlate'] as String
          : "",
      riderVehicle: json['riderVehicle'] != null
          ? json['riderVehicle'] as String
          : "",
      riderVehicleImg: json['riderVehicleImg'] != null
          ? json['riderVehicleImg'] as String
          : "",
      riderRating: json['riderRating'] != null
          ? (json['riderRating'] as num).toDouble()
          : null,
      riderImg: json['riderImg'] != null ? json['riderImg'] as String : "",
      deliveryLatitude: (json['deliveryLatitude'] as num).toDouble(),
      deliveryLongitude: (json['deliveryLongitude'] as num).toDouble(),
      deliveryAddress: json['deliveryAddress'] as String,
      deliveryType: json['deliveryType'] as String,
      instructions: json['instructions'] as String,
      serviceType: json['serviceType'] as String,
      total: (json['total'] as num).toDouble(),
      items: (json['items'] as List<dynamic>)
          .map((e) => OrderItemDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'orderId': orderId,
      'status': status,
      'statusLabel': statusLabel,
      'progressStep': progressStep,
      'arrivalTime': arrivalTime,
      'latestArrivalTime': latestArrivalTime,
      'restaurantName': restaurantName,
      'restaurantAddress': restaurantAddress,
      'riderLatitude': riderLatitude,
      'riderLongitude': riderLongitude,
      'riderHeading': riderHeading,
      'deliveryLatitude': deliveryLatitude,
      'deliveryLongitude': deliveryLongitude,
      'deliveryAddress': deliveryAddress,
      'deliveryType': deliveryType,
      'instructions': instructions,
      'serviceType': serviceType,
      'total': total,
      'items': items.map((e) => e.toJson()).toList(),
    };
  }

  factory OrderTrackingDto.fromRawJson(String str) =>
      OrderTrackingDto.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  OrderTrackingDto copyWith({
    String? orderId,
    String? status,
    String? statusLabel,
    int? progressStep,
    String? arrivalTime,
    String? latestArrivalTime,
    String? restaurantName,
    String? restaurantAddress,
    double? riderLatitude,
    double? riderLongitude,
    double? riderHeading,
    double? deliveryLatitude,
    double? deliveryLongitude,
    String? deliveryAddress,
    String? deliveryType,
    String? instructions,
    String? serviceType,
    double? total,
    List<OrderItemDto>? items,
  }) {
    return OrderTrackingDto(
      orderId: orderId ?? this.orderId,
      status: status ?? this.status,
      statusLabel: statusLabel ?? this.statusLabel,
      progressStep: progressStep ?? this.progressStep,
      arrivalTime: arrivalTime ?? this.arrivalTime,
      latestArrivalTime: latestArrivalTime ?? this.latestArrivalTime,
      restaurantName: restaurantName ?? this.restaurantName,
      restaurantAddress: restaurantAddress ?? this.restaurantAddress,
      riderLatitude: riderLatitude ?? this.riderLatitude,
      riderLongitude: riderLongitude ?? this.riderLongitude,
      riderHeading: riderHeading ?? this.riderHeading,
      deliveryLatitude: deliveryLatitude ?? this.deliveryLatitude,
      deliveryLongitude: deliveryLongitude ?? this.deliveryLongitude,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      deliveryType: deliveryType ?? this.deliveryType,
      instructions: instructions ?? this.instructions,
      serviceType: serviceType ?? this.serviceType,
      total: total ?? this.total,
      items: items ?? this.items,
    );
  }

  @override
  String toString() {
    return 'OrderTrackingDto(orderId: $orderId, status: $status, '
        'progressStep: $progressStep, total: $total, items: ${items.length})';
  }
}

/// Nested DTO for order line items.
class OrderItemDto {
  final String name;
  final int qty;
  final double unitPrice;

  const OrderItemDto({
    required this.name,
    required this.qty,
    required this.unitPrice,
  });

  factory OrderItemDto.fromJson(Map<String, dynamic> json) {
    return OrderItemDto(
      name: json['name'] as String,
      qty: (json['qty'] as num).toInt(),
      unitPrice: (json['unitPrice'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'name': name, 'qty': qty, 'unitPrice': unitPrice};
  }

  OrderItemDto copyWith({String? name, int? qty, double? unitPrice}) {
    return OrderItemDto(
      name: name ?? this.name,
      qty: qty ?? this.qty,
      unitPrice: unitPrice ?? this.unitPrice,
    );
  }

  @override
  String toString() =>
      'OrderItemDto(name: $name, qty: $qty, unitPrice: $unitPrice)';
}
