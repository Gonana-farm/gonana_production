/// Base exception class for all app exceptions
abstract class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic originalError;

  AppException(this.message, {this.code, this.originalError});

  @override
  String toString() => message;
}

/// Network-related exceptions
class NetworkException extends AppException {
  NetworkException(super.message, {super.code, super.originalError});
}

/// Authentication exceptions
class AuthenticationException extends AppException {
  AuthenticationException(super.message, {super.code, super.originalError});
}

/// Validation exceptions
class ValidationException extends AppException {
  ValidationException(super.message, {super.code, super.originalError});
}

/// Storage exceptions
class StorageException extends AppException {
  StorageException(super.message, {super.code, super.originalError});
}

/// Server exceptions
class ServerException extends AppException {
  final int? statusCode;
  
  ServerException(
    super.message, {
    this.statusCode,
    super.code,
    super.originalError,
  });
}

/// Unknown exceptions
class UnknownException extends AppException {
  UnknownException(super.message, {super.code, super.originalError});
}

