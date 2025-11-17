import 'dart:convert';
import 'dart:developer';

import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/models/get_order_model.dart' as IncomingOrder;
import '../../data/models/get_outgoing_orders.dart' as OutgoingOrder;
import 'chat_controller.dart';
import '../../data/models/chat_model.dart';

class ChatChannelRef {
  final String channelId;
  final String participantId;

  const ChatChannelRef({
    required this.channelId,
    required this.participantId,
  });
}

class ChatBadgeController extends GetxController {
  static const String _prefsKey = 'chat_last_viewed_map';

  final ChatController chatController =
      Get.isRegistered<ChatController>()
          ? Get.find<ChatController>()
          : Get.put(ChatController(), permanent: true);

  final RxMap<String, DateTime> _lastViewed = <String, DateTime>{}.obs;
  final RxSet<String> _unreadChannels = <String>{}.obs;

  RxSet<String> get unreadChannels => _unreadChannels;
  int get totalUnread => _unreadChannels.length;

  @override
  void onInit() {
    super.onInit();
    _loadLastViewed();
  }

  Future<void> _loadLastViewed() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getString(_prefsKey);
      if (stored != null && stored.isNotEmpty) {
        final rawMap = jsonDecode(stored) as Map<String, dynamic>;
        final mapped = rawMap.map((key, value) {
          final parsed = DateTime.tryParse(value as String? ?? '');
          return MapEntry(key, parsed ?? DateTime.fromMillisecondsSinceEpoch(0));
        });
        _lastViewed.assignAll(mapped);
      }
    } catch (e) {
      log('Error loading chat last viewed timestamps: $e');
    }
  }

  Future<void> _persistLastViewed() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawMap = _lastViewed.map((key, value) =>
          MapEntry(key, value.toIso8601String()));
      await prefs.setString(_prefsKey, jsonEncode(rawMap));
    } catch (e) {
      log('Error saving chat last viewed timestamps: $e');
    }
  }

  Future<void> refreshUnreadStatuses(
    List<ChatChannelRef> channels,
    String currentUserId,
  ) async {
    if (channels.isEmpty || currentUserId.isEmpty) return;

    for (final channel in channels) {
      if (channel.channelId.isEmpty || channel.participantId.isEmpty) continue;
      try {
        final latest = await chatController.fetchLatestMessage(
          channel.participantId,
          channel.channelId,
        );
        _updateChannelUnreadState(
          channelId: channel.channelId,
          latestMessage: latest,
          currentUserId: currentUserId,
        );
      } catch (e) {
        log('Error refreshing chat badge for ${channel.channelId}: $e');
      }
    }
  }

  void _updateChannelUnreadState({
    required String channelId,
    required ChatModel? latestMessage,
    required String currentUserId,
  }) {
    if (latestMessage == null) {
      _unreadChannels.remove(channelId);
      return;
    }

    final latestTime = latestMessage.createdAt ??
        latestMessage.updatedAt ??
        DateTime.fromMillisecondsSinceEpoch(0);
    final lastSeen =
        _lastViewed[channelId] ?? DateTime.fromMillisecondsSinceEpoch(0);
    final isUnread = latestMessage.senderId != currentUserId &&
        latestTime.isAfter(lastSeen);

    if (isUnread) {
      _unreadChannels.add(channelId);
    } else {
      _unreadChannels.remove(channelId);
    }
  }

  Future<void> markChannelAsRead(String channelId) async {
    if (channelId.isEmpty) return;
    _lastViewed[channelId] = DateTime.now();
    _unreadChannels.remove(channelId);
    await _persistLastViewed();
  }

  bool isChannelUnread(String? channelId) {
    if (channelId == null || channelId.isEmpty) return false;
    return _unreadChannels.contains(channelId);
  }

  static List<ChatChannelRef> buildChannelRefs({
    required List<IncomingOrder.Datum> incomingOrders,
    required List<OutgoingOrder.Datum> outgoingOrders,
    required String currentUserId,
  }) {
    final refs = <ChatChannelRef>{};

    for (final order in incomingOrders) {
      final channelId = order.shipbubbleId ?? '';
      final farmerId = order.farmerId ?? '';
      final customerId = order.customerId ?? '';
      final counterpartId =
          currentUserId == customerId ? farmerId : customerId;
      if (channelId.isEmpty || counterpartId.isEmpty) continue;
      refs.add(ChatChannelRef(
        channelId: channelId,
        participantId: counterpartId,
      ));
    }

    for (final order in outgoingOrders) {
      final channelId = order.shipbubbleId ?? '';
      final farmerId = order.farmerId ?? '';
      final customerId = order.customerId ?? '';
      final counterpartId =
          currentUserId == customerId ? farmerId : customerId;
      if (channelId.isEmpty || counterpartId.isEmpty) continue;
      refs.add(ChatChannelRef(
        channelId: channelId,
        participantId: counterpartId,
      ));
    }

    return refs.toList();
  }
}

