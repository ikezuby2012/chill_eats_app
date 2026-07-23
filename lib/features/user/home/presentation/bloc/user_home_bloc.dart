import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';
import 'package:uber_eats/core/api/api_response.dart';
import 'package:uber_eats/core/service/location_service.dart';
import 'package:uber_eats/features/user/home/data/domain/nearby_category_dto.dart';
import 'package:uber_eats/features/user/home/data/domain/nearby_menu_item_dto.dart';
import 'package:uber_eats/features/user/home/data/domain/restaurant_model.dart';
import 'package:uber_eats/features/user/home/data/repositories/category_repository.dart';
import 'package:uber_eats/features/user/home/data/repositories/home_menu_repository.dart';
import 'package:uber_eats/features/user/home/data/repositories/restaurant_repository.dart';

import '../../../../home/data/repositories/mock_food_repository.dart';

abstract class UserHomeEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadHomeEvent extends UserHomeEvent {}

class LoadDeliveryRestaurantsEvent extends UserHomeEvent {}

class LoadPickupRestaurantsEvent extends UserHomeEvent {}

class LoadDineInRestaurantsEvent extends UserHomeEvent {}

class GetGeoCurrentAddressEvent extends UserHomeEvent {}

enum UserHomeStatus { initial, loading, success, failure }

class UserHomeState extends Equatable {
  final UserHomeStatus status;
  final List<String> categories;
  final List<RestaurantDto> nearbyRestaurants;
  final String selectedCategory;
  final String searchQuery;
  final String userDistrict;
  final String userState;
  final String userCountry;
  final List<Map<String, String>>? uniqueRestaurantNearbyCoordinates;

  final String? error;
  final LatLng? userCoordinate;
  final List<LatLng> nearbyCoordinates;
  final List<NearbyMenuItemDto>? nearbyMenuItemDto;

  const UserHomeState({
    this.status = UserHomeStatus.initial,
    this.categories = const [],
    this.nearbyRestaurants = const [],
    this.selectedCategory = 'Featured',
    this.searchQuery = '',
    this.userDistrict = '',
    this.userState = '',
    this.userCountry = '',
    this.uniqueRestaurantNearbyCoordinates = const [],
    this.error = '',
    this.userCoordinate,
    this.nearbyCoordinates = const [],
    this.nearbyMenuItemDto = const [],
  });

  UserHomeState copyWith({
    UserHomeStatus? status,
    List<String>? categories,
    List<RestaurantDto>? nearbyRestaurants,
    String? selectedCategory,
    String? searchQuery,
    String? userDistrict,
    String? userState,
    String? userCountry,
    List<Map<String, String>>? uniqueRestaurantNearbyCoordinates,
    String? error,
    LatLng? UserCoordinate,
    List<LatLng>? nearbyCoordinates,
    List<NearbyMenuItemDto>? nearbyMenuItemDto,
  }) => UserHomeState(
    status: status ?? this.status,
    categories: categories ?? this.categories,
    selectedCategory: selectedCategory ?? this.selectedCategory,
    nearbyRestaurants: nearbyRestaurants ?? this.nearbyRestaurants,
    searchQuery: searchQuery ?? this.searchQuery,
    userDistrict: userDistrict ?? this.userDistrict,
    userState: userState ?? this.userState,
    userCountry: userCountry ?? this.userCountry,
    uniqueRestaurantNearbyCoordinates:
        uniqueRestaurantNearbyCoordinates ??
        this.uniqueRestaurantNearbyCoordinates,
    error: error ?? this.error,
    userCoordinate: UserCoordinate ?? this.userCoordinate,
    nearbyCoordinates: nearbyCoordinates ?? this.nearbyCoordinates,
    nearbyMenuItemDto: nearbyMenuItemDto ?? this.nearbyMenuItemDto,
  );

  @override
  List<Object?> get props => [
    status,
    categories,
    selectedCategory,
    searchQuery,
    userState,
    userCountry,
    userCoordinate,
    nearbyCoordinates,
    nearbyMenuItemDto,
  ];
}

class UserHomeBloc extends Bloc<UserHomeEvent, UserHomeState> {
  final RestaurantRepository _restaurantRepository;
  final CategoryRepository _categoryRepo;
  final HomeMenuRepository _homeMenuRepo;

  UserHomeBloc(
    this._restaurantRepository,
    this._categoryRepo,
    this._homeMenuRepo,
  ) : super(const UserHomeState()) {
    on<LoadHomeEvent>(_onLoad);
    on<GetGeoCurrentAddressEvent>(_getUserCurrentGeoLocation);
    on<LoadPickupRestaurantsEvent>(_onLoadPickup);
    on<LoadDineInRestaurantsEvent>(_onLoadDineIn);
  }

  Future<void> _onLoad(LoadHomeEvent event, Emitter<UserHomeState> emit) async {
    emit(state.copyWith(status: UserHomeStatus.loading));
    await Future.delayed(const Duration(milliseconds: 600));
    emit(
      state.copyWith(
        status: UserHomeStatus.success,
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

  Future<void> _onLoadPickup(
    LoadPickupRestaurantsEvent event,
    Emitter<UserHomeState> emit,
  ) async {
    emit(state.copyWith(status: UserHomeStatus.loading));
    print("on load pickup");
    try {
      final location = await LocationService.getCurrentGPSLocation();
      // print(location.latitude);
      // print(location.longitude);

      final result = await Future.wait([
        _restaurantRepository.getNearby(
          lat: location.latitude,
          lng: location.longitude,
        ),
        _categoryRepo.getNearbyCategories(
          lat: location.latitude,
          lng: location.longitude,
        ),
      ]);

      final nearbyRestaurants = result[0] as PaginatedData<RestaurantDto>;
      final nearbyCategories = result[1] as PaginatedData<NearbyCategoryDto>;

      // final uniqueRestaurantNearbyCoordinates = nearbyRestaurants.Data.toDistinctCoordinates();
      // print(json.encode(nearbyRestaurants));

      final nearbyCoordinates =
          nearbyRestaurants.Data.toDistinctAddressCoordinates();

      // print(nearbyCoordinates);
      emit(
        state.copyWith(
          status: UserHomeStatus.success,
          nearbyRestaurants: nearbyRestaurants.Data,
          // uniqueRestaurantNearbyCoordinates: uniqueRestaurantNearbyCoordinates,
          categories: nearbyCategories.Data.map((e) => e.categoryName).toList(),
          UserCoordinate: LatLng(location.latitude, location.longitude),
          nearbyCoordinates: nearbyCoordinates,
        ),
      );
    } catch (e) {
      print(e);
      emit(state.copyWith(status: UserHomeStatus.failure, error: e.toString()));
    }
  }

  Future<void> _onLoadDineIn(
    LoadDineInRestaurantsEvent event,
    Emitter<UserHomeState> emit,
  ) async {
    print("it hits here Dine");

    emit(state.copyWith(status: UserHomeStatus.loading));
    try {
      final location = await LocationService.getCurrentGPSLocation();

      final result = await _homeMenuRepo.getNearbyRestaurantMenuItems(
        lat: location.latitude,
        lng: location.longitude,
        radiusKm: 5,
      );

      emit(
        state.copyWith(
          status: UserHomeStatus.success,
          nearbyMenuItemDto: result.Data,
        ),
      );
    } catch (e) {
      print("an error inside dine in");
      print(e);
      emit(state.copyWith(status: UserHomeStatus.failure, error: e.toString()));
    }
  }
}
