import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:gonana/features/controllers/chat/chat_controller.dart';
import 'package:gonana/features/presentation/widgets/widgets.dart';
import '../../../../consts.dart';
import 'package:ably_flutter/ably_flutter.dart' as ably;

import '../../../data/models/chat_model.dart';

class Message {
  final String text;
  final bool isSentByUser;

  Message({required this.text, required this.isSentByUser});
}

class ChatScreen extends StatefulWidget {
  final String recipientId;
  final String userId;
  final String channel;

  const ChatScreen(
      {super.key,
      required this.recipientId,
      required this.channel,
      required this.userId});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late ably.Realtime realtime;
  late ably.RealtimeChannel channel;
  final ChatController chatController = Get.put(ChatController());
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _initializeAbly();
    chatController.fetchMessages(widget.recipientId, widget.channel);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _initializeAbly() async {
    final clientOptions = ably.ClientOptions.fromKey(
        'TN4mVA.lK73pg:mBTlrFoRRyNdX6agI9GbpS83shEtKPLjGPtPY5KsE6E');
    clientOptions.clientId = widget.userId;

    realtime = ably.Realtime(options: clientOptions);
    channel = realtime.channels.get(widget.channel);

    // Enter presence
    channel.presence.enter({'username': widget.userId});

    // Fetch historical messages
    try {
      final result =
          await channel.history(ably.RealtimeHistoryParams(limit: 50));
      for (var message in result.items) {
        if (message.data is Map) {
          final data = Map<String, dynamic>.from(message.data as Map);
          final newMessage = ChatModel.fromJson(data);

          // Only add the message if it doesn't already exist
          if (!chatController.chatModel.any((msg) => msg.id == newMessage.id)) {
            setState(() {
              chatController.chatModel.add(newMessage);
              _scrollToBottom();
            });
          }
        }
      }
    } catch (e) {
      log("Error fetching message history: $e");
    }

    // Subscribe to new messages
    channel.subscribe(name: 'message').listen((ably.Message message) {
      if (message.data is Map) {
        final data = Map<String, dynamic>.from(message.data as Map);
        final newMessage = ChatModel.fromJson(data);

        // Only add the message if it doesn't already exist
        if (!chatController.chatModel.any((msg) => msg.id == newMessage.id)) {
          setState(() {
            chatController.chatModel.add(newMessage);
            _scrollToBottom();
          });
        }
      } else {
        log("Unexpected message data type: ${message.data.runtimeType}");
      }
    });
  }

  _sendMessage(String text) async {
    final success = await chatController.sendMessage(
        recipientId: widget.recipientId,
        channel: widget.channel,
        message: text,
        isUrl: false,
        userId: widget.userId);
    _scrollToBottom();
    if (success != null && success.message != null) {
      _messageController.clear();
    } else {
      log("Failed to send message");
    }
  }

  TextEditingController _messageController = TextEditingController();

  Widget _buildMessageInputField() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      color: Colors.white,
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              onChanged: (value) {
                setState(() {
                  _messageController.text = value;
                });
              },
              decoration: InputDecoration(
                hintText: "Type a message...",
                focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: greenColor)),
                errorBorder:
                    OutlineInputBorder(borderSide: BorderSide(color: redColor)),
                focusedErrorBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: greyColor)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30.0),
                ),
              ),
            ),
          ),
          IconButton(
            icon: Icon(Icons.send,
                color: _messageController.text.isEmpty
                    ? Colors.grey
                    : Colors.green),
            onPressed: () async {
              await _sendMessage(_messageController.text);
            },
          ),
        ],
      ),
    );
  }

  // Scroll to the bottom whenever a new message is added
  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Chat")),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(15.0),
          child: Column(
            children: [
              Expanded(
                child: Obx(() {
                  if (chatController.chatModel.isEmpty) {
                    return Center(child: Text("No messages"));
                  } else {
                    return ListView.builder(
                      padding: const EdgeInsets.all(8.0),
                      controller: _scrollController,
                      itemCount: chatController.chatModel.length,
                      itemBuilder: (context, index) {
                        final messageData = chatController.chatModel[index];
                        final messageText = messageData.message;
                        final isSentByUser = widget.userId ==
                                chatController.chatModel[index].senderId
                            ? true
                            : false;

                        final message = Message(
                          text: messageText ?? "",
                          isSentByUser: isSentByUser,
                        );

                        return _buildMessageBubble(message);
                      },
                    );
                  }
                }),
              ),
              _buildMessageInputField(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMessageBubble(Message message) {
    bool isSentByUser = message.isSentByUser;

    return Align(
      alignment: isSentByUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 8.0),
        padding: const EdgeInsets.all(12.0),
        constraints: BoxConstraints(maxWidth: 250),
        decoration: BoxDecoration(
          color: isSentByUser ? Colors.blueAccent : Colors.grey[300],
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isSentByUser ? 16 : 0),
            bottomRight: Radius.circular(isSentByUser ? 0 : 16),
          ),
        ),
        child: Text(
          message.text,
          style: TextStyle(
            color: isSentByUser ? Colors.white : Colors.black87,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}
