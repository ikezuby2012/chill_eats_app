import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uber_eats/features/home/domain/entities/food_entity.dart';

// Events
abstract class CartEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class AddToCartEvent extends CartEvent {
  final FoodItem item;
  AddToCartEvent(this.item);
  @override
  List<Object?> get props => [item];
}

class RemoveFromCartEvent extends CartEvent {
  final String itemId;
  RemoveFromCartEvent(this.itemId);
  @override
  List<Object?> get props => [itemId];
}

class UpdateQuantityEvent extends CartEvent {
  final String itemId;
  final int quantity;
  UpdateQuantityEvent(this.itemId, this.quantity);
  @override
  List<Object?> get props => [itemId, quantity];
}

class ClearCartEvent extends CartEvent {}

// State
class CartState extends Equatable {
  final List<CartItem> items;
  final bool isCheckingOut;

  const CartState({this.items = const [], this.isCheckingOut = false});

  int get totalItems =>
      items.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal =>
      items.fold(0, (sum, item) => sum + item.totalPrice);

  double get deliveryFee => subtotal >= 15 ? 0 : 2.99;

  double get total => subtotal + deliveryFee;

  CartState copyWith({List<CartItem>? items, bool? isCheckingOut}) =>
      CartState(
        items: items ?? this.items,
        isCheckingOut: isCheckingOut ?? this.isCheckingOut,
      );

  @override
  List<Object?> get props => [items, isCheckingOut];


}

// BLoC
class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc() : super(const CartState()) {
    on<AddToCartEvent>(_onAdd);
    on<RemoveFromCartEvent>(_onRemove);
    on<UpdateQuantityEvent>(_onUpdateQty);
    on<ClearCartEvent>((_, emit) => emit(const CartState()));
  }

  void _onAdd(AddToCartEvent event, Emitter<CartState> emit) {
    final items = List<CartItem>.from(state.items);
    final idx = items.indexWhere((i) => i.foodItem.id == event.item.id);
    if (idx >= 0) {
      items[idx] = items[idx].copyWith(quantity: items[idx].quantity + 1);
    } else {
      items.add(CartItem(foodItem: event.item, quantity: 1));
    }
    emit(state.copyWith(items: items));
  }

  void _onRemove(RemoveFromCartEvent event, Emitter<CartState> emit) {
    final items = state.items
        .where((i) => i.foodItem.id != event.itemId)
        .toList();
    emit(state.copyWith(items: items));
  }

  void _onUpdateQty(UpdateQuantityEvent event, Emitter<CartState> emit) {
    final items = List<CartItem>.from(state.items);
    final idx = items.indexWhere((i) => i.foodItem.id == event.itemId);
    if (idx >= 0) {
      if (event.quantity <= 0) {
        items.removeAt(idx);
      } else {
        items[idx] = items[idx].copyWith(quantity: event.quantity);
      }
    }
    emit(state.copyWith(items: items));
  }
}
