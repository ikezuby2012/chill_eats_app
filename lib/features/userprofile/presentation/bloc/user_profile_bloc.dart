import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uber_eats/core/models/app_user.dart';

abstract class UserProfileEvent extends Equatable {
  const UserProfileEvent();
  @override
  List<Object?> get props => [];
}

class LoadUserProfile extends UserProfileEvent {}
class LoadPromotions extends UserProfileEvent {}
class ApplyPromoCodeEvent extends UserProfileEvent {
  final String code;
  const ApplyPromoCodeEvent(this.code);
}

enum UserProfileStatus { initial, loading, success, failure }

class UserProfileState extends Equatable {
  final UserProfileStatus status;
  final AppUser? profile;
  // final List<PromotionCard>? promotions;
  final String? errorMessage;

  const UserProfileState({
    this.status = UserProfileStatus.initial,
    this.profile,
    // this.promotions,
    this.errorMessage,
  });

  UserProfileState copyWith({
    UserProfileStatus? status,
    AppUser? profile,
    // List<PromotionCard>? promotions,
    String? errorMessage,
  }) {
    return UserProfileState(
      status: status ?? this.status,
      profile: profile ?? this.profile,
      // promotions: promotions ?? this.promotions,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, profile, errorMessage];
}

class UserProfileBloc extends Bloc<UserProfileEvent, UserProfileState> {
  UserProfileBloc() : super(const UserProfileState()) {
    on<LoadUserProfile>(_onLoadUserProfile);
    on<LoadPromotions>(_onLoadPromotions);
    on<ApplyPromoCodeEvent>(_onApplyPromoCode);
  }

  Future<void> _onLoadUserProfile(LoadUserProfile event, Emitter<UserProfileState> emit) async {
    emit(state.copyWith(status: UserProfileStatus.loading));
  }

  Future<void> _onLoadPromotions(LoadPromotions event, Emitter<UserProfileState> emit) async {
    if (state.profile == null) {
      emit(state.copyWith(status: UserProfileStatus.loading));
    }
  }

  Future<void> _onApplyPromoCode(ApplyPromoCodeEvent event, Emitter<UserProfileState> emit) async {
    emit(state.copyWith(status: UserProfileStatus.loading));
  }
}