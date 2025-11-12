import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:gonana/features/controllers/cart/cart_controller.dart';
import 'package:gonana/consts.dart';

class CartBadgeIcon extends StatelessWidget {
  final VoidCallback? onTap;
  final double iconSize;

  const CartBadgeIcon({
    super.key,
    this.onTap,
    this.iconSize = 40,
  });

  @override
  Widget build(BuildContext context) {
    final cartController = Get.find<CartController>();
    
    return GestureDetector(
      onTap: onTap ?? () => Get.toNamed('/cart'),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          SvgPicture.asset(
            height: iconSize,
            width: iconSize,
            "assets/svgs/cart.svg",
          ),
          Positioned(
            top: -4,
            right: -4,
            child: Obx(() {
              final products = cartController.cartModel.value.products ?? [];
              final count = products.length;
              if (count == 0) {
                return const SizedBox.shrink();
              }
              return Container(
                constraints: const BoxConstraints(
                  minWidth: 18,
                  minHeight: 18,
                ),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.red[500],
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    count > 99 ? '99+' : '$count',
                    style: const TextStyle(
                      color: primaryColor,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

