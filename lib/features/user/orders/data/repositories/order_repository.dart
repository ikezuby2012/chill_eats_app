import 'package:dartz/dartz.dart';
import 'package:uber_eats/core/api/api_client.dart';
import 'package:uber_eats/core/api/api_response.dart';
import 'package:uber_eats/core/utils/extension.dart';
import 'package:uber_eats/core/utils/failure.dart';
import 'package:uber_eats/features/user/orders/data/entities/created_order_response_dto.dart';
import 'package:uber_eats/features/user/orders/data/entities/order_summary_dto.dart';
import 'package:uber_eats/features/user/orders/data/entities/order_tracking_dto.dart';

class OrderRepository {
  final ApiClient _api;

  OrderRepository(this._api);

  Future<Either<Failure, CreatedOrderResponseDto>> createOrder({
    required String addressId,
    String? contactEmail,
    String? contactPhone,
    String? contactName,
    String? customerNotes = '',
  }) async {
    try {
      final result = await _api.postObject(
        endpoint: "/order",
        body: {
          "addressId": addressId,
          if (contactEmail.isNotNullOrEmpty) "contactEmail": "string",
          if (contactName.isNotNullOrEmpty) "contactName": "string",
          if (contactPhone.isNotNullOrEmpty) "contactPhone": "string",
          "customerNotes": customerNotes,
        },
        fromJson: CreatedOrderResponseDto.fromJson,
      );
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<Either<Failure, PaginatedData<OrderSummaryDto>>> getOrderHistory({
    int page = 1,
    int pageSize = 20,
    DateTime? from,
    DateTime? to,
  }) async {
    try {
      final result = await _api.getPaged(
        endpoint: '/order',
        queryParameters: {
          "Page": page,
          "pageSize": pageSize,
          if (from != null) "from": from,
          if (to != null) "to": to,
        },
        fromJson: OrderSummaryDto.fromJson,
      );
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<Either<Failure, CreatedOrderResponseDto>> getOrderInfo({
    required String Id,
  }) async {
    try {
      final result = await _api.getObject(
        endpoint: '/order/$Id',
        fromJson: CreatedOrderResponseDto.fromJson,
      );
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<Either<Failure, OrderTrackingDto>> getOrderTrackInfo({
    required String Id
  }) async {
    try {
      final result = await _api.getObject(
        endpoint: '/tracking/order/$Id',
        fromJson: OrderTrackingDto.fromJson,
      );

      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
