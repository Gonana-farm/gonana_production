import 'dart:convert';
import 'dart:developer';

import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:gonana/core/services/cache_service.dart';
import 'package:gonana/core/base/base_controller.dart';

import '../../data/models/notification_model.dart';
import '../../utilities/api_routes.dart';
import '../../utilities/network.dart';

class NotificationController extends BaseController {
  final _cacheService = CacheService();
  static const String _cacheKey = 'notifications_data';
  static const String _openedNotificationsKey = 'opened_notifications';
  Future<bool> registerPlayerId(String id) async {
    try {
      var data = {'id': id};
      var res =
          await NetworkApi().authPostData(data, ApiRoute.registerPlayerId);
      final result = jsonDecode(res.body);
      if (res.statusCode == 201) {
        log('$result');
        log("Success ${res.statusCode}");
        return true;
      } else {
        log("Failed ${res.statusCode}");
        print(result['message']);
        return false;
      }
    } catch (e) {
      log("Register error Error=> $e");
      return false;
    }
  }

  Rx<NotificationModel> notificationModel =
      Rx<NotificationModel>(NotificationModel());
  RxInt unopenedCount = 0.obs;
      
  Future<bool> fetchNotification({bool forceRefresh = false}) async {
    try {
      // Check cache first if not forcing refresh
      if (!forceRefresh) {
        final cachedData = await _cacheService.getCache(_cacheKey);
        if (cachedData != null) {
          try {
            notificationModel.value = notificationModelFromJson(jsonEncode(cachedData));
            return true;
          } catch (e) {
            log('Error parsing cached notifications: $e');
          }
        }
      }

      // Fetch from API
      setLoading(true);
      var responseBody =
          await NetworkApi().authGetData(ApiRoute.fetchNotifications);
      final response = jsonDecode(responseBody.body);
      
      if (responseBody.statusCode == 200) {
        notificationModel.value = notificationModelFromJson(responseBody.body);
        
        // Save to cache
        await _cacheService.saveCache(_cacheKey, response);
        
        // Update unopened count
        await _updateUnopenedCount();
        
        setLoading(false);
        log("notifications fetched || $response");
        return true;
      } else {
        setLoading(false);
        return false;
      }
    } catch (e) {
      log('Error fetching notifications: $e');
      setLoading(false);
      return false;
    }
  }

  /// Get count of unopened notifications
  Future<int> getUnopenedCount() async {
    try {
      final notifications = notificationModel.value.data ?? [];
      if (notifications.isEmpty) return 0;

      final prefs = await SharedPreferences.getInstance();
      final openedIds = prefs.getStringList(_openedNotificationsKey) ?? [];

      final unopenedCount = notifications.where((notification) {
        return !openedIds.contains(notification.id);
      }).length;

      return unopenedCount;
    } catch (e) {
      log('Error getting unopened notifications count: $e');
      return 0;
    }
  }

  /// Update unopened count reactively
  Future<void> _updateUnopenedCount() async {
    final count = await getUnopenedCount();
    unopenedCount.value = count;
  }

  /// Mark all notifications as opened
  Future<void> markAllAsOpened() async {
    try {
      final notifications = notificationModel.value.data ?? [];
      if (notifications.isEmpty) return;

      final prefs = await SharedPreferences.getInstance();
      final openedIds = notifications.map((n) => n.id ?? '').where((id) => id.isNotEmpty).toList();
      await prefs.setStringList(_openedNotificationsKey, openedIds);
      
      // Update unopened count
      await _updateUnopenedCount();
    } catch (e) {
      log('Error marking notifications as opened: $e');
    }
  }

  /// Mark a specific notification as opened
  Future<void> markAsOpened(String? notificationId) async {
    if (notificationId == null || notificationId.isEmpty) return;
    
    try {
      final prefs = await SharedPreferences.getInstance();
      final openedIds = prefs.getStringList(_openedNotificationsKey) ?? [];
      if (!openedIds.contains(notificationId)) {
        openedIds.add(notificationId);
        await prefs.setStringList(_openedNotificationsKey, openedIds);
        
        // Update unopened count
        await _updateUnopenedCount();
      }
    } catch (e) {
      log('Error marking notification as opened: $e');
    }
  }
}
