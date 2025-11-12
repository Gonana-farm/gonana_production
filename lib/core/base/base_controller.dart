import 'package:get/get.dart';

/// Base controller with common functionality for all controllers
/// Provides loading state management and error handling
abstract class BaseController extends GetxController {
  // Loading states
  final RxBool isLoading = false.obs;
  final RxBool isSubmitting = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxString? errorMessage = RxString('');

  /// Set loading state
  void setLoading(bool value) {
    isLoading.value = value;
  }

  /// Set submitting state (for form submissions)
  void setSubmitting(bool value) {
    isSubmitting.value = value;
  }

  /// Set loading more state (for pagination)
  void setLoadingMore(bool value) {
    isLoadingMore.value = value;
  }

  /// Set error message
  void setError(String? message) {
    errorMessage?.value = message ?? '';
  }

  /// Clear error
  void clearError() {
    errorMessage?.value = '';
  }

  /// Execute async operation with loading state
  Future<T?> executeWithLoading<T>(
    Future<T> Function() operation, {
    bool useSubmitting = false,
  }) async {
    try {
      if (useSubmitting) {
        setSubmitting(true);
      } else {
        setLoading(true);
      }
      clearError();
      final result = await operation();
      return result;
    } catch (e) {
      setError(e.toString());
      return null;
    } finally {
      if (useSubmitting) {
        setSubmitting(false);
      } else {
        setLoading(false);
      }
    }
  }

  @override
  void onClose() {
    isLoading.close();
    isSubmitting.close();
    isLoadingMore.close();
    errorMessage?.close();
    super.onClose();
  }
}

