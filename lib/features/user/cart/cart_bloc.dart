// import 'package:equatable/equatable.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:uber_eats/features/user/home/data/domain/menu_item_dto.dart';
//
// class CartItemModel {
//   final MenuItemDto item;
//   final int quantity;
//   final String? notes;
//
//   const CartItemModel({required this.item, this.quantity = 1, this.notes});
//
//   CartItemModel copyWith({int? quantity, String? notes}) =>
//       CartItemModel(item: item, quantity: quantity ?? this.quantity, notes: notes ?? this.notes);
//
//   double get lineTotal => item.effectivePrice * quantity;
// }
//
// // ── Events ────────────────────────────────────────────────────────────────────
// abstract class CartEvent extends Equatable {
//   const CartEvent();
//   @override List<Object?> get props => [];
// }
//
// class AddItemEvent extends CartEvent {
//   final MenuItemDto item;
//   final String? restaurantId;
//   const AddItemEvent({required this.item, this.restaurantId});
//   @override List<Object?> get props => [item.id];
// }
// class DecrementItemEvent extends CartEvent {
//   final String itemId;
//   const DecrementItemEvent({required this.itemId});
//   @override List<Object> get props => [itemId];
// }
// class RemoveItemEvent extends CartEvent {
//   final String itemId;
//   const RemoveItemEvent({required this.itemId});
//   @override List<Object> get props => [itemId];
// }
// class ClearCartEvent extends CartEvent {}
// class ApplyPromoEvent extends CartEvent {
//   final String code;
//   const ApplyPromoEvent(this.code);
//   @override List<Object> get props => [code];
// }
// class RemovePromoEvent extends CartEvent {}
//
// // ── State ─────────────────────────────────────────────────────────────────────
// class CartState extends Equatable {
//   final List<CartItemModel> items;
//   final String? restaurantId;
//   final String? promoCode;
//   final double discount;
//
//   const CartState({
//     this.items       = const [],
//     this.restaurantId,
//     this.promoCode,
//     this.discount    = 0,
//   });
//
//   double get subtotal     => items.fold(0, (s, e) => s + e.lineTotal);
//   double get deliveryFee  => items.isEmpty ? 0 : 1.99;
//   double get tax          => subtotal * 0.085;
//   double get total        => subtotal + deliveryFee + tax - discount;
//   int    get totalItems   => items.fold(0, (s, e) => s + e.quantity);
//
//   int itemCount(String itemId) {
//     final idx = items.indexWhere((e) => e.item.id == itemId);
//     return idx >= 0 ? items[idx].quantity : 0;
//   }
//
//   CartState copyWith({
//     List<CartItemModel>? items,
//     String? restaurantId,
//     String? promoCode,
//     double? discount,
//   }) =>
//       CartState(
//         items:        items        ?? this.items,
//         restaurantId: restaurantId ?? this.restaurantId,
//         promoCode:    promoCode    ?? this.promoCode,
//         discount:     discount     ?? this.discount,
//       );
//
//   @override
//   List<Object?> get props => [items, restaurantId, promoCode, discount];
// }
//
// // ── BLoC ──────────────────────────────────────────────────────────────────────
// class CartBloc extends Bloc<CartEvent, CartState> {
//   CartBloc() : super(const CartState()) {
//     on<AddItemEvent>      (_onAdd);
//     on<DecrementItemEvent>(_onDecrement);
//     on<RemoveItemEvent>   (_onRemove);
//     on<ClearCartEvent>    (_onClear);
//     on<ApplyPromoEvent>   (_onPromo);
//     on<RemovePromoEvent>  (_onRemovePromo);
//   }
//
//   void _onAdd(AddItemEvent e, Emitter<CartState> emit) {
//     final items = List<CartItemModel>.from(state.items);
//     final idx   = items.indexWhere((i) => i.item.id == e.item.id);
//     if (idx >= 0) {
//       // Max 20 per item (PRD rule)
//       if (items[idx].quantity >= 20) return;
//       items[idx] = items[idx].copyWith(quantity: items[idx].quantity + 1);
//     } else {
//       items.add(CartItemModel(item: e.item));
//     }
//     emit(state.copyWith(items: items, restaurantId: e.restaurantId ?? state.restaurantId));
//   }
//
//   void _onDecrement(DecrementItemEvent e, Emitter<CartState> emit) {
//     final items = List<CartItemModel>.from(state.items);
//     final idx   = items.indexWhere((i) => i.item.id == e.itemId);
//     if (idx < 0) return;
//     if (items[idx].quantity <= 1) {
//       items.removeAt(idx);
//     } else {
//       items[idx] = items[idx].copyWith(quantity: items[idx].quantity - 1);
//     }
//     emit(state.copyWith(
//       items: items,
//       restaurantId: items.isEmpty ? null : state.restaurantId,
//     ));
//   }
//
//   void _onRemove(RemoveItemEvent e, Emitter<CartState> emit) {
//     final items = state.items.where((i) => i.item.id != e.itemId).toList();
//     emit(state.copyWith(items: items, restaurantId: items.isEmpty ? null : state.restaurantId));
//   }
//
//   void _onClear(ClearCartEvent _, Emitter<CartState> emit) =>
//       emit(const CartState());
//
//   void _onPromo(ApplyPromoEvent e, Emitter<CartState> emit) {
//     // Client-side preview — actual validation via POST /promos/validate
//     emit(state.copyWith(promoCode: e.code));
//   }
//
//   void _onRemovePromo(RemovePromoEvent _, Emitter<CartState> emit) =>
//       emit(state.copyWith(promoCode: null, discount: 0));
// }
