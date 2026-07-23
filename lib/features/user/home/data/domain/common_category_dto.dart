class CommonCategoryDto {
  final String name;
  final int restaurantCount;
  final String? iconUrl;

  const CommonCategoryDto({
    required this.name,
    required this.restaurantCount,
    this.iconUrl,
  });

  factory CommonCategoryDto.fromJson(Map<String, dynamic> json) =>
      CommonCategoryDto(
        name: json['name'] ?? "",
        restaurantCount: json['restaurantCount'] ?? 0,
        iconUrl: json['iconUrl'] ?? "",
      );

  Map<String, dynamic> toJson() => {
    'name': name,
    'restaurantCount': restaurantCount,
    'iconUrl': iconUrl,
  };
}
