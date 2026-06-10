import 'package:equatable/equatable.dart';
import 'package:uber_eats/features/user/home/data/domain/restaurant_model.dart';
import 'package:uber_eats/features/user/home/data/domain/restaurant_query_params.dart';
import 'package:uber_eats/features/user/home/presentation/bloc/restaurant_bloc.dart';

class RestaurantState extends Equatable {
  final RestaurantStatus status;
  final List<RestaurantDto> restaurants;
  final List<RestaurantDto> featured;
  final RestaurantQueryParams params;
  final int totalCount;
  final bool hasMore;
  final String? error;

  const RestaurantState({
    this.status      = RestaurantStatus.initial,
    this.restaurants = const [],
    this.featured    = const [],
    this.params      = const RestaurantQueryParams(),
    this.totalCount  = 0,
    this.hasMore     = false,
    this.error,
  });

  RestaurantState copyWith({
    RestaurantStatus? status,
    List<RestaurantDto>? restaurants,
    List<RestaurantDto>? featured,
    RestaurantQueryParams? params,
    int? totalCount,
    bool? hasMore,
    String? error,
  }) =>
      RestaurantState(
        status:      status      ?? this.status,
        restaurants: restaurants ?? this.restaurants,
        featured:    featured    ?? this.featured,
        params:      params      ?? this.params,
        totalCount:  totalCount  ?? this.totalCount,
        hasMore:     hasMore     ?? this.hasMore,
        error:       error,
      );

  @override
  List<Object?> get props => [status, restaurants, featured, totalCount, hasMore, error];
}
