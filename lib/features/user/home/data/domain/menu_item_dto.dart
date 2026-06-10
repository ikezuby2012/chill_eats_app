class MenuItemDto {
  final String  id;
  final String  name;
  final String? description;
  final double  price;
  final double? discountPrice;
  final String? imageUrl;
  final int?    calories;
  final int     prepTimeMin;
  final bool    isAvailable;
  final bool    isPopular;

  const MenuItemDto({
    required this.id,
    required this.name,
    this.description,
    required this.price,
    this.discountPrice,
    this.imageUrl,
    this.calories,
    required this.prepTimeMin,
    required this.isAvailable,
    required this.isPopular,
  });

  factory MenuItemDto.fromJson(Map<String, dynamic> j) => MenuItemDto(
    id:            j['id'],
    name:          j['name'],
    description:   j['description'],
    price:         (j['price'] as num).toDouble(),
    discountPrice: j['discountPrice'] != null ? (j['discountPrice'] as num).toDouble() : null,
    imageUrl:      j['imageUrl'],
    calories:      j['calories'],
    prepTimeMin:   j['prepTimeMin'] ?? 15,
    isAvailable:   j['isAvailable'] ?? true,
    isPopular:     j['isPopular'] ?? false,
  );

  double get effectivePrice => discountPrice ?? price;
  bool get hasDiscount => discountPrice != null && discountPrice! < price;
}