import 'package:flutter/material.dart';

/// Reusable pagination widget for lists
/// Shows loading indicator when loading more data
class PaginationLoader extends StatelessWidget {
  final bool isLoading;
  final bool hasMore;
  final VoidCallback? onLoadMore;

  const PaginationLoader({
    super.key,
    required this.isLoading,
    required this.hasMore,
    this.onLoadMore,
  });

  @override
  Widget build(BuildContext context) {
    if (!hasMore) {
      return const SizedBox.shrink();
    }

    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.all(16.0),
        child: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return const SizedBox.shrink();
  }
}

/// Scroll controller extension for pagination
/// Automatically triggers load more when near bottom
class PaginationScrollController extends ScrollController {
  final VoidCallback? onLoadMore;
  final double threshold;

  PaginationScrollController({
    this.onLoadMore,
    this.threshold = 0.8,
  }) : super() {
    addListener(_onScroll);
  }

  void _onScroll() {
    if (hasClients) {
      final maxScroll = position.maxScrollExtent;
      final currentScroll = position.pixels;
      final delta = maxScroll - currentScroll;

      if (delta < (maxScroll * (1 - threshold))) {
        onLoadMore?.call();
      }
    }
  }

  @override
  void dispose() {
    removeListener(_onScroll);
    super.dispose();
  }
}

