/// Các exception tùy chỉnh cho ứng dụng

/// Base exception cho toàn bộ app
abstract class AppException implements Exception {
  final String message;
  final String? details;

  const AppException(this.message, [this.details]);

  @override
  String toString() {
    return 'AppException: $message${details != null ? ' - Details: $details' : ''}';
  }
}

/// Lỗi kết nối mạng (SocketException, TimeoutException)
class NetworkException extends AppException {
  const NetworkException(String message, [String? details])
      : super(message, details);

  @override
  String toString() => 'NetworkException: $message';
}

/// Lỗi server (HTTP 5xx)
class ServerException extends AppException {
  final int statusCode;

  const ServerException(String message, this.statusCode, [String? details])
      : super(message, details);

  @override
  String toString() =>
      'ServerException: $message (Status: $statusCode)';
}

/// Lỗi client (HTTP 4xx)
class ClientException extends AppException {
  final int statusCode;

  const ClientException(String message, this.statusCode, [String? details])
      : super(message, details);

  @override
  String toString() =>
      'ClientException: $message (Status: $statusCode)';
}

/// Lỗi parse JSON
class ParseException extends AppException {
  const ParseException(String message, [String? details])
      : super(message, details);

  @override
  String toString() => 'ParseException: $message';
}

/// Lỗi cache
class CacheException extends AppException {
  const CacheException(String message, [String? details])
      : super(message, details);

  @override
  String toString() => 'CacheException: $message';
}

/// Lỗi không xác định
class UnknownException extends AppException {
  const UnknownException(String message, [String? details])
      : super(message, details);

  @override
  String toString() => 'UnknownException: $message';
}

/// Factory tạo exception từ HTTP response
class ExceptionFactory {
  /// Tạo exception dựa theo HTTP status code
  static AppException fromStatusCode(int statusCode, String message) {
    if (statusCode >= 400 && statusCode < 500) {
      return ClientException(message, statusCode);
    } else if (statusCode >= 500) {
      return ServerException(message, statusCode);
    } else {
      return UnknownException('Unexpected status code: $statusCode - $message');
    }
  }

  /// Tạo exception từ dynamic error
  static AppException fromError(dynamic error) {
    if (error is FormatException) {
      return ParseException('JSON parsing failed', error.message);
    } else if (error is AppException) {
      return error;
    } else {
      return UnknownException('Unexpected error: ${error.toString()}');
    }
  }
}