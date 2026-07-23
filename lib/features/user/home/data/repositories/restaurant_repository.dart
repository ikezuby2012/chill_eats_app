import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:uber_eats/core/api/api_client.dart';
import 'package:uber_eats/core/api/api_response.dart';
import 'package:uber_eats/features/user/home/data/domain/menu_category_dto.dart';
import 'package:uber_eats/features/user/home/data/domain/menu_item_dto.dart';
import 'package:uber_eats/features/user/home/data/domain/restaurant_model.dart';
import 'package:uber_eats/features/user/home/data/domain/restaurant_query_params.dart';

/// Public endpoints do NOT require a token (see PRD policy map).
/// The Dio client still attaches a token if one is present; the server ignores it.
class RestaurantRepository {
  final Dio _dio;

  RestaurantRepository(ApiClient client) : _dio = client.dio;

  /// GET /restaurants — paginated, filterable list
  Future<PaginatedData<RestaurantDto>> getRestaurants(
    RestaurantQueryParams params,
  ) async {
    try {
      final resp = await _dio.get(
        '/restaurant',
        queryParameters: params.toQueryMap(),
      );

      final envelope = resp.data as Map<String, dynamic>;

      if (resp.statusCode != 200) {
        throw _apiError(envelope);
      }

      if ((envelope['status'] as String).toLowerCase() != "success")
        throw _apiError(envelope);

      return PaginatedData.fromJson(envelope['data'], RestaurantDto.fromJson);
    } catch (ex) {
      print(ex);
      throw new Exception(ex);
    }
  }

  /// GET /restaurants/featured — curated list (Public)
  Future<PaginatedData<RestaurantDto>> getFeatured() async {
    try {
      final resp = await _dio.get('/restaurants/featured');
      final envelope = resp.data as Map<String, dynamic>;

      if (resp.statusCode != 200) {
        throw _apiError(envelope);
      }

      if ((envelope['status'] as String).toLowerCase() != "success")
        throw _apiError(envelope);

      return PaginatedData.fromJson(envelope['data'], RestaurantDto.fromJson);
    } catch (ex) {
      print(ex);
      throw new Exception(ex);
    }
  }

  /// GET /restaurants/Popular — curated list (Public)
  Future<List<RestaurantDto>> getPopular() async {
    try {
      final resp = await _dio.get('/restaurant/popular');
      final envelope = resp.data as Map<String, dynamic>;

      if (resp.statusCode != 200) {
        throw _apiError(envelope);
      }

      if ((envelope['status'] as String).toLowerCase() != "success")
        throw _apiError(envelope);

      return (envelope['data'] as List)
          .map((e) => RestaurantDto.fromJson(e))
          .toList();
    } catch (ex) {
      print(ex);
      throw new Exception(ex);
    }
  }

  /// GET /restaurants/nearby — sorted by distance, requires lat + lng (Public)
  Future<PaginatedData<RestaurantDto>> getNearby({
    required double lat,
    required double lng,
    double radius = 5,
  }) async {
    try {
      final resp = await _dio.get(
        '/restaurants/nearby',
        queryParameters: {'lat': lat, 'lng': lng, 'radius': radius},
      );
      final envelope = resp.data as Map<String, dynamic>;

      if (resp.statusCode != 200) {
        throw _apiError(envelope);
      }

      if ((envelope['status'] as String).toLowerCase() != "success")
        throw _apiError(envelope);

      return PaginatedData.fromJson(envelope['data'], RestaurantDto.fromJson);
    } catch (ex) {
      print(ex);
      throw new Exception(ex);
    }
  }

  /// GET /restaurants/{id} — detail (Public)
  Future<RestaurantDto> getRestaurant(String id) async {
    try {
      final resp = await _dio.get('/restaurant/$id');
      final envelope = resp.data as Map<String, dynamic>;

      if (resp.statusCode != 200) {
        throw _apiError(envelope);
      }

      if ((envelope['status'] as String).toLowerCase() != "success")
        throw _apiError(envelope);

      return RestaurantDto.fromJson(envelope['data']);
    } catch (ex) {
      print(ex);
      throw new Exception(ex);
    }

  }

  /// GET /restaurants/{id}/menu — full menu grouped by category (Public)
  Future<List<MenuItemDto>> getMenu(String restaurantId) async {
    try {
      final resp = await _dio.get('/restaurant/$restaurantId/menu-item');
      final envelope = resp.data as Map<String, dynamic>;

      if (resp.statusCode != 200) {
        throw _apiError(envelope);
      }

      if ((envelope['status'] as String).toLowerCase() != "success")
        throw _apiError(envelope);

      return (envelope['data'] as List)
          .map((e) => MenuItemDto.fromJson(e))
          .toList();
    } catch (ex) {
      print(ex);
      throw new Exception(ex);
    }
  }

  Future<List<MenuCategoryDto>> getMenuCategories(String restaurantId) async {
    try {
      final resp = await _dio.get('/restaurant/$restaurantId/menu-categories');
      final envelope = resp.data as Map<String, dynamic>;

      if (resp.statusCode != 200) {
        throw _apiError(envelope);
      }

      if ((envelope['status'] as String).toLowerCase() != "success")
        throw _apiError(envelope);

      return (envelope['data'] as List)
          .map((e) => MenuCategoryDto.fromJson(e))
          .toList();
    } catch (ex) {
      print(ex);
      throw new Exception(ex);
    }
  }

  Exception _apiError(Map<String, dynamic> envelope) =>
      Exception(envelope['message'] ?? 'An error occurred');
}
