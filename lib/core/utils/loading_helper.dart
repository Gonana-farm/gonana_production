import 'package:flutter/material.dart';

/// Helper class to manage loading states consistently across the app
class LoadingHelper {
  /// Executes an async operation with proper loading state management
  /// Ensures loading is always stopped, even on navigation or errors
  static Future<T?> executeWithLoading<T>({
    required BuildContext context,
    required Function(bool) setLoading,
    required Future<T> Function() operation,
    Function(Object)? onError,
  }) async {
    setLoading(true);
    try {
      final result = await operation();
      // Check if widget is still mounted before updating state
      if (context.mounted) {
        setLoading(false);
      }
      return result;
    } catch (e) {
      if (context.mounted) {
        setLoading(false);
        if (onError != null) {
          onError(e);
        }
      }
      return null;
    }
  }
}

