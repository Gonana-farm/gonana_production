import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gonana/consts.dart';

/// Debounced search widget with improved performance
class DebouncedSearchWidget extends StatefulWidget {
  final TextEditingController controller;
  final Function(String) onSearch;
  final String? hintText;
  final Duration debounceDuration;
  final bool showClearButton;

  const DebouncedSearchWidget({
    super.key,
    required this.controller,
    required this.onSearch,
    this.hintText = "type here to search",
    this.debounceDuration = const Duration(milliseconds: 500),
    this.showClearButton = true,
  });

  @override
  State<DebouncedSearchWidget> createState() => _DebouncedSearchWidgetState();
}

class _DebouncedSearchWidgetState extends State<DebouncedSearchWidget> {
  Timer? _debounceTimer;
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    widget.controller.removeListener(_onSearchChanged);
    super.dispose();
  }

  void _onSearchChanged() {
    if (_debounceTimer?.isActive ?? false) {
      _debounceTimer!.cancel();
    }

    setState(() {
      _isSearching = true;
    });

    _debounceTimer = Timer(widget.debounceDuration, () {
      // Always call onSearch, even with empty string, so filtering can reset
      widget.onSearch(widget.controller.text);
      setState(() {
        _isSearching = false;
      });
    });
  }

  void _clearSearch() {
    widget.controller.clear();
    widget.onSearch('');
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 55,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        border: Border.all(width: 1.5, color: darkColor),
        color: Colors.white,
      ),
      child: TextField(
        controller: widget.controller,
        style: const TextStyle(color: Colors.black),
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.all(20),
          border: InputBorder.none,
          hintText: widget.hintText,
          hintStyle: const TextStyle(color: darkGreyColor, fontSize: 15),
          prefixIcon: Padding(
            padding: const EdgeInsets.all(15.0),
            child: _isSearching
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: greenColor,
                    ),
                  )
                : SvgPicture.asset(
                    "assets/svgs/Search.svg",
                    width: 24,
                    height: 24,
                  ),
          ),
          suffixIcon: widget.showClearButton &&
                  widget.controller.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, color: darkGreyColor),
                  onPressed: _clearSearch,
                )
              : null,
        ),
      ),
    );
  }
}

