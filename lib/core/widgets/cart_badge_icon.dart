import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../consts.dart';
import '../../features/controllers/cart/cart_controller.dart';

class CartBadgeIcon extends StatelessWidget {
  final VoidCallback? onTap;
  final double iconSize;

  const CartBadgeIcon({
    super.key,
    this.onTap,
    this.iconSize = 26,
  });

  @override
  Widget build(BuildContext context) {
    final cartController = Get.find<CartController>();

    return Obx(() {
      final products = cartController.cartModel.value.products ?? [];
      final count = products.length;

      return GestureDetector(
        onTap: onTap ?? () => Get.toNamed('/cart'),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: iconSize + 30,
              height: iconSize + 30,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xffFDFDFD), Color(0xffF1F1F1)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Center(
                child: Icon(
                  Icons.shopping_cart_outlined,
                  size: iconSize,
                  color: const Color(0xff1A1A1A),
                ),
              ),
            ),
            if (count > 0)
              Positioned(
                top: -4,
                right: -4,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.red[500],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: Text(
                    count > 99 ? '99+' : '$count',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    });
  }
}

