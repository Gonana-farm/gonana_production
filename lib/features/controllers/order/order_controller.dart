import 'dart:convert';
import 'dart:developer';

import 'package:get/get.dart' as getx;
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:gonana/features/controllers/cart/cart_controller.dart';
import 'package:gonana/features/data/models/cart_model.dart';
import 'package:gonana/features/data/models/get_order_model.dart';
import 'package:gonana/features/data/models/get_outgoing_orders.dart';
import 'package:gonana/features/data/models/order_model.dart';

import '../../presentation/widgets/widgets.dart';
import '../../utilities/api_routes.dart';
import '../../utilities/network.dart';
import 'package:gonana/core/services/cache_service.dart';
import 'package:gonana/core/base/base_controller.dart';
import 'dart:convert';

class OrderController extends BaseController {
  final _cacheService = CacheService();
  static const String _cacheKeyIncoming = 'incoming_orders';
  static const String _cacheKeyOutgoing = 'outgoing_orders';
  static const String _openedOrdersKey = 'opened_orders';
  
  String item = "";
  final cartController = Get.find<CartController>();
  Rx<GetOrdersModel> getOrderModel = Rx<GetOrdersModel>(GetOrdersModel());
  Rx<GetOutgoingOrdersModel> getOutGoingOrderModel =
      Rx<GetOutgoingOrdersModel>(GetOutgoingOrdersModel());
  RxInt unopenedCount = 0.obs;

  int incomingLimit = 20;
  int incomingPage = 1;
  bool incomingHasMore = true;
  bool isFetchingIncoming = false;

  int outgoingLimit = 20;
  int outgoingPage = 1;
  bool outgoingHasMore = true;
  bool isFetchingOutgoing = false;

  Future<bool> getOrders({bool forceRefresh = false}) async {
    incomingPage = 1;
    incomingHasMore = true;
    isFetchingIncoming = false;
    try {
      // Check cache first if not forcing refresh
      if (!forceRefresh) {
        final cachedData = await _cacheService.getCache(_cacheKeyIncoming);
        if (cachedData != null) {
          try {
            getOrderModel.value = getOrdersModelFromJson(jsonEncode(cachedData));
            return true;
          } catch (e) {
            log('Error parsing cached orders: $e');
          }
        }
      }

      // Fetch from API
      setLoading(true);
      var responseBody = await NetworkApi().authGetData(
          '${ApiRoute.getIncomingOrders}?limit=$incomingLimit&page=$incomingPage');
      final response = jsonDecode(responseBody.body);
      
      if (responseBody.statusCode == 200) {
        final parsedModel = getOrdersModelFromJson(responseBody.body);
        getOrderModel.value = parsedModel;
        final data = parsedModel.data ?? [];
        if (data.length < incomingLimit) {
          incomingHasMore = false;
        }
        
        // Save to cache
        await _cacheService.saveCache(_cacheKeyIncoming, response);
        
        // Update unopened count
        await _updateUnopenedCount();
        
        setLoading(false);
        log("all orders || $response");
        return true;
      } else {
        setLoading(false);
        return false;
      }
    } catch (e) {
      log('Error fetching orders: $e');
      setLoading(false);
      return false;
    }
  }

  Future<bool> getOutGoingOrders({bool forceRefresh = false}) async {
    outgoingPage = 1;
    outgoingHasMore = true;
    isFetchingOutgoing = false;
    try {
      // Check cache first if not forcing refresh
      if (!forceRefresh) {
        final cachedData = await _cacheService.getCache(_cacheKeyOutgoing);
        if (cachedData != null) {
          try {
            getOutGoingOrderModel.value =
                getOutgoingOrdersModelFromJson(jsonEncode(cachedData));
            return true;
          } catch (e) {
            log('Error parsing cached outgoing orders: $e');
          }
        }
      }

      // Fetch from API
      setLoadingMore(true);
      var responseBody = await NetworkApi().authGetData(
          '${ApiRoute.getOutgoingOrders}?limit=$outgoingLimit&page=$outgoingPage');
      final response = jsonDecode(responseBody.body);
      
      if (responseBody.statusCode == 200) {
        final parsedModel =
            getOutgoingOrdersModelFromJson(responseBody.body);
        getOutGoingOrderModel.value = parsedModel;
        final data = parsedModel.data ?? [];
        if (data.length < outgoingLimit) {
          outgoingHasMore = false;
        }
        
        // Save to cache
        await _cacheService.saveCache(_cacheKeyOutgoing, response);
        
        // Update unopened count
        await _updateUnopenedCount();
        
        setLoadingMore(false);
        log("all orders || $response");
        return true;
      } else {
        setLoadingMore(false);
        return false;
      }
    } catch (e) {
      log('Error fetching outgoing orders: $e');
      setLoadingMore(false);
      return false;
    }
  }

  Future<bool> fetchMoreIncoming() async {
    if (isFetchingIncoming || !incomingHasMore) return false;
    isFetchingIncoming = true;
    incomingPage++;
    try {
      final responseBody = await NetworkApi().authGetData(
          '${ApiRoute.getIncomingOrders}?limit=$incomingLimit&page=$incomingPage');
      if (responseBody.statusCode == 200) {
        final parsedModel = getOrdersModelFromJson(responseBody.body);
        final data = parsedModel.data ?? [];
        if (data.isEmpty) {
          incomingHasMore = false;
        } else {
          getOrderModel.value.data ??= [];
          getOrderModel.value.data!.addAll(data);
          if (data.length < incomingLimit) {
            incomingHasMore = false;
          }
          update();
        }
        isFetchingIncoming = false;
        return true;
      }
    } catch (e) {
      log('fetchMoreIncoming error: $e');
    }
    isFetchingIncoming = false;
    incomingHasMore = false;
    return false;
  }

  Future<bool> fetchMoreOutgoing() async {
    if (isFetchingOutgoing || !outgoingHasMore) return false;
    isFetchingOutgoing = true;
    outgoingPage++;
    try {
      final responseBody = await NetworkApi().authGetData(
          '${ApiRoute.getOutgoingOrders}?limit=$outgoingLimit&page=$outgoingPage');
      if (responseBody.statusCode == 200) {
        final parsedModel =
            getOutgoingOrdersModelFromJson(responseBody.body);
        final data = parsedModel.data ?? [];
        if (data.isEmpty) {
          outgoingHasMore = false;
        } else {
          getOutGoingOrderModel.value.data ??= [];
          getOutGoingOrderModel.value.data!.addAll(data);
          if (data.length < outgoingLimit) {
            outgoingHasMore = false;
          }
          update();
        }
        isFetchingOutgoing = false;
        return true;
      }
    } catch (e) {
      log('fetchMoreOutgoing error: $e');
    }
    isFetchingOutgoing = false;
    outgoingHasMore = false;
    return false;
  }

  Future<Map<String, dynamic>> confirmOrderSent(
      String? productId, context) async {
    var response;
    try {
      var data = {
        'orderId': productId,
      };
      var responseBody =
          await NetworkApi().authPostData(data, ApiRoute.confirmSentOrder);
      response = jsonDecode(responseBody.body);
      // log("added cart items || $responseBody");
      log("order || $response");
      if (responseBody.statusCode == 201) {
        SuccessSnackbar.show(context, "Order confirmation received");
        return response;
      } else {
        ErrorSnackbar.show(context, response["message"]);
        return response;
      }
    } catch (e) {
      print(e);
      return response;
    }
  }

  Future<Map<String, dynamic>> confirmOrderReceived(
      String? productId, context) async {
    var response;
    try {
      var data = {
        'orderId': productId,
      };
      print("data: $data");
      var responseBody =
          await NetworkApi().authPostData(data, ApiRoute.confirmReceivedOrder);
      response = jsonDecode(responseBody.body);
      // log("added cart items || $responseBody");
      log("order || $response");
      if (responseBody.statusCode == 201) {
        SuccessSnackbar.show(context, "Order confirmation received");
        return response;
      } else {
        ErrorSnackbar.show(context, response["message"]);
        return response;
      }
    } catch (e) {
      print(e);
      return response;
    }
  }

  Future<Map<String, dynamic>> complain(String? productId, context) async {
    var response;
    try {
      var data = {
        'orderId': productId,
      };
      var responseBody =
          await NetworkApi().authPostData(data, ApiRoute.confirmReceivedOrder);
      response = jsonDecode(responseBody.body);
      // log("added cart items || $responseBody");
      log("order || $response");
      if (responseBody.statusCode == 201) {
        SuccessSnackbar.show(context, "Order complain received");
        return response;
      } else {
        ErrorSnackbar.show(context, response["message"]);
        return response;
      }
    } catch (e) {
      print(e);
      return response;
    }
  }

  /// Get count of unopened orders
  Future<int> getUnopenedCount() async {
    try {
      final incomingOrders = getOrderModel.value.data ?? [];
      final outgoingOrders = getOutGoingOrderModel.value.data ?? [];
      
      if (incomingOrders.isEmpty && outgoingOrders.isEmpty) return 0;

      final prefs = await SharedPreferences.getInstance();
      final openedIds = prefs.getStringList(_openedOrdersKey) ?? [];

      final unopenedIncoming = incomingOrders.where((order) {
        return !openedIds.contains(order.id);
      }).length;

      final unopenedOutgoing = outgoingOrders.where((order) {
        return !openedIds.contains(order.id);
      }).length;

      return unopenedIncoming + unopenedOutgoing;
    } catch (e) {
      log('Error getting unopened orders count: $e');
      return 0;
    }
  }

  /// Update unopened count reactively
  Future<void> _updateUnopenedCount() async {
    final count = await getUnopenedCount();
    unopenedCount.value = count;
  }

  /// Mark all orders as opened
  Future<void> markAllAsOpened() async {
    try {
      final incomingOrders = getOrderModel.value.data ?? [];
      final outgoingOrders = getOutGoingOrderModel.value.data ?? [];
      
      final prefs = await SharedPreferences.getInstance();
      final openedIds = <String>[];
      
      openedIds.addAll(incomingOrders.map((o) => o.id ?? '').where((id) => id.isNotEmpty));
      openedIds.addAll(outgoingOrders.map((o) => o.id ?? '').where((id) => id.isNotEmpty));
      
      await prefs.setStringList(_openedOrdersKey, openedIds);
      
      // Update unopened count
      await _updateUnopenedCount();
    } catch (e) {
      log('Error marking orders as opened: $e');
    }
  }

  /// Mark a specific order as opened
  Future<void> markAsOpened(String? orderId) async {
    if (orderId == null || orderId.isEmpty) return;
    
    try {
      final prefs = await SharedPreferences.getInstance();
      final openedIds = prefs.getStringList(_openedOrdersKey) ?? [];
      if (!openedIds.contains(orderId)) {
        openedIds.add(orderId);
        await prefs.setStringList(_openedOrdersKey, openedIds);
      }
    } catch (e) {
      log('Error marking order as opened: $e');
    }
  }
//
//   Future<bool> order() async {
//     try {
//       var responseBody =
//           await NetworkApi().authGetData("${ApiRoute.getOrders}/$item");
//       final response = jsonDecode(responseBody.body);
//       orderModel = orderModelFromJson(responseBody);
//       log("item ordered || $responseBody");
//       return true;
//     } catch (e) {
//       print(e);
//       return false;
//     }
//   }
}
