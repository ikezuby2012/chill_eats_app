import 'package:dartz/dartz.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uber_eats/core/utils/failure.dart';
import 'package:uber_eats/features/user/cart/domain/entities/cart.dart';
import 'package:uber_eats/features/user/cart/domain/repositories/cart_repository.dart';
import 'package:uber_eats/features/user/cart/presentation/bloc/cart_event.dart';
import 'package:uber_eats/features/user/cart/presentation/bloc/cart_state.dart';

import '../../domain/entities/user_cart.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  final CartRepository _repo;

  CartBloc({required CartRepository repo})
    : _repo = repo,
      super(const CartState()) {
    on<CartStarted>(_onStarted);
    on<CartItemAdded>(_onItemAdded);
    on<CartItemQuantityChanged>(_onQuantityChanged);
    on<CartItemRemoved>(_onItemRemoved);
    on<CartCleared>(_onCleared);
    on<CartConflictResolved>(_onConflictResolved);
    on<CartPromoApplied>(_onPromoApplied);
    on<CartPromoRemoved>(_onPromoRemoved);
  }

  // ── CartStarted ────────────────────────────────────────────────────────────
  Future<void> _onStarted(CartStarted _, Emitter<CartState> emit) async {
    debugPrint("it hit here ---- on Started");
    emit(state.copyWith(status: CartStatus.loading));

    final result = await Future.wait([
      _repo.getCart(),
      _repo.getCartSummary(), // or whichever method returns CartSummary
    ]);

    final cartResult = result[0] as Either<Failure, UserCart>;
    final summaryResult = result[1] as Either<Failure, CartSummary>;

    print("proceed");

    // Handle both results
    cartResult.fold(
      (failure) {
        debugPrint("Cart failed");
        emit(
          state.copyWith(
            status: CartStatus.failure,
            errorMessage: failure.message,
          ),
        );
      },
      (cart) {
        summaryResult.fold(
          (summaryFailure) => emit(
            state.copyWith(
              status: CartStatus.failure,
              errorMessage: summaryFailure.message,
            ),
          ),
          (summary) {
            print(cart.items?.length);
            emit(
              state.copyWith(
                status: CartStatus.success,
                userCartData: cart,
                cartSummary: summary,
              ),
            );
          },
        );
      },
    );
  }

  // ── CartItemAdded ──────────────────────────────────────────────────────────
  Future<void> _onItemAdded(
    CartItemAdded event,
    Emitter<CartState> emit,
  ) async {
    debugPrint("Add item event received: ${event.menuItemId}");
    emit(state.copyWith(status: CartStatus.mutating));

    final result = await _repo.addCartItem(
      menuItemId: event.menuItemId,
      quantity: event.quantity,
      notes: event.notes,
    );

    debugPrint("Repository returned.");

    result.fold(
      (failure) {
        if (failure is CartConflictFailure) {
          emit(
            state.copyWith(
              status: CartStatus.success,
              conflictPending: CartConflictPending(
                existingRestaurantName: failure.existingRestaurantName,
                incomingMenuItemId: failure.incomingMenuItemId,
                incomingRestaurantId: failure.incomingRestaurantId,
                conflictMessage: failure.message,
              ),
            ),
          );
        } else {
          emit(
            state.copyWith(
              status: CartStatus.failure,
              errorMessage: failure.message,
            ),
          );
        }
      },
      (cart) {
        emit(
          state.copyWith(
            status: CartStatus.success,
            userCartData: cart,
            clearConflict: true,
          ),
        );

        add(CartStarted());
      },
    );
  }

  // ── CartItemQuantityChanged ────────────────────────────────────────────────
  // Future<void> _onQuantityChanged(
  //   CartItemQuantityChanged event,
  //   Emitter<CartState> emit,
  // ) async {
  //   final updatedItems = state.cart.items.map((item) {
  //     if (item.id == event.cartItemId) {
  //       return CartItem(
  //         id: item.id,
  //         menuItemId: item.menuItemId,
  //         name: item.name,
  //         imageUrl: item.imageUrl,
  //         unitPrice: item.unitPrice,
  //         quantity: event.quantity,
  //         notes: item.notes,
  //       );
  //     }
  //     return item;
  //   }).toList();
  //
  //   emit(
  //     state.copyWith(
  //       status: CartStatus.mutating,
  //       cart: _rebuildCart(state.cart, items: updatedItems),
  //     ),
  //   );
  //   final result = await _repo.updateItem(
  //     cartItemId: event.cartItemId,
  //     quantity: event.quantity,
  //   );
  //   result.fold((failure) {
  //     add(CartStarted()); // Rollback
  //     emit(
  //       state.copyWith(
  //         status: CartStatus.failure,
  //         errorMessage: failure.message,
  //       ),
  //     );
  //   }, (cart) => emit(state.copyWith(status: CartStatus.success, cart: cart)));
  // }

  Future<void> _onQuantityChanged(
    CartItemQuantityChanged event,
    Emitter<CartState> emit,
  ) async {
    print("updating cart item quantity");
    emit(state.copyWith(status: CartStatus.mutating));

    final Either<Failure, UserCart> result;

    switch (event.ActionType) {
      case UpdateCartItemQualityAction.Increase:
        result = await _repo.increaseCartItemQuantity(event.cartItemId);
        break;

      case UpdateCartItemQualityAction.Decrease:
        result = await _repo.decreaseCartItemQuantity(event.cartItemId);
        break;
    }

    result.fold(
      (failure) {
        emit(
          state.copyWith(
            status: CartStatus.failure,
            errorMessage: failure.message,
          ),
        );

        // Reload the cart so the UI is restored to the server state
        add(CartStarted());
      },
      (updatedCart) {
        emit(
          state.copyWith(status: CartStatus.success, userCartData: updatedCart),
        );

        add(CartStarted());
      },
    );
  }

  // ── CartItemRemoved ────────────────────────────────────────────────────────
  Future<void> _onItemRemoved(
    CartItemRemoved event,
    Emitter<CartState> emit,
  ) async {
    final updatedItems = state.userCartData!.items!
        .where((i) => i.id != event.cartItemId)
        .toList();
    emit(state.copyWith(status: CartStatus.mutating));

    final result = await _repo.deleteCartItem(event.cartItemId);
    result.fold(
      (failure) {
        add(CartStarted()); // Rollback
        emit(
          state.copyWith(
            status: CartStatus.failure,
            errorMessage: failure.message,
          ),
        );
      },
      (cart) =>
          emit(state.copyWith(status: CartStatus.success, userCartData: cart)),
    );
  }

  // ── CartCleared ────────────────────────────────────────────────────────────
  Future<void> _onCleared(CartCleared event, Emitter<CartState> emit) async {
    emit(state.copyWith(status: CartStatus.mutating));
    final result = await _repo.clearCart(event.cartId);
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: CartStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (_) => emit(state.copyWith(status: CartStatus.success)),
    );
  }

  // ── CartConflictResolved ───────────────────────────────────────────────────
  Future<void> _onConflictResolved(
    CartConflictResolved event,
    Emitter<CartState> emit,
  ) async {
    emit(state.copyWith(clearConflict: true));
    add(CartItemAdded(menuItemId: event.menuItemId));
  }

  // ── CartPromoApplied ───────────────────────────────────────────────────────
  Future<void> _onPromoApplied(
    CartPromoApplied event,
    Emitter<CartState> emit,
  ) async {
    emit(
      state.copyWith(status: CartStatus.promoLoading, clearPromoError: true),
    );
    final result = await _repo.applyPromoCode(
      cartId: event.cartId,
      code: event.code,
    );
    result.fold(
      (failure) {
        final detail = failure is ValidationFailure ? failure.detail : null;
        emit(
          state.copyWith(
            status: CartStatus.success,
            promoError: detail ?? failure.message,
          ),
        );
      },
      (summary) => emit(
        state.copyWith(
          status: CartStatus.success,

          // cart: _cartWithSummary(state.cart, summary),
          clearPromoError: true,
        ),
      ),
    );
  }

  // ── CartPromoRemoved ───────────────────────────────────────────────────────
  Future<void> _onPromoRemoved(
    CartPromoRemoved event,
    Emitter<CartState> emit,
  ) async {
    emit(state.copyWith(status: CartStatus.promoLoading));
    final result = await _repo.removePromoCode(event.cartId);
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: CartStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (summary) => emit(
        state.copyWith(
          status: CartStatus.success,
          // userCartData: _cartWithSummary(state.cart, summary),
        ),
      ),
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────────
  // Cart _rebuildCart(UserCart base, CartSummary summary, {List<CartItem>? items}) => Cart(
  //   id: base.id,
  //   restaurantId: base.restaurantId,
  //   restaurantName: base.restaurant?.name,
  //   items: items ?? base.items ?? [],
  //   promoCode: base.promoCode,
  //   summary: summary,
  // );
  //
  // Cart _cartWithSummary(Cart base, CartSummary summary) => Cart(
  //   id: base.id,
  //   restaurantId: base.restaurantId,
  //   restaurantName: base.restaurantName,
  //   items: base.items,
  //   promoCode: base.promoCode,
  //   summary: summary,
  // );
}
