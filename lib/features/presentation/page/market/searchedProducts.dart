import "package:flutter/material.dart";
import 'package:get/get.dart';
import "package:gonana/consts.dart";
import "package:gonana/core/widgets/cached_image.dart";
import "package:gonana/core/widgets/empty_state.dart";
import "package:gonana/core/widgets/loading_button.dart";
import "package:gonana/features/controllers/cart/cart_controller.dart";
import "package:gonana/features/controllers/market/market_controllers.dart";
import "package:gonana/features/data/models/searched_model.dart";
import "package:gonana/features/data/models/post_model.dart" as PostModel;
import "package:gonana/features/presentation/widgets/widgets.dart";
import "package:google_fonts/google_fonts.dart";

import "../feeds/user_store.dart";
import "buy_now.dart";

class AllSearchedProducts extends StatefulWidget {
  final List<SearchProduct> searchResults;
  const AllSearchedProducts({super.key, required this.searchResults});

  @override
  State<AllSearchedProducts> createState() => _AllSearchedProductsState();
}

class _AllSearchedProductsState extends State<AllSearchedProducts> {
  ProductController marketController = Get.find<ProductController>();
  final CartController cartController = Get.find<CartController>();

  @override
  Widget build(BuildContext context) {
    final arguments = Get.arguments ?? {};
    final String searchQuery = arguments["searchQuery"] ?? "";
    final List<SearchProduct> searchResults = widget.searchResults;

    return Scaffold(
        backgroundColor: const Color(0xffF1F1F1),
        appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xff292D32)),
              onPressed: () {
                Get.back();
                marketController.clearList();
              },
        ),
        title: Text(
          'Search Results',
          style: GoogleFonts.montserrat(
            color: const Color(0xff292D32),
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
        body: SafeArea(
        child: searchResults.isEmpty
            ? EmptySearchState()
            : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20.0, vertical: 16.0),
                    child: Text(
                      "Results for: \"$searchQuery\"",
                      style: GoogleFonts.montserrat(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: darkGreyColor,
                      ),
                    ),
                  ),
                  Expanded(
                        child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                            itemCount: searchResults.length,
                            itemBuilder: (context, index) {
                        final product = searchResults[index];
                        return _SearchProductCard(
                          product: product,
                          index: index,
                        );
                      },
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _SearchProductCard extends StatelessWidget {
  final SearchProduct product;
  final int index;

  const _SearchProductCard({
    required this.product,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final cartController = Get.find<CartController>();
    final imageUrl = product.images != null && product.images!.isNotEmpty
        ? product.images![0]
        : null;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            // Convert SearchProduct to Datum format for BuyNowPage
            final datum = _convertSearchProductToDatum(product);
            Get.to(() => BuyNowPage(
              productModel: datum,
              index: index, // Use the search result index
            ));
          },
          borderRadius: BorderRadius.circular(12),
                                    child: Padding(
            padding: const EdgeInsets.all(12.0),
                                      child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                // Product Image
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: CachedImage(
                    imageUrl: imageUrl,
                    width: 100,
                    height: 100,
                    fit: BoxFit.cover,
                    borderRadius: 8,
                  ),
                ),
                const SizedBox(width: 12),
                // Product Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                        product.title ?? "N/A",
                        style: GoogleFonts.montserrat(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: darkColor,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      if (product.body != null && product.body!.isNotEmpty) ...[
                                              Text(
                          product.body!,
                          style: GoogleFonts.montserrat(
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            color: darkGreyColor,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                      ],
                                              Text(
                        "₦${product.amount ?? 0}",
                        style: GoogleFonts.montserrat(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: greenColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Add to Cart Button
                      Obx(() {
                        final isSubmitting = cartController.isSubmitting.value;
                        return LoadingSmallButton(
                          title: 'Add to Cart',
                                            onPressed: () async {
                            print('=== BUTTON PRESSED ===');
                            try {
                              // Use productId (product ID) as that's what the API expects
                              // product.id is the post ID, product.productId is the product ID
                              final productId = product.productId ?? product.id;
                              print('Product ID extracted: $productId');
                              
                              if (productId == null || productId.isEmpty) {
                                print('ERROR: Product ID is missing');
                                ErrorSnackbar.show(
                                    context, "Product ID is missing");
                                return;
                              }
                              
                              // Debug log
                              print('Calling addToCart with productId=$productId');
                              
                              final success = await cartController.addToCart(
                                productId,
                                context,
                              );
                              
                              print('Add to cart result: $success');
                              // fetchCart is already called in addToCart
                              // No need to call it again
                            } catch (e, stackTrace) {
                              print('ERROR in onPressed: $e');
                              print('Stack trace: $stackTrace');
                            }
                          },
                          isLoading: isSubmitting,
                          isEnabled: !isSubmitting && 
                                    ((product.productId != null && product.productId!.isNotEmpty) ||
                                     (product.id != null && product.id!.isNotEmpty)),
                          backgroundColor: greenColor,
                          textColor: Colors.white,
                          width: double.infinity,
                          height: 36,
                        );
                      }),
                    ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
        ),
      ),
    );
  }

  /// Convert SearchProduct to Datum format for BuyNowPage
  PostModel.Datum _convertSearchProductToDatum(SearchProduct searchProduct) {
    // Convert address list
    List<PostModel.Address>? convertedAddresses;
    if (searchProduct.address != null && searchProduct.address!.isNotEmpty) {
      convertedAddresses = searchProduct.address!.map((a) {
        return PostModel.Address(
          address: a.address,
          code: a.code,
        );
      }).toList();
    }

    // Convert location
    PostModel.Location? convertedLocation;
    if (searchProduct.location != null) {
      convertedLocation = PostModel.Location(
        type: searchProduct.location!.type,
        coordinates: searchProduct.location!.coordinates,
      );
    }

    final product = PostModel.Product(
      id: searchProduct.id,
      selfShipping: searchProduct.selfShipping,
      address: convertedAddresses,
      location: convertedLocation,
      categories: searchProduct.categories,
      weight: searchProduct.weight,
      quantity: searchProduct.quantity,
      amount: searchProduct.amount,
      tags: searchProduct.tags,
      body: searchProduct.body,
      images: searchProduct.images,
      title: searchProduct.title,
      type: searchProduct.type,
      publisherId: searchProduct.publisherId,
      createdAt: searchProduct.createdAt,
      updatedAt: searchProduct.updatedAt,
      v: searchProduct.v,
      productId: searchProduct.productId,
    );

    return PostModel.Datum(
      product: product,
      ownerId: null,
      ownerPhoto: null,
      ownerName: null,
    );
  }
}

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

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              InkWell(
                onTap: () {
                  // Navigator.pushNamed(context, PageConst.checkoutPage);
                },
                child: Container(
                  width: 115,
                  height: 103,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    // image: const DecorationImage(
                    //   image: AssetImage('assets/images/image 4.png'),
                    //   fit: BoxFit.cover,
                    // ),
                  ),
                  child: marketController.discountMarketModel!.data != null &&
                          widget.index >= 0 &&
                          widget.index <
                              marketController
                                  .discountMarketModel!.data!.length &&
                          marketController.discountMarketModel!
                                  .data![widget.index].images !=
                              null &&
                          marketController.discountMarketModel!
                              .data![widget.index].images!.isNotEmpty
                      ? CachedImage(
                          imageUrl: marketController.discountMarketModel!.data![widget.index].images![0],
                            fit: BoxFit.cover,
                        )
                      : Container(),
                ),
              ),
            ],
          ),
          sizeHor(15.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${marketController.discountMarketModel!.data![widget.index].body}',
                  style: const TextStyle(color: darkColor),
                ),
                sizeVer(10),
                Text(
                  "${marketController.discountMarketModel!.data![widget.index].amount}",
                  style: const TextStyle(
                      fontSize: 20,
                      color: greenColor,
                      fontWeight: FontWeight.w600),
                ),
                sizeVer(4.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Container(
                          child: FutureBuilder<String?>(
                            future: marketController
                                .discountedProductAddress(widget.index),
                            builder: (BuildContext context,
                                AsyncSnapshot<String?> snapshot) {
                              if (snapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return const CircularProgressIndicator();
                              } else if (snapshot.hasError) {
                                return Text("Error: ${snapshot.error}",
                                    style: const TextStyle(
                                        color: Color(0xff000000),
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700));
                              } else {
                                return Text(
                                  snapshot.data ?? "",
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.black,
                                    fontSize: 14,
                                    fontFamily: 'Proxima Nova',
                                    fontWeight: FontWeight.w400,
                                    height: 0.92,
                                  ),
                                );
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                    Container(
                      height: 60,
                      width: MediaQuery.of(context).size.width * 0.2,
                      child: ElevatedButton(
                        onPressed: () async {
                          bool created = false;
                          // Use datumId (the 'id' from API) not id (_id)
                          final product = marketController.discountMarketModel!.data![widget.index];
                          final productId = product.datumId ?? product.id;
                          created = await cartController.addToCart(productId, context);
                          if (created) {
                            await cartController.fetchCart();
                            SuccessSnackbar.show(context, "Item added to cart");
                            cartController.updateCartItems();
                          }
                        },
                        style: ButtonStyle(
                          backgroundColor:
                              MaterialStateProperty.all<Color>(greenColor),
                          foregroundColor:
                              MaterialStateProperty.all<Color>(primaryColor),
                        ),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 13.0),
                          child: Text('Add to cart'),
                        ),
                      ),
                    )
                  ],
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}
