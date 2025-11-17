import 'package:flutter/widgets.dart';

typedef PaginationCondition = bool Function();
typedef PaginationCallback = Future<void> Function();

/// Lightweight helper to attach infinite-scroll listeners to any [ScrollController].
/// Register this in `initState` for list-heavy screens to avoid duplicating
/// pagination boilerplate.
class PaginationManager {
  PaginationManager({
    required this.controller,
    required this.onLoadMore,
    required this.canLoadMore,
    required this.isLoading,
    this.offset = 200,
  });

  final ScrollController controller;
  final PaginationCallback onLoadMore;
  final PaginationCondition canLoadMore;
  final PaginationCondition isLoading;
  final double offset;

  VoidCallback? _listener;

  void attach() {
    _listener ??= () {
      if (!controller.hasClients) return;
      final position = controller.position;
      final shouldTrigger =
          position.pixels >= position.maxScrollExtent - offset;
      if (shouldTrigger && canLoadMore() && !isLoading()) {
        onLoadMore();
      }
    };
    controller.addListener(_listener!);
  }

  void detach() {
    if (_listener != null) {
      controller.removeListener(_listener!);
      _listener = null;
    }
  }
}

