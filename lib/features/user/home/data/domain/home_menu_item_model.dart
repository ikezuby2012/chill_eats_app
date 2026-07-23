// lib/features/customer/home/data/models/home_menu_item_model.dart

class HomeMenuItemModel {
  final String  menuItemId;
  final String  menuItemName;
  final String? menuItemImage;
  final double  price;
  final double? discountPrice;
  final int     prepTimeMin;
  final String  restaurantId;
  final String  restaurantName;
  final String? restaurantLogo;
  final double  restaurantRating;
  final String  deliveryFee;
  final String  deliveryTime;
  final String? description;

  const HomeMenuItemModel({
    required this.menuItemId,
    required this.menuItemName,
    this.menuItemImage,
    required this.price,
    this.discountPrice,
    required this.prepTimeMin,
    required this.restaurantId,
    required this.restaurantName,
    this.restaurantLogo,
    required this.restaurantRating,
    required this.deliveryFee,
    required this.deliveryTime,
    this.description
  });

  factory HomeMenuItemModel.fromJson(Map<String, dynamic> j) =>
      HomeMenuItemModel(
        menuItemId:       j['menuItemId']       as String,
        menuItemName:     j['menuItemName']      as String,
        menuItemImage:    j['menuItemImage']     as String?,
        price:            (j['price']            as num).toDouble(),
        discountPrice:    (j['discountPrice']    as num?)?.toDouble(),
        prepTimeMin:      j['prepTimeMin']       as int,
        restaurantId:     j['restaurantId']      as String,
        restaurantName:   j['restaurantName']    as String,
        restaurantLogo:   j['restaurantLogo']    as String?,
        restaurantRating: (j['restaurantRating'] as num).toDouble(),
        deliveryFee:      j['deliveryFee']       as String,
        deliveryTime:     j['deliveryTime']      as String,
        description:      j['description'] ?? "",
      );

  Map<String, dynamic> toJson() => {
    'menuItemId':       menuItemId,
    'menuItemName':     menuItemName,
    'menuItemImage':    menuItemImage,
    'price':            price,
    'discountPrice':    discountPrice,
    'prepTimeMin':      prepTimeMin,
    'restaurantId':     restaurantId,
    'restaurantName':   restaurantName,
    'restaurantLogo':   restaurantLogo,
    'restaurantRating': restaurantRating,
    'deliveryFee':      deliveryFee,
    'deliveryTime':     deliveryTime,
  };

  // ── computed helpers ───────────────────────────────────────────────────────

  /// True when a lower discountPrice exists
  bool get hasDiscount =>
      discountPrice != null && discountPrice! < price;

  /// The price the customer actually pays
  double get effectivePrice => discountPrice ?? price;

  /// Formatted saving e.g. "15% off"
  String get discountLabel {
    if (!hasDiscount) return '';
    final pct = ((1 - discountPrice! / price) * 100).round();
    return '$pct% off';
  }

  /// Amount saved in raw decimal
  double get savingsAmount => hasDiscount ? price - discountPrice! : 0.0;

  /// True when prepTimeMin is under 15 — used to show a "Quick" badge
  bool get isQuick => prepTimeMin <= 15;

  HomeMenuItemModel copyWith({
    String?  menuItemId,
    String?  menuItemName,
    String?  menuItemImage,
    double?  price,
    double?  discountPrice,
    int?     prepTimeMin,
    String?  restaurantId,
    String?  restaurantName,
    String?  restaurantLogo,
    double?  restaurantRating,
    String?  deliveryFee,
    String?  deliveryTime,
  }) =>
      HomeMenuItemModel(
        menuItemId:       menuItemId       ?? this.menuItemId,
        menuItemName:     menuItemName     ?? this.menuItemName,
        menuItemImage:    menuItemImage    ?? this.menuItemImage,
        price:            price            ?? this.price,
        discountPrice:    discountPrice    ?? this.discountPrice,
        prepTimeMin:      prepTimeMin      ?? this.prepTimeMin,
        restaurantId:     restaurantId     ?? this.restaurantId,
        restaurantName:   restaurantName   ?? this.restaurantName,
        restaurantLogo:   restaurantLogo   ?? this.restaurantLogo,
        restaurantRating: restaurantRating ?? this.restaurantRating,
        deliveryFee:      deliveryFee      ?? this.deliveryFee,
        deliveryTime:     deliveryTime     ?? this.deliveryTime,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is HomeMenuItemModel &&
              runtimeType == other.runtimeType &&
              menuItemId == other.menuItemId;

  @override
  int get hashCode => menuItemId.hashCode;

  @override
  String toString() =>
      'HomeMenuItemModel(id: $menuItemId, name: $menuItemName, '
          'price: $price, restaurant: $restaurantName)';
}