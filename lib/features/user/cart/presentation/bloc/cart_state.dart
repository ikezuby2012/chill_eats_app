import 'package:equatable/equatable.dart';
import 'package:uber_eats/features/user/cart/domain/entities/cart.dart';
import 'package:uber_eats/features/user/cart/domain/entities/cart_item.dart';
import 'package:uber_eats/features/user/cart/domain/entities/user_cart.dart';

enum CartStatus {
  initial,
  loading,
  success,
  mutating,
  failure,
  promoLoading,
  promoError,
}

class CartState extends Equatable {
  final CartStatus status;
  final String? errorMessage;
  final List<UserCart>? userCart;
  final CartConflictPending? conflictPending;
  final String? promoError;
  final UserCart? userCartData;
  final CartSummary? cartSummary;

  const CartState({
    this.status = CartStatus.initial,
    // this.cart            = const Cart(summary: CartSummary.zero()),
    this.errorMessage,
    this.conflictPending,
    this.promoError,
    this.userCart = const [],
    this.userCartData,
    this.cartSummary,
  });

  bool get isEmpty => userCartData?.isEmpty ?? true;

  bool get canCheckout => !isEmpty && cartSummary!.meetMinimumOrder;

  bool get isMutating => status == CartStatus.mutating;

  bool get isPromoLoading => status == CartStatus.promoLoading;

  List<CartItem> get items =>
      userCartData?.items?.isEmpty ?? true ? [] : userCartData!.items!;

  double get total => cartSummary?.total ?? 0;

  int get totalQuantity => items.fold(0, (sum, item) => sum + item.quantity);

  CartState copyWith({
    CartStatus? status,
    // Cart? cart,
    String? errorMessage,
    CartConflictPending? conflictPending,
    bool clearConflict = false,
    String? promoError,
    bool clearPromoError = false,
    List<UserCart>? userCart,
    UserCart? userCartData,
    CartSummary? cartSummary,
  }) => CartState(
    status: status ?? this.status,
    // cart:            cart            ?? this.cart,
    errorMessage: errorMessage ?? this.errorMessage,
    conflictPending: clearConflict
        ? null
        : conflictPending ?? this.conflictPending,
    promoError: clearPromoError ? null : promoError ?? this.promoError,
    userCart: userCart ?? this.userCart,
    userCartData: userCartData ?? this.userCartData,
    cartSummary: cartSummary ?? this.cartSummary,
  );

  int itemCount(String menuItemId) {
    final item = userCartData?.items?.cast<CartItem?>().firstWhere(
      (e) => e?.menuItemId == menuItemId,
      orElse: () => null,
    );

    return item?.quantity ?? 0;
  }

  CartItem? findByMenuItemId(String menuItemId) {
    final items = userCartData?.items;
    if (items == null) return null;

    try {
      return items.firstWhere((item) => item.menuItem?.id == menuItemId);
    } catch (_) {
      return null;
    }
  }

  @override
  List<Object?> get props => [
    status,
    userCart,
    userCartData,
    cartSummary,
    errorMessage,
    conflictPending,
    promoError,
  ];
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
  List<Object> get props => [
    existingRestaurantName,
    incomingMenuItemId,
    incomingRestaurantId,
  ];
}
