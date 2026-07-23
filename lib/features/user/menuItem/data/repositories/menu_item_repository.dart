import 'package:uber_eats/core/api/api_client.dart';
import 'package:uber_eats/features/user/menuItem/data/domain/menu_item_detail_dto.dart';
import 'package:uber_eats/features/user/menuItem/data/domain/related_menu_item_dto.dart';

class MenuItemRepository {
  final ApiClient _api;

  MenuItemRepository(this._api);

  Future<MenuItemDetailDto> getSelectedMenuItem({required String Id}) {
    return _api.getObject(
      endpoint: "/restaurant/menu-item/$Id",
      fromJson: MenuItemDetailDto.fromJson,
    );
  }

  Future<List<RelatedMenuItemDto>> getRelatedMenuItem({
    required String RestaurantId,
    required String MenuItemId,
    int Limit = 10,
  }) {
    return _api.getList(
      endpoint: "/restaurant/$RestaurantId/menu-item/related",
      queryParameters: {"excludeMenuItemId": MenuItemId, "limit": Limit},
      fromJson: RelatedMenuItemDto.fromJson,
    );
  }
}
