class ApiResponse<T> {
  final String statusText;
  final int code;
  final String message;
  final T? data;
  final List<ValidationError>? errors;
  final String? traceId;

  ApiResponse({
    required this.statusText,
    required this.code,
    required this.message,
    this.data,
    this.errors,
    this.traceId,
  });

  bool get isSuccess => code >= 200 && code < 300;

  factory ApiResponse.fromJson(Map<String, dynamic> json,
      T Function(Object? json)? fromJsonT,) {
    List<ValidationError>? parsedErrors;

    if (json['errors'] != null) {
      parsedErrors = (json['errors'] as List)
          .map((e) => ValidationError.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    return ApiResponse<T>(
      statusText:
      json['status']?.toString() ?? json['title'] ?? json['Status'] ?? '',
      code: json['code'] ?? json['status'] ?? json['Code'] ?? 0,
      message: json['message'] ?? json['detail'] ?? json['Message'] ?? '',
      errors: parsedErrors,
      traceId: json['traceId'],

      data: (json['data'] != null && fromJsonT != null)
          ? fromJsonT(json['data'])
          : (json['Data'] != null && fromJsonT != null)
          ? fromJsonT(json['Data'])
          : null,
    );
  }
}

class ValidationError {
  final String code;
  final String description;
  final int type;

  ValidationError({
    required this.code,
    required this.description,
    required this.type,
  });

  factory ValidationError.fromJson(Map<String, dynamic> json) {
    return ValidationError(
      code: json['code'] ?? '',
      description: json['description'] ?? '',
      type: json['type'] ?? 0,
    );
  }
}

class PaginatedData<T> {
  final List<T> Data;
  final int PageNumber;
  final int PageSize;
  final int TotalItems;

  const PaginatedData({
    required this.Data,
    required this.PageNumber,
    required this.PageSize,
    required this.TotalItems,
  });

  factory PaginatedData.fromJson(Map<String, dynamic> json,
      T Function(Map<String, dynamic>) fromJsonT) =>
      PaginatedData(
          Data: (json['data'] as List).map((e) => fromJsonT(e)).toList(),
          PageNumber: json['pageNumber'],
          PageSize: json['pageSize'],
          TotalItems: json['totalItems']);
}
