import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gonana/consts.dart';

/// Reusable empty state widget
class EmptyState extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? svgAsset;
  final IconData? icon;
  final Widget? actionButton;
  final Color? iconColor;

  const EmptyState({
    super.key,
    required this.title,
    this.subtitle,
    this.svgAsset,
    this.icon,
    this.actionButton,
    this.iconColor,
  }) : assert(svgAsset != null || icon != null, 'Either svgAsset or icon must be provided');

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (svgAsset != null)
              SvgPicture.asset(
                svgAsset!,
                width: 189.71,
                height: 156.03,
              )
            else if (icon != null)
              Icon(
                icon,
                size: 120,
                color: iconColor ?? greenColor,
              ),
            const SizedBox(height: 24),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.black,
                fontSize: 24,
                fontFamily: 'Proxima Nova',
                fontWeight: FontWeight.w600,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 12),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 14,
                  fontFamily: 'Proxima Nova',
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
            if (actionButton != null) ...[
              const SizedBox(height: 24),
              actionButton!,
            ],
          ],
        ),
      ),
    );
  }
}

/// Empty state for cart
class EmptyCartState extends StatelessWidget {
  final VoidCallback? onShopNow;
  
  const EmptyCartState({super.key, this.onShopNow});

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      title: 'Your cart is empty',
      subtitle: 'Add items to your cart to get started',
      svgAsset: 'assets/svgs/empty_product.svg',
      actionButton: onShopNow != null
          ? ElevatedButton(
              onPressed: onShopNow,
              style: ElevatedButton.styleFrom(
                backgroundColor: greenColor,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Shop Now',
                style: TextStyle(color: Colors.white),
              ),
            )
          : null,
    );
  }
}

/// Empty state for orders
class EmptyOrdersState extends StatelessWidget {
  final bool isIncoming;
  
  const EmptyOrdersState({super.key, this.isIncoming = true});

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      title: isIncoming
          ? 'No orders received yet'
          : 'No orders sent yet',
      subtitle: isIncoming
          ? 'Orders you receive will appear here'
          : 'Orders you send will appear here',
      svgAsset: 'assets/svgs/empty_product.svg',
    );
  }
}

/// Empty state for notifications
class EmptyNotificationsState extends StatelessWidget {
  const EmptyNotificationsState({super.key});

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      title: 'No notifications yet',
      subtitle: 'All notifications will be visible here',
      svgAsset: 'assets/svgs/empty_product.svg',
    );
  }
}

/// Empty state for search
class EmptySearchState extends StatelessWidget {
  final String? searchQuery;
  
  const EmptySearchState({super.key, this.searchQuery});

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      title: searchQuery != null
          ? 'No results found for "$searchQuery"'
          : 'No search results',
      subtitle: 'Try searching with different keywords',
      icon: Icons.search_off,
      iconColor: greyColor,
    );
  }
}

