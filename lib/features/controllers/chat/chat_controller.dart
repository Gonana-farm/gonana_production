import 'dart:convert';
import 'dart:developer';

import 'package:get/get.dart';
import 'package:gonana/core/base/base_controller.dart';
import 'package:gonana/features/data/models/chat_model.dart';
import 'package:gonana/features/presentation/widgets/widgets.dart';

import '../../utilities/api_routes.dart';

class ChatController extends BaseController {
  Future<ChatModel?> sendMessage({
    required String recipientId,
    required String channel,
    required String message,
    required String userId,
    bool isUrl = false,
  }) async {
    try {
      var data = {
        'recipientId': recipientId,
        'channel': channel,
        'message': message,
        'isUrl': isUrl,
      };

      var res = await apiRepository.authPost(data, ApiRoute.sendMessage);
      final result = jsonDecode(res.body);

      if (res.statusCode == 201) {
        log("Message sent successfully: $result");

        // Create a ChatModel instance with details of the sent message
        final newMessage = ChatModel(
          id: result['_id'],
          message: message,
          channel: channel,
          isUrl: isUrl,
          receiverId: recipientId,
          senderId: userId,
          createdAt: DateTime.now(),
        );

        // Add the message to chatModel for instant UI update, but avoid duplicates
        // if (!chatModel.any((msg) => msg.id == newMessage.id)) {
        //   chatModel.add(newMessage);
        // }

        return newMessage;
      } else {
        final errorMessage =
            result["message"] ?? "Failed to send message. Please try again.";
        ErrorSnackbar.show(Get.context!, errorMessage);
        log("Failed to send message: $result");
        throw Exception(errorMessage);
      }
    } catch (e, s) {
      log("Send Message Error=> $e");
      log("Send Message Stack=> $s");
      throw Exception(e.toString());
    }
  }

  RxList<ChatModel> chatModel = <ChatModel>[].obs;

  Future<void> fetchMessages(String recipientId, String channelId) async {
    try {
      var res =
          await apiRepository.authGet('api/message/$recipientId/$channelId');
      var response = jsonDecode(res.body);
      log('MessageResponse: $response');

      if (res.statusCode == 200) {
        chatModel.value = chatModelFromJson(res.body);
        log("FetchedMessages: ${chatModel.value}");
      } else {
        log('ErrorFetchingMessages: Invalid status code');
      }
    } catch (e, s) {
      log('ErrorFetchingMessages: $e');
      log('ErrorStackTrace: $s');
    }
  }

  Future<ChatModel?> fetchLatestMessage(
      String recipientId, String channelId) async {
    try {
      var res =
          await apiRepository.authGet('api/message/$recipientId/$channelId');

      if (res.statusCode == 200) {
        final messages = chatModelFromJson(res.body);
        if (messages.isEmpty) return null;
        messages.sort((a, b) {
          final aTime =
              a.createdAt ?? a.updatedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          final bTime =
              b.createdAt ?? b.updatedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          return aTime.compareTo(bTime);
        });
        return messages.last;
      }
    } catch (e, s) {
      log('Error fetching latest message: $e');
      log('ErrorStackTrace latest message: $s');
    }
    return null;
  }
}
