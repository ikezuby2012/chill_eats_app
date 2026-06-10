import 'dart:ui';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uber_eats/features/user/grocery/domain/entities/grocery_entities.dart';

abstract class GroceryEvent extends Equatable {
  const GroceryEvent();

  @override List<Object?> get props => [];
}

class GroceryStoreSelected extends GroceryEvent {
  final String storeId;

  const GroceryStoreSelected(this.storeId);

  @override List<Object> get props => [storeId];
}

class GroceryItemAdded extends GroceryEvent {
  final GroceryProduct product;

  const GroceryItemAdded(this.product);

  @override List<Object> get props => [product.id];
}

class GroceryItemDecremented extends GroceryEvent {
  final String productId;

  const GroceryItemDecremented(this.productId);

  @override List<Object> get props => [productId];
}

class GroceryItemNoteUpdated extends GroceryEvent {
  final String productId;
  final String note;

  const GroceryItemNoteUpdated(this.productId, this.note);

  @override List<Object> get props => [productId];
}

class GroceryCartCleared extends GroceryEvent {}

class GroceryState extends Equatable {
  final List<GroceryStore> stores;
  final GroceryStore? selectedStore;
  final List<GroceryCategory> categories;
  final List<GroceryCartItem> cartItems;

  const GroceryState({
    this.stores = const [],
    this.selectedStore,
    this.categories = const [],
    this.cartItems = const [],
  });

  int get cartCount => cartItems.fold(0, (s, i) => s + i.quantity);

  double get cartTotal => cartItems.fold(0.0, (s, i) => s + i.lineTotal);

  double get minimumOrder => 10.0;

  double get shortfall => (minimumOrder - cartTotal).clamp(0, minimumOrder);

  bool get meetsMinimum => cartTotal >= minimumOrder;

  int itemCount(String productId) {
    final idx = cartItems.indexWhere((i) => i.product.id == productId);
    return idx >= 0 ? cartItems[idx].quantity : 0;
  }

  GroceryState copyWith({
    List<GroceryStore>? stores,
    GroceryStore? selectedStore,
    List<GroceryCategory>? categories,
    List<GroceryCartItem>? cartItems,
  }) =>
      GroceryState(
        stores: stores ?? this.stores,
        selectedStore: selectedStore ?? this.selectedStore,
        categories: categories ?? this.categories,
        cartItems: cartItems ?? this.cartItems,
      );

  @override List<Object?> get props =>
      [selectedStore?.id, categories, cartItems];
}

class GroceryBloc extends Bloc<GroceryEvent, GroceryState> {
  GroceryBloc() : super(GroceryState(
    stores:        _mockStores,
    selectedStore: _mockStores.first,
    categories:    _mockCategories,
  )) {
    on<GroceryStoreSelected>   (_onStoreSelected);
    on<GroceryItemAdded>       (_onItemAdded);
    on<GroceryItemDecremented> (_onItemDecremented);
    on<GroceryItemNoteUpdated> (_onNoteUpdated);
    on<GroceryCartCleared>     (_onCartCleared);
  }

  void _onStoreSelected(GroceryStoreSelected e, Emitter<GroceryState> emit) {
    final store = state.stores.firstWhere(
            (s) => s.id == e.storeId, orElse: () => state.stores.first);
    emit(state.copyWith(selectedStore: store));
  }

  void _onItemAdded(GroceryItemAdded e, Emitter<GroceryState> emit) {
    final items = List<GroceryCartItem>.from(state.cartItems);
    final idx   = items.indexWhere((i) => i.product.id == e.product.id);
    if (idx >= 0) {
      items[idx] = items[idx].copyWith(quantity: items[idx].quantity + 1);
    } else {
      items.add(GroceryCartItem(product: e.product));
    }
    emit(state.copyWith(cartItems: items));
  }

  void _onItemDecremented(GroceryItemDecremented e, Emitter<GroceryState> emit) {
    final items = List<GroceryCartItem>.from(state.cartItems);
    final idx   = items.indexWhere((i) => i.product.id == e.productId);
    if (idx < 0) return;
    if (items[idx].quantity <= 1) {
      items.removeAt(idx);
    } else {
      items[idx] = items[idx].copyWith(quantity: items[idx].quantity - 1);
    }
    emit(state.copyWith(cartItems: items));
  }

  void _onNoteUpdated(GroceryItemNoteUpdated e, Emitter<GroceryState> emit) {
    final items = state.cartItems.map((i) =>
    i.product.id == e.productId ? i.copyWith(note: e.note) : i).toList();
    emit(state.copyWith(cartItems: items));
  }

  void _onCartCleared(GroceryCartCleared _, Emitter<GroceryState> emit) {
    emit(state.copyWith(cartItems: []));
  }

  // ── Mock data ───────────────────────────────────────────────────────────────
  static final _mockStores = [
    GroceryStore(id: 'safeway', name: 'Safeway',
        brandColor: const Color(0xFFCC0000),
        deliveryTime: '30-45 min', deliveryFee: 'Free', isPopular: true),
    GroceryStore(id: 'freshworks', name: 'FreshWorks',
        brandColor: const Color(0xFF2E7D32),
        deliveryTime: '25-35 min', deliveryFee: '\$1.99'),
    GroceryStore(id: 'grocerysmart', name: 'GrocerySmart',
        brandColor: const Color(0xFF1565C0),
        deliveryTime: '35-50 min', deliveryFee: 'Free'),
    GroceryStore(id: 'cardinal', name: 'Cardinal',
        brandColor: const Color(0xFFBF360C),
        deliveryTime: '20-30 min', deliveryFee: '\$0.99'),
    GroceryStore(id: 'swans', name: "Swan's Chase",
        brandColor: const Color(0xFF4A148C),
        deliveryTime: '40-55 min', deliveryFee: 'Free'),
    GroceryStore(id: 'saveo', name: 'Save-O',
        brandColor: const Color(0xFFE65100),
        deliveryTime: '25-40 min', deliveryFee: '\$1.49'),
  ];

  static final _banana = GroceryProduct(
    id: 'banana_organic', name: 'Organic Banana',
    imageUrl: 'https://images.unsplash.com/photo-1543218024-57a70143c369?w=400',
    pricePerUnit: 0.27, unit: 'pc',
    pricePerGround: 1.09,
    packageDesc: '1 banana',
    isOrganic: true,
    nutrition: NutritionFacts(
      servingSize: 'about 1 banana',
      calories: 110,
      nutrients: {
        'Total Fat':            NutritionNutrient('0g', '0%'),
        'Saturated Fat':        NutritionNutrient('0g', '0%'),
        'Trans Fat':            NutritionNutrient('0g', '0%'),
        'Sodium':               NutritionNutrient('0mg', '0%'),
        'Total Carbohydrate':   NutritionNutrient('30g', '10%'),
        'Dietary Fiber':        NutritionNutrient('3g', '10%'),
        'Sugars':               NutritionNutrient('19g', null),
        'Protein':              NutritionNutrient('1g', null),
        'Potassium':            NutritionNutrient('', '15%'),
        'Calcium':              NutritionNutrient('', '0%'),
        'Iron':                 NutritionNutrient('', '2%'),
        'Vitamin A':            NutritionNutrient('', '2%'),
        'Vitamin C':            NutritionNutrient('', '35%'),
      },
    ),
    related: [],
  );

  static final _mockCategories = [
    GroceryCategory(id: 'fruits_veg', name: 'Fruits & Vegetables', emoji: '🥦',
        products: [
          _banana,
          GroceryProduct(id: 'avocado', name: 'Avocado', pricePerUnit: 1.29, unit: 'ea',
              imageUrl: 'https://images.unsplash.com/photo-1523049673857-eb18f1d7b578?w=300', isOrganic: true),
          GroceryProduct(id: 'lemon', name: 'Lemon', pricePerUnit: 0.49, unit: 'ea',
              imageUrl: 'https://images.unsplash.com/photo-1582476578856-f72c1db5ef0e?w=300'),
          GroceryProduct(id: 'strawberry', name: 'Strawberries', pricePerUnit: 3.99, unit: 'lb',
              imageUrl: 'https://images.unsplash.com/photo-1464965911861-746a04b4bca6?w=300'),
          GroceryProduct(id: 'mango', name: 'Mango', pricePerUnit: 1.49, unit: 'ea',
              imageUrl: 'https://images.unsplash.com/photo-1553279768-865429fa0078?w=300'),
          GroceryProduct(id: 'watermelon', name: 'Watermelon', pricePerUnit: 4.99, unit: 'ea',
              imageUrl: 'https://images.unsplash.com/photo-1587049633312-d628ae50a8ae?w=300'),
        ]),
    GroceryCategory(id: 'frozen', name: 'Frozen Foods', emoji: '🧊',
        products: [
          GroceryProduct(id: 'frozen_pizza', name: 'Frozen Pizza', pricePerUnit: 6.99, unit: 'ea',
              imageUrl: 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=300'),
          GroceryProduct(id: 'ice_cream', name: 'Ice Cream', pricePerUnit: 4.49, unit: 'ea',
              imageUrl: 'https://images.unsplash.com/photo-1563805042-7684c019e1cb?w=300'),
          GroceryProduct(id: 'frozen_veg', name: 'Mixed Vegetables', pricePerUnit: 2.79, unit: 'ea',
              imageUrl: 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=300'),
          GroceryProduct(id: 'frozen_salmon', name: 'Salmon Fillet', pricePerUnit: 8.99, unit: 'lb',
              imageUrl: 'https://images.unsplash.com/photo-1467003909585-2f8a72700288?w=300'),
        ]),
    GroceryCategory(id: 'bakery', name: 'Bakery & Groceries', emoji: '🍞',
        products: [
          GroceryProduct(id: 'sourdough', name: 'Sourdough Loaf', pricePerUnit: 5.49, unit: 'ea',
              imageUrl: 'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=300'),
          GroceryProduct(id: 'chocolate', name: 'Milk Chocolate', pricePerUnit: 2.49, unit: 'ea',
              imageUrl: 'https://images.unsplash.com/photo-1481391319762-47dff72954d9?w=300'),
          GroceryProduct(id: 'chips', name: 'Potato Chips', pricePerUnit: 3.29, unit: 'ea',
              imageUrl: 'https://images.unsplash.com/photo-1566478989037-eec170784d0b?w=300'),
        ]),
    GroceryCategory(id: 'meat', name: 'Meat, Seafood & Plant-Based', emoji: '🥩',
        products: [
          GroceryProduct(id: 'chicken', name: 'Chicken Breast', pricePerUnit: 5.99, unit: 'lb',
              imageUrl: 'https://images.unsplash.com/photo-1604503468506-a8da13d82791?w=300'),
          GroceryProduct(id: 'ground_beef', name: 'Ground Beef', pricePerUnit: 6.49, unit: 'lb',
              imageUrl: 'https://images.unsplash.com/photo-1602470520998-f4a52199a3d6?w=300'),
          GroceryProduct(id: 'sausage', name: 'Turkey Sausage', pricePerUnit: 4.29, unit: 'pk',
              imageUrl: 'https://images.unsplash.com/photo-1627662168223-7df99068099a?w=300'),
        ]),
    GroceryCategory(id: 'cheese', name: 'Cheese', emoji: '🧀',
        products: [
          GroceryProduct(id: 'cheddar', name: 'Cheddar Slices', pricePerUnit: 4.49, unit: 'pk',
              imageUrl: 'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=300'),
          GroceryProduct(id: 'mozzarella', name: 'Fresh Mozzarella', pricePerUnit: 3.99, unit: 'ea',
              imageUrl: 'https://images.unsplash.com/photo-1589881133595-a3c085cb731d?w=300'),
        ]),
  ];
}
