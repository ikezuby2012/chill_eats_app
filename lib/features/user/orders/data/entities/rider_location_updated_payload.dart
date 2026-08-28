class RiderLocationUpdatedPayload {
  final String riderId;
  final String orderId;
  final double latitude;
  final double longitude;
  final double? bearing;
  final double? speed;
  final DateTime recordedAt;

  const RiderLocationUpdatedPayload({
    required this.riderId,
    required this.orderId,
    required this.latitude,
    required this.longitude,
    this.bearing,
    this.speed,
    required this.recordedAt,
  });

  factory RiderLocationUpdatedPayload.fromJson(
      Map<String, dynamic> json,
      ) {
    return RiderLocationUpdatedPayload(
      riderId: json['riderId'] as String,
      orderId: json['orderId'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      bearing: (json['bearing'] as num?)?.toDouble(),
      speed: (json['speed'] as num?)?.toDouble(),
      recordedAt: DateTime.parse(json['recordedAt'] as String),
    );
  }
}