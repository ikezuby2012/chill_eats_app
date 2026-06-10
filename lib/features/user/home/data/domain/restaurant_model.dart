import 'package:uber_eats/core/models/address_dto.dart';

class RestaurantDto {
  final String id;
  final String name;
  final String? description;
  final String? logoUrl;
  final String? bannerUrl;
  final double rating;
  final int totalReviews;
  final double deliveryFeeMin;
  final double deliveryFeeMax;
  final int estDeliveryMin;
  final int estDeliveryMax;
  final bool isOpen;
  final bool uberOnePartner;
  final List<AddressDto>? addresses;
  final double? distanceKm;

  const RestaurantDto({
    required this.id,
    required this.name,
    this.description,
    this.logoUrl,
    this.bannerUrl,
    required this.rating,
    required this.totalReviews,
    required this.deliveryFeeMin,
    required this.deliveryFeeMax,
    required this.estDeliveryMin,
    required this.estDeliveryMax,
    required this.isOpen,
    required this.uberOnePartner,
    this.addresses,
    this.distanceKm,
  });

  factory RestaurantDto.fromJson(Map<String, dynamic> j) {
    List<AddressDto>? parsedAddresses;
    if (j['addresses'] != null) {
      parsedAddresses = (j['addresses'] as List)
          .map(
            (addressJson) =>
                AddressDto.fromJson(addressJson as Map<String, dynamic>),
          )
          .toList();
    }

    return RestaurantDto(
      id: j['id'],
      name: j['name'],
      description: j['description'],
      logoUrl: j['logoUrl'],
      bannerUrl: j['bannerUrl'],
      rating: (j['rating'] as num).toDouble(),
      totalReviews: j['totalReviews'] ?? 0,
      deliveryFeeMin: (j['deliveryFeeMin'] as num).toDouble(),
      deliveryFeeMax: (j['deliveryFeeMax'] as num).toDouble(),
      estDeliveryMin: j['estDeliveryMin'] ?? 10,
      estDeliveryMax: j['estDeliveryMax'] ?? 30,
      isOpen: j['isOpen'] ?? false,
      uberOnePartner: j['uberOnePartner'] ?? false,
      addresses: parsedAddresses,
      distanceKm: j['distanceKm'] != null
          ? (j['distanceKm'] as num).toDouble()
          : null,
    );
  }

  String get deliveryFeeLabel {
    if (deliveryFeeMin == 0) return 'Free delivery';
    if (deliveryFeeMin == deliveryFeeMax)
      return '\$${deliveryFeeMin.toStringAsFixed(2)}';
    return '\$${deliveryFeeMin.toStringAsFixed(0)}–\$${deliveryFeeMax.toStringAsFixed(0)}';
  }

  String get deliveryTimeLabel => '$estDeliveryMin–$estDeliveryMax min';

  String get distanceLabel => distanceKm != null
      ? distanceKm! < 1
            ? '${(distanceKm! * 1000).round()} m'
            : '${distanceKm!.toStringAsFixed(1)} km'
      : '';
}
