import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uber_eats/core/service/location_service.dart';
import 'package:uber_eats/features/home/domain/entities/food_entity.dart';

import '../../../../home/data/repositories/mock_food_repository.dart';

abstract class UserHomeEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadHomeEvent extends UserHomeEvent {}

class GetGeoCurrentAddressEvent extends UserHomeEvent {}

enum UserHomeStatus { initial, loading, success, failure }

class UserHomeState extends Equatable {
  final UserHomeStatus status;
  final List<FoodItem> foodItems;
  final List<FoodItem> filteredItems;
  final List<Restaurant> restaurants;
  final List<String> categories;
  final String selectedCategory;
  final String searchQuery;
  final String userDistrict;
  final String userState;
  final String userCountry;

  const UserHomeState({
    this.status = UserHomeStatus.initial,
    this.foodItems = const [],
    this.filteredItems = const [],
    this.restaurants = const [],
    this.categories = const [],
    this.selectedCategory = 'Featured',
    this.searchQuery = '',
    this.userDistrict = '',
    this.userState = '',
    this.userCountry = '',
  });

  UserHomeState copyWith({
    UserHomeStatus? status,
    List<FoodItem>? foodItems,
    List<FoodItem>? filteredItems,
    List<Restaurant>? restaurants,
    List<String>? categories,
    String? selectedCategory,
    String? searchQuery,
    String? userDistrict,
    String? userState,
    String? userCountry,
  }) => UserHomeState(
    status: status ?? this.status,
    foodItems: foodItems ?? this.foodItems,
    filteredItems: filteredItems ?? this.filteredItems,
    restaurants: restaurants ?? this.restaurants,
    categories: categories ?? this.categories,
    selectedCategory: selectedCategory ?? this.selectedCategory,
    searchQuery: searchQuery ?? this.searchQuery,
    userDistrict: userDistrict ?? this.userDistrict,
    userState: userState ?? this.userState,
    userCountry: userCountry ?? this.userCountry,
  );

  @override
  List<Object?> get props => [
    status,
    filteredItems,
    categories,
    selectedCategory,
    searchQuery,
    userState,
    userCountry,
  ];
}

class UserHomeBloc extends Bloc<UserHomeEvent, UserHomeState> {
  UserHomeBloc() : super(const UserHomeState()) {
    on<LoadHomeEvent>(_onLoad);
    on<GetGeoCurrentAddressEvent>(_getUserCurrentGeoLocation);
  }

  Future<void> _onLoad(LoadHomeEvent event, Emitter<UserHomeState> emit) async {
    emit(state.copyWith(status: UserHomeStatus.loading));
    await Future.delayed(const Duration(milliseconds: 600));
    final items = MockFoodRepository.getFoodItems();
    emit(
      state.copyWith(
        status: UserHomeStatus.success,
        foodItems: items,
        filteredItems: items,
        restaurants: MockFoodRepository.getRestaurants(),
        categories: MockFoodRepository.getCategories(),
      ),
    );
  }

  Future<void> _getUserCurrentGeoLocation(
    GetGeoCurrentAddressEvent event,
    Emitter<UserHomeState> emit,
  ) async {
    emit(state.copyWith(status: UserHomeStatus.loading));
    try {
      final addressMap = await LocationService.getAddressFromCurrentLocation();

      if (addressMap != null) {
        // 3. Update state with retrieved info on success
        emit(
          state.copyWith(
            status: UserHomeStatus.success,
            userDistrict: addressMap['district'] ?? 'Unknown District',
            userState: addressMap['state'] ?? 'Unknown State',
            userCountry: addressMap['country'] ?? 'Unknown Country',
          ),
        );
      } else {
        // Handle the case where permissions were denied or GPS was off
        emit(state.copyWith(status: UserHomeStatus.failure));
      }
    } catch (e) {
      print("BLoC Location Error: $e");
      emit(state.copyWith(status: UserHomeStatus.failure));
    }
  }
}
