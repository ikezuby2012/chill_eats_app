import 'package:dartz/dartz.dart';
import 'package:uber_eats/core/api/api_client.dart';
import 'package:uber_eats/core/api/api_response.dart';
import 'package:uber_eats/core/notifications/notification_dto.dart';
import 'package:uber_eats/core/utils/failure.dart';

abstract class NotificationRepository {
  Future<Either<Failure, PaginatedData<NotificationDto>>> getNotifications({
    bool unreadOnly = false,
    int page = 1,
    int pageSize = 20,
  });

  Future<Either<Failure, Unit>> markAsRead({required String id});

  Future<Either<Failure, Unit>> markAllAsRead();

  Future<Either<Failure, Unit>> delete({required String id});

  Future<Either<Failure, Unit>> registerDeviceToken({
    required String token,
    required String platform,
  });

  Future<Either<Failure, Unit>> unregisterDeviceToken({
    required String token,
  });
}

class NotificationRepositoryImpl implements NotificationRepository {
  final ApiClient _api;

  NotificationRepositoryImpl(this._api);

  @override
  Future<Either<Failure, PaginatedData<NotificationDto>>> getNotifications({
    bool unreadOnly = false,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final result = await _api.getPaged<NotificationDto>(
        endpoint: '/notifications',
        queryParameters: {
          'unreadOnly': unreadOnly.toString(),
          'page': page.toString(),
          'pageSize': pageSize.toString(),
        },
        fromJson: NotificationDto.fromJson,
      );
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> markAsRead({required String id}) async {
    try {
      await _api.putObject<void>(
        endpoint: '/notifications/$id/read',
        fromJson: (json) => null,
      );
      return const Right(unit);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> markAllAsRead() async {
    try {
      await _api.putObject<void>(
        endpoint: '/notifications/read-all',
        fromJson: (json) => null,
      );
      return const Right(unit);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> delete({required String id}) async {
    try {
      await _api.deleteObject<void>(
        endpoint: '/notifications/$id',
        fromJson: (json) => null,
      );
      return const Right(unit);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> registerDeviceToken({
    required String token,
    required String platform,
  }) async {
    try {
      await _api.postObject<void>(
        endpoint: '/notifications/device-token',
        body: {
          'token': token,
          'platform': platform,
        },
        fromJson: (json) => null,
      );
      return const Right(unit);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> unregisterDeviceToken({
    required String token,
  }) async {
    try {
      await _api.deleteObject<void>(
        endpoint: '/notifications/device-token',
        body: {
          'token': token,
        },
        fromJson: (json) => null,
      );
      return const Right(unit);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}