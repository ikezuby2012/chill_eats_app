class AfricaCuisineItemModel {
  final String  menuItemId;
  final String  name;
  final double  price;
  final double? discountPrice;
  final String? imageUrl;
  final String  categoryName;
  final String  restaurantId;
  final String  restaurantName;
  final String? restaurantLogo;

  const AfricaCuisineItemModel({
    required this.menuItemId,
    required this.name,
    required this.price,
    this.discountPrice,
    this.imageUrl,
    required this.categoryName,
    required this.restaurantId,
    required this.restaurantName,
    this.restaurantLogo,
  });

  factory AfricaCuisineItemModel.fromJson(Map<String, dynamic> j) => AfricaCuisineItemModel(
    menuItemId:     j['menuItemId']     as String,
    name:           j['name']           as String,
    price:          (j['price']         as num).toDouble(),
    discountPrice:  (j['discountPrice'] as num?)?.toDouble(),
    imageUrl:       j['imageUrl']       as String?,
    categoryName:   j['categoryName']   as String,
    restaurantId:   j['restaurantId']   as String,
    restaurantName: j['restaurantName'] as String,
    restaurantLogo: j['restaurantLogo'] as String?,
  );
}