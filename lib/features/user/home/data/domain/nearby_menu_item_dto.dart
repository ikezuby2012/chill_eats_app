class NearbyMenuItemDto {
  final String menuItemId;
  final String menuItemName;
  final String menuItemDescription;
  final double price;
  final double? discountPrice;
  final String imageLink;
  final int prepTimeMin;
  final bool isPopular;
  final int calories;
  final String categoryId;
  final String categoryName;
  final String restaurantId;
  final String restaurantName;
  final String restaurantLogo;
  final double restaurantRating;
  final bool restaurantIsOpen;
  final String deliveryFee;
  final String deliveryTime;

  NearbyMenuItemDto({
    required this.menuItemId,
    required this.menuItemName,
    required this.menuItemDescription,
    required this.price,
    this.discountPrice,
    required this.imageLink,
    required this.prepTimeMin,
    required this.isPopular,
    required this.calories,
    required this.categoryId,
    required this.categoryName,
    required this.restaurantId,
    required this.restaurantName,
    required this.restaurantLogo,
    required this.restaurantRating,
    required this.restaurantIsOpen,
    required this.deliveryFee,
    required this.deliveryTime,
  });

  factory NearbyMenuItemDto.fromJson(Map<String, dynamic> json) {
    return NearbyMenuItemDto(
      menuItemId: json['menuItemId'] as String,
      menuItemName: json['menuItemName'] as String,
      menuItemDescription: json['menuItemDescription'] as String,
      price: (json['price'] as num).toDouble(),
      discountPrice: json['discountPrice'] != null
          ? (json['discountPrice'] as num).toDouble()
          : null,
      imageLink: json['imageLink'] as String,
      prepTimeMin: json['prepTimeMin'] as int,
      isPopular: json['isPopular'] as bool,
      calories: json['calories'] as int,
      categoryId: json['categoryId'] as String,
      categoryName: json['categoryName'] as String,
      restaurantId: json['restaurantId'] as String,
      restaurantName: json['restaurantName'] as String,
      restaurantLogo: json['restaurantLogo'] as String,
      restaurantRating: (json['restaurantRating'] as num).toDouble(),
      restaurantIsOpen: json['restaurantIsOpen'] as bool,
      deliveryFee: json['deliveryFee'] as String,
      deliveryTime: json['deliveryTime'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'menuItemId': menuItemId,
      'menuItemName': menuItemName,
      'menuItemDescription': menuItemDescription,
      'price': price,
      'discountPrice': discountPrice,
      'imageLink': imageLink,
      'prepTimeMin': prepTimeMin,
      'isPopular': isPopular,
      'calories': calories,
      'categoryId': categoryId,
      'categoryName': categoryName,
      'restaurantId': restaurantId,
      'restaurantName': restaurantName,
      'restaurantLogo': restaurantLogo,
      'restaurantRating': restaurantRating,
      'restaurantIsOpen': restaurantIsOpen,
      'deliveryFee': deliveryFee,
      'deliveryTime': deliveryTime,
    };
  }
}