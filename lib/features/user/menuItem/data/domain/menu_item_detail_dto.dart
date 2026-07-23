class MenuItemDetailDto {
  final String id;
  final String name;
  final String description;
  final double price; // Changed to double
  final double? discountPrice; // Changed to double?
  final String imageLink;
  final int prepTimeMin;
  final bool isPopular;
  final bool isAvailable;
  final int calories;
  final int sortOrder;
  final String categoryId;
  final String categoryName;
  final String restaurantId;
  final String restaurantName;
  final String restaurantLogo;
  final String restaurantBanner;
  final double restaurantRating;
  final int restaurantTotalReviews;
  final bool restaurantIsOpen;
  final String deliveryFee;
  final String deliveryTime;
  final double minOrderAmount; // Changed to double

  MenuItemDetailDto({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    this.discountPrice,
    required this.imageLink,
    required this.prepTimeMin,
    required this.isPopular,
    required this.isAvailable,
    required this.calories,
    required this.sortOrder,
    required this.categoryId,
    required this.categoryName,
    required this.restaurantId,
    required this.restaurantName,
    required this.restaurantLogo,
    required this.restaurantBanner,
    required this.restaurantRating,
    required this.restaurantTotalReviews,
    required this.restaurantIsOpen,
    required this.deliveryFee,
    required this.deliveryTime,
    required this.minOrderAmount,
  });

  factory MenuItemDetailDto.fromJson(Map<String, dynamic> json) {
    return MenuItemDetailDto(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      price: (json['price'] as num).toDouble(),
      // Convert to double
      discountPrice: json['discountPrice'] != null
          ? (json['discountPrice'] as num)
                .toDouble() // Convert to double
          : null,
      imageLink: json['imageLink'] as String,
      prepTimeMin: json['prepTimeMin'] as int,
      isPopular: json['isPopular'] as bool,
      isAvailable: json['isAvailable'] as bool,
      calories: json['calories'] as int,
      sortOrder: json['sortOrder'] as int,
      categoryId: json['categoryId'] as String,
      categoryName: json['categoryName'] as String,
      restaurantId: json['restaurantId'] as String,
      restaurantName: json['restaurantName'] as String,
      restaurantLogo: json['restaurantLogo'] as String,
      restaurantBanner: json['restaurantBanner'] as String,
      restaurantRating: (json['restaurantRating'] as num).toDouble(),
      restaurantTotalReviews: json['restaurantTotalReviews'] as int,
      restaurantIsOpen: json['restaurantIsOpen'] as bool,
      deliveryFee: json['deliveryFee'] as String,
      deliveryTime: json['deliveryTime'] as String,
      minOrderAmount: (json['minOrderAmount'] as num)
          .toDouble(), // Convert to double
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'discountPrice': discountPrice,
      'imageLink': imageLink,
      'prepTimeMin': prepTimeMin,
      'isPopular': isPopular,
      'isAvailable': isAvailable,
      'calories': calories,
      'sortOrder': sortOrder,
      'categoryId': categoryId,
      'categoryName': categoryName,
      'restaurantId': restaurantId,
      'restaurantName': restaurantName,
      'restaurantLogo': restaurantLogo,
      'restaurantBanner': restaurantBanner,
      'restaurantRating': restaurantRating,
      'restaurantTotalReviews': restaurantTotalReviews,
      'restaurantIsOpen': restaurantIsOpen,
      'deliveryFee': deliveryFee,
      'deliveryTime': deliveryTime,
      'minOrderAmount': minOrderAmount,
    };
  }
}
