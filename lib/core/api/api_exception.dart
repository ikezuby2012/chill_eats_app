class ApiException implements Exception {
  final int? statusCode;
  final String message;
  final String? title;
  final String? type;
  final String? traceId;

  const ApiException({
    this.statusCode,
    required this.message,
    this.title,
    this.type,
    this.traceId,
  });

  @override
  String toString() => message;
}