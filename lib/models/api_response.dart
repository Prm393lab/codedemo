import 'package:json_annotation/json_annotation.dart';

// Cần thiết cho code generation
part 'api_response.g.dart';

/// Wrapper chung cho HTTP response
@JsonSerializable(genericArgumentFactories: true)
class ApiResponse<T> {
  final int statusCode;
  final String message;
  final T? data;
  final bool success;
  final DateTime timestamp;

  const ApiResponse({
    required this.statusCode,
    required this.message,
    required this.success,
    this.data,
    required this.timestamp,
  });

  /// Factory từ JSON với generic type
  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json) fromJsonT,
  ) =>
      _$ApiResponseFromJson(json, fromJsonT);

  Map<String, dynamic> toJson(Object? Function(T value) toJsonT) =>
      _$ApiResponseToJson(this, toJsonT);

  /// Tạo response thành công
  factory ApiResponse.success({
    required T data,
    String message = 'Success',
    int statusCode = 200,
  }) {
    return ApiResponse<T>(
      statusCode: statusCode,
      message: message,
      success: true,
      data: data,
      timestamp: DateTime.now(),
    );
  }

  /// Tạo response lỗi
  factory ApiResponse.error({
    required String message,
    int statusCode = 500,
    T? data,
  }) {
    return ApiResponse<T>(
      statusCode: statusCode,
      message: message,
      success: false,
      data: data,
      timestamp: DateTime.now(),
    );
  }

  @override
  String toString() {
    return 'ApiResponse(statusCode: $statusCode, message: $message, success: $success, data: $data)';
  }
}