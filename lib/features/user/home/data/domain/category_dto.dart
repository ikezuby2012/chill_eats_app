class CategoryDto {
  final String id;
  final String name;
  final int? displayOrder;
  final bool isActive;

  CategoryDto({
    required this.id,
    required this.name,
    this.displayOrder,
    required this.isActive,
  });

  factory CategoryDto.fromJson(Map<String, dynamic> json) {
    return CategoryDto(
      id: json['id'] as String,
      name: json['name'] as String,
      displayOrder: json['displayOrder'] as int?,
      isActive: json['isActive'] as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'displayOrder': displayOrder,
      'isActive': isActive,
    };
  }
}