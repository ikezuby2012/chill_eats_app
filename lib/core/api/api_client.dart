import "package:dio/dio.dart";
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:uber_eats/core/api/api_exception.dart';
import 'package:uber_eats/core/api/api_response.dart';
import 'package:uber_eats/core/constants/exceptions.dart';

const _IsProduction = false;
const _localUrl = "http://192.168.0.118:5000/api/v1"; //"http://10.10.10.209:5000/api/v1";  : 192.168.43.134 192.168.0.118:   192.168.43.134
const _prodUrl = "";
const _tokenKey = 'access_token';
const _refreshKey = 'refresh_token';
const _baseUrl = _IsProduction ? _prodUrl : _localUrl;

class ApiClient {
  final Dio dio;

  final FlutterSecureStorage _storage;

  ApiClient({
    FlutterSecureStorage? storage,
  })  : _storage = storage ?? const FlutterSecureStorage(),
        dio = Dio(
          BaseOptions(
            baseUrl: _baseUrl,
            connectTimeout: const Duration(seconds: 60),
            receiveTimeout: const Duration(seconds: 120),
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
          ),
        ) {
    dio.interceptors.add(
      _AuthInterceptor(_storage, dio),
    );
  }

  Future<List<T>> getList<T>({
    required String endpoint,
    required T Function(Map<String, dynamic>) fromJson,
    Map<String, dynamic>? queryParameters,
  }) async {
    final envelope = await _request(
          () => dio.get<Map<String, dynamic>>(
        endpoint,
        queryParameters: queryParameters,
      ),
    );

    final data = envelope["data"] as List;

    return data
        .map((e) => fromJson(e as Map<String, dynamic>))
        .toList();
  }

  //-------------------- GET OBJECT --------------------

  Future<T> getObject<T>({
    required String endpoint,
    required T Function(Map<String, dynamic>) fromJson,
    Map<String, dynamic>? queryParameters,
  }) async {
    final envelope = await _request(
          () => dio.get<Map<String, dynamic>>(
        endpoint,
        queryParameters: queryParameters,
      ),
    );

    return fromJson(
      envelope["data"] as Map<String, dynamic>,
    );
  }

  Future<PaginatedData<T>> getPaged<T>({
    required String endpoint,
    required T Function(Map<String, dynamic>) fromJson,
    Map<String, dynamic>? queryParameters,
  }) async {
    final envelope = await _request(
          () => dio.get<Map<String, dynamic>>(
        endpoint,
        queryParameters: queryParameters,
      ),
    );

    return PaginatedData<T>.fromJson(
      envelope['data'] as Map<String, dynamic>,
      fromJson,
    );
  }

  //-------------------- POST --------------------

  Future<T> postObject<T>({
    required String endpoint,
    Object? body,
    required T Function(Map<String, dynamic>) fromJson,
  }) async {
    final envelope = await _request(
          () => dio.post<Map<String, dynamic>>(
        endpoint,
        data: body,
      ),
    );

    return fromJson(
      envelope["data"] as Map<String, dynamic>,
    );
  }

  //-------------------- PUT --------------------

  Future<T> putObject<T>({
    required String endpoint,
    Object? body,
    required T Function(Map<String, dynamic>) fromJson,
  }) async {
    final envelope = await _request(
          () => dio.put<Map<String, dynamic>>(
        endpoint,
        data: body,
      ),
    );

    return fromJson(
      envelope["data"] as Map<String, dynamic>,
    );
  }

  //-------------------- PATCH --------------------

  Future<T> patchObject<T>({
    required String endpoint,
    Object? body,
    required T Function(Map<String, dynamic>) fromJson,
  }) async {
    final envelope = await _request(
          () => dio.patch<Map<String, dynamic>>(
        endpoint,
        data: body,
      ),
    );

    return fromJson(
      envelope["data"] as Map<String, dynamic>,
    );
  }

  //-------------------- DELETE --------------------

  Future<void> delete({
    required String endpoint,
  }) async {
    await _request(
          () => dio.delete<Map<String, dynamic>>(endpoint),
    );
  }

  Future<T> deleteObject<T>({
    required String endpoint,
    required T Function(Map<String, dynamic>) fromJson,
    Map<String, dynamic>? queryParameters,
  }) async {
    final envelope = await _request(
          () => dio.delete<Map<String, dynamic>>(
        endpoint,
        queryParameters: queryParameters,
      ),
    );

    return fromJson(
      envelope["data"] as Map<String, dynamic>,
    );
  }

  //------------------------------------------------------

  Future<Map<String, dynamic>> _request(
      Future<Response<Map<String, dynamic>>> Function() request,
      ) async {
    try {
      final response = await request();

      if (response.data == null) {
        throw const ApiException(
          message: "Empty response from server.",
        );
      }

      return response.data!;
    } on DioException catch (e) {
      print(e);
      throw _handleDioError(e);
    }
  }

  ApiException _handleDioError(DioException e) {
    final response = e.response;

    if (response?.data is Map<String, dynamic>) {
      final problem = response!.data as Map<String, dynamic>;

      if (problem.containsKey("detail")) {
        return ApiException(
          statusCode: problem["status"],
          title: problem["title"],
          message: problem["detail"] ?? "Unknown error",
          type: problem["type"],
          traceId: problem["traceId"],
        );
      }

      return ApiException(
        statusCode: response.statusCode,
        message: problem["message"] ?? "Unexpected error.",
      );
    }

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return const ApiException(
          message: "Connection timeout.",
        );

      case DioExceptionType.sendTimeout:
        return const ApiException(
          message: "Send timeout.",
        );

      case DioExceptionType.receiveTimeout:
        return const ApiException(
          message: "Receive timeout.",
        );

      case DioExceptionType.connectionError:
        return const ApiException(
          message: "No internet connection.",
        );

      case DioExceptionType.cancel:
        return const ApiException(
          message: "Request cancelled.",
        );

      default:
        return ApiException(
          message: e.message ?? "Unexpected error.",
        );
    }
  }
}

class _AuthInterceptor extends QueuedInterceptorsWrapper {
  final FlutterSecureStorage _storage;
  final Dio dio;

  _AuthInterceptor(this._storage, this.dio);

  @override
  Future<void> onRequest(
      RequestOptions options,
      RequestInterceptorHandler handler,
      ) async {
    final token = await _storage.read(key: _tokenKey);

    if (token != null) {
      if (JwtDecoder.isExpired(token)) {
        try {
          await _doRefresh();
        } catch (e) {
          debugPrint("Token refresh failed: $e");
        }
      }

      final fresh = await _storage.read(key: _tokenKey);
      if (fresh != null) {
        options.headers['Authorization'] = 'Bearer $fresh';
      }
    }

    handler.next(options);
  }

  Future<void> _doRefresh() async {
    final refreshToken = await _storage.read(key: _refreshKey);
    if (refreshToken == null) throw SessionExpiredException();

    final refreshDio = Dio(BaseOptions(baseUrl: _baseUrl));
    final resp = await refreshDio.post(
      '/auth/refresh',
      data: {'refreshToken': refreshToken},
    );

    final newAccess = resp.data['data']['accessToken'] as String;
    final newRefresh = resp.data['data']['refreshToken'] as String;
    await _storage.write(key: _tokenKey, value: newAccess);
    await _storage.write(key: _refreshKey, value: newRefresh);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401) {
      try {
        await _doRefresh();
        // Retry original request with new token
        final token = await _storage.read(key: _tokenKey);
        final opts = err.requestOptions;
        opts.headers['Authorization'] = 'Bearer $token';
        final response = await dio.fetch(opts);
        handler.resolve(response);
        return;
      } catch (_) {
        await _storage.deleteAll();
        handler.reject(
          DioException(
            requestOptions: err.requestOptions,
            error: SessionExpiredException(),
          ),
        );
        return;
      }
    }
    handler.next(err);
  }
}
