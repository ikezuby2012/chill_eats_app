class AddressDto {
  final String id;
  final String? userId;
  final String label;
  final String street;
  final String city;
  final String state;
  final String country;
  final String postalCode;
  final double? latitude;
  final double? longitude;
  final String? latitudeRaw;
  final String? longitudeRaw;
  final bool isDefault;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? deliveryInstructions;
  final String? buildingType;
  final String? addressLabel;
  final Map<String, dynamic>? buildingDetails;


  AddressDto({
    required this.id,
    this.userId,
    required this.label,
    required this.street,
    required this.city,
    required this.state,
    required this.country,
    required this.postalCode,
    this.latitude,
    this.longitude,
    this.latitudeRaw,
    this.longitudeRaw,
    required this.isDefault,
    this.createdAt,
    this.updatedAt,
    this.deliveryInstructions,
    this.buildingType,
    this.addressLabel,
    this.buildingDetails
  });

  factory AddressDto.fromJson(Map<String, dynamic> json) {
    return AddressDto(
      id: json['id'] ?? '',
      userId: json['userId'],
      label: json['label'] ?? '',
      street: json['street'] ?? '',
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      country: json['country'] ?? '',
      postalCode: json['postalCode'] ?? '',
      latitude: json['latitude'] != null
          ? (json['latitude'] as num).toDouble()
          : null,
      longitude: json['longitude'] != null
          ? (json['longitude'] as num).toDouble()
          : null,
      latitudeRaw: json['latitudeRaw'],
      longitudeRaw: json['longitudeRaw'],
      isDefault: json['isDefault'] ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : null,
      deliveryInstructions: json['deliveryInstructions'],
      buildingType: json['buildingType'],
      addressLabel: json['addressLabel'],
      buildingDetails: json['buildingDetails']
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'label': label,
      'street': street,
      'city': city,
      'state': state,
      'country': country,
      'postalCode': postalCode,
      'latitude': latitude,
      'longitude': longitude,
      'latitudeRaw': latitudeRaw,
      'longitudeRaw': longitudeRaw,
      'isDefault': isDefault,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }
}

extension UserAddressListExtension on List<AddressDto> {
  AddressDto? get isDefault {
    if (isEmpty) return null;

    return firstWhere(
          (address) => address.isDefault,
      orElse: () => first,
    );
  }
}