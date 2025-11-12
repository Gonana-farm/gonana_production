import 'package:get/get.dart';

/// Mixin for pagination functionality
/// Provides standardized pagination state and methods
mixin PaginationMixin on GetxController {
  // Pagination state
  final RxInt currentPage = 1.obs;
  final RxInt pageLimit = 15.obs;
  final RxBool hasMore = true.obs;
  final RxBool isLoadingMore = false.obs;

  /// Reset pagination to initial state
  void resetPagination() {
    currentPage.value = 1;
    hasMore.value = true;
    isLoadingMore.value = false;
  }

  /// Increment page for next fetch
  void incrementPage() {
    currentPage.value++;
  }

  /// Set has more data flag
  void setHasMore(bool value) {
    hasMore.value = value;
  }

  /// Set loading more state
  void setLoadingMore(bool value) {
    isLoadingMore.value = value;
  }

  /// Check if can load more
  bool get canLoadMore => hasMore.value && !isLoadingMore.value;

  /// Standard pagination check after fetching data
  void checkPaginationStatus(int fetchedItemsCount) {
    if (fetchedItemsCount < pageLimit.value) {
      setHasMore(false);
    }
  }
}

