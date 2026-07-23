import 'package:uber_eats/core/api/api_client.dart';
import 'package:uber_eats/core/api/api_response.dart';
import 'package:uber_eats/features/user/home/data/domain/africa_cuisine_item_model.dart';
import 'package:uber_eats/features/user/home/data/domain/home_menu_item_model.dart';
import 'package:uber_eats/features/user/home/data/domain/home_section_item_model.dart';
import 'package:uber_eats/features/user/home/data/domain/nearby_menu_item_dto.dart';

class HomeMenuRepository {
  final ApiClient _api;

  HomeMenuRepository(this._api);

  Future<List<HomeMenuItemModel>> getRecentOffers({int limit = 10}) =>
      _api.getList(
        endpoint: '/home/offers',
        queryParameters: {'limit': limit},
        fromJson: HomeMenuItemModel.fromJson,
      );

  Future<List<HomeMenuItemModel>> getQuickEats({int limit = 10}) =>
      _api.getList(
        endpoint: '/home/quick-eats',
        queryParameters: {'limit': limit},
        fromJson: HomeMenuItemModel.fromJson,
      );

  Future<List<AfricaCuisineItemModel>> getAfricaCuisine({int limit = 10}) =>
      _api.getList(
        endpoint: '/home/africa-cuisine',
        queryParameters: {'limit': limit},
        fromJson: AfricaCuisineItemModel.fromJson,
      );

  Future<List<HomeMenuItemModel>> getCheapDelivery({
    int limit = 10,
    int maxFee = 1000,
  }) => _api.getList(
    endpoint: '/home/cheap-delivery',
    queryParameters: {'limit': limit, 'maxFee': maxFee},
    fromJson: HomeMenuItemModel.fromJson,
  );

  Future<List<HomeMenuItemModel>> getPopularBestChoice({
    int limit = 10,
    double minRating = 3.5,
  }) => _api.getList(
    endpoint: '/home/best-choice',
    queryParameters: {'limit': limit, 'minRating': minRating},
    fromJson: HomeMenuItemModel.fromJson,
  );

  Future<List<HomeSectionItemModel>> getRiceDishes({int limit = 10}) =>
      _api.getList(
        endpoint: '/home/rice-dishes',
        queryParameters: {'limit': limit},
        fromJson: HomeSectionItemModel.fromJson,
      );

  Future<List<HomeSectionItemModel>> getProtein({int limit = 10}) =>
      _api.getList(
        endpoint: '/home/protein',
        queryParameters: {'limit': limit},
        fromJson: HomeSectionItemModel.fromJson,
      );

  Future<List<HomeSectionItemModel>> getInternationalCuisine({
    int limit = 10,
  }) => _api.getList(
    endpoint: '/home/international-cuisine',
    queryParameters: {'limit': limit},
    fromJson: HomeSectionItemModel.fromJson,
  );

  Future<List<HomeSectionItemModel>> getDrinkSmoothies({int limit = 10}) =>
      _api.getList(
        endpoint: '/home/drinks-smoothies',
        queryParameters: {'limit': limit},
        fromJson: HomeSectionItemModel.fromJson,
      );

  Future<PaginatedData<NearbyMenuItemDto>> getNearbyRestaurantMenuItems({
    required double lat,
    required double lng,
    required double radiusKm,
    int pageNumber = 1,
    int pageSize = 20,
  }) => _api.getPaged(
    endpoint: '/restaurant/nearby/menu-item',
    queryParameters: {
      'lat': lat,
      'lng': lng,
      'radiusKm': radiusKm,
      'pageNumber': pageNumber,
      'pageSize': pageSize,
    },
    fromJson: NearbyMenuItemDto.fromJson,
  );
}
