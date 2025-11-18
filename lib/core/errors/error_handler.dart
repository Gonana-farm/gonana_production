import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;
import 'app_exceptions.dart';

/// Centralized error handler for the application
class ErrorHandler {
  /// Handle and convert errors to AppException
  static AppException handleError(dynamic error) {
    log('ErrorHandler: $error', error: error, stackTrace: StackTrace.current);

    if (error is AppException) {
      return error;
    }

    if (error is DioException) {
      return _handleDioError(error);
    }

    if (error is http.ClientException) {
      return NetworkException(
        'Network connection failed. Please check your internet connection.',
        originalError: error,
      );
    }

    if (error is FormatException) {
      return ValidationException(
        'Invalid data format. Please try again.',
        originalError: error,
      );
    }

    return UnknownException(
      error.toString(),
      originalError: error,
    );
  }

  /// Handle Dio-specific errors
  static AppException _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return NetworkException(
          'Connection timeout. Please check your internet connection.',
          code: 'TIMEOUT',
          originalError: error,
        );

      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final message = _extractErrorMessage(error.response?.data);

        if (statusCode == 401) {
          return AuthenticationException(
            message ?? 'Authentication failed. Please login again.',
            code: 'UNAUTHORIZED',
            originalError: error,
          );
        }

        if (statusCode == 403) {
          return AuthenticationException(
            message ?? 'Access forbidden.',
            code: 'FORBIDDEN',
            originalError: error,
          );
        }

        if (statusCode != null && statusCode >= 500) {
          return ServerException(
            message ?? 'Server error. Please try again later.',
            statusCode: statusCode,
            code: 'SERVER_ERROR',
            originalError: error,
          );
        }

        return ServerException(
          message ?? 'Request failed. Please try again.',
          statusCode: statusCode,
          code: 'BAD_RESPONSE',
          originalError: error,
        );

      case DioExceptionType.cancel:
        return NetworkException(
          'Request cancelled.',
          code: 'CANCELLED',
          originalError: error,
        );

      case DioExceptionType.connectionError:
        return NetworkException(
          'No internet connection. Please check your network.',
          code: 'NO_CONNECTION',
          originalError: error,
        );

      default:
        return NetworkException(
          'Network error occurred. Please try again.',
          code: 'UNKNOWN_NETWORK_ERROR',
          originalError: error,
        );
    }
  }

  /// Extract error message from response data
  static String? _extractErrorMessage(dynamic data) {
    if (data == null) return null;

    if (data is Map<String, dynamic>) {
      return data['message'] as String? ??
          data['error'] as String? ??
          data['errors']?.toString();
    }

    if (data is String) {
      try {
        final json = data as Map<String, dynamic>;
        return json['message'] as String? ?? json['error'] as String?;
      } catch (_) {
        return data;
      }
    }

    return data.toString();
  }

  /// Get user-friendly error message
  static String getErrorMessage(AppException exception) {
    return exception.message;
  }
}

