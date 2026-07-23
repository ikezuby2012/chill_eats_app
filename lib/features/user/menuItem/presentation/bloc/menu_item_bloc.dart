import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uber_eats/core/utils/extension.dart';
import 'package:uber_eats/features/user/menuItem/data/domain/menu_item_detail_dto.dart';
import 'package:uber_eats/features/user/menuItem/data/domain/related_menu_item_dto.dart';
import 'package:uber_eats/features/user/menuItem/data/repositories/menu_item_repository.dart';

abstract class MenuItemEvent extends Equatable {
  const MenuItemEvent();

  @override
  List<Object?> get props => [];
}

class MenuItemSelectedEvent extends MenuItemEvent {
  final String menuItemId;

  const MenuItemSelectedEvent(this.menuItemId);

  @override
  List<Object> get props => [menuItemId];
}

enum MenuItemStatus { initial, loading, success, failure }

class MenuItemState extends Equatable {
  final MenuItemStatus status;
  final MenuItemDetailDto? selectedMenuItem;
  final List<RelatedMenuItemDto>? relatedMenuItems;
  final String? errorMessage;

  const MenuItemState({
    this.status = MenuItemStatus.initial,
    this.selectedMenuItem,
    this.relatedMenuItems = const [],
    this.errorMessage = ""
  });

  MenuItemState copyWith({
    MenuItemStatus? status,
    MenuItemDetailDto? selectedMenuItem,
    List<RelatedMenuItemDto>? relatedMenuItems,
    String? errorMessage,
  }) => MenuItemState(
    status: status ?? this.status,
    selectedMenuItem: selectedMenuItem ?? this.selectedMenuItem,
    relatedMenuItems: relatedMenuItems ?? this.relatedMenuItems,
    errorMessage: errorMessage ?? this.errorMessage,
  );

  @override
  List<Object?> get props => [status, selectedMenuItem, relatedMenuItems];
}

class MenuItemBloc extends Bloc<MenuItemEvent, MenuItemState> {
  final MenuItemRepository _menuItemRepository;

  MenuItemBloc(this._menuItemRepository) : super(const MenuItemState()) {
    on<MenuItemSelectedEvent>(_onMenuItemSelected);
  }

  Future<void> _onMenuItemSelected(
      MenuItemSelectedEvent event,
      Emitter<MenuItemState> emit,
      ) async {
    emit(state.copyWith(status: MenuItemStatus.loading));

    try {
      final menuItemDetails = await _menuItemRepository.getSelectedMenuItem(
        Id: event.menuItemId,
      );

      List<RelatedMenuItemDto> relatedMenuItems = [];

      if (menuItemDetails.restaurantId.isNotNullOrEmpty) {
        relatedMenuItems = await _menuItemRepository.getRelatedMenuItem(
          RestaurantId: menuItemDetails.restaurantId,
          MenuItemId: event.menuItemId,
        );
      }

      emit(
        state.copyWith(
          status: MenuItemStatus.success,
          selectedMenuItem: menuItemDetails,
          relatedMenuItems: relatedMenuItems,
        ),
      );
    } catch (e, stackTrace) {
      debugPrint(e.toString());
      debugPrintStack(stackTrace: stackTrace);

      emit(
        state.copyWith(
          status: MenuItemStatus.failure,
        ),
      );
    }
  }
}
