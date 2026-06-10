class RestaurantQueryParams {
  final int page;
  final int pageSize;
  final double? lat;
  final double? lng;
  final double radius;
  final String? category;
  final bool? isOpen;
  final bool? uberOne;
  final double? minRating;
  final String? search;
  final String sortBy; // distance | rating | deliveryTime

  const RestaurantQueryParams({
    this.page      = 1,
    this.pageSize  = 20,
    this.lat,
    this.lng,
    this.radius    = 10,
    this.category,
    this.isOpen,
    this.uberOne,
    this.minRating,
    this.search,
    this.sortBy    = 'distance',
  });

  Map<String, dynamic> toQueryMap() => {
    'page': page,
    'pageSize': pageSize,
    if (lat != null) 'lat': lat,
    if (lng != null) 'lng': lng,
    'radius': radius,
    if (category != null) 'category': category,
    if (isOpen != null) 'isOpen': isOpen,
    if (uberOne != null) 'uberOne': uberOne,
    if (minRating != null) 'minRating': minRating,
    if (search != null) 'search': search,
    'sortBy': sortBy,
  };

  RestaurantQueryParams copyWith({
    int? page, int? pageSize, double? lat, double? lng, double? radius,
    String? category, bool? isOpen, bool? uberOne, double? minRating,
    String? search, String? sortBy,
  }) =>
      RestaurantQueryParams(
        page:      page      ?? this.page,
        pageSize:  pageSize  ?? this.pageSize,
        lat:       lat       ?? this.lat,
        lng:       lng       ?? this.lng,
        radius:    radius    ?? this.radius,
        category:  category  ?? this.category,
        isOpen:    isOpen    ?? this.isOpen,
        uberOne:   uberOne   ?? this.uberOne,
        minRating: minRating ?? this.minRating,
        search:    search    ?? this.search,
        sortBy:    sortBy    ?? this.sortBy,
      );
}
