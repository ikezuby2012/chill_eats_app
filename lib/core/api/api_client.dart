import "package:dio/dio.dart";
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:uber_eats/core/constants/exceptions.dart';

const _IsProduction = false;
const _localUrl = "http://192.168.0.118:5000/api/v1"; //"http://10.10.10.209:5000/api/v1";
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
}

class _AuthInterceptor extends QueuedInterceptorsWrapper {
  final FlutterSecureStorage _storage;
  final Dio _dio;

  _AuthInterceptor(this._storage, this._dio);

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _storage.read(key: _tokenKey);
    if (token != null) {
      if (!JwtDecoder.isExpired(token) &&
          JwtDecoder.getRemainingTime(token).inSeconds < 60) {
        await _doRefresh();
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
        final response = await _dio.fetch(opts);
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
