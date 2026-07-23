import 'package:dio/dio.dart';

abstract class BaseApiService {
  final Dio dio;

  BaseApiService(this.dio);

  Future<List<T>> getList<T>({
    required String endpoint,
    required T Function(Map<String, dynamic>) fromJson,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await dio.get<Map<String, dynamic>>(
        endpoint,
        queryParameters: queryParameters,
      );

      final envelope = response.data!;

      if (response.statusCode != 200) {
        throw Exception(envelope['message']);
      }

      final data = envelope['data'] as List<dynamic>;

      return data
          .map((e) => fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw Exception(e.message);
    }
  }
}