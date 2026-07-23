import 'package:dartz/dartz.dart';
import 'package:uber_eats/core/utils/failure.dart';
import 'package:uber_eats/features/user/cart/domain/entities/cart.dart';
import 'package:uber_eats/features/user/cart/domain/entities/user_cart.dart';

abstract class CartRepository {
  /// GET /cart
  /// Returns paginated cart list for the user.
  Future<Either<Failure, UserCart>> getCart({
    int pageSize = 20,
    int pageNumber = 1,
  });

  /// GET /cart/summary
  /// Returns cart summary for the current user.
  Future<Either<Failure, CartSummary>> getCartSummary();

  /// POST /cart/items
  /// Adds an item to the cart.
  Future<Either<Failure, UserCart>> addCartItem({
    required String menuItemId,
    required int quantity,
    String? notes,
    String? promoCode,
  });

  /// PUT /cart/items/{itemId}
  /// Updates quantity of a cart item.
  Future<Either<Failure, UserCart>> updateCartItem({
    required String itemId,
    required int quantity,
  });

  /// DELETE /cart/items/{itemId}
  /// Removes a cart item.
  Future<Either<Failure, UserCart>> deleteCartItem(String itemId);

  /// DELETE /cart/{cartId}
  /// Clears the entire cart.
  Future<Either<Failure, Unit>> clearCart(String cartId);

  /// POST /cart/{cartId}/promo
  /// Applies a promo code to the cart.
  Future<Either<Failure, CartSummary>> applyPromoCode({
    required String cartId,
    required String code,
  });

  /// DELETE /cart/{cartId}/promo
  /// Removes promo code from the cart.
  Future<Either<Failure, CartSummary>> removePromoCode(String cartId);

  /// PATCH /cart/items/{cartItemId}/increase
  /// Removes promo code from the cart.
  Future<Either<Failure, UserCart>> increaseCartItemQuantity(String cartItemId);

  /// PATCH /cart/items/{cartItemId}/decrease
  /// Removes promo code from the cart.
  Future<Either<Failure, UserCart>> decreaseCartItemQuantity(String cartItemId);
}