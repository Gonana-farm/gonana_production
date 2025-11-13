// ignore_for_file: unused_local_variable

import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart' as getx;
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:gonana/core/base/base_controller.dart';
import 'package:gonana/core/services/cache_service.dart';
import 'package:gonana/features/data/models/courier_model.dart';
import 'package:gonana/features/data/models/order_model.dart';
import 'package:gonana/features/data/models/succesful_transaction_model.dart';
import 'package:http/http.dart' as http;

import '../../data/models/cart_model.dart';
import '../../presentation/widgets/widgets.dart';
import '../../utilities/api_routes.dart';
import '../../utilities/network.dart';

class CartController extends BaseController {
  final _cacheService = CacheService();
  static const String _cacheKey = 'cart_data';

  Rx<CartModel> cartModel = Rx<CartModel>(CartModel());
  // CartModel? cartModel;
  final RxList<Product> cartProduct = <Product>[].obs;
  final RxList<OrdersModel> orderModel = <OrdersModel>[].obs;

  RxInt quantity = 0.obs;
  RxInt cartItems = 0.obs;
  RxInt totalPrice = 0.obs;
  RxInt selectedItemsCount = 0.obs;
  String item = "";
  var couriers = <CourierModel>[].obs;

  void updateQuantityPerItem(int newQuantity) {
    quantity.value = newQuantity;
    update();
  }

  void clearPrice() {
    totalPrice.value = 0;
    update();
  }

  void updateUnitPerItem(int newQuantity, int index) {
    final products = cartModel.value.products;
    if (products != null && index >= 0 && index < products.length) {
      products[index].unit = newQuantity;
      update();
    }
  }

  void updateCartItems() {
    final products = cartModel.value.products ?? [];
    cartItems.value = products.length;
    update();
  }

  int calculateTotalPrice() {
    for (Product item in cartProduct!) {
      totalPrice += (item.amount! * quantity.value);
    }
    return totalPrice.toInt();
  }

  Future<bool> fetchCart({bool forceRefresh = false}) async {
    try {
      // Check cache first if not forcing refresh

      if (!forceRefresh) {
        final cachedData = await _cacheService.getCache(_cacheKey);
        if (cachedData != null) {
          try {
            final cachedCartModel = cartModelFromJson(jsonEncode(cachedData));
            cartModel.value = cachedCartModel;
            updateCartItems();
            // Force refresh to ensure UI updates
            cartModel.refresh();
            return true;
          } catch (e) {
            log('Error parsing cached cart: $e');
          }
        }
      }
      // Fetch from API
      setLoading(true);
      print("fetchCart: Starting...");
      log('fetchCart: Starting API call to ${ApiRoute.fetchCart}');
      
      http.Response responseBody;
      try {
        print('About to call authGetData...');
        responseBody = await NetworkApi().authGetData(ApiRoute.fetchCart);
        print('authGetData completed!');
        
        print('fetchCart: API Response - Status: ${responseBody.statusCode}');
        print('fetchCart: API Response - Body: ${responseBody.body}');
        log('fetchCart: API Response - Status: ${responseBody.statusCode}');
        log('fetchCart: API Response - Body: ${responseBody.body}');
      } catch (e, stackTrace) {
        print('ERROR in fetchCart API call: $e');
        print('Stack trace: $stackTrace');
        log('ERROR in fetchCart API call: $e');
        setLoading(false);
        return false;
      }
      
      print('Checking status code: ${responseBody.statusCode}');
      if (responseBody.statusCode == 200) {
        print('Status is 200, parsing response...');
        try {
          print('Decoding JSON...');
          final response = jsonDecode(responseBody.body);
          print('JSON decoded successfully');
          print('Response keys: ${response.keys}');
          print('Response success: ${response['success']}');
          print('Response products type: ${response['products']?.runtimeType}');
          print('Response products length: ${(response['products'] as List?)?.length ?? 'null'}');
          log('fetchCart: Parsed JSON response: $response');

          print('Calling cartModelFromJson...');
          final newCartModel = cartModelFromJson(responseBody.body);
          print('cartModelFromJson completed');

          // Log cart contents for debugging
          print('fetchCart: Cart model parsed - Products count: ${newCartModel.products?.length ?? 0}');
          print('fetchCart: Cart success flag: ${newCartModel.success}');
          log('fetchCart: Cart model parsed - Products count: ${newCartModel.products?.length ?? 0}');
          log('fetchCart: Cart success flag: ${newCartModel.success}');

          if (newCartModel.products != null &&
              newCartModel.products!.isNotEmpty) {
            log('fetchCart: Cart products IDs: ${newCartModel.products!.map((p) => p.id ?? 'null').toList()}');
            log('fetchCart: Cart products titles: ${newCartModel.products!.map((p) => p.title ?? 'null').toList()}');
          } else {
            log('fetchCart: Cart is empty or products list is null');
            if (newCartModel.products == null) {
              log('fetchCart: products field is null');
            } else {
              log('fetchCart: products list is empty (length: ${newCartModel.products!.length})');
            }
          }

          // Update the cart model
          cartModel.value = newCartModel;
          updateCartItems();

          log('fetchCart: Cart model updated, cartItems count: ${cartItems.value}');

          // Save to cache
          await _cacheService.saveCache(_cacheKey, response);

          setLoading(false);
          // Force update to trigger reactive rebuilds
          cartModel.refresh();
          log('fetchCart: Completed successfully');
          return true;
        } catch (e, stackTrace) {
          print('ERROR in fetchCart parsing: $e');
          print('Stack trace: $stackTrace');
          print('Response body that failed: ${responseBody.body}');
          log('fetchCart: Error parsing cart response: $e');
          log('fetchCart: Stack trace: $stackTrace');
          log('fetchCart: Response body: ${responseBody.body}');
          setLoading(false);
          return false;
        }
      } else {
        log('fetchCart: Failed to fetch cart - Status: ${responseBody.statusCode}, Body: ${responseBody.body}');
        setLoading(false);
        return false;
      }
    } catch (e) {
      log('Error fetching cart: $e');
      setLoading(false);
      return false;
    }
  }
  // Future<bool> fetchCartItem() async {
  //   try {
  //     var responseBody =
  //         await NetworkApi().authGetData("${ApiRoute.fetchCartItem}/$item");
  //     final response = jsonDecode(responseBody.body);
  //     cartModel = cartModelFromJson(responseBody);
  //     log("cart item || $responseBody");
  //     return true;
  //   } catch (e) {
  //     print(e);
  //     return false;
  //   }
  // }

  Future<bool> addToCart(String? productId, BuildContext context) async {
    print('=== addToCart CALLED ===');
    print('productId: $productId');
    print('context mounted: ${context.mounted}');
    
    if (productId == null || productId.isEmpty) {
      print('ERROR: productId is null or empty');
      log('addToCart: productId is null or empty');
      if (context.mounted) {
        ErrorSnackbar.show(context, 'Invalid product ID');
      }
      return false;
    }
    
    try {
      print('Setting submitting to true...');
      setSubmitting(true);
      print('addToCart: Starting - productId=$productId');
      log('addToCart: Starting - productId=$productId');

      var data = {
        'product_id': productId,
      };
      print('Making API call to addToCart...');
      print('Data: $data');
      print('Route: ${ApiRoute.addToCart}');
      
      var responseBody =
          await NetworkApi().authPostData(data, ApiRoute.addToCart);
      
      print('API call completed!');
      print("addToCart API Response - Status: ${responseBody.statusCode}");
      print("addToCart API Response - Body: ${responseBody.body}");
      log("addToCart API Response - Status: ${responseBody.statusCode}");
      log("addToCart API Response - Body: ${responseBody.body}");

      print('Parsing JSON response...');
      var response = jsonDecode(responseBody.body);
      print("addToCart Parsed Response: $response");
      log("addToCart Parsed Response: $response");
      
      final responseMessage =
          response['message']?.toString().toLowerCase() ?? '';
      final isAlreadyAdded = responseMessage.contains('already') ||
          responseMessage.contains('exist');
      
      print('isAlreadyAdded: $isAlreadyAdded');
      print('Status code check: ${responseBody.statusCode == 201 || responseBody.statusCode == 200 || isAlreadyAdded}');
      
      // Handle success cases (200, 201) or "already added" cases
      if (responseBody.statusCode == 201 ||
          responseBody.statusCode == 200 ||
          isAlreadyAdded) {
        print('addToCart: API call successful, refreshing cart...');
        log('addToCart: API call successful, refreshing cart...');
        
        // Always refresh cart to show current state, even if already added
        print('Force refreshing cache...');
        await _cacheService.forceRefresh(_cacheKey);
        print('Fetching cart...');
        final cartFetched = await fetchCart(forceRefresh: true);
        
        print('addToCart: Cart fetch result: $cartFetched');
        print('addToCart: Cart products count after fetch: ${cartModel.value.products?.length ?? 0}');
        log('addToCart: Cart fetch result: $cartFetched');
        log('addToCart: Cart products count after fetch: ${cartModel.value.products?.length ?? 0}');

        if (context.mounted) {
          if (isAlreadyAdded) {
            SuccessSnackbar.show(
                context, response['message'] ?? "Item is already in cart");
          } else {
            SuccessSnackbar.show(context, "Item added to cart");
          }
        }
        setSubmitting(false);
        log('addToCart: Success (already added: $isAlreadyAdded)');
        return true;
      } else {
        log('addToCart: API returned error status, but still refreshing cart...');

        // For other errors, still refresh cart to show current state
        await _cacheService.forceRefresh(_cacheKey);
        final cartFetched = await fetchCart(forceRefresh: true);

        log('addToCart: Cart fetch result after error: $cartFetched');
        log('addToCart: Cart products count after error fetch: ${cartModel.value.products?.length ?? 0}');

        final errorMessage =
            response['message'] ?? 'Failed to add item to cart';
        log('addToCart: Failed - $errorMessage');
        if (context.mounted) {
          ErrorSnackbar.show(context, errorMessage);
        }
        setSubmitting(false);
        return false;
      }
    } catch (e, stackTrace) {
      log('Error adding to cart: $e');
      log('Stack trace: $stackTrace');
      if (context.mounted) {
        ErrorSnackbar.show(
            context, 'Failed to add item to cart. Please try again.');
      }
      setSubmitting(false);
      return false;
    }
  }

  Future<bool> removeItem(String? productId) async {
    try {
      setSubmitting(true);
      var data = {
        'product_id': productId,
      };
      var responseBody =
          await NetworkApi().deleteData(data, ApiRoute.addToCart);
      var response = jsonDecode(responseBody.body);
      log("remove cart items response || $response");

      if (responseBody.statusCode == 200 || responseBody.statusCode == 204) {
        // Clear cache and refresh cart
        await _cacheService.forceRefresh(_cacheKey);
        await fetchCart(forceRefresh: true);
        setSubmitting(false);
        return true;
      } else {
        setSubmitting(false);
        return false;
      }
    } catch (e) {
      log('Error removing item: $e');
      setSubmitting(false);
      return false;
    }
  }

  Future<bool> updateQuantity() async {
    int? quantity;
    try {
      var data = {'quantity': quantity};
      var responseBody = await NetworkApi()
          .putData(data, "${ApiRoute.updateCart}$item/update-price");
      var response = jsonDecode(responseBody.body);
      log("quantity updated || ${responseBody.body}");
      return true;
    } catch (e) {
      print(e);
      return false;
    }
  }

  // Future<bool> placeOrder() async {
  //   String? image;
  //   String? product_name;
  //   String? product_id;
  //   int? quantity;
  //   double? amount;
  //   double? sum_total;
  //   String? payment_method;
  //   String? payment_url;
  //   String? payment_status;
  //   String? status;
  //   String? created_at;
  //   String? updated_at;
  //   try {
  //     var data = {
  //       'productName': product_name,
  //       'productId': product_id,
  //       'quantity': quantity,
  //       'amount': amount,
  //       'sumTotal': sum_total,
  //       'paymentMethod': payment_method,
  //       'paymentUrl': payment_url,
  //       'paymentStatus': payment_status,
  //       'status': status,
  //       'createAt': created_at,
  //       'updatedAt': updated_at,
  //     };
  //     FormData formData;
  //     MultipartFile productImage;
  //     if (image!.isNotEmpty) {
  //       productImage = await MultipartFile.fromFile(
  //         image!,
  //         filename: '${image}',
  //       );
  //
  //       formData = FormData.fromMap(data..addAll({"image": productImage}));
  //       var responseBody = await NetworkApi().authPostData(
  //           data, ApiRoute.placeOrder,
  //           multimediaRequest: formData);
  //       var response = jsonDecode(responseBody);
  //       log("order placed || $responseBody");
  //       return true;
  //     } else {
  //       var data = {
  //         'image': image,
  //         'productName': product_name,
  //         'productId': product_id,
  //         'quantity': quantity,
  //         'amount': amount,
  //         'sumTotal': sum_total,
  //         'paymentMethod': payment_method,
  //         'paymentUrl': payment_url,
  //         'paymentStatus': payment_status,
  //         'status': status,
  //         'createAt': created_at,
  //         'updatedAt': updated_at,
  //       };
  //       var responseBody =
  //           await NetworkApi().authPostData(data, ApiRoute.placeOrder);
  //       var response = jsonDecode(responseBody);
  //       log("order placed || $responseBody");
  //       return true;
  //     }
  //   } catch (e) {
  //     print(e);
  //     return false;
  //   }
  // }

  SuccesfullTransactionModel? succesfullTransactionModel;
  Future<bool> getRates(
      List<Order> order, String serviceCode, var context) async {
    try {
      var data = {"orders": order, "service_code": serviceCode};
      for (var item in order) {
        print('Order ID: ${item.id}');
        print('Units: ${item.units}');
      }
      var res = await NetworkApi().authPostData(data, ApiRoute.getRates);
      var response = jsonDecode(res.body);
      print("got here");
      // log('Message: $response');
      log('status code: ${res.statusCode}');
      if (res.statusCode == 201) {
        succesfullTransactionModel =
            succesfullTransactionModelFromJson(res.body);
        log('Message: $response');
        SuccessSnackbar.show(context, "successful");
        return true;
      } else {
        ErrorSnackbar.show(context, response["message"]);
        return false;
      }
    } catch (e, s) {
      log("checkOut Error=> $e");
      log("checkOut Stack=> $s");
    }
    return false;
  }

  Future<bool> placeOrder(
      List<Order> order, String serviceCode, var context) async {
    try {
      var data = {"orders": order, "service_code": serviceCode};
      log("data: $data");
      for (var item in order) {
        print('Order ID: ${item.id}');
        print('Units: ${item.units}');
      }
      var res = await NetworkApi().authPostData(data, ApiRoute.placeOrder);
      var response = jsonDecode(res.body);
      print("got here");
      log('Message: $response');
      log('status code: ${res.statusCode}');
      if (res.statusCode == 201) {
        SuccessSnackbar.show(context, "Successful");
        return true;
      } else {
        ErrorSnackbar.show(context, response["message"]);
        return false;
      }
    } catch (e, s) {
      log("checkOut Error=> $e");
      log("checkOut Stack=> $s");
      return false;
    }
  }

  Future<bool> buyValidateProduct(String address, var context) async {
    try {
      var data = {'address': address};
      var res =
          await NetworkApi().authPostData(data, ApiRoute.validateUserAddress);
      final result = jsonDecode(res.body);
      if (res.statusCode == 201) {
        log('statcode: ${res.statusCode}');
        log('rezz: $result');
        return true;
      } else {
        log('rezzzz: $result');
        ErrorSnackbar.show(context, result['message']);
        return false;
      }
    } catch (e, s) {
      log("vaalidate Error=> $e");
      log("vaalidate Stack=> $s");
      return false;
    }
  }

  Future<bool> validateAddress(String address, var context) async {
    try {
      var data = {'address': address};
      var res = await NetworkApi().authPostData(data, ApiRoute.validateAddress);
      final result = jsonDecode(res.body);
      if (res.statusCode == 201) {
        log('statcode: ${res.statusCode}');
        log('rezz: $result');
        return true;
      } else {
        log('rezzzz: $result');
        ErrorSnackbar.show(context, result['message']);
        return false;
      }
    } catch (e, s) {
      log("vaalidate Error=> $e");
      log("vaalidate Stack=> $s");
      return false;
    }
  }

  Future<bool> updateAddress(String address, var context) async {
    try {
      var data = {'address': address};
      var res = await NetworkApi().patch(data, ApiRoute.updateAddress);
      final result = jsonDecode(res.body);
      if (res.statusCode == 200) {
        log('statcode: ${res.statusCode}');
        log('rezz: $result');
        return true;
      } else {
        log('rezzzz: $result');
        ErrorSnackbar.show(context, result['message']);
        return false;
      }
    } catch (e, s) {
      log("vaalidate Error=> $e");
      log("vaalidate Stack=> $s");
      return false;
    }
  }

  CourierModel? courierModel;
  Future<bool> fetchActiveCourier() async {
    try {
      var res = await NetworkApi().authGetData(ApiRoute.fetchCourier);
      final result = jsonDecode(res.body);
      //courierModel = courierModelFromJson(res.body);
      if (res.statusCode == 200) {
        log("Couriers: $result");
        courierModel = courierModelFromJson(res.body);
        update();
        return true;
      } else {
        log("Fail Couriers: $result");
        update();
        return false;
      }
    } catch (e, s) {
      log("fetchActiveCourier Error=> $e");
      log("fetchActiveCourier Stack=> $s");
      update();
      return false;
    }
  }
}
