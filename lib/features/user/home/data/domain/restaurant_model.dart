import 'package:latlong2/latlong.dart';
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
  final List<AddressDto>? addresses;
  final double? distanceKm;
  final String? ownerId;
  final String? phoneNumber;
  final String? email;
  final AddressDto? address;
  final String? addressId;
  final double? minOrderAmount;
  final bool isActive;
  final bool isCompanyPartner;
  final String? createdAt;
  final String? updatedAt;
  final String? createdBy;
  final String? updatedBy;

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
    this.addresses = const [],
    this.distanceKm,
    this.ownerId,
    this.phoneNumber,
    this.email,
    this.address,
    this.addressId,
    this.minOrderAmount,
    required this.isActive,
    required this.isCompanyPartner,
    this.createdAt,
    this.updatedAt,
    this.createdBy,
    this.updatedBy,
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
      addresses: parsedAddresses,
      distanceKm: j['distanceKm'] != null
          ? (j['distanceKm'] as num).toDouble()
          : null,
      ownerId: j['ownerId'],
      phoneNumber: j['phoneNumber'],
      email: j['email'],
      address: j['address'] != null
          ? AddressDto.fromJson(j['address'] as Map<String, dynamic>)
          : null,
      addressId: j['addressId'],
      minOrderAmount: j['minOrderAmount'] != null
          ? (j['minOrderAmount'] as num).toDouble()
          : null,
      isActive: j['isActive'] ?? false,
      isCompanyPartner: j['isCompanyPartner'] ?? false,
      createdAt: j['createdAt'],
      updatedAt: j['updatedAt'],
      createdBy: j['createdBy'],
      updatedBy: j['updatedBy'],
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

  String get location {
    if (addresses == null || addresses!.isEmpty) return '';

    // First, try to find an address with isDefault = true
    final defaultAddress = addresses!.firstWhere(
          (addr) => addr.isDefault == true,
      orElse: () => addresses!.first, // fallback to first address
    );

    return '${defaultAddress.street}, ${defaultAddress.city}, ${defaultAddress.state}, ${defaultAddress.country}';
  }
}

extension RestaurantCoordinatesExtractor on List<RestaurantDto> {

  List<LatLng> toDistinctCoordinatesLng() {
    final coordinates = <LatLng>[];
    final seenPairs = <String>{};

    for (final restaurant in this) {
      if (restaurant.addresses == null) continue;

      for (final addr in restaurant.addresses!) {
        double? lat;
        double? lng;

        if (addr.latitude != null && addr.longitude != null) {
          lat = addr.latitude!;
          lng = addr.longitude!;
        } else if (addr.latitudeRaw != null &&
            addr.longitudeRaw != null) {
          lat = double.tryParse(addr.latitudeRaw!);
          lng = double.tryParse(addr.longitudeRaw!);
        }

        if (lat == null || lng == null) continue;

        final key = '$lat,$lng';

        if (seenPairs.add(key)) {
          print(key);
          coordinates.add(LatLng(lat, lng));
        }
      }
    }

    return coordinates;
  }

  List<LatLng> toDistinctAddressCoordinates() {
    final coordinates = <LatLng>[];
    final seenPairs = <String>{};

    for (final restaurant in this) {
      final addr = restaurant.address;

      if (addr == null) continue;

      double? lat;
      double? lng;

      if (addr.latitude != null && addr.longitude != null) {
        lat = addr.latitude!;
        lng = addr.longitude!;
      } else if (addr.latitudeRaw != null &&
          addr.longitudeRaw != null) {
        lat = double.tryParse(addr.latitudeRaw!);
        lng = double.tryParse(addr.longitudeRaw!);
      }

      if (lat == null || lng == null) continue;

      final key = '$lat,$lng';

      if (seenPairs.add(key)) {
        coordinates.add(LatLng(lat, lng));
      }
    }

    return coordinates;
  }
}
