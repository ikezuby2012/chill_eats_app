import 'package:uber_eats/core/api/api_client.dart';
import 'package:uber_eats/core/api/api_response.dart';
import 'package:uber_eats/features/user/home/data/domain/common_category_dto.dart';
import 'package:uber_eats/features/user/home/data/domain/nearby_category_dto.dart';

class CategoryRepository {
  final ApiClient _api;

  CategoryRepository(this._api);

  Future<List<CommonCategoryDto>> getCommonCategories({int limit = 10}) {
    return _api.getList(
      endpoint: "/restaurant/common-categories",
      queryParameters: {"limit": limit},
      fromJson: CommonCategoryDto.fromJson,
    );
  }

  Future<PaginatedData<NearbyCategoryDto>> getNearbyCategories({
    required double lat,
    required double lng,
    double radius = 5,
    int pageSize = 20,
  }) {
    return _api.getPaged(
      endpoint: "/restaurant/nearby-categories",
      queryParameters: {'lat': lat, 'lng': lng, 'radiuskm': radius, 'pageSize': pageSize},
      fromJson: NearbyCategoryDto.fromJson,
    );
  }
}
