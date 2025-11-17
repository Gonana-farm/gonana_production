import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:gonana/features/controllers/market/market_controllers.dart';
import 'package:gonana/features/controllers/cart/cart_controller.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../consts.dart';
import '../../../../core/utils/pagination_manager.dart';
import '../../../../core/widgets/cached_image.dart';
import '../../../../core/widgets/cart_badge_icon.dart';
import '../../../../core/widgets/debounced_search.dart';
import '../../../../core/widgets/loading_button.dart';
import '../../../../core/widgets/pull_to_refresh.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../widgets/search_page.dart';
import '../../widgets/widgets.dart';
import '../feeds/user_store.dart';
import 'cart_page.dart';
import 'hot_deals_item.dart';

class HotDealsPage extends StatefulWidget {
  const HotDealsPage({Key? key}) : super(key: key);

  @override
  State<HotDealsPage> createState() => _HotDealsPageState();
}

class _HotDealsPageState extends State<HotDealsPage> {
  final TextEditingController _searchController = TextEditingController();
  final ProductController marketController = Get.find<ProductController>();
  final ScrollController scrollController = ScrollController();
  PaginationManager? _paginationManager;

  String get searchItem => _searchController.text;

  bool loading = false;
  bool hasMore = true;

  @override
  void initState() {
    super.initState();
    if (marketController.discountMarketModel == null) {
      marketController.fetchDiscountedProducts();
    }

    _paginationManager = PaginationManager(
      controller: scrollController,
      onLoadMore: getMoreData,
      canLoadMore: () => hasMore,
      isLoading: () => loading,
    )..attach();
  }

  @override
  void dispose() {
    _paginationManager?.detach();
    _searchController.dispose();
    scrollController.dispose();
    super.dispose();
  }
  
  Future<void> getMoreData() async {
    if (loading || !hasMore) return;
    
    setState(() {
      loading = true;
    });
    
    try {
      final currentLength = marketController.discountMarketModel?.data?.length ?? 0;
      await marketController.fetchMoreDiscountedProducts();
      final newLength = marketController.discountMarketModel?.data?.length ?? 0;
      
      // Check if we got more data
      if (newLength == currentLength) {
        hasMore = false;
      }
    } catch (e) {
      debugPrint("Error loading more hot deals: $e");
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF1F1F1),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xff292D32)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Hot Deals',
          style: GoogleFonts.montserrat(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: const Color(0xff292D32),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: CartBadgeIcon(
              onTap: () => Get.to(() => CartPage()),
            ),
          ),
        ],
      ),
      body: GetBuilder<ProductController>(
        builder: (controller) {
          final products = controller.discountMarketModel?.data ?? [];
          final isLoading = controller.isLoading.value;
          final isEmpty = products.isEmpty && !isLoading;

        return ThemedRefreshIndicator(
          onRefresh: () async {
            if (mounted) {
              setState(() {
                hasMore = true;
                loading = false;
              });
            }
            await marketController.fetchDiscountedProducts(forceRefresh: true);
          },
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DebouncedSearchWidget(
                      controller: _searchController,
                      onSearch: (query) {
                        // Search functionality can be added here if needed
                      },
                      hintText: "Search hot deals...",
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "Limited Time Offers",
                      style: GoogleFonts.montserrat(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xff292D32),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "These are rare deals, buy them quick before they're gone.",
                      style: GoogleFonts.montserrat(
                        fontSize: 14,
                        color: const Color(0xff666666),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: isEmpty
                    ? const EmptyState(
                        icon: Icons.local_offer_outlined,
                        title: 'No Hot Deals',
                        subtitle: 'Check back later for amazing deals!',
                      )
                    : ListView.builder(
                        controller: scrollController,
                        padding: const EdgeInsets.symmetric(horizontal: 20.0),
                        itemCount: products.length,
                        itemBuilder: (context, index) {
                          return Column(
                            children: [
                              HotDealsCard(index: index),
                              if (index < products.length - 1)
                                const Divider(
                                  thickness: 1,
                                  color: Color(0xFFE0E0E0),
                                  height: 24,
                                ),
                            ],
                          );
                        },
                      ),
              ),
              if (loading)
                const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: SizedBox(
                    height: 30,
                    width: 30,
                    child: CircularProgressIndicator(
                      color: greenColor,
                    ),
                  ),
                ),
            ],
          ),
        );
        },
      ),
    );
  }
}
// ProductController productController = Get.put(ProductController());

class HotDealsCard extends StatefulWidget {
  final int index;
  const HotDealsCard({
    super.key,
    required this.index,
  });

  @override
  State<HotDealsCard> createState() => _HotDealsCardState();
}

class _HotDealsCardState extends State<HotDealsCard> {
  final marketController = Get.find<ProductController>();
  final cartController = Get.find<CartController>();
  bool _isAddingToCart = false;

  @override
  Widget build(BuildContext context) {
    final product = marketController.discountMarketModel?.data?[widget.index];
    if (product == null) return const SizedBox.shrink();

    return InkWell(
      onTap: () {
        Get.to(() => HotDealsItem(
              productModel: product,
              index: widget.index,
            ));
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8.0),
        padding: const EdgeInsets.all(12.0),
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
            // Product Image
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Container(
                width: 120,
                height: 120,
                color: Colors.grey[200],
                child: product.images != null && product.images!.isNotEmpty
                    ? CachedImage(
                        imageUrl: product.images![0],
                        width: 120,
                        height: 120,
                        fit: BoxFit.cover,
                        borderRadius: 10,
                      )
                    : const Icon(Icons.image, size: 40, color: Colors.grey),
              ),
            ),
            const SizedBox(width: 16),
            // Product Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.title ?? 'Untitled',
                    style: GoogleFonts.montserrat(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xff292D32),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  if (product.body != null && product.body!.isNotEmpty)
                    Text(
                      product.body!,
                      style: GoogleFonts.montserrat(
                        fontSize: 12,
                        color: const Color(0xff666666),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "NGN ${product.amount ?? 0}",
                            style: GoogleFonts.montserrat(
                              fontSize: 18,
                              color: greenColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            "\$ ${product.usd_price ?? 0}",
                            style: GoogleFonts.montserrat(
                              fontSize: 14,
                              color: greenColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  FutureBuilder<String?>(
                    future: marketController.discountedProductAddress(widget.index),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        );
                      }
                      return Text(
                        snapshot.data ?? "Location unavailable",
                        style: GoogleFonts.montserrat(
                          fontSize: 12,
                          color: const Color(0xff666666),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  LoadingSmallButton(
                    title: 'Add to Cart',
                    onPressed: _isAddingToCart ? null : () async {
                      final productId = product.datumId ?? product.id;
                      if (productId != null) {
                        setState(() {
                          _isAddingToCart = true;
                        });
                        try {
                          await cartController.addToCart(productId, context);
                        } finally {
                          if (mounted) {
                            setState(() {
                              _isAddingToCart = false;
                            });
                          }
                        }
                      }
                    },
                    isLoading: _isAddingToCart,
                    backgroundColor: greenColor,
                    textColor: Colors.white,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
