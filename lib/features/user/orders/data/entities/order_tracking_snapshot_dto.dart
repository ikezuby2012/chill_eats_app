import 'package:uber_eats/core/models/address_dto.dart';
import 'package:uber_eats/core/models/rider_location_dto.dart';

class OrderTrackingSnapshotDto {
  final String orderId;
  final String status;
  final RiderLocationDto? riderLocation;
  final AddressDto? deliveryAddress;
  final int? estimatedMinutesRemaining;

  const OrderTrackingSnapshotDto({
    required this.orderId,
    required this.status,
    this.riderLocation,
    this.deliveryAddress,
    this.estimatedMinutesRemaining,
  });

  factory OrderTrackingSnapshotDto.fromJson(
      Map<String, dynamic> json,
      ) {
    return OrderTrackingSnapshotDto(
      orderId: json['orderId'],
      status: json['status'] ?? '',
      riderLocation: json['riderLocation'] != null
          ? RiderLocationDto.fromJson(json['riderLocation'])
          : null,
      deliveryAddress: json['deliveryAddress'] != null
          ? AddressDto.fromJson(json['deliveryAddress'])
          : null,
      estimatedMinutesRemaining:
      json['estimatedMinutesRemaining'],
    );
  }
}