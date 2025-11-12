import 'dart:ui';

import 'package:buttons_tabbar/buttons_tabbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:gonana/features/controllers/order/order_controller.dart';
import 'package:gonana/features/data/models/get_order_model.dart' as IncomingOrder;
import 'package:gonana/features/data/models/get_outgoing_orders.dart' as OutgoingOrder;
import 'package:gonana/core/widgets/empty_state.dart';
import 'package:gonana/core/widgets/pull_to_refresh.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../consts.dart';
import '../../../../core/widgets/modern_dialog.dart';
import '../../widgets/widgets.dart';

class Orders extends StatefulWidget {
  const Orders({Key? key}) : super(key: key);

  @override
  State<Orders> createState() => _OrdersState();
}

class _OrdersState extends State<Orders> {
  final OrderController getOrdersController = Get.find<OrderController>();
  
  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  void _loadOrders() async {
    // Load from cache first (fast), then refresh if needed
    await getOrdersController.getOrders(forceRefresh: false);
    await getOrdersController.getOutGoingOrders(forceRefresh: false);
    // Optionally refresh in background
    getOrdersController.getOrders(forceRefresh: true);
    getOrdersController.getOutGoingOrders(forceRefresh: true);
  }

  Future<void> _onRefresh() async {
    await getOrdersController.getOrders(forceRefresh: true);
    await getOrdersController.getOutGoingOrders(forceRefresh: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF1F1F1),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Get.back(),
            icon: const Icon(
              Icons.arrow_back,
              size: 20,
              color: Color(0xff292D32),
          ),
        ),
        title: const Text(
          'Orders',
          style: TextStyle(
            color: Color(0xff292D32),
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        child: DefaultTabController(
              initialIndex: 0,
              length: 2,
              child: Column(
                children: [
                  Center(
                    child: ButtonsTabBar(
                  backgroundColor: const Color(0xff29844B),
                  unselectedBackgroundColor: const Color(0xffF1F1F1),
                      unselectedLabelStyle: const TextStyle(
                          color: Colors.black,
                          fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                      labelStyle: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                      tabs: const [
                    Tab(text: "Incoming orders"),
                    Tab(text: "Outgoing orders"),
                  ],
                ),
              ),
              Expanded(
                child: Obx(() {
                  if (getOrdersController.isLoading.value) {
                    return const Center(
                      child: CircularProgressIndicator(color: greenColor),
                    );
                  }

                  return ThemedRefreshIndicator(
                    onRefresh: _onRefresh,
                    child: TabBarView(
                      children: [
                        _buildIncomingOrders(),
                        _buildOutgoingOrders(),
                      ],
                    ),
                  );
                }),
              ),
            ],
                                    ),
                                  ),
                                ),
                              );
  }

  Widget _buildIncomingOrders() {
    final orders = getOrdersController.getOrderModel.value.data ?? [];
    
    if (orders.isEmpty) {
      return const EmptyOrdersState(isIncoming: true);
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        return _OrderCard(
          order: orders[index],
          isIncoming: true,
          onComplain: () => _showComplainDialog(context, orders[index].id),
          onReceived: () => _showReceivedDialog(context, orders[index].id),
        );
      },
    );
  }

  Widget _buildOutgoingOrders() {
    final orders = getOrdersController.getOutGoingOrderModel.value.data ?? [];
    
    if (orders.isEmpty) {
      return const EmptyOrdersState(isIncoming: false);
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        return _OrderCard(
          outgoingOrder: orders[index],
          isIncoming: false,
          onSent: () => _showSentDialog(context, orders[index].id),
        );
      },
    );
  }

  void _showComplainDialog(BuildContext context, String? orderId) {
    bool isLoadingComplain = false;
    String response = "";
    
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.5),
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Dialog(
                backgroundColor: Colors.transparent,
                elevation: 0,
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 400),
                  decoration: BoxDecoration(
                                color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                                                    child: Padding(
                    padding: const EdgeInsets.all(24.0),
                                                              child: Column(
                      mainAxisSize: MainAxisSize.min,
                                                                children: [
                        // Icon
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: redColor.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.warning_amber_rounded,
                            size: 40,
                            color: redColor,
                          ),
                        ),
                        const SizedBox(height: 24),
                        
                        // Title
                                                                            Text(
                          'File Complaint',
                          style: GoogleFonts.montserrat(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xff292D32),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        
                        // Message
                                                                  Text(
                          response.isNotEmpty
                              ? response
                              : 'Note: You are prompting for this because you haven\'t received this item in 5 days?',
                          style: GoogleFonts.montserrat(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xff666666),
                            height: 1.5,
                          ),
                                                                                                  textAlign: TextAlign.center,
                                                                                                ),
                        const SizedBox(height: 32),
                        
                        // Button
                                                                  SizedBox(
                          width: double.infinity,
                          height: 48,
                                                                                child: Container(
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFE53E3E), Color(0xFFC53030)],
                              ),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: redColor.withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                                                                              ),
                                                                                            ],
                                                                                          ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: isLoadingComplain ? null : () async {
                                                                                                  setState(() {
                                                                                                    isLoadingComplain = true;
                                                                                                  });
                                  var success = await getOrdersController.complain(orderId, context);
                                                                                                    setState(() {
                                    response = success["message"] ?? "Request processed";
                                                                                                      isLoadingComplain = false;
                                                                                                    });
                                  if (success["statusCode"] == 201 && dialogContext.mounted) {
                                    Future.delayed(const Duration(seconds: 2), () {
                                      if (dialogContext.mounted) {
                                        Navigator.of(dialogContext).pop();
                                      }
                                    });
                                  }
                                },
                                borderRadius: BorderRadius.circular(12),
                                child: Center(
                                  child: isLoadingComplain
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                          ),
                                        )
                                      : Text(
                                          'Proceed',
                                          style: GoogleFonts.montserrat(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                          ),
                                        ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (response.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(0xFFE0E0E0),
                                  width: 1.5,
                                ),
                              ),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () => Navigator.of(dialogContext).pop(),
                                  borderRadius: BorderRadius.circular(12),
                                  child: Center(
                                    child: Text(
                                      'Close',
                                      style: GoogleFonts.montserrat(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xff292D32),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                                                                                ),
                                                                              );
                                                                            },
                                                                          );
                                                                        },
    );
  }

  void _showReceivedDialog(BuildContext context, String? orderId) {
                                                                              bool isLoadingReceived = false;
    String response = "";
    
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.5),
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
                                                                              return BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Dialog(
                backgroundColor: Colors.transparent,
                elevation: 0,
                                                                                child: Container(
                  constraints: const BoxConstraints(maxWidth: 400),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                                                                                          child: Column(
                      mainAxisSize: MainAxisSize.min,
                                                                                            children: [
                        // Icon
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: greenColor.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.check_circle_rounded,
                            size: 40,
                            color: greenColor,
                          ),
                        ),
                        const SizedBox(height: 24),
                        
                        // Title
                        Text(
                          'Confirm Received',
                          style: GoogleFonts.montserrat(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xff292D32),
                          ),
                                                                                                  textAlign: TextAlign.center,
                                                                                                ),
                        const SizedBox(height: 12),
                        
                        // Message
                        Text(
                          response.isNotEmpty
                              ? response
                              : 'Note: You are prompting this to confirm that you have received this item',
                          style: GoogleFonts.montserrat(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xff666666),
                            height: 1.5,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 32),
                        
                        // Button
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [greenColor, greenColor.withOpacity(0.8)],
                              ),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: greenColor.withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: isLoadingReceived ? null : () async {
                                                                                            setState(() {
                                                                                              isLoadingReceived = true;
                                                                                            });
                                  var success = await getOrdersController.confirmOrderReceived(orderId, context);
                                                                                              setState(() {
                                    response = success["message"] ?? "Order confirmed";
                                                                                                isLoadingReceived = false;
                                                                                              });
                                  if (success["statusCode"] == 201 && dialogContext.mounted) {
                                    Future.delayed(const Duration(seconds: 2), () {
                                      if (dialogContext.mounted) {
                                        Navigator.of(dialogContext).pop();
                                      }
                                    });
                                  }
                                },
                                borderRadius: BorderRadius.circular(12),
                                child: Center(
                                  child: isLoadingReceived
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                          ),
                                        )
                                      : Text(
                                          'Proceed',
                                          style: GoogleFonts.montserrat(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                                              ),
                                                            ),
                                                          ),
                                                      ),
                                                    ),
                                                  ),
                        ),
                        if (response.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(0xFFE0E0E0),
                                  width: 1.5,
                                ),
                              ),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () => Navigator.of(dialogContext).pop(),
                                  borderRadius: BorderRadius.circular(12),
                                  child: Center(
                                    child: Text(
                                      'Close',
                                      style: GoogleFonts.montserrat(
                                        fontSize: 14,
                                                  fontWeight: FontWeight.w600,
                                        color: const Color(0xff292D32),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showSentDialog(BuildContext context, String? orderId) {
                                                                              bool isLoadingSent = false;
    String response = "";
    
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.5),
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
                                                                              return BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Dialog(
                backgroundColor: Colors.transparent,
                elevation: 0,
                                                                                child: Container(
                  constraints: const BoxConstraints(maxWidth: 400),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                                                                                          child: Column(
                      mainAxisSize: MainAxisSize.min,
                                                                                            children: [
                        // Icon
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: greenColor.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.local_shipping_rounded,
                            size: 40,
                            color: greenColor,
                          ),
                        ),
                        const SizedBox(height: 24),
                        
                        // Title
                        Text(
                          'Confirm Sent',
                          style: GoogleFonts.montserrat(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xff292D32),
                          ),
                                                                                                  textAlign: TextAlign.center,
                                                                                                ),
                        const SizedBox(height: 12),
                        
                        // Message
                        Text(
                          response.isNotEmpty
                              ? response
                              : 'Note: You are prompting this to confirm that you have sent this item',
                          style: GoogleFonts.montserrat(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xff666666),
                            height: 1.5,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 32),
                        
                        // Button
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [greenColor, greenColor.withOpacity(0.8)],
                              ),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: greenColor.withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: isLoadingSent ? null : () async {
                                                                                            setState(() {
                                                                                              isLoadingSent = true;
                                                                                            });
                                  var success = await getOrdersController.confirmOrderSent(orderId, context);
                                                                                              setState(() {
                                    response = success["message"] ?? "Order confirmed";
                                                                                                isLoadingSent = false;
                                                                                              });
                                  if (success["statusCode"] == 201 && dialogContext.mounted) {
                                    Future.delayed(const Duration(seconds: 2), () {
                                      if (dialogContext.mounted) {
                                        Navigator.of(dialogContext).pop();
                                      }
                                    });
                                  }
                                },
                                borderRadius: BorderRadius.circular(12),
                                child: Center(
                                  child: isLoadingSent
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                          ),
                                        )
                                      : Text(
                                          'Proceed',
                                          style: GoogleFonts.montserrat(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                          ),
                                        ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (response.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(0xFFE0E0E0),
                                  width: 1.5,
                                ),
                              ),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () => Navigator.of(dialogContext).pop(),
                                  borderRadius: BorderRadius.circular(12),
                                  child: Center(
                                    child: Text(
                                      'Close',
                                      style: GoogleFonts.montserrat(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xff292D32),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                                                                                ),
                                                                              );
                                                                            },
                                                                          );
                                                                        },
    );
  }
}

class _OrderCard extends StatelessWidget {
  final IncomingOrder.Datum? order;
  final OutgoingOrder.Datum? outgoingOrder;
  final bool isIncoming;
  final VoidCallback? onComplain;
  final VoidCallback? onReceived;
  final VoidCallback? onSent;

  const _OrderCard({
    this.order,
    this.outgoingOrder,
    required this.isIncoming,
    this.onComplain,
    this.onReceived,
    this.onSent,
  });

  @override
  Widget build(BuildContext context) {
    final productName = isIncoming
        ? order?.productName ?? 'N/A'
        : outgoingOrder?.productName ?? 'N/A';
    final productDescription = isIncoming
        ? order?.productDescription ?? ''
        : outgoingOrder?.productDescription ?? '';
    final quantity = isIncoming
        ? order?.quantity ?? 0
        : outgoingOrder?.quantity ?? 0;
    final amount = isIncoming
        ? order?.productAmount ?? 0
        : outgoingOrder?.productAmount ?? 0;
    final status = isIncoming ? order?.status : null;
    final imageUrl = isIncoming
        ? (order?.image?.isNotEmpty == true ? order!.image![0] : null)
        : (outgoingOrder?.image?.isNotEmpty == true
            ? outgoingOrder!.image![0]
            : null);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: CachedNetworkImage(
              imageUrl: imageUrl ?? 'https://via.placeholder.com/100',
              width: 100,
              height: 100,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                width: 100,
                height: 100,
                color: Colors.grey[200],
                child: const Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: greenColor,
                  ),
                ),
              ),
              errorWidget: (context, url, error) => Container(
                width: 100,
                height: 100,
                color: Colors.grey[200],
                child: const Icon(Icons.image_not_supported, color: Colors.grey),
                                                              ),
                                                            ),
                                                          ),
          const SizedBox(width: 16),
          Expanded(
                                            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        productName,
                        style: const TextStyle(
                          fontSize: 16,
                                                    fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (status != null) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: status == "pending"
                              ? Colors.yellow.shade100
                              : Colors.green.shade100,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          status.toUpperCase(),
                                                  style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: status == "pending"
                                ? Colors.yellow.shade800
                                : Colors.green.shade800,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Qty: $quantity',
                  style: const TextStyle(
                                                    fontSize: 14,
                    color: Color(0xff444444),
                  ),
                ),
                if (productDescription.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    productDescription,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xff444444),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 8),
                Text(
                  "NGN $amount",
                  style: const TextStyle(
                    fontSize: 18,
                                                    fontWeight: FontWeight.w600,
                    color: Color(0xff29844B),
                  ),
                ),
                const SizedBox(height: 12),
                if (isIncoming) ...[
                  Row(
                    children: [
                      Expanded(
                        child: TinyButton(
                          title: "Complain",
                          onPressed: onComplain ?? () {},
                          borderColor: true,
                          textColor: Colors.redAccent,
                          isLoading: false,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TinyButton(
                          title: "Received?",
                          onPressed: onReceived ?? () {},
                          borderColor: false,
                          textColor: Colors.white,
                          isLoading: false,
                                                  ),
                                                ),
                                              ],
                                            ),
                ] else ...[
                  TinyButton(
                    title: "Sent order?",
                    onPressed: onSent ?? () {},
                    borderColor: false,
                    textColor: Colors.white,
                    isLoading: false,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
