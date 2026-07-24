/// Base exception class for network and API errors.
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic data;

  ApiException(this.message, {this.statusCode, this.data});

  @override
  String toString() => 'ApiException: $message (StatusCode: $statusCode)';
}

/// Thrown when there is no internet connection or network failure.
class NetworkException extends ApiException {
  NetworkException([super.message = "No internet connection detected."]);
}

/// Thrown when user authentication fails (401 / 403).
class AuthException extends ApiException {
  AuthException(super.message, {super.statusCode, super.data});
}

/// Thrown when validation error occurs on API request (422).
class ValidationException extends ApiException {
  final Map<String, dynamic>? errors;
  ValidationException(super.message, {super.statusCode, this.errors}) : super(data: errors);
}

/// Thrown when server errors occur (500+).
class ServerException extends ApiException {
  ServerException([super.message = "Internal server error occurred.", int? statusCode]) : super(statusCode: statusCode);
}
