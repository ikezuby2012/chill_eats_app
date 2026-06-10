import 'package:equatable/equatable.dart';
import 'package:uber_eats/features/user/cart/domain/entities/cart.dart';

enum CartStatus { initial, loading, success, mutating, failure, promoLoading, promoError }

class CartState extends Equatable {
  final CartStatus status;
  final Cart cart;
  final String? errorMessage;

  /// Non-null when a 409 conflict is pending — BLoC stays in this state
  /// until the user resolves the dialog (confirms or cancels)
  final CartConflictPending? conflictPending;

  /// Non-null when POST /cart/promo returns 422
  final String? promoError;

  const CartState({
    this.status          = CartStatus.initial,
    this.cart            = const Cart(summary: CartSummary.zero()),
    this.errorMessage,
    this.conflictPending,
    this.promoError,
  });

  bool get isEmpty         => cart.isEmpty;
  bool get canCheckout     => !isEmpty && cart.summary.meetsMinimumOrder;
  bool get isMutating      => status == CartStatus.mutating;
  bool get isPromoLoading  => status == CartStatus.promoLoading;

  CartState copyWith({
    CartStatus? status,
    Cart? cart,
    String? errorMessage,
    CartConflictPending? conflictPending,
    bool clearConflict   = false,
    String? promoError,
    bool clearPromoError = false,
  }) =>
      CartState(
        status:          status          ?? this.status,
        cart:            cart            ?? this.cart,
        errorMessage:    errorMessage    ?? this.errorMessage,
        conflictPending: clearConflict   ? null : conflictPending ?? this.conflictPending,
        promoError:      clearPromoError ? null : promoError      ?? this.promoError,
      );

  @override
  List<Object?> get props =>
      [status, cart, errorMessage, conflictPending, promoError];
}

/// Held in state while the conflict dialog is open
class CartConflictPending extends Equatable {
  final String existingRestaurantName;
  final String incomingMenuItemId;
  final String incomingRestaurantId;
  final String conflictMessage;

  const CartConflictPending({
    required this.existingRestaurantName,
    required this.incomingMenuItemId,
    required this.incomingRestaurantId,
    required this.conflictMessage,
  });

  @override
  List<Object> get props =>
      [existingRestaurantName, incomingMenuItemId, incomingRestaurantId];
}
