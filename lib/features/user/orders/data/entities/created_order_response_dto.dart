import 'package:equatable/equatable.dart';
import 'package:uber_eats/core/models/address_dto.dart';
import 'package:uber_eats/core/models/app_user.dart';
import 'package:uber_eats/features/user/home/data/domain/restaurant_model.dart';

class CreatedOrderResponseDto extends Equatable {
  final String id;
  final String customerId;
  final AppUser? customer;
  final String restaurantId;
  final RestaurantDto restaurant;
  final String? riderId;
  final AppUser? rider;
  final String addressId;
  final AddressDto address;
  final String orderStatus;
  final double subTotal;
  final double deliveryFee;
  final double discount;
  final double tax;
  final double total;
  final String? promoCode;
  final String? paymentRef;
  final String? notes;
  final String? contactEmail;
  final String? contactPhone;
  final String? contactName;
  final String? cancellationNotes;
  final String orderCode;
  final DateTime? checkoutAt;
  final DateTime? acceptedAt;
  final DateTime? pickedUpAt;
  final DateTime? deliveredAt;
  final DateTime createdAt;
  final String createdBy;
  final DateTime? updatedAt;
  final String? updatedBy;
  final int? estimatedDeliveryMinutes;
  final int? estimatedTravelMinutes;

  const CreatedOrderResponseDto({
    required this.id,
    required this.customerId,
    this.customer,
    required this.restaurantId,
    required this.restaurant,
    this.riderId,
    this.rider,
    required this.addressId,
    required this.address,
    required this.orderStatus,
    required this.subTotal,
    required this.deliveryFee,
    required this.discount,
    required this.tax,
    required this.total,
    this.promoCode,
    this.paymentRef,
    this.notes,
    this.contactEmail,
    this.contactPhone,
    this.contactName,
    this.cancellationNotes,
    required this.orderCode,
    this.checkoutAt,
    this.acceptedAt,
    this.pickedUpAt,
    this.deliveredAt,
    required this.createdAt,
    required this.createdBy,
    this.updatedAt,
    this.updatedBy,
    this.estimatedDeliveryMinutes,
    this.estimatedTravelMinutes,
  });

  factory CreatedOrderResponseDto.fromJson(Map<String, dynamic> json) {
    return CreatedOrderResponseDto(
      id: json['id'] as String,
      customerId: json['customerId'] as String,
      customer: json['customer'] != null
          ? AppUser.fromJson(json['customer'] as Map<String, dynamic>)
          : null,
      restaurantId: json['restaurantId'] as String,
      restaurant: RestaurantDto.fromJson(json['restaurant'] as Map<String, dynamic>),
      riderId: json['riderId'] as String?,
      rider: json['rider'] != null
          ? AppUser.fromJson(json['rider'] as Map<String, dynamic>)
          : null,
      addressId: json['addressId'] as String,
      address: AddressDto.fromJson(json['address'] as Map<String, dynamic>),
      orderStatus: json['orderStatus'] as String,
      subTotal: (json['subTotal'] as num).toDouble(),
      deliveryFee: (json['deliveryFee'] as num).toDouble(),
      discount: (json['discount'] as num).toDouble(),
      tax: (json['tax'] as num).toDouble(),
      total: (json['total'] as num).toDouble(),
      promoCode: json['promoCode'] as String?,
      paymentRef: json['paymentRef'] as String?,
      notes: json['notes'] as String?,
      contactEmail: json['contactEmail'] as String?,
      contactPhone: json['contactPhone'] as String?,
      contactName: json['contactName'] as String?,
      cancellationNotes: json['cancellationNotes'] as String?,
      orderCode: json['orderCode'] as String,
      checkoutAt: json['checkoutAt'] != null
          ? DateTime.parse(json['checkoutAt'] as String)
          : null,
      acceptedAt: json['acceptedAt'] != null
          ? DateTime.parse(json['acceptedAt'] as String)
          : null,
      pickedUpAt: json['pickedUpAt'] != null
          ? DateTime.parse(json['pickedUpAt'] as String)
          : null,
      deliveredAt: json['deliveredAt'] != null
          ? DateTime.parse(json['deliveredAt'] as String)
          : null,
      createdAt: DateTime.parse(json['createdAt'] as String),
      createdBy: json['createdBy'] as String,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
      updatedBy: json['updatedBy'] as String?,
      estimatedDeliveryMinutes: json['estimatedDeliveryMinutes'] as int?,
      estimatedTravelMinutes: json['estimatedTravelMinutes'] as int?,
    );
  }


  CreatedOrderResponseDto copyWith({
    String? id,
    String? customerId,
    AppUser? customer,
    String? restaurantId,
    RestaurantDto? restaurant,
    String? riderId,
    AppUser? rider,
    String? addressId,
    AddressDto? address,
    String? orderStatus,
    double? subTotal,
    double? deliveryFee,
    double? discount,
    double? tax,
    double? total,
    String? promoCode,
    String? paymentRef,
    String? notes,
    String? contactEmail,
    String? contactPhone,
    String? contactName,
    String? cancellationNotes,
    String? orderCode,
    DateTime? checkoutAt,
    DateTime? acceptedAt,
    DateTime? pickedUpAt,
    DateTime? deliveredAt,
    DateTime? createdAt,
    String? createdBy,
    DateTime? updatedAt,
    String? updatedBy,
    int? estimatedDeliveryMinutes,
    int? estimatedTravelMinutes,
  }) {
    return CreatedOrderResponseDto(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      customer: customer ?? this.customer,
      restaurantId: restaurantId ?? this.restaurantId,
      restaurant: restaurant ?? this.restaurant,
      riderId: riderId ?? this.riderId,
      rider: rider ?? this.rider,
      addressId: addressId ?? this.addressId,
      address: address ?? this.address,
      orderStatus: orderStatus ?? this.orderStatus,
      subTotal: subTotal ?? this.subTotal,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      discount: discount ?? this.discount,
      tax: tax ?? this.tax,
      total: total ?? this.total,
      promoCode: promoCode ?? this.promoCode,
      paymentRef: paymentRef ?? this.paymentRef,
      notes: notes ?? this.notes,
      contactEmail: contactEmail ?? this.contactEmail,
      contactPhone: contactPhone ?? this.contactPhone,
      contactName: contactName ?? this.contactName,
      cancellationNotes: cancellationNotes ?? this.cancellationNotes,
      orderCode: orderCode ?? this.orderCode,
      checkoutAt: checkoutAt ?? this.checkoutAt,
      acceptedAt: acceptedAt ?? this.acceptedAt,
      pickedUpAt: pickedUpAt ?? this.pickedUpAt,
      deliveredAt: deliveredAt ?? this.deliveredAt,
      createdAt: createdAt ?? this.createdAt,
      createdBy: createdBy ?? this.createdBy,
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
      estimatedDeliveryMinutes:
      estimatedDeliveryMinutes ?? this.estimatedDeliveryMinutes,
      estimatedTravelMinutes:
      estimatedTravelMinutes ?? this.estimatedTravelMinutes,
    );
  }

  @override
  List<Object?> get props => [
    id,
    customerId,
    customer,
    restaurantId,
    restaurant,
    riderId,
    rider,
    addressId,
    address,
    orderStatus,
    subTotal,
    deliveryFee,
    discount,
    tax,
    total,
    promoCode,
    paymentRef,
    notes,
    contactEmail,
    contactPhone,
    contactName,
    cancellationNotes,
    orderCode,
    checkoutAt,
    acceptedAt,
    pickedUpAt,
    deliveredAt,
    createdAt,
    createdBy,
    updatedAt,
    updatedBy,
    estimatedDeliveryMinutes,
    estimatedTravelMinutes,
  ];
}