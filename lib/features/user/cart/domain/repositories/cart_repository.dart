import 'package:dartz/dartz.dart';
import 'package:uber_eats/core/utils/failure.dart';
import 'package:uber_eats/features/user/cart/domain/entities/cart.dart';

abstract class CartRepository {
  /// GET /cart — always 200, returns Cart.empty() when no active cart
  Future<Either<Failure, Cart>> getCart();

  /// POST /cart/items — may return CartConflictFailure (409)
  Future<Either<Failure, Cart>> addItem({
    required String menuItemId,
    required String restaurantId,
    int quantity = 1,
    String? notes,
  });

  /// PUT /cart/items/{id} — quantity must be 1–20
  Future<Either<Failure, Cart>> updateItem({
    required String cartItemId,
    required int quantity,
  });

  /// DELETE /cart/items/{id}
  Future<Either<Failure, Cart>> removeItem(String cartItemId);

  /// DELETE /cart — idempotent 204, always succeeds
  Future<Either<Failure, Unit>> clearCart();

  /// POST /cart/promo — 422 on validation failure
  Future<Either<Failure, CartSummary>> applyPromo(String code);

  /// DELETE /cart/promo
  Future<Either<Failure, CartSummary>> removePromo();

  /// GET /cart/summary
  Future<Either<Failure, CartSummary>> getSummary();
}
