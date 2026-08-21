import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:uber_eats/core/api/api_client.dart';
import 'package:uber_eats/core/api/api_response.dart';
import 'package:uber_eats/core/utils/failure.dart';
import 'package:uber_eats/features/user/checkout/data/entities/payment_confirmation_dto.dart';
import 'package:uber_eats/features/user/checkout/data/entities/payment_dto.dart';
import 'package:uber_eats/features/user/checkout/data/entities/payment_history_dto.dart';
import 'package:uber_eats/features/user/checkout/data/entities/payment_intent_dto.dart';
import 'package:uber_eats/features/user/checkout/data/entities/payment_method_dto.dart';

abstract class PaymentRepository {
  Future<Either<Failure, PaymentIntentDto>> createIntent({
    required String orderId,
    int gatewayId = 2,
  });

  Future<Either<Failure, PaymentConfirmationDto>> confirmPayment({
    required String paymentId,
    String? customerNotes,
  });

  Future<Either<Failure, List<PaymentMethodDto>>> getPaymentMethods({
    int gatewayId = 2,
  });

  Future<Either<Failure, PaymentMethodDto>> attachPaymentMethod({
    required String paymentMethodToken,
    int gatewayId = 2,
  });

  Future<Either<Failure, Unit>> detachPaymentMethod({
    required String methodId,
    int gatewayId = 2,
  });

  Future<Either<Failure, PaginatedData<PaymentHistoryDto>>> getPaymentHistory({
    int page = 1,
    int pageSize = 20,
  });

  Future<Either<Failure, PaymentDto>> getPaymentStatus({required String Id});
}

class PaymentRepositoryImpl implements PaymentRepository {
  final ApiClient _api;

  PaymentRepositoryImpl(this._api);

  @override
  Future<Either<Failure, PaymentIntentDto>> createIntent({
    required String orderId,
    int gatewayId = 2,
  }) async {
    try {
      final result = await _api.postObject<PaymentIntentDto>(
        endpoint: '/payments/intent',
        body: {'orderId': orderId, 'gatewayId': gatewayId},
        fromJson: PaymentIntentDto.fromJson,
      );

      print(result);
      return Right(result);
    } catch (e) {
      print(e.toString());
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, PaymentConfirmationDto>> confirmPayment({
    required String paymentId,
    String? customerNotes,
  }) async {
    try {
      final result = await _api.postObject<PaymentConfirmationDto>(
        endpoint: '/payments/confirm',
        body: {'paymentId': paymentId, 'customerNotes': customerNotes},
        fromJson: PaymentConfirmationDto.fromJson,
      );
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<PaymentMethodDto>>> getPaymentMethods({
    int gatewayId = 2,
  }) async {
    try {
      final result = await _api.getList<PaymentMethodDto>(
        endpoint: '/payments/methods',
        queryParameters: {'gatewayId': gatewayId.toString()},
        fromJson: PaymentMethodDto.fromJson,
      );
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, PaymentMethodDto>> attachPaymentMethod({
    required String paymentMethodToken,
    int gatewayId = 2,
  }) async {
    try {
      final result = await _api.postObject<PaymentMethodDto>(
        endpoint: '/payments/methods',
        body: {
          'paymentMethodToken': paymentMethodToken,
          'gatewayId': gatewayId,
        },
        fromJson: PaymentMethodDto.fromJson,
      );
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> detachPaymentMethod({
    required String methodId,
    int gatewayId = 2,
  }) async {
    try {
      await _api.delete(
        endpoint: '/payments/methods/$methodId',
        // qu: {'gatewayId': gatewayId.toString()}, endpoint: '',
      );
      return const Right(unit);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, PaginatedData<PaymentHistoryDto>>> getPaymentHistory({
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final result = await _api.getPaged<PaymentHistoryDto>(
        endpoint: '/payments/history',
        queryParameters: {
          'page': page.toString(),
          'pageSize': pageSize.toString(),
        },
        fromJson: PaymentHistoryDto.fromJson,
      );
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, PaymentDto>> getPaymentStatus({
    required String Id,
  }) async {
    try {
      final result = await _api.getObject<PaymentDto>(
        endpoint: '/payments/$Id/status',
        fromJson: PaymentDto.fromJson,
      );
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
