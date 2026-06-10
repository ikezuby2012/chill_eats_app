import 'package:dio/dio.dart';
import 'package:uber_eats/core/api/api_client.dart';
import 'package:uber_eats/core/api/api_response.dart';
import 'package:uber_eats/features/user/home/data/domain/menu_category_dto.dart';
import 'package:uber_eats/features/user/home/data/domain/restaurant_model.dart';
import 'package:uber_eats/features/user/home/data/domain/restaurant_query_params.dart';

/// Public endpoints do NOT require a token (see PRD policy map).
/// The Dio client still attaches a token if one is present; the server ignores it.
class RestaurantRepository {
  final Dio _dio;

  RestaurantRepository(ApiClient client) : _dio = client.dio;

  /// GET /restaurants — paginated, filterable list
  Future<PaginatedData<RestaurantDto>> getRestaurants(RestaurantQueryParams params) async {
    final resp = await _dio.get('/restaurants', queryParameters: params.toQueryMap());
    final envelope = resp.data as Map<String, dynamic>;
    if (!(envelope['success'] as bool)) throw _apiError(envelope);
    return PaginatedData.fromJson(envelope['data'], RestaurantDto.fromJson);
  }

  /// GET /restaurants/featured — curated list (Public)
  Future<List<RestaurantDto>> getFeatured() async {
    final resp = await _dio.get('/restaurants/featured');
    final envelope = resp.data as Map<String, dynamic>;
    if (!(envelope['success'] as bool)) throw _apiError(envelope);
    return (envelope['data'] as List).map((e) => RestaurantDto.fromJson(e)).toList();
  }

  /// GET /restaurants/nearby — sorted by distance, requires lat + lng (Public)
  Future<List<RestaurantDto>> getNearby({required double lat, required double lng, double radius = 5}) async {
    final resp = await _dio.get('/restaurants/nearby',
        queryParameters: {'lat': lat, 'lng': lng, 'radius': radius});
    final envelope = resp.data as Map<String, dynamic>;
    if (!(envelope['success'] as bool)) throw _apiError(envelope);
    return (envelope['data'] as List).map((e) => RestaurantDto.fromJson(e)).toList();
  }

  /// GET /restaurants/{id} — detail (Public)
  Future<RestaurantDto> getRestaurant(String id) async {
    final resp = await _dio.get('/restaurants/$id');
    final envelope = resp.data as Map<String, dynamic>;
    if (!(envelope['success'] as bool)) throw _apiError(envelope);
    return RestaurantDto.fromJson(envelope['data']);
  }

  /// GET /restaurants/{id}/menu — full menu grouped by category (Public)
  Future<List<MenuCategoryDto>> getMenu(String restaurantId) async {
    final resp = await _dio.get('/restaurants/$restaurantId/menu');
    final envelope = resp.data as Map<String, dynamic>;
    if (!(envelope['success'] as bool)) throw _apiError(envelope);
    return (envelope['data'] as List).map((e) => MenuCategoryDto.fromJson(e)).toList();
  }

  Exception _apiError(Map<String, dynamic> envelope) =>
      Exception(envelope['message'] ?? 'An error occurred');
}