import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uber_eats/core/api/api_response.dart';
import 'package:uber_eats/features/user/home/data/domain/africa_cuisine_item_model.dart';
import 'package:uber_eats/features/user/home/data/domain/common_category_dto.dart';
import 'package:uber_eats/features/user/home/data/domain/home_menu_item_model.dart';
import 'package:uber_eats/features/user/home/data/domain/home_section_item_model.dart';
import 'package:uber_eats/features/user/home/data/domain/menu_category_dto.dart';
import 'package:uber_eats/features/user/home/data/domain/restaurant_model.dart';
import 'package:uber_eats/features/user/home/data/domain/restaurant_query_params.dart';
import 'package:uber_eats/features/user/home/data/repositories/category_repository.dart';
import 'package:uber_eats/features/user/home/data/repositories/home_menu_repository.dart';
import 'package:uber_eats/features/user/home/data/repositories/restaurant_repository.dart';
import 'package:uber_eats/features/user/home/presentation/bloc/restaurant_state.dart';

abstract class RestaurantEvent extends Equatable {
  const RestaurantEvent();

  @override
  List<Object?> get props => [];
}

class LoadRestaurants extends RestaurantEvent {
  final RestaurantQueryParams params;

  const LoadRestaurants({this.params = const RestaurantQueryParams()});

  @override
  List<Object> get props => [params.page, params.search ?? '', params.sortBy];
}

class LoadMoreRestaurants extends RestaurantEvent {}

class SearchRestaurants extends RestaurantEvent {
  final String query;

  const SearchRestaurants(this.query);

  @override
  List<Object> get props => [query];
}

class FilterRestaurants extends RestaurantEvent {
  final RestaurantQueryParams params;

  const FilterRestaurants(this.params);

  @override
  List<Object> get props => [params.hashCode];
}

class RefreshRestaurants extends RestaurantEvent {}

class LoadRestaurantDetail extends RestaurantEvent {
  final String restaurantId;

  const LoadRestaurantDetail(this.restaurantId);

  @override
  List<Object?> get props => [restaurantId];
}

enum RestaurantStatus { initial, loading, loadingMore, success, failure }

class RestaurantBloc extends Bloc<RestaurantEvent, RestaurantState> {
  final RestaurantRepository _repo;
  final CategoryRepository _categoryRepo;
  final HomeMenuRepository _homeMenuRepo;

  RestaurantBloc(this._repo, this._categoryRepo, this._homeMenuRepo)
    : super(const RestaurantState()) {
    on<LoadRestaurants>(_onLoad);
    on<LoadMoreRestaurants>(_onLoadMore);
    on<SearchRestaurants>(_onSearch);
    on<FilterRestaurants>(_onFilter);
    on<RefreshRestaurants>(_onRefresh);
    on<LoadRestaurantDetail>(_onLoadRestaurantDetail);
  }

  Future<void> _onLoad(
    LoadRestaurants event,
    Emitter<RestaurantState> emit,
  ) async {
    emit(
      state.copyWith(status: RestaurantStatus.loading, params: event.params),
    );
    // print("on load restaurants");
    try {
      final results = await Future.wait([
        _repo.getRestaurants(event.params), // 0
        _repo.getFeatured(), // 1
        _categoryRepo.getCommonCategories(), // 2
        _repo.getPopular(), // 3

        _homeMenuRepo.getRecentOffers(limit: 10), // 4
        _homeMenuRepo.getQuickEats(limit: 10), // 5
        _homeMenuRepo.getAfricaCuisine(limit: 10), // 6
        _homeMenuRepo.getProtein(limit: 10), // 7
        _homeMenuRepo.getCheapDelivery(limit: 10, maxFee: 1000), // 8
        _homeMenuRepo.getDrinkSmoothies(limit: 10), // 9
        _homeMenuRepo.getPopularBestChoice(limit: 10), // 10
        _homeMenuRepo.getInternationalCuisine(limit: 10), // 11
      ]);

      final page = results[0] as PaginatedData<RestaurantDto>;
      final featured = results[1] as PaginatedData<RestaurantDto>;
      final categories = results[2] as List<CommonCategoryDto>;
      final popularRestaurants = results[3] as List<RestaurantDto>;

      final recentOffers = results[4] as List<HomeMenuItemModel>;
      final quickEats = results[5] as List<HomeMenuItemModel>;
      final africaCuisine = results[6] as List<AfricaCuisineItemModel>;
      final protein = results[7] as List<HomeSectionItemModel>;
      final cheapDelivery = results[8] as List<HomeMenuItemModel>;
      final drinkSmoothies = results[9] as List<HomeSectionItemModel>;
      final popularBestChoice = results[10] as List<HomeMenuItemModel>;
      final internationalCuisine = results[11] as List<HomeSectionItemModel>;

      emit(
        state.copyWith(
          status: RestaurantStatus.success,

          restaurants: page.Data,
          featured: featured.Data,
          categories: categories,
          popularRestaurants: popularRestaurants,
          recentOffers: recentOffers,
          quickEats: quickEats,
          africaCuisine: africaCuisine,
          protein: protein,
          cheapDelivery: cheapDelivery,
          drinkSmoothies: drinkSmoothies,
          popularBestChoice: popularBestChoice,
          internationalCuisine: internationalCuisine,

          totalCount: page.TotalItems,
          hasMore: page.PageSize == event.params.pageSize,
          params: event.params,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(status: RestaurantStatus.failure, error: e.toString()),
      );
    }
  }

  Future<void> _onLoadMore(
    LoadMoreRestaurants _,
    Emitter<RestaurantState> emit,
  ) async {
    if (!state.hasMore || state.status == RestaurantStatus.loadingMore) return;
    emit(state.copyWith(status: RestaurantStatus.loadingMore));
    try {
      final nextParams = state.params.copyWith(page: state.params.page + 1);
      final page = await _repo.getRestaurants(nextParams);
      emit(
        state.copyWith(
          status: RestaurantStatus.success,
          restaurants: [...state.restaurants, ...page.Data],
          totalCount: page.TotalItems,
          hasMore: page.PageSize < 10,
          //page.totalPages,
          params: nextParams,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(status: RestaurantStatus.failure, error: e.toString()),
      );
    }
  }

  Future<void> _onSearch(
    SearchRestaurants event,
    Emitter<RestaurantState> emit,
  ) async {
    final params = state.params.copyWith(
      search: event.query.isEmpty ? null : event.query,
      page: 1,
    );
    add(LoadRestaurants(params: params));
  }

  Future<void> _onFilter(
    FilterRestaurants event,
    Emitter<RestaurantState> emit,
  ) async {
    add(LoadRestaurants(params: event.params.copyWith(page: 1)));
  }

  Future<void> _onRefresh(
    RefreshRestaurants _,
    Emitter<RestaurantState> emit,
  ) async {
    add(LoadRestaurants(params: state.params.copyWith(page: 1)));
  }

  Future<void> _onLoadRestaurantDetail(
    LoadRestaurantDetail event,
    Emitter<RestaurantState> emit,
  ) async {
    emit(state.copyWith(status: RestaurantStatus.loading));

    try {
      final results = await Future.wait([
        _repo.getRestaurant(event.restaurantId),
        _repo.getMenuCategories(event.restaurantId),
      ]);

      emit(
        state.copyWith(
          status: RestaurantStatus.success,
          selectedRestaurant: results[0] as RestaurantDto,
          menuCategories: results[1] as List<MenuCategoryDto>,
        ),
      );
    } catch (e) {
      print(e);
      emit(
        state.copyWith(
          status: RestaurantStatus.failure,
          error: e.toString(),
        ),
      );
    }
  }
}
