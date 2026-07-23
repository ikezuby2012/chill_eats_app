import 'package:dartz/dartz.dart';
import 'package:uber_eats/core/api/api_client.dart';
import 'package:uber_eats/core/utils/failure.dart';
import 'package:uber_eats/features/user/cart/domain/entities/cart.dart';
import 'package:uber_eats/features/user/cart/domain/entities/user_cart.dart';
import 'package:uber_eats/features/user/cart/domain/repositories/cart_repository.dart'; // Assumes you're using dartz for Either

class CartRepositoryImpl implements CartRepository {
  final ApiClient _apiClient;

  CartRepositoryImpl(this._apiClient);

  @override
  Future<Either<Failure, UserCart>> getCart({
    int pageSize = 20,
    int pageNumber = 1,
  }) async {
    try {
      final result = await _apiClient.getObject<UserCart>(
        endpoint: '/cart',
        fromJson: UserCart.fromJson,
      );
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, CartSummary>> getCartSummary() async {
    try {
      final result = await _apiClient.getObject<CartSummary>(
        endpoint: '/cart/summary',
        fromJson: CartSummary.fromJson,
      );
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserCart>> addCartItem({
    required String menuItemId,
    required int quantity,
    String? notes,
    String? promoCode,
  }) async {
    try {
      final result = await _apiClient.postObject<UserCart>(
        endpoint: '/cart/items',
        body: {
          'menuItemId': menuItemId,
          'quantity': quantity,
          if (notes != null) 'notes': notes,
          if (promoCode != null) 'promoCode': promoCode,
        },
        fromJson: UserCart.fromJson,
      );
      return Right(result);
    }  catch (e) {
      print(e);
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserCart>> updateCartItem({
    required String itemId,
    required int quantity,
  }) async {
    try {
      final result = await _apiClient.putObject<UserCart>(
        endpoint: '/cart/items/$itemId',
        body: {'quantity': quantity},
        fromJson: UserCart.fromJson,
      );
      return Right(result);
    }  catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserCart>> deleteCartItem(String itemId) async {
    try {
      final result = await _apiClient.deleteObject<UserCart>(
        endpoint: '/cart/items/$itemId',
        fromJson: UserCart.fromJson
      );
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }



  @override
  Future<Either<Failure, Unit>> clearCart(String cartId) async {
    try {
      await _apiClient.delete(endpoint: '/cart/$cartId');
      return const Right(unit);
    }  catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, CartSummary>> applyPromoCode({
    required String cartId,
    required String code,
  }) async {
    try {
      final result = await _apiClient.postObject<CartSummary>(
        endpoint: '/cart/$cartId/promo',
        body: {'code': code},
        fromJson: CartSummary.fromJson,
      );
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, CartSummary>> removePromoCode(String cartId) async {
    try {
      final result = await _apiClient.deleteObject<CartSummary>(
        endpoint: '/cart/$cartId/promo',
        fromJson: CartSummary.fromJson,
      );
      return Right(result);
    }  catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserCart>> decreaseCartItemQuantity(String cartItemId) async {
    try {
      final result = await _apiClient.patchObject<UserCart>(
        endpoint: '/cart/items/$cartItemId/decrease',
        fromJson: UserCart.fromJson,
      );
      return Right(result);
    }  catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserCart>> increaseCartItemQuantity(String cartItemId)  async {
    try {
      final result = await _apiClient.patchObject<UserCart>(
        endpoint: '/cart/items/$cartItemId/increase',
        fromJson: UserCart.fromJson,
      );
      return Right(result);
    }  catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}