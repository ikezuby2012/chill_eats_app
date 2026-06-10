import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uber_eats/core/utils/failure.dart';
import 'package:uber_eats/features/user/cart/domain/entities/cart.dart';
import 'package:uber_eats/features/user/cart/domain/entities/cart_item.dart';
import 'package:uber_eats/features/user/cart/domain/repositories/cart_repository.dart';
import 'package:uber_eats/features/user/cart/presentation/bloc/cart_event.dart';
import 'package:uber_eats/features/user/cart/presentation/bloc/cart_state.dart';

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
    emit(state.copyWith(status: CartStatus.loading));
    final result = await _repo.getCart(); // 🟢 Direct repo call
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: CartStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (cart) => emit(state.copyWith(status: CartStatus.success, cart: cart)),
    );
  }

  // ── CartItemAdded ──────────────────────────────────────────────────────────
  Future<void> _onItemAdded(
    CartItemAdded event,
    Emitter<CartState> emit,
  ) async {
    emit(state.copyWith(status: CartStatus.mutating));

    final result = await _repo.addItem(
      menuItemId: event.menuItemId,
      restaurantId: event.restaurantId,
      quantity: event.quantity,
      notes: event.notes,
    );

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
      (cart) => emit(
        state.copyWith(
          status: CartStatus.success,
          cart: cart,
          clearConflict: true,
        ),
      ),
    );
  }

  // ── CartItemQuantityChanged ────────────────────────────────────────────────
  Future<void> _onQuantityChanged(
    CartItemQuantityChanged event,
    Emitter<CartState> emit,
  ) async {
    final updatedItems = state.cart.items.map((item) {
      if (item.id == event.cartItemId) {
        return CartItem(
          id: item.id,
          menuItemId: item.menuItemId,
          name: item.name,
          imageUrl: item.imageUrl,
          unitPrice: item.unitPrice,
          quantity: event.quantity,
          notes: item.notes,
        );
      }
      return item;
    }).toList();

    emit(
      state.copyWith(
        status: CartStatus.mutating,
        cart: _rebuildCart(state.cart, items: updatedItems),
      ),
    );
    final result = await _repo.updateItem(
      cartItemId: event.cartItemId,
      quantity: event.quantity,
    );
    result.fold((failure) {
      add(CartStarted()); // Rollback
      emit(
        state.copyWith(
          status: CartStatus.failure,
          errorMessage: failure.message,
        ),
      );
    }, (cart) => emit(state.copyWith(status: CartStatus.success, cart: cart)));
  }

  // ── CartItemRemoved ────────────────────────────────────────────────────────
  Future<void> _onItemRemoved(
    CartItemRemoved event,
    Emitter<CartState> emit,
  ) async {
    final updatedItems = state.cart.items
        .where((i) => i.id != event.cartItemId)
        .toList();
    emit(
      state.copyWith(
        status: CartStatus.mutating,
        cart: _rebuildCart(state.cart, items: updatedItems),
      ),
    );

    final result = await _repo.removeItem(event.cartItemId);
    result.fold((failure) {
      add(CartStarted()); // Rollback
      emit(
        state.copyWith(
          status: CartStatus.failure,
          errorMessage: failure.message,
        ),
      );
    }, (cart) => emit(state.copyWith(status: CartStatus.success, cart: cart)));
  }

  // ── CartCleared ────────────────────────────────────────────────────────────
  Future<void> _onCleared(CartCleared _, Emitter<CartState> emit) async {
    emit(state.copyWith(status: CartStatus.mutating));
    final result = await _repo.clearCart();
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: CartStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (_) =>
          emit(state.copyWith(status: CartStatus.success, cart: Cart.empty())),
    );
  }

  // ── CartConflictResolved ───────────────────────────────────────────────────
  Future<void> _onConflictResolved(
    CartConflictResolved event,
    Emitter<CartState> emit,
  ) async {
    emit(state.copyWith(clearConflict: true));
    add(
      CartItemAdded(
        menuItemId: event.menuItemId,
        restaurantId: event.restaurantId,
      ),
    );
  }

  // ── CartPromoApplied ───────────────────────────────────────────────────────
  Future<void> _onPromoApplied(
    CartPromoApplied event,
    Emitter<CartState> emit,
  ) async {
    emit(
      state.copyWith(status: CartStatus.promoLoading, clearPromoError: true),
    );
    final result = await _repo.applyPromo(event.code);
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
          cart: _cartWithSummary(state.cart, summary),
          clearPromoError: true,
        ),
      ),
    );
  }

  // ── CartPromoRemoved ───────────────────────────────────────────────────────
  Future<void> _onPromoRemoved(
    CartPromoRemoved _,
    Emitter<CartState> emit,
  ) async {
    emit(state.copyWith(status: CartStatus.promoLoading));
    final result = await _repo.removePromo();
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
          cart: _cartWithSummary(state.cart, summary),
        ),
      ),
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────────
  Cart _rebuildCart(Cart base, {List<CartItem>? items}) => Cart(
    id: base.id,
    restaurantId: base.restaurantId,
    restaurantName: base.restaurantName,
    items: items ?? base.items,
    promoCode: base.promoCode,
    summary: base.summary,
  );

  Cart _cartWithSummary(Cart base, CartSummary summary) => Cart(
    id: base.id,
    restaurantId: base.restaurantId,
    restaurantName: base.restaurantName,
    items: base.items,
    promoCode: base.promoCode,
    summary: summary,
  );
}
