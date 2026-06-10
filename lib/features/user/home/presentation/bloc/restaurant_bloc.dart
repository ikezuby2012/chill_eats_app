import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uber_eats/core/api/api_response.dart';
import 'package:uber_eats/features/user/home/data/domain/restaurant_model.dart';
import 'package:uber_eats/features/user/home/data/domain/restaurant_query_params.dart';
import 'package:uber_eats/features/user/home/data/repositories/restaurant_repository.dart';
import 'package:uber_eats/features/user/home/presentation/bloc/restaurant_state.dart';

abstract class RestaurantEvent extends Equatable {
  const RestaurantEvent();
  @override List<Object?> get props => [];
}

class LoadRestaurants extends RestaurantEvent {
  final RestaurantQueryParams params;
  const LoadRestaurants({this.params = const RestaurantQueryParams()});
  @override List<Object> get props => [params.page, params.search ?? '', params.sortBy];
}

class LoadMoreRestaurants  extends RestaurantEvent {}
class SearchRestaurants    extends RestaurantEvent {
  final String query;
  const SearchRestaurants(this.query);
  @override List<Object> get props => [query];
}
class FilterRestaurants    extends RestaurantEvent {
  final RestaurantQueryParams params;
  const FilterRestaurants(this.params);
  @override List<Object> get props => [params.hashCode];
}
class RefreshRestaurants   extends RestaurantEvent {}

enum RestaurantStatus { initial, loading, loadingMore, success, failure }

class RestaurantBloc extends Bloc<RestaurantEvent, RestaurantState> {
  final RestaurantRepository _repo;

  RestaurantBloc(this._repo) : super(const RestaurantState()) {
    on<LoadRestaurants>   (_onLoad);
    on<LoadMoreRestaurants>(_onLoadMore);
    on<SearchRestaurants> (_onSearch);
    on<FilterRestaurants> (_onFilter);
    on<RefreshRestaurants>(_onRefresh);
  }

  Future<void> _onLoad(LoadRestaurants event, Emitter<RestaurantState> emit) async {
    emit(state.copyWith(status: RestaurantStatus.loading, params: event.params));
    try {
      final results = await Future.wait([
        _repo.getRestaurants(event.params),
        _repo.getFeatured(),
      ]);
      final page     = results[0] as PaginatedData<RestaurantDto>;
      final featured = results[1] as List<RestaurantDto>;
      emit(state.copyWith(
        status:      RestaurantStatus.success,
        restaurants: page.Data,
        featured:    featured,
        totalCount:  page.TotalItems,
        hasMore:     page.PageSize < 10,//page.totalPages,
        params:      event.params,
      ));
    } catch (e) {
      emit(state.copyWith(status: RestaurantStatus.failure, error: e.toString()));
    }
  }

  Future<void> _onLoadMore(LoadMoreRestaurants _, Emitter<RestaurantState> emit) async {
    if (!state.hasMore || state.status == RestaurantStatus.loadingMore) return;
    emit(state.copyWith(status: RestaurantStatus.loadingMore));
    try {
      final nextParams = state.params.copyWith(page: state.params.page + 1);
      final page = await _repo.getRestaurants(nextParams);
      emit(state.copyWith(
        status:      RestaurantStatus.success,
        restaurants: [...state.restaurants, ...page.Data],
        totalCount:  page.TotalItems,
        hasMore:     page.PageSize < 10,//page.totalPages,
        params:      nextParams,
      ));
    } catch (e) {
      emit(state.copyWith(status: RestaurantStatus.failure, error: e.toString()));
    }
  }

  Future<void> _onSearch(SearchRestaurants event, Emitter<RestaurantState> emit) async {
    final params = state.params.copyWith(search: event.query.isEmpty ? null : event.query, page: 1);
    add(LoadRestaurants(params: params));
  }

  Future<void> _onFilter(FilterRestaurants event, Emitter<RestaurantState> emit) async {
    add(LoadRestaurants(params: event.params.copyWith(page: 1)));
  }

  Future<void> _onRefresh(RefreshRestaurants _, Emitter<RestaurantState> emit) async {
    add(LoadRestaurants(params: state.params.copyWith(page: 1)));
  }
}
