import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uber_eats/features/home/data/repositories/mock_food_repository.dart';
import 'package:uber_eats/features/home/domain/entities/food_entity.dart';

abstract class HomeEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadHomeEvent extends HomeEvent {}

class SelectCategoryEvent extends HomeEvent {
  final String category;

  SelectCategoryEvent(this.category);

  @override
  List<Object?> get props => [category];
}

class SearchFoodEvent extends HomeEvent {
  final String query;

  SearchFoodEvent(this.query);

  @override
  List<Object?> get props => [query];
}

enum HomeStatus { initial, loading, success, failure }

class HomeState extends Equatable {
  final HomeStatus status;
  final List<FoodItem> foodItems;
  final List<FoodItem> filteredItems;
  final List<Restaurant> restaurants;
  final List<String> categories;
  final String selectedCategory;
  final String searchQuery;

  const HomeState({
    this.status = HomeStatus.initial,
    this.foodItems = const [],
    this.filteredItems = const [],
    this.restaurants = const [],
    this.categories = const [],
    this.selectedCategory = 'Featured',
    this.searchQuery = '',
  });

  HomeState copyWith({
    HomeStatus? status,
    List<FoodItem>? foodItems,
    List<FoodItem>? filteredItems,
    List<Restaurant>? restaurants,
    List<String>? categories,
    String? selectedCategory,
    String? searchQuery,
  }) => HomeState(
    status: status ?? this.status,
    foodItems: foodItems ?? this.foodItems,
    filteredItems: filteredItems ?? this.filteredItems,
    restaurants: restaurants ?? this.restaurants,
    categories: categories ?? this.categories,
    selectedCategory: selectedCategory ?? this.selectedCategory,
    searchQuery: searchQuery ?? this.searchQuery,
  );

  @override
  List<Object?> get props => [
    status,
    filteredItems,
    categories,
    selectedCategory,
    searchQuery,
  ];
}

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc() : super(const HomeState()) {
    on<LoadHomeEvent>(_onLoad);
    on<SelectCategoryEvent>(_onSelectCategory);
    on<SearchFoodEvent>(_onSearch);
  }

  Future<void> _onLoad(LoadHomeEvent event, Emitter<HomeState> emit) async {
    emit(state.copyWith(status: HomeStatus.loading));
    await Future.delayed(const Duration(milliseconds: 600));
    final items = MockFoodRepository.getFoodItems();
    emit(
      state.copyWith(
        status: HomeStatus.success,
        foodItems: items,
        filteredItems: items,
        restaurants: MockFoodRepository.getRestaurants(),
        categories: MockFoodRepository.getCategories(),
      ),
    );
  }

  void _onSelectCategory(SelectCategoryEvent event, Emitter<HomeState> emit) {
    final filtered = state.foodItems
        .where((i) => i.category == event.category)
        .toList();
    emit(
      state.copyWith(selectedCategory: event.category, filteredItems: filtered),
    );
  }

  void _onSearch(SearchFoodEvent event, Emitter<HomeState> emit) {
    final q = event.query.toLowerCase();
    final filtered = q.isEmpty
        ? state.foodItems
        : state.foodItems
              .where(
                (i) =>
                    i.name.toLowerCase().contains(q) ||
                    i.category.toLowerCase().contains(q),
              )
              .toList();
    emit(state.copyWith(searchQuery: event.query, filteredItems: filtered));
  }
}
