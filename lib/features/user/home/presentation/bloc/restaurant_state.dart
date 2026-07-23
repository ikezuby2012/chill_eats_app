import 'package:equatable/equatable.dart';
import 'package:uber_eats/features/user/home/data/domain/africa_cuisine_item_model.dart';
import 'package:uber_eats/features/user/home/data/domain/common_category_dto.dart';
import 'package:uber_eats/features/user/home/data/domain/home_menu_item_model.dart';
import 'package:uber_eats/features/user/home/data/domain/home_section_item_model.dart';
import 'package:uber_eats/features/user/home/data/domain/menu_category_dto.dart';
import 'package:uber_eats/features/user/home/data/domain/restaurant_model.dart';
import 'package:uber_eats/features/user/home/data/domain/restaurant_query_params.dart';
import 'package:uber_eats/features/user/home/presentation/bloc/restaurant_bloc.dart';

class RestaurantState extends Equatable {
  final RestaurantStatus status;
  final List<RestaurantDto> restaurants;
  final List<RestaurantDto> featured;
  final List<CommonCategoryDto> categories;
  final List<RestaurantDto> popularRestaurants;

  final List<HomeMenuItemModel> recentOffers;
  final List<HomeMenuItemModel> quickEats;
  final List<AfricaCuisineItemModel> africaCuisine;
  final List<HomeSectionItemModel> protein;
  final List<HomeMenuItemModel> cheapDelivery;
  final List<HomeSectionItemModel> drinkSmoothies;
  final List<HomeMenuItemModel> popularBestChoice;
  final List<HomeSectionItemModel> internationalCuisine;

  final RestaurantQueryParams params;
  final int totalCount;
  final bool hasMore;
  final String? error;

  final RestaurantDto? selectedRestaurant;
  final List<MenuCategoryDto> menuCategories;

  const RestaurantState({
    this.status = RestaurantStatus.initial,
    this.restaurants = const [],
    this.featured = const [],
    this.categories = const [],
    this.popularRestaurants = const [],

    this.recentOffers = const [],
    this.quickEats = const [],
    this.africaCuisine = const [],
    this.protein = const [],
    this.cheapDelivery = const [],
    this.drinkSmoothies = const [],
    this.popularBestChoice = const [],
    this.internationalCuisine = const [],

    this.params = const RestaurantQueryParams(),
    this.totalCount = 0,
    this.hasMore = false,
    this.error,
    this.selectedRestaurant,
    this.menuCategories = const []
  });

  RestaurantState copyWith({
    RestaurantStatus? status,
    List<RestaurantDto>? restaurants,
    List<RestaurantDto>? featured,
    List<CommonCategoryDto>? categories,
    List<RestaurantDto>? popularRestaurants,
    List<HomeMenuItemModel>? recentOffers,
    List<HomeMenuItemModel>? quickEats,
    List<AfricaCuisineItemModel>? africaCuisine,
    List<HomeSectionItemModel>? protein,
    List<HomeMenuItemModel>? cheapDelivery,
    List<HomeSectionItemModel>? drinkSmoothies,
    List<HomeMenuItemModel>? popularBestChoice,
    List<HomeSectionItemModel>? internationalCuisine,

    RestaurantQueryParams? params,
    int? totalCount,
    bool? hasMore,
    String? error,

    RestaurantDto? selectedRestaurant,
    List<MenuCategoryDto>? menuCategories,
  }) {
    return RestaurantState(
      status: status ?? this.status,
      restaurants: restaurants ?? this.restaurants,
      featured: featured ?? this.featured,
      categories: categories ?? this.categories,
      popularRestaurants: popularRestaurants ?? this.popularRestaurants,
      recentOffers: recentOffers ?? this.recentOffers,
      quickEats: quickEats ?? this.quickEats,
      africaCuisine: africaCuisine ?? this.africaCuisine,
      protein: protein ?? this.protein,
      cheapDelivery: cheapDelivery ?? this.cheapDelivery,
      drinkSmoothies: drinkSmoothies ?? this.drinkSmoothies,
      popularBestChoice: popularBestChoice ?? this.popularBestChoice,
      internationalCuisine: internationalCuisine ?? this.internationalCuisine,

      params: params ?? this.params,
      totalCount: totalCount ?? this.totalCount,
      hasMore: hasMore ?? this.hasMore,
      error: error,

      selectedRestaurant:  selectedRestaurant ?? this.selectedRestaurant,
      menuCategories: menuCategories ?? this.menuCategories,
    );
  }

  @override
  List<Object?> get props => [
    status,
    restaurants,
    featured,
    categories,

    recentOffers,
    quickEats,
    africaCuisine,
    protein,
    cheapDelivery,
    drinkSmoothies,
    popularBestChoice,
    internationalCuisine,

    totalCount,
    hasMore,
    error,
  ];
}
