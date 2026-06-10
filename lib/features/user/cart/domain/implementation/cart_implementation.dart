import 'package:dio/dio.dart';
import 'package:dartz/dartz.dart';
import 'package:uber_eats/core/api/api_client.dart';
import 'package:uber_eats/core/utils/failure.dart';
import 'package:uber_eats/features/user/cart/domain/entities/cart.dart';
import 'package:uber_eats/features/user/cart/domain/repositories/cart_repository.dart'; // Assumes you're using dartz for Either

class CartRepositoryImpl implements CartRepository {
  final Dio _dio;

  CartRepositoryImpl(ApiClient client) : _dio = client.dio;

  @override
  Future<Either<Failure, Cart>> getCart() async {
    try {
      final resp = await _dio.get('/cart');
      final envelope = resp.data as Map<String, dynamic>;

      if (!(envelope['success'] as bool)) {
        return Left(ServerFailure(envelope['message'] ?? 'Failed to fetch cart'));
      }

      return Right(Cart.fromJson(envelope['data']));
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Cart>> addItem({
    required String menuItemId,
    required String restaurantId,
    int quantity = 1,
    String? notes,
  }) async {
    try {
      final resp = await _dio.post('/cart/items', data: {
        'menuItemId': menuItemId,
        'restaurantId': restaurantId,
        'quantity': quantity,
        if (notes != null) 'notes': notes,
      });

      final envelope = resp.data as Map<String, dynamic>;
      return Right(Cart.fromJson(envelope['data']));
    } on DioException catch (e) {
      // ── 409 Conflict Flow Mapping ──────────────────────────────────────────
      if (e.response?.statusCode == 409) {
        final errorData = e.response?.data?['data'] ?? {};
        return Left(CartConflictFailure(
          message: e.response?.data?['message'] ?? 'Cart conflict detected',
          existingRestaurantName: errorData['existingRestaurantName'] ?? 'Another Restaurant',
          incomingMenuItemId: menuItemId,
          incomingRestaurantId: restaurantId,
        ));
      }
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Cart>> updateItem({
    required String cartItemId,
    required int quantity,
  }) async {
    try {
      final resp = await _dio.put('/cart/items/$cartItemId', data: {
        'quantity': quantity,
      });
      final envelope = resp.data as Map<String, dynamic>;
      return Right(Cart.fromJson(envelope['data']));
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Cart>> removeItem(String cartItemId) async {
    try {
      final resp = await _dio.delete('/cart/items/$cartItemId');
      final envelope = resp.data as Map<String, dynamic>;
      return Right(Cart.fromJson(envelope['data']));
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> clearCart() async {
    try {
      await _dio.delete('/cart');
      return const Right(unit); // unit is dartz's equivalent to void
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, CartSummary>> applyPromo(String code) async {
    try {
      final resp = await _dio.post('/cart/promo', data: {'code': code});
      final envelope = resp.data as Map<String, dynamic>;
      return Right(CartSummary.fromJson(envelope['data']));
    } on DioException catch (e) {
      if (e.response?.statusCode == 422) {
        return Left(ValidationFailure(
          e.response?.data?['message'] ?? 'Invalid promo code',
          detail: e.response?.data?['errors']?['code'] ?? 'Code could not be validated',
        ));
      }
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, CartSummary>> removePromo() async {
    try {
      final resp = await _dio.delete('/cart/promo');
      final envelope = resp.data as Map<String, dynamic>;
      return Right(CartSummary.fromJson(envelope['data']));
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, CartSummary>> getSummary() async {
    try {
      final resp = await _dio.get('/cart/summary');
      final envelope = resp.data as Map<String, dynamic>;
      return Right(CartSummary.fromJson(envelope['data']));
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  // ── Centralised Failure Transformer ────────────────────────────────────────
  Failure _handleDioError(DioException e) {
    final message = e.response?.data?['message'] ?? 'Network request failed';
    return ServerFailure(message);
  }
}