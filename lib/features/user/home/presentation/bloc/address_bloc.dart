import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uber_eats/core/api/api_client.dart';
import 'package:uber_eats/core/models/address_dto.dart';

abstract class AddressEvent extends Equatable {
  const AddressEvent();

  @override
  List<Object?> get props => [];
}

class SaveAddressToServerEvent extends AddressEvent {
  final String street;
  final String city;
  final String state;
  final String country;
  final String postalCode;
  final double lat;
  final double lng;
  final String instructions;
  final String buildingType;
  final Map<String, String> buildingDetails;
  final String addressLabel;
  final bool isDefault;

  const SaveAddressToServerEvent({
    required this.street,
    required this.city,
    required this.state,
    required this.country,
    required this.postalCode,
    required this.lat,
    required this.lng,
    required this.instructions,
    required this.buildingType,
    required this.buildingDetails,
    required this.addressLabel,
    required this.isDefault,
  });

  @override
  List<Object?> get props => [
    street,
    city,
    state,
    country,
    postalCode,
    lat,
    lng,
    instructions,
    buildingType,
  ];
}

class FetchUserAddressesEvent extends AddressEvent {}

class AddressSelected extends AddressEvent {
  final AddressDto address;

  const AddressSelected(this.address);

  @override
  List<Object?> get props => [address];
}

class UpdateSavedAddressEvent extends AddressEvent {
  final String id;
  final String street;
  final String city;
  final String state;
  final String country;
  final String postalCode;
  final double lat;
  final double lng;
  final String instructions;
  final String buildingType;
  final Map<String, String> buildingDetails;
  final String addressLabel;
  final bool isDefault;

  const UpdateSavedAddressEvent({
    required this.id,
    required this.street,
    required this.city,
    required this.state,
    required this.country,
    required this.postalCode,
    required this.lat,
    required this.lng,
    required this.instructions,
    required this.buildingType,
    required this.buildingDetails,
    required this.addressLabel,
    required this.isDefault,
  });

  @override
  List<Object?> get props => [
    id,
    street,
    city,
    state,
    country,
    postalCode,
    lat,
    lng,
    instructions,
    buildingType,
    buildingDetails,
    addressLabel,
    isDefault,
  ];
}

enum AddressSubmissionStatus { initial, loading, success, failure }

class AddressState extends Equatable {
  final AddressSubmissionStatus status;
  final AddressSubmissionStatus fetchStatus;
  final String? errorMessage;
  final List<AddressDto>? userAddresses;
  final AddressDto? selectedAddress;

  const AddressState({
    this.status = AddressSubmissionStatus.initial,
    this.fetchStatus = AddressSubmissionStatus.initial,
    this.errorMessage,
    this.userAddresses,
    this.selectedAddress,
  });

  AddressState copyWith({
    AddressSubmissionStatus? status,
    String? errorMessage,
    AddressSubmissionStatus? fetchStatus,
    List<AddressDto>? userAddresses,
    AddressDto? selectedAddress,
    bool clearSelectedAddress = false,
  }) {
    return AddressState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      fetchStatus: fetchStatus ?? this.fetchStatus,
      userAddresses: userAddresses ?? this.userAddresses,
      selectedAddress: clearSelectedAddress
          ? null
          : selectedAddress ?? this.selectedAddress,
    );
  }

  @override
  List<Object?> get props => [
    status,
    errorMessage,
    fetchStatus,
    userAddresses,
    selectedAddress,
  ];
}

class AddressBloc extends Bloc<AddressEvent, AddressState> {
  final ApiClient _api;

  AddressBloc({required ApiClient api})
    : _api = api,
      super(const AddressState()) {
    on<SaveAddressToServerEvent>(_onSaveAddressToServer);
    on<FetchUserAddressesEvent>(_onFetchUserSavedAddresses);
    on<UpdateSavedAddressEvent>(_onUpdateUserSavedAddresses);
    on<AddressSelected>(_onAddressSelected);
  }

  //final String token = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJhdWQiOiJkZXZlbG9wZXJzIiwiaXNzIjoiY2xlYW4tYXJjaGl0ZWN0dXJlIiwiZXhwIjoxNzgyMDM2MTk0LCJzdWIiOiJkNzg5OTc0NS1iYTIwLTQyMzMtODNhMS1mZGUxOTRmZWNhYzkiLCJlbWFpbCI6IjhjbGF1ZGlhQHdzaHUubmV0IiwiaWF0IjoxNzgxODIwMTk0LCJuYmYiOjE3ODE4MjAxOTR9.huvLWMTzfa_Hhp6xgR6jTnt1lqq2BgVdpoLIdolVu3E";

  Future<void> _onSaveAddressToServer(
    SaveAddressToServerEvent event,
    Emitter<AddressState> emit,
  ) async {
    emit(state.copyWith(status: AddressSubmissionStatus.loading));

    try {
      // Formulate the raw backend payload map structure
      final Map<String, dynamic> payload = {
        "Label": event.addressLabel,
        "street": event.street,
        "city": event.city,
        "state": event.state,
        "country": event.country,
        "postalCode": event.postalCode,
        "latitudeRaw": event.lat.toString(),
        "longitudeRaw": event.lng.toString(),
        "deliveryInstructions": event.instructions,
        "buildingType": event.buildingType,
        "buildingDetails": event.buildingDetails,
        "addressLabel": event.addressLabel,
        "IsDefault": event.isDefault,
      };

      print(payload);
      final response = await _api.dio.post(
        "/users/me/addresses",
        data: payload,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        emit(state.copyWith(status: AddressSubmissionStatus.success));
      } else {
        emit(
          state.copyWith(
            status: AddressSubmissionStatus.failure,
            errorMessage: "Failed to save address. Server error.",
          ),
        );
      }
    } catch (e) {
      print(e);
      emit(
        state.copyWith(
          status: AddressSubmissionStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<List<AddressDto>> _onFetchUserSavedAddresses(
    FetchUserAddressesEvent event,
    Emitter<AddressState> emit,
  ) async {
    emit(state.copyWith(fetchStatus: AddressSubmissionStatus.loading));
    try {
      final response = await _api.dio.get("/users/me/addresses");

      if (response.statusCode == 200 && response.data != null) {
        final List<dynamic> dataList = response.data['data'] ?? [];
        final userAddresses = dataList
            .map((json) => AddressDto.fromJson(json))
            .toList();

        emit(
          state.copyWith(
            fetchStatus: AddressSubmissionStatus.success,
            userAddresses: userAddresses,
          ),
        );

        print("user addresses");
        print(userAddresses);
        return userAddresses;
      } else {
        emit(
          state.copyWith(
            fetchStatus: AddressSubmissionStatus.failure,
            errorMessage: "Failed to fetch user addresses. Server error.",
          ),
        );
      }
      throw Exception("Failed to fetch addresses");
    } catch (e) {
      emit(
        state.copyWith(
          fetchStatus: AddressSubmissionStatus.failure,
          errorMessage: "Failed to fetch user addresses. Server error.",
        ),
      );
      throw Exception("Network error: $e");
    }
  }

  Future<void> _onUpdateUserSavedAddresses(
    UpdateSavedAddressEvent event,
    Emitter<AddressState> emit,
  ) async {
    emit(state.copyWith(fetchStatus: AddressSubmissionStatus.loading));

    try {
      final Map<String, dynamic> payload = {
        "Label": event.addressLabel,
        "street": event.street,
        "city": event.city,
        "state": event.state,
        "country": event.country,
        "postalCode": event.postalCode,
        "latitudeRaw": event.lat.toString(),
        "longitudeRaw": event.lng.toString(),
        "deliveryInstructions": event.instructions,
        "buildingType": event.buildingType,
        "buildingDetails": event.buildingDetails,
        "addressLabel": event.addressLabel,
        "IsDefault": event.isDefault,
      };

      final response = await _api.dio.put(
        "/users/me/addresses/${event.id}",
        data: payload,
      );

      if (response.statusCode == 200) {
        emit(state.copyWith(status: AddressSubmissionStatus.success));

        add(FetchUserAddressesEvent());
      } else {
        emit(
          state.copyWith(
            status: AddressSubmissionStatus.failure,
            errorMessage: "Failed to update address",
          ),
        );
      }
    } catch (e) {
      emit(
        state.copyWith(
          fetchStatus: AddressSubmissionStatus.failure,
          errorMessage: "Failed to fetch user addresses. Server error.",
        ),
      );
      throw Exception("Network error: $e");
    }
  }

  Future<void> _onAddressSelected(
    AddressSelected event,
    Emitter<AddressState> emit,
  ) async {
    emit(state.copyWith(selectedAddress: event.address));
  }
}
