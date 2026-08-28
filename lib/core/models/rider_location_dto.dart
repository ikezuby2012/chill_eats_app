import 'dart:convert';

class RiderLocationDto {
  final String id;
  final String riderId;
  final String orderId;
  final double? latitude;
  final double? longitude;
  final double? accuracy;
  final double? bearing;
  final double? speed;
  final DateTime? createdAt;
  final String? createdBy;
  final DateTime? updatedAt;
  final String? updatedBy;

  const RiderLocationDto({
    required this.id,
    required this.riderId,
    required this.orderId,
    this.latitude,
    this.longitude,
    this.accuracy,
    this.bearing,
    this.speed,
    this.createdAt,
    this.createdBy,
    this.updatedAt,
    this.updatedBy,
  });

  factory RiderLocationDto.fromJson(Map<String, dynamic> json) {
    return RiderLocationDto(
      id: json['id'] as String,
      riderId: json['riderId'] as String,
      orderId: json['orderId'] as String,
      latitude: _toDouble(json['latitude']),
      // C# property is misspelled as "Longitiude" — try all common variants
      longitude: _toDouble(
        json['Longitiude'] ?? json['longitude'] ?? json['Longitude'],
      ),
      accuracy: _toDouble(json['accuracy']),
      bearing: _toDouble(json['bearing']),
      speed: _toDouble(json['speed']),
      createdAt: _toDateTime(json['createdAt']),
      createdBy: json['createdBy'] as String?,
      updatedAt: _toDateTime(json['updatedAt']),
      updatedBy: json['updatedBy'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'riderId': riderId,
      'orderId': orderId,
      'latitude': latitude,
      // Send the correct spelling; fix the backend typo when possible
      'longitude': longitude,
      'accuracy': accuracy,
      'bearing': bearing,
      'speed': speed,
      'createdAt': createdAt?.toIso8601String(),
      'createdBy': createdBy,
      'updatedAt': updatedAt?.toIso8601String(),
      'updatedBy': updatedBy,
    };
  }

  factory RiderLocationDto.fromRawJson(String str) =>
      RiderLocationDto.fromJson(json.decode(str) as Map<String, dynamic>);

  String toRawJson() => json.encode(toJson());

  RiderLocationDto copyWith({
    String? id,
    String? riderId,
    String? orderId,
    double? latitude,
    double? longitude,
    double? accuracy,
    double? bearing,
    double? speed,
    DateTime? createdAt,
    String? createdBy,
    DateTime? updatedAt,
    String? updatedBy,
  }) {
    return RiderLocationDto(
      id: id ?? this.id,
      riderId: riderId ?? this.riderId,
      orderId: orderId ?? this.orderId,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      accuracy: accuracy ?? this.accuracy,
      bearing: bearing ?? this.bearing,
      speed: speed ?? this.speed,
      createdAt: createdAt ?? this.createdAt,
      createdBy: createdBy ?? this.createdBy,
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
    );
  }

  @override
  String toString() {
    return 'RiderLocationDto(id: $id, riderId: $riderId, orderId: $orderId, '
        'lat: $latitude, lng: $longitude, accuracy: $accuracy, '
        'bearing: $bearing, speed: $speed, createdAt: $createdAt)';
  }

  // ─── Helpers ───────────────────────────────────────────────

  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    return (value as num).toDouble();
  }

  static DateTime? _toDateTime(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    return DateTime.tryParse(value as String);
  }
}