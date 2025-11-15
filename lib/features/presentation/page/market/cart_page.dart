import 'dart:math';
import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:gonana/core/widgets/debounced_search.dart';
import 'package:gonana/core/widgets/empty_state.dart';
import 'package:gonana/core/widgets/loading_button.dart';
import 'package:gonana/core/widgets/pull_to_refresh.dart';
import 'package:gonana/features/controllers/cart/cart_controller.dart';
import 'package:gonana/features/data/models/cart_model.dart';
import 'package:gonana/features/presentation/page/home.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../consts.dart';
import '../../../../core/widgets/cached_image.dart';
import '../../../../core/widgets/modern_dialog.dart';
import '../../../controllers/fiat_wallet/transaction_controller.dart';
import '../../../data/models/order_model.dart';
import '../../widgets/widgets.dart';
import 'address_courier.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final TextEditingController _searchController = TextEditingController();
  final TransactionController transactionController =
      Get.put(TransactionController());
  final CartController cartController = Get.find<CartController>();
  bool? BVNisSubmited = false;
  bool _hasRefreshedOnBuild = false;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
      getBVNStatus();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        resetTotalPrice();
      _loadCartData();
      });
      orderList.clear();
      checkedItems.clear();
      final cartController = Get.find<CartController>();
      cartController.selectedItemsCount.value = 0;
  }

  void _loadCartData() async {
    // Load from cache first (fast), then refresh if needed
    await cartController.fetchCart(forceRefresh: false);
    // Optionally refresh in background
    cartController.fetchCart(forceRefresh: true);
  }

  Future<void> _onRefresh() async {
    await cartController.fetchCart(forceRefresh: true);
  }

  void resetTotalPrice() {
    cartController.clearPrice();
  }

  getBVNStatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    BVNisSubmited = prefs.getBool('bvnSubmission');
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Refresh cart once when page is first built (e.g., when navigated to)
    if (!_hasRefreshedOnBuild) {
      _hasRefreshedOnBuild = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        cartController.fetchCart(forceRefresh: true);
      });
    }

            return Scaffold(
              backgroundColor: const Color(0xffF1F1F1),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xff292D32)),
                                            onPressed: () {
            cartController.totalPrice.value = 0;
                                              orderList.clear();
                                              checkedItems.clear();
                                              cartController.selectedItemsCount.value = 0;
                                              Get.back();
          },
        ),
        title: const Text(
          'Cart',
          style: TextStyle(
            color: Color(0xff292D32),
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Obx(() {
        if (cartController.isLoading.value &&
            (cartController.cartModel.value.products == null ||
                cartController.cartModel.value.products!.isEmpty)) {
          return const Center(
            child: CircularProgressIndicator(color: greenColor),
          );
        }

        final allProducts = cartController.cartModel.value.products ?? [];
        
        // Filter products based on search query
        final products = _searchQuery.isEmpty
            ? allProducts
            : allProducts.where((product) {
                final query = _searchQuery.toLowerCase();
                final title = (product.title ?? '').toLowerCase();
                final body = (product.body ?? '').toLowerCase();
                final from = (product.from ?? '').toLowerCase();
                return title.contains(query) ||
                    body.contains(query) ||
                    from.contains(query);
              }).toList();
        
        final isEmpty = products.isEmpty;

        return ThemedRefreshIndicator(
          onRefresh: _onRefresh,
          child: Column(
            children: [
              Expanded(
                child: isEmpty && _searchQuery.isEmpty
                    ? const EmptyCartState()
                    : ListView(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        children: [
                          const SizedBox(height: 16),
                          DebouncedSearchWidget(
                                      controller: _searchController,
                            onSearch: (query) {
                              setState(() {
                                _searchQuery = query;
                              });
                            },
                            hintText: "Search in cart...",
                          ),
                          const SizedBox(height: 24),
                          if (isEmpty && _searchQuery.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 32.0),
                              child: Center(
                                child: Text(
                                  'No items found',
                                  style: GoogleFonts.montserrat(
                                    fontSize: 14,
                                    color: const Color(0xff666666),
                                  ),
                                ),
                              ),
                            )
                          else
                            ...products.asMap().entries.map((entry) {
                            final index = entry.key;
                            final product = entry.value;
                                        return Column(
                                          children: [
                                _ImprovedCartCard(
                                    index: index, product: product),
                                if (index < products.length - 1)
                                  const Divider(
                                              thickness: 1,
                                    color: Color(0xFFE0E0E0),
                                    height: 24,
                                  ),
                                          ],
                                        );
                                      }),
                          const SizedBox(height: 100),
                                ],
                              ),
                            ),
              if (!isEmpty) _CartBottomBar(),
            ],
          ),
        );
      }),
    );
  }
}

// Global lists for cart management
List<Product> checkedItems = [];
List<Order> orderList = [];
bool? isSelected;
bool isLoading = false;

class _ImprovedCartCard extends StatefulWidget {
  final int index;
  final Product product;

  const _ImprovedCartCard({
    required this.index,
    required this.product,
  });

  @override
  State<_ImprovedCartCard> createState() => _ImprovedCartCardState();
}

class _ImprovedCartCardState extends State<_ImprovedCartCard> {
  int _count = 1;
  bool _isSelected = false;

  @override
  void initState() {
    super.initState();
    _count = widget.product.unit ?? 1;
    _isSelected = checkedItems.contains(widget.product);
  }

  double roundToDecimalPlaces(double value, int decimalPlaces) {
    double multiplier = pow(10, decimalPlaces).toDouble();
    return (value * multiplier).round() / multiplier;
  }

  void _updateSelection(bool? value) {
    if (value == null) return;

    setState(() {
      _isSelected = value;
    });

    final cartController = Get.find<CartController>();
    if (value) {
      if (!checkedItems.contains(widget.product)) {
        checkedItems.add(widget.product);
        cartController.totalPrice.value +=
            (widget.product.amount ?? 0) * _count;
        cartController.selectedItemsCount.value = checkedItems.length;
        cartController.updateUnitPerItem(_count, widget.index);
      }
    } else {
      checkedItems.remove(widget.product);
      cartController.totalPrice.value -= (widget.product.amount ?? 0) * _count;
      cartController.selectedItemsCount.value = checkedItems.length;
    }
  }

  void _incrementQuantity() {
    final cartController = Get.find<CartController>();
    setState(() {
      _count++;
      cartController.updateUnitPerItem(_count, widget.index);
    });

    if (_isSelected) {
      cartController.totalPrice.value += widget.product.amount ?? 0;
    }
  }

  void _decrementQuantity() {
    final cartController = Get.find<CartController>();
    if (_count > 1) {
      setState(() {
        _count--;
        cartController.updateUnitPerItem(_count, widget.index);
      });

      if (_isSelected) {
        cartController.totalPrice.value -= widget.product.amount ?? 0;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
              Checkbox(
                value: _isSelected,
                activeColor: greenColor,
                onChanged: _updateSelection,
              ),
              const SizedBox(width: 12),
              Expanded(
                                      child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                    Text(
                      widget.product.title ?? '',
                                              style: GoogleFonts.montserrat(
                        color: darkColor,
                                                  fontWeight: FontWeight.w600,
                        fontSize: 18,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (widget.product.from != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        "from ${widget.product.from}",
                        style: GoogleFonts.montserrat(
                          color: darkGreyColor,
                          fontWeight: FontWeight.w400,
                          fontSize: 12,
                        ),
                      ),
                    ],
                                  ],
                                ),
                              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: CachedNetworkImage(
                  imageUrl: widget.product.image?.isNotEmpty == true
                      ? widget.product.image![0]
                      : 'https://via.placeholder.com/100',
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    width: 80,
                    height: 80,
                    color: Colors.grey[200],
                    child: const Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: greenColor,
                      ),
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    width: 80,
                    height: 80,
                    color: Colors.grey[200],
                    child: const Icon(Icons.image_not_supported,
                        color: Colors.grey),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                    if (widget.product.body != null) ...[
                      Text(
                        widget.product.body!,
                        style: const TextStyle(
                          color: darkColor,
                          fontSize: 14,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                    ],
                    Text(
                      "NGN ${widget.product.amount ?? 0}",
                      style: GoogleFonts.montserrat(
                        fontSize: 18,
                        color: greenColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (widget.product.usdAmount != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        "\$ ${roundToDecimalPlaces(double.tryParse(widget.product.usdAmount ?? '0.0') ?? 0.0, 4)}",
                                                  style: GoogleFonts.montserrat(
                                                    fontSize: 14,
                          color: darkGreyColor,
                                                    fontWeight: FontWeight.w400,
                                                  ),
                                                ),
                    ],
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            _QuantityButton(
                              icon: Icons.remove,
                              onPressed: _count > 1 ? _decrementQuantity : null,
                            ),
                            const SizedBox(width: 16),
                            Text(
                              '$_count',
                              style: GoogleFonts.montserrat(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 16),
                            _QuantityButton(
                              icon: Icons.add,
                              onPressed: _incrementQuantity,
                            ),
                          ],
                        ),
                        IconButton(
                          onPressed: () => _showDeleteDialog(context),
                          icon: const Icon(Icons.delete_outline,
                              color: Colors.red),
                          tooltip: 'Remove item',
                        ),
                      ],
                    ),
                            ],
                          ),
                        ),
            ],
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(BuildContext context) {
    final cartController = Get.find<CartController>();

    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.5),
      builder: (BuildContext dialogContext) {
        return Obx(() {
          return ModernConfirmationDialog(
            title: 'Remove Item',
            message:
                'Are you sure you want to remove this item from your cart?',
            confirmText: 'Remove',
            cancelText: 'Cancel',
            icon: Icons.delete_outline_rounded,
            iconColor: Colors.red,
            isDestructive: true,
            isLoading: cartController.isSubmitting.value,
            onConfirm: () async {
              // Remove from checkedItems if it was selected
              if (checkedItems.contains(widget.product)) {
                checkedItems.remove(widget.product);
                cartController.selectedItemsCount.value = checkedItems.length;
                // Update total price if item was selected
                final selectedCount = widget.product.unit ?? 1;
                cartController.totalPrice.value -= (widget.product.amount ?? 0) * selectedCount;
              }
              final success =
                  await cartController.removeItem(widget.product.id);
              if (success && dialogContext.mounted) {
                Navigator.of(dialogContext).pop();
                // Show success message
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Item removed from cart'),
                    backgroundColor: greenColor,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    margin: const EdgeInsets.all(16),
              ),
            );
          }
            },
            onCancel: () => Navigator.of(dialogContext).pop(),
          );
        });
      },
    );
  }
}

class _QuantityButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;

  const _QuantityButton({
    required this.icon,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: onPressed != null ? const Color(0xFFE7E7E7) : Colors.grey[300],
        shape: BoxShape.circle,
      ),
      child: IconButton(
        padding: EdgeInsets.zero,
        icon: Icon(icon, size: 18, color: const Color(0xff292D32)),
        onPressed: onPressed,
      ),
    );
  }
}

class _CartBottomBar extends StatelessWidget {
  const _CartBottomBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Total estimate",
                    style: GoogleFonts.montserrat(
                      fontSize: 12,
                      color: darkGreyColor,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Obx(() {
                    final cartController = Get.find<CartController>();
                    return Text(
                      "NGN ${cartController.totalPrice.value}",
                      style: GoogleFonts.montserrat(
                        fontSize: 20,
                        color: greenColor,
                        fontWeight: FontWeight.w700,
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Obx(() {
              final cartController = Get.find<CartController>();
              final hasSelectedItems = cartController.selectedItemsCount.value > 0 && cartController.totalPrice.value > 0;
              return LoadingGradientButton(
                title: 'Checkout',
                onPressed: hasSelectedItems
                    ? () async {
                        if (checkedItems.isEmpty) {
                          return;
                        }
                        orderList.clear();
                        for (var product in checkedItems) {
                          orderList.add(Order(
                            id: product.id ?? '',
                            units: product.unit ?? 1,
                          ));
                        }
                        // Pre-fetch couriers before navigating
                        await cartController.fetchActiveCourier();
                        Get.to(() => const AddressCourier());
                      }
                    : null,
                isLoading: cartController.isSubmitting.value,
                gradient: const LinearGradient(
                  colors: [Color(0xff29844B), Color(0xff072C27)],
                ),
                width: 150,
                height: 50,
              );
            }),
          ],
        ),
      ),
    );
  }
}

// Legacy CartCard for backward compatibility
class CartCard extends StatefulWidget {
  final int index;
  const CartCard({super.key, required this.index});

  @override
  State<CartCard> createState() => _CartCardState();
}

class _CartCardState extends State<CartCard> {
  int _count = 1;
  bool value = false;

  double roundToDecimalPlaces(double value, int decimalPlaces) {
    double multiplier = pow(10, decimalPlaces).toDouble();
    return (value * multiplier).round() / multiplier;
  }

  @override
  Widget build(BuildContext context) {
    final cartController = Get.find<CartController>();
    return Obx(() {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 30.0,
              width: 20.0,
              child: Checkbox(
                value: this.value,
                activeColor: Color(0xff29844B),
                onChanged: (value) async {
                  setState(() {
                    this.value = value!;
                  });

                  if (value!) {
                    setState(() {
                      cartController.totalPrice.value += cartController
                          .cartModel!.value.products![widget.index].amount!;
                      checkedItems.add(cartController
                          .cartModel.value.products![widget.index]);
                      cartController.updateUnitPerItem(1, widget.index);
                    });
                  }
                  if (!value) {
                    setState(() {
                      cartController.totalPrice.value -= cartController
                          .cartModel!.value.products![widget.index].amount!;
                      checkedItems.remove(cartController
                          .cartModel.value.products![widget.index]);
                    });
                  }
                },
              ),
            ),
            sizeHor(10.0),
            Flexible(
              child: Text(
                overflow: TextOverflow.ellipsis,
                cartController.cartModel!.value.products![widget.index].title !=
                        null
                    ? "${cartController.cartModel!.value.products![widget.index].title}"
                    : "",
                style: GoogleFonts.montserrat(
                    color: darkColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 24),
              ),
            ),
            sizeHor(10.0),
            Flexible(
              child: Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(
                  overflow: TextOverflow.ellipsis,
                  cartController
                              .cartModel!.value.products![widget.index].from !=
                          null
                      ? "from ${cartController.cartModel!.value.products![widget.index].from}"
                      : "",
                  style: GoogleFonts.montserrat(
                      color: darkColor,
                      fontWeight: FontWeight.w400,
                      fontSize: 14),
                ),
              ),
            ),
          ],
        ),
        sizeVer(15),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 77.34,
              height: 72.26,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
              ),
              child: cartController
                          .cartModel!.value.products![widget.index].image !=
                      null
                  ? CachedImage(
                      imageUrl:
                        (cartController.cartModel.value.products != null &&
                                cartController.cartModel.value
                                        .products![widget.index].image !=
                                    null &&
                                  cartController
                                      .cartModel
                                      .value
                                      .products![widget.index]
                                      .image!
                                      .isNotEmpty)
                            ? cartController.cartModel.value
                                .products![widget.index].image![0]
                              : null,
                        fit: BoxFit.cover,
                      borderRadius: 10,
                    )
                  : Container(),
            ),
            sizeHor(15.0),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          cartController.cartModel!.value
                                      .products![widget.index].body !=
                                  null
                              ? "${cartController.cartModel!.value.products![widget.index].body}"
                              : "",
                          style: TextStyle(color: darkColor),
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          successDialog(context, widget.index);
                        },
                        icon: Icon(Icons.delete_outlined),
                        color: Colors.red,
                      ),
                    ],
                  ),
                  sizeVer(10),
                  Text(
                    cartController.cartModel!.value.products![widget.index]
                                .amount! !=
                            null
                        ? "NGN ${cartController.cartModel!.value.products![widget.index].amount!}"
                        : "NGN",
                    style: GoogleFonts.montserrat(
                        fontSize: 20,
                        color: greenColor,
                        fontWeight: FontWeight.w600),
                  ),
                  sizeVer(5),
                  Text(
                    cartController.cartModel!.value.products![widget.index]
                                .usdAmount !=
                            null
                        ? "\$ ${roundToDecimalPlaces(double.tryParse(cartController.cartModel!.value.products![widget.index].usdAmount ?? '0.0') ?? 0.0, 4)} "
                        : "\$",
                    style: GoogleFonts.montserrat(
                        fontSize: 20,
                        color: greenColor,
                        fontWeight: FontWeight.w600),
                  ),
                  sizeVer(4.0),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        // child: Column(
                        //   crossAxisAlignment: CrossAxisAlignment.start,
                        //   children: [
                        //     // Text("NGN 30000",
                        //     //     style: GoogleFonts.montserrat(
                        //     //       color: const Color.fromRGBO(0, 0, 0, 1),
                        //     //       fontSize: 10,
                        //     //       decoration: TextDecoration.lineThrough,
                        //     //       decorationColor: Colors.black,
                        //     //       decorationThickness: 2.0,
                        //     //     )),
                        //     sizeVer(5.0),
                        //     Text(
                        //         cartController.cartModel![widget.index].title !=
                        //                 null
                        //             ? "${cartController.cartModel![widget.index].title}"
                        //             : "",
                        //         style: GoogleFonts.sourceSansPro(
                        //           color: const Color.fromRGBO(0, 0, 0, 1),
                        //           fontSize: 12,
                        //         )),
                        //   ],
                        // ),
                      ),
                      // sizeHor(20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          IconButton(
                            onPressed: () {
                              if (_count == 1 && !value) {
                                setState(() {
                                  _count++;
                                  cartController.updateQuantityPerItem(_count);
                                  cartController.updateUnitPerItem(
                                      _count, widget.index);
                                  // orderController.updateOrdersUnit(
                                  //     _count, widget.index);
                                });
                                setState(() {
                                  cartController.totalPrice.value +=
                                      cartController.cartModel!.value
                                              .products![widget.index].amount! *
                                      2;
                                  value = true;
                                  checkedItems.add(cartController
                                      .cartModel.value.products![widget.index]);
                                });
                              }
                              // else if(_count < 1){
                              //
                              // }
                              else {
                                setState(() {
                                  _count++;
                                  cartController.updateQuantityPerItem(_count);
                                  cartController.updateUnitPerItem(
                                      _count, widget.index);
                                  // orderController.updateOrdersUnit(
                                  //     _count, widget.index);
                                });
                                setState(() {
                                  cartController.totalPrice.value +=
                                      cartController.cartModel!.value
                                          .products![widget.index].amount!;
                                });
                              }
                            },
                            icon: Container(
                              width: 30,
                              height: 30,
                              decoration: const BoxDecoration(
                                color: Color.fromRGBO(231, 231, 231, 1),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.add,
                                color: Color.fromRGBO(41, 45, 50, 1),
                                size: 20,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8.0, vertical: 8.0),
                            child: Text(
                              '$_count',
                              style: GoogleFonts.montserrat(
                                  fontSize: 12, fontWeight: FontWeight.w400),
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              // _decrement();
                              // setState(() {
                              //   cartController.totalPrice -= cartController
                              //       .cartModel![widget.index].amount!;
                              // });
                              if (_count > 1) {
                                setState(() {
                                  _count--;
                                  cartController.updateQuantityPerItem(_count);
                                  cartController.updateUnitPerItem(
                                      _count, widget.index);
                                  // orderController.updateOrdersUnit(
                                  //     _count, widget.index);
                                });
                                setState(() {
                                  cartController.totalPrice.value -=
                                      cartController.cartModel!.value
                                          .products![widget.index].amount!;
                                });
                              }
                            },
                            icon: Container(
                              width: 30,
                              height: 30,
                              decoration: const BoxDecoration(
                                color: Color.fromRGBO(231, 231, 231, 1),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.remove,
                                color: Color.fromRGBO(41, 45, 50, 1),
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      )
                    ],
                  )
                ],
              ),
            ),
          ],
        ),
      ]);
    });
  }
}

Future<dynamic> successDialog(BuildContext context, int index) {
  return showDialog(
    context: context,
    barrierDismissible: true,
    builder: (BuildContext context) {
      return BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
            title: const Center(
              child: Icon(
                size: 60,
                Icons.check_circle_outlined,
              ),
            ),
            content: Padding(
            padding: const EdgeInsets.only(left: 0.0),
            child: SizedBox(
                height: 50,
                child: Column(
                  children: [
                    Center(
                      child: Text(
                        'Are you sure you want to remove this item',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              Center(
              child: Obx(() {
                final cartController = Get.find<CartController>();
                return DialogGradientButton(
                  title: 'Yes, remove it',
                  onPressed: () async {
                    bool created = false;
                    created = await cartController.removeItem(
                        cartController.cartModel!.value.products![index].id);
                    if (created) {
                      cartController.updateCartItems();
                      await cartController.fetchCart(forceRefresh: true);
                      Navigator.pop(context);
                      Future.delayed(const Duration(milliseconds: 500), () {
                        Get.offAll(() => HomePage(navIndex: 0));
                      });
                    }
                  },
                  isLoading: cartController.isSubmitting.value,
                );
              }),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 10, top: 20),
                child: Center(
                  child: DialogWhiteButton(
                    title: 'No, Keep the item',
                    onPressed: () {
                      Get.back();
                    },
                  isLoading: false,
                  ),
                ),
              ),
            ],
        ),
      );
    },
  );
}
