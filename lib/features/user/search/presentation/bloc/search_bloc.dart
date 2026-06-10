import 'dart:ui';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uber_eats/features/user/search/domain/entities/search_entities.dart';

abstract class SearchEvent extends Equatable {
  const SearchEvent();

  @override
  List<Object?> get props => [];
}

class SearchQueryChanged extends SearchEvent {
  final String query;

  const SearchQueryChanged(this.query);

  @override
  List<Object> get props => [query];
}

class SearchSubmitted extends SearchEvent {
  final String query;

  const SearchSubmitted(this.query);

  @override
  List<Object> get props => [query];
}

class SearchTabChanged extends SearchEvent {
  final SearchTab tab;

  const SearchTabChanged(this.tab);

  @override
  List<Object> get props => [tab];
}

class SearchFilterToggled extends SearchEvent {
  final String filterId;

  const SearchFilterToggled(this.filterId);

  @override
  List<Object> get props => [filterId];
}

class SearchCleared extends SearchEvent {}

enum SearchStatus { idle, loading, success, failure }

class SearchState extends Equatable {
  final String query;
  final SearchStatus status;
  final SearchTab activeTab;
  final List<SearchResult> results;
  final List<SearchFilter> filters;
  final List<SearchCategory> topCategories;
  final List<SearchCategory> allCategories;
  final String? error;

  const SearchState({
    this.query = '',
    this.status = SearchStatus.idle,
    this.activeTab = SearchTab.search,
    this.results = const [],
    this.filters = const [],
    this.topCategories = const [],
    this.allCategories = const [],
    this.error,
  });

  bool get isIdle => query.isEmpty && status == SearchStatus.idle;

  bool get hasResults => results.isNotEmpty;

  List<SearchFilter> get activeFilters =>
      filters.where((f) => f.isSelected).toList();

  SearchState copyWith({
    String? query,
    SearchStatus? status,
    SearchTab? activeTab,
    List<SearchResult>? results,
    List<SearchFilter>? filters,
    List<SearchCategory>? topCategories,
    List<SearchCategory>? allCategories,
    String? error,
  }) => SearchState(
    query: query ?? this.query,
    status: status ?? this.status,
    activeTab: activeTab ?? this.activeTab,
    results: results ?? this.results,
    filters: filters ?? this.filters,
    topCategories: topCategories ?? this.topCategories,
    allCategories: allCategories ?? this.allCategories,
    error: error,
  );

  @override
  List<Object?> get props => [
    query,
    status,
    activeTab,
    results,
    filters,
    error,
  ];
}

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  SearchBloc()
    : super(
        SearchState(
          topCategories: _topCategories,
          allCategories: _allCategories,
          filters: _defaultFilters,
        ),
      ) {
    on<SearchQueryChanged>(_onQueryChanged);
    on<SearchSubmitted>(_onSubmitted);
    on<SearchTabChanged>(_onTabChanged);
    on<SearchFilterToggled>(_onFilterToggled);
    on<SearchCleared>(_onCleared);
  }

  Future<void> _onQueryChanged(
    SearchQueryChanged event,
    Emitter<SearchState> emit,
  ) async {
    emit(state.copyWith(query: event.query));
    if (event.query.isEmpty) {
      emit(state.copyWith(query: '', status: SearchStatus.idle, results: []));
      return;
    }
    // Debounce is handled in the page via a Timer; BLoC just stores the value
  }

  Future<void> _onSubmitted(
    SearchSubmitted event,
    Emitter<SearchState> emit,
  ) async {
    if (event.query.trim().isEmpty) return;
    emit(state.copyWith(status: SearchStatus.loading, query: event.query));

    // Simulate API call — replace with real repository call
    await Future.delayed(const Duration(milliseconds: 600));

    emit(
      state.copyWith(
        status: SearchStatus.success,
        results: _mockResults(event.query),
      ),
    );
  }

  void _onTabChanged(SearchTabChanged event, Emitter<SearchState> emit) {
    emit(state.copyWith(activeTab: event.tab));
    if (event.tab != SearchTab.search) {
      // Load tab-specific content
      emit(
        state.copyWith(
          status: SearchStatus.success,
          results: _mockResults(event.tab.name),
        ),
      );
    }
  }

  void _onFilterToggled(SearchFilterToggled event, Emitter<SearchState> emit) {
    final updated = state.filters
        .map(
          (f) => f.id == event.filterId
              ? f.copyWith(isSelected: !f.isSelected)
              : f,
        )
        .toList();
    emit(state.copyWith(filters: updated));
    // Re-search with new filters
    if (state.query.isNotEmpty) {
      add(SearchSubmitted(state.query));
    }
  }

  void _onCleared(SearchCleared _, Emitter<SearchState> emit) {
    emit(
      SearchState(
        topCategories: _topCategories,
        allCategories: _allCategories,
        filters: _defaultFilters,
      ),
    );
  }

  // ── Mock data ─────────────────────────────────────────────────────────────
  static List<SearchResult> _mockResults(String query) => [
    SearchResult(
      id: '1',
      name: 'Papa\'s Restaurant & Meatballs',
      subtitle: 'Italian • Pasta • Pizza',
      imageUrl:
          'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=400',
      rating: 4.7,
      reviewCount: 340,
      deliveryTime: '20-35 min',
      deliveryFee: 'Free',
      isSponsored: true,
      badgeLabel: 'Sponsored',
    ),
    SearchResult(
      id: '2',
      name: 'Ice Cream Bar',
      subtitle: 'Desserts • Ice Cream',
      imageUrl:
          'https://images.unsplash.com/photo-1563805042-7684c019e1cb?w=400',
      rating: 4.5,
      reviewCount: 210,
      deliveryTime: '15-25 min',
      deliveryFee: '\$1.99',
    ),
    SearchResult(
      id: '3',
      name: 'Goco Restaurant',
      subtitle: 'Asian • Noodles • Rice',
      imageUrl:
          'https://images.unsplash.com/photo-1569050467447-ce54b3bbc37d?w=400',
      rating: 4.3,
      reviewCount: 180,
      deliveryTime: '25-40 min',
      deliveryFee: 'Free',
      badgeLabel: 'Deal',
      badgeColor: const Color(0xFF8DC63F),
    ),
    SearchResult(
      id: '4',
      name: 'Ohana',
      subtitle: 'Hawaiian • Poke • Bowls',
      imageUrl:
          'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=400',
      rating: 4.8,
      reviewCount: 520,
      deliveryTime: '20-30 min',
      deliveryFee: 'Free',
    ),
    SearchResult(
      id: '5',
      name: 'Lika\'s Home',
      subtitle: 'Comfort Food • Burgers',
      imageUrl:
          'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=400',
      rating: 4.4,
      reviewCount: 89,
      deliveryTime: '30-45 min',
      deliveryFee: '\$0.99',
    ),
    SearchResult(
      id: '6',
      name: 'Spazio',
      subtitle: 'Italian • Wine • Fine Dining',
      imageUrl:
          'https://images.unsplash.com/photo-1414235077428-338989a2e8c0?w=400',
      rating: 4.9,
      reviewCount: 780,
      deliveryTime: '35-50 min',
      deliveryFee: '\$2.99',
      badgeLabel: 'Popular',
    ),
    SearchResult(
      id: '7',
      name: 'Whippy Tea',
      subtitle: 'Bubble Tea • Drinks',
      imageUrl:
          'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=400',
      rating: 4.2,
      reviewCount: 112,
      deliveryTime: '15-20 min',
      deliveryFee: 'Free',
    ),
  ];

  static const _topCategories = [
    SearchCategory(id: 'food', name: 'Food', emoji: '🍔'),
    SearchCategory(id: 'grocery', name: 'Grocery', emoji: '🛒'),
    SearchCategory(id: 'alcohol', name: 'Alcohol', emoji: '🍷'),
    SearchCategory(id: 'retail', name: 'Retail', emoji: '🛍️'),
    SearchCategory(id: 'beauty', name: 'Beauty', emoji: '💄'),
    SearchCategory(id: 'flowers', name: 'Flowers', emoji: '💐'),
  ];

  static const _allCategories = [
    SearchCategory(id: 'mexican', name: 'Mexican', emoji: '🌮'),
    SearchCategory(id: 'fastfood', name: 'Fast Food', emoji: '🍟'),
    SearchCategory(id: 'pizza', name: 'Pizza', emoji: '🍕'),
    SearchCategory(id: 'sushi', name: 'Sushi', emoji: '🍣'),
    SearchCategory(id: 'indian', name: 'Indian', emoji: '🍛'),
    SearchCategory(id: 'thai', name: 'Thai', emoji: '🍜'),
    SearchCategory(id: 'chinese', name: 'Chinese', emoji: '🥡'),
    SearchCategory(id: 'american', name: 'American', emoji: '🫐'),
    SearchCategory(id: 'vegan', name: 'Vegan', emoji: '🥗'),
    SearchCategory(id: 'desserts', name: 'Desserts', emoji: '🍰'),
    SearchCategory(id: 'drinks', name: 'Drinks', emoji: '🧃'),
    SearchCategory(id: 'breakfast', name: 'Breakfast', emoji: '🥞'),
    SearchCategory(id: 'salads', name: 'Salads', emoji: '🥙'),
    SearchCategory(id: 'sandwiches', name: 'Sandwiches', emoji: '🥪'),
    SearchCategory(id: 'burgers', name: 'Burgers', emoji: '🍔'),
    SearchCategory(id: 'noodles', name: 'Noodles', emoji: '🍝'),
    SearchCategory(id: 'seafood', name: 'Seafood', emoji: '🦞'),
    SearchCategory(id: 'bbq', name: 'BBQ', emoji: '🥩'),
  ];

  static const _defaultFilters = [
    SearchFilter(id: 'sort', label: 'Sort'),
    SearchFilter(id: 'pickup', label: 'Pickup'),
    SearchFilter(id: 'delivery', label: 'Delivery'),
    SearchFilter(id: 'dietary', label: 'Dietary'),
  ];
}
