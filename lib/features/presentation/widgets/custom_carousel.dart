import 'package:flutter/material.dart';
import 'dart:async';

class CustomCarousel extends StatefulWidget {
  final List<Widget> items;
  final double height;
  final double viewportFraction;
  final bool autoPlay;
  final Duration autoPlayInterval;
  final Function(int)? onPageChanged;
  final bool enableInfiniteScroll;
  final CustomCarouselController? controller;

  const CustomCarousel({
    Key? key,
    required this.items,
    this.height = 200.0,
    this.viewportFraction = 1.0,
    this.autoPlay = false,
    this.autoPlayInterval = const Duration(seconds: 3),
    this.onPageChanged,
    this.enableInfiniteScroll = true,
    this.controller,
  }) : super(key: key);

  @override
  State<CustomCarousel> createState() => _CustomCarouselState();
}

class _CustomCarouselState extends State<CustomCarousel> {
  late PageController _pageController;
  int _currentPage = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      viewportFraction: widget.viewportFraction,
      initialPage: widget.enableInfiniteScroll ? 1000 : 0,
    );
    
    if (widget.controller != null) {
      widget.controller!._state = this;
    }
    
    if (widget.autoPlay) {
      _startAutoPlay();
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void _startAutoPlay() {
    _timer = Timer.periodic(widget.autoPlayInterval, (timer) {
      if (_pageController.hasClients) {
        _pageController.nextPage(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  void nextPage({Duration? duration, Curve? curve}) {
    if (_pageController.hasClients) {
      _pageController.nextPage(
        duration: duration ?? const Duration(milliseconds: 300),
        curve: curve ?? Curves.easeInOut,
      );
    }
  }

  void previousPage({Duration? duration, Curve? curve}) {
    if (_pageController.hasClients) {
      _pageController.previousPage(
        duration: duration ?? const Duration(milliseconds: 300),
        curve: curve ?? Curves.easeInOut,
      );
    }
  }

  void animateToPage(int page, {Duration? duration, Curve? curve}) {
    if (_pageController.hasClients) {
      _pageController.animateToPage(
        page,
        duration: duration ?? const Duration(milliseconds: 300),
        curve: curve ?? Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: widget.height,
          child: PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              final actualIndex = index % widget.items.length;
              setState(() {
                _currentPage = actualIndex;
              });
              widget.onPageChanged?.call(actualIndex);
            },
            itemBuilder: (context, index) {
              final actualIndex = index % widget.items.length;
              return widget.items[actualIndex];
            },
          ),
        ),
        if (widget.items.length > 1)
          Padding(
            padding: const EdgeInsets.only(top: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                widget.items.length,
                (index) => Container(
                  width: 8.0,
                  height: 8.0,
                  margin: const EdgeInsets.symmetric(horizontal: 4.0),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _currentPage == index
                        ? Theme.of(context).primaryColor
                        : Colors.grey.withOpacity(0.5),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class CustomCarouselController {
  _CustomCarouselState? _state;

  void nextPage({Duration? duration, Curve? curve}) => _state?.nextPage(duration: duration, curve: curve);
  void previousPage({Duration? duration, Curve? curve}) => _state?.previousPage(duration: duration, curve: curve);
  void animateToPage(int page, {Duration? duration, Curve? curve}) => _state?.animateToPage(page, duration: duration, curve: curve);
} 