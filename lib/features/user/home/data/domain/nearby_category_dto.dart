class NearbyCategoryDto {
  final String categoryId;
  final String categoryName;
  final int sortOrder;
  final String restaurantId;
  final String restaurantName;
  final String? restaurantLogo;
  final double restaurantRating;
  final bool restaurantIsOpen;
  final int menuItemCount;

  const NearbyCategoryDto({
    required this.categoryId,
    required this.categoryName,
    required this.sortOrder,
    required this.restaurantId,
    required this.restaurantName,
    this.restaurantLogo,
    required this.restaurantRating,
    required this.restaurantIsOpen,
    required this.menuItemCount,
  });

  factory NearbyCategoryDto.fromJson(Map<String, dynamic> json) {
    return NearbyCategoryDto(
      categoryId: json['categoryId'] as String,
      categoryName: json['categoryName'] as String,
      sortOrder: json['sortOrder'] ?? 0,
      restaurantId: json['restaurantId'] as String,
      restaurantName: json['restaurantName'] as String,
      restaurantLogo: json['restaurantLogo'] as String?,
      restaurantRating: (json['restaurantRating'] as num?)?.toDouble() ?? 0.0,
      restaurantIsOpen: json['restaurantIsOpen'] ?? false,
      menuItemCount: json['menuItemCount'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'categoryId': categoryId,
      'categoryName': categoryName,
      'sortOrder': sortOrder,
      'restaurantId': restaurantId,
      'restaurantName': restaurantName,
      'restaurantLogo': restaurantLogo,
      'restaurantRating': restaurantRating,
      'restaurantIsOpen': restaurantIsOpen,
      'menuItemCount': menuItemCount,
    };
  }

  NearbyCategoryDto copyWith({
    String? categoryId,
    String? categoryName,
    int? sortOrder,
    String? restaurantId,
    String? restaurantName,
    String? restaurantLogo,
    double? restaurantRating,
    bool? restaurantIsOpen,
    int? menuItemCount,
  }) {
    return NearbyCategoryDto(
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      sortOrder: sortOrder ?? this.sortOrder,
      restaurantId: restaurantId ?? this.restaurantId,
      restaurantName: restaurantName ?? this.restaurantName,
      restaurantLogo: restaurantLogo ?? this.restaurantLogo,
      restaurantRating: restaurantRating ?? this.restaurantRating,
      restaurantIsOpen: restaurantIsOpen ?? this.restaurantIsOpen,
      menuItemCount: menuItemCount ?? this.menuItemCount,
    );
  }
}
