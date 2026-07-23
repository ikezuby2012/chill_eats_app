class RelatedMenuItemDto {
  final String id;
  final String name;
  final String description;
  final double price;
  final double? discountPrice;
  final String imageLink;
  final int prepTimeMin;
  final bool isPopular;
  final String categoryName;

  RelatedMenuItemDto({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    this.discountPrice,
    required this.imageLink,
    required this.prepTimeMin,
    required this.isPopular,
    required this.categoryName,
  });

  factory RelatedMenuItemDto.fromJson(Map<String, dynamic> json) {
    return RelatedMenuItemDto(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      price: (json['price'] as num).toDouble(),
      discountPrice: json['discountPrice'] != null
          ? (json['discountPrice'] as num).toDouble()
          : null,
      imageLink: json['imageLink'] as String,
      prepTimeMin: json['prepTimeMin'] as int,
      isPopular: json['isPopular'] as bool,
      categoryName: json['categoryName'] as String,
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
      'categoryName': categoryName,
    };
  }
}