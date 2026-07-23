class HomeSectionItemModel {
  final String id;
  final String name;
  final double price;
  final double? discountPrice;
  final String? imageUrl;
  final String categoryName;
  final String restaurantId;
  final String restaurantName;
  final String? restaurantLogo;
  final double restaurantRating;
  final String deliveryFee;
  final String deliveryTime;
  final int prepTimeMin;

  const HomeSectionItemModel({
    required this.id,
    required this.name,
    required this.price,
    this.discountPrice,
    this.imageUrl,
    required this.categoryName,
    required this.restaurantId,
    required this.restaurantName,
    this.restaurantLogo,
    required this.restaurantRating,
    required this.deliveryFee,
    required this.deliveryTime,
    required this.prepTimeMin,
  });

  factory HomeSectionItemModel.fromJson(Map<String, dynamic> j) =>
      HomeSectionItemModel(
        id: j['id'] as String,
        name: j['name'] as String,
        price: (j['price'] as num).toDouble(),
        discountPrice: (j['discountPrice'] as num?)?.toDouble(),
        imageUrl: j['imageUrl'] as String?,
        categoryName: j['categoryName'] as String,
        restaurantId: j['restaurantId'] as String,
        restaurantName: j['restaurantName'] as String,
        restaurantLogo: j['restaurantLogo'] as String?,
        restaurantRating: (j['restaurantRating'] as num).toDouble(),
        deliveryFee: j['deliveryFee'] as String,
        deliveryTime: j['deliveryTime'] as String,
        prepTimeMin: j['prepTimeMin'] as int,
      );

  bool get hasDiscount => discountPrice != null && discountPrice! < price;

  double get effectivePrice => discountPrice ?? price;

  String get discountLabel {
    if (!hasDiscount) return '';
    final pct = ((1 - discountPrice! / price) * 100).round();
    return '$pct% off';
  }
}
