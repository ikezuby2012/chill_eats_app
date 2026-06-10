import 'package:uber_eats/features/user/home/data/domain/menu_item_dto.dart';

class MenuCategoryDto {
  final String id;
  final String name;
  final int displayOrder;
  final List<MenuItemDto> items;

  const MenuCategoryDto({
    required this.id,
    required this.name,
    required this.displayOrder,
    required this.items,
  });

  factory MenuCategoryDto.fromJson(Map<String, dynamic> j) => MenuCategoryDto(
    id:           j['id'],
    name:         j['name'],
    displayOrder: j['displayOrder'] ?? 0,
    items: (j['items'] as List<dynamic>? ?? [])
        .map((e) => MenuItemDto.fromJson(e))
        .toList(),
  );
}