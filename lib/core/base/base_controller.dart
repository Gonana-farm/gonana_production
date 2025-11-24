import 'package:get/get.dart';
import 'package:gonana/core/errors/app_exceptions.dart';
import 'package:gonana/core/errors/error_handler.dart';
import 'package:gonana/features/data/repositories/api_repository.dart';
import 'package:gonana/features/presentation/widgets/widgets.dart';

/// Base controller with common functionality for all controllers
/// Provides loading state management, error handling, and standardized async operations
abstract class BaseController extends GetxController {
  final ApiRepository apiRepository = Get.find<ApiRepository>();
  // Loading states
  final RxBool isLoading = false.obs;
  final RxBool isSubmitting = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxString errorMessage = ''.obs;
  final Rxn<AppException> currentError = Rxn<AppException>();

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

  /// Set error from exception
  void setError(AppException exception) {
    currentError.value = exception;
    errorMessage.value = ErrorHandler.getErrorMessage(exception);
  }

  /// Set error message directly
  void setErrorMessage(String message) {
    errorMessage.value = message;
    currentError.value = UnknownException(message);
  }

  /// Clear error
  void clearError() {
    errorMessage.value = '';
    currentError.value = null;
  }

  /// Execute async operation with loading state and error handling
  Future<T?> executeWithLoading<T>(
    Future<T> Function() operation, {
    bool useSubmitting = false,
    bool showErrorSnackbar = true,
    String? successMessage,
  }) async {
    try {
      if (useSubmitting) {
        setSubmitting(true);
      } else {
        setLoading(true);
      }
      clearError();
      
      final result = await operation();
      
      if (successMessage != null && result != null) {
        SuccessSnackbar.show(Get.context!, successMessage);
      }
      
      return result;
    } catch (e) {
      final exception = ErrorHandler.handleError(e);
      setError(exception);
      
      if (showErrorSnackbar) {
        ErrorSnackbar.show(
          Get.context!,
          ErrorHandler.getErrorMessage(exception),
        );
      }
      
      return null;
    } finally {
      if (useSubmitting) {
        setSubmitting(false);
      } else {
        setLoading(false);
      }
    }
  }

  /// Execute async operation without loading state (for background operations)
  Future<T?> executeSilently<T>(
    Future<T> Function() operation, {
    bool showErrorSnackbar = false,
  }) async {
    try {
      clearError();
      return await operation();
    } catch (e) {
      final exception = ErrorHandler.handleError(e);
      setError(exception);
      
      if (showErrorSnackbar) {
        ErrorSnackbar.show(
          Get.context!,
          ErrorHandler.getErrorMessage(exception),
        );
      }
      
      return null;
    }
  }

  @override
  void onClose() {
    isLoading.close();
    isSubmitting.close();
    isLoadingMore.close();
    errorMessage.close();
    currentError.close();
    super.onClose();
  }
}

