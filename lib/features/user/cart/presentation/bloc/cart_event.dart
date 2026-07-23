import 'package:equatable/equatable.dart';

enum UpdateCartItemQualityAction { Increase, Decrease }

abstract class CartEvent extends Equatable {
  const CartEvent();

  @override
  List<Object?> get props => [];
}

/// Boot: load cart from server on app start / cart tab open
class CartStarted extends CartEvent {}

/// POST /cart/items — may trigger 409 conflict flow
class CartItemAdded extends CartEvent {
  final String menuItemId;
  final int quantity;
  final String? notes;

  const CartItemAdded({
    required this.menuItemId,
    this.quantity = 1,
    this.notes,
  });

  @override
  List<Object?> get props => [menuItemId, quantity];
}

/// PUT /cart/items/{id} — quantity 1–20
class CartItemQuantityChanged extends CartEvent {
  final String cartItemId;
  // final int quantity;
  final UpdateCartItemQualityAction ActionType;

  const CartItemQuantityChanged({
    required this.cartItemId,
    // required this.quantity,
    this.ActionType = UpdateCartItemQualityAction.Increase
  });

  @override
  List<Object> get props => [cartItemId, ActionType];
}

/// DELETE /cart/items/{id}
class CartItemRemoved extends CartEvent {
  final String cartItemId;

  const CartItemRemoved(this.cartItemId);

  @override
  List<Object> get props => [cartItemId];
}

/// DELETE /cart — user confirmed clear after 409 conflict dialog
class CartCleared extends CartEvent {
  final String cartId;

  const CartCleared(this.cartId);

  @override
  List<Object> get props => [cartId];
}

/// After clearing on conflict, immediately re-add the pending item
class CartConflictResolved extends CartEvent {
  final String menuItemId;
  final String restaurantId;

  const CartConflictResolved({
    required this.menuItemId,
    required this.restaurantId,
  });

  @override
  List<Object> get props => [menuItemId, restaurantId];
}

/// POST /cart/promo
class CartPromoApplied extends CartEvent {
  final String cartId;
  final String code;

  const CartPromoApplied(this.cartId, this.code);

  @override
  List<Object> get props => [cartId, code];
}

/// DELETE /cart/promo
class CartPromoRemoved extends CartEvent {
  final String cartId;

  const CartPromoRemoved(this.cartId);

  @override
  List<Object> get props => [cartId];
}
