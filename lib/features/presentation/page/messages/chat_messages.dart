import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../../consts.dart';
import '../../../controllers/chat/chat_badge_controller.dart';
import '../../../controllers/chat/chat_controller.dart';
import '../../../data/models/chat_model.dart';
import '../../widgets/widgets.dart';

class Message {
  final String id;
  final String text;
  final bool isSentByUser;
  final DateTime? timestamp;
  final bool isPending;
  final bool isFailed;

  Message({
    required this.id,
    required this.text,
    required this.isSentByUser,
    this.timestamp,
    this.isPending = false,
    this.isFailed = false,
  });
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
  final ChatController chatController = Get.isRegistered<ChatController>()
      ? Get.find<ChatController>()
      : Get.put(ChatController(), permanent: true);
  final ChatBadgeController chatBadgeController =
      Get.isRegistered<ChatBadgeController>()
          ? Get.find<ChatBadgeController>()
          : Get.put(ChatBadgeController(), permanent: true);
  late ScrollController _scrollController;
  Timer? _refreshTimer;
  bool _isSending = false;
  bool _isLoadingHistory = false;
  final Set<String> _pendingMessageIds = {};
  final Set<String> _failedMessageIds = {};
  final Map<String, String> _failureReasons = {};
  final DateFormat _dateLabelFormat = DateFormat('EEE, MMM d');

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _initializeChatHistory();
    _refreshTimer =
        Timer.periodic(const Duration(seconds: 8), (_) => _loadMessages());
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _initializeChatHistory() async {
    await _loadMessages(scrollToBottom: true);
    await chatBadgeController.markChannelAsRead(widget.channel);
  }

  Future<void> _loadMessages({bool scrollToBottom = false}) async {
    if (_isLoadingHistory) return;
    setState(() {
      _isLoadingHistory = true;
    });
    try {
      await chatController.fetchMessages(widget.recipientId, widget.channel);
      if (scrollToBottom) {
        Future.delayed(const Duration(milliseconds: 200), _scrollToBottom);
      }
      await chatBadgeController.markChannelAsRead(widget.channel);
      _cleanupLocalStatuses();
    } catch (e, s) {
      log('Error loading chat history: $e');
      log('StackTrace: $s');
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingHistory = false;
        });
      }
    }
  }

  void _cleanupLocalStatuses() {
    final ids = chatController.chatModel.map((m) => m.id ?? '').toSet();
    _pendingMessageIds
        .removeWhere((tempId) => tempId.isNotEmpty && !ids.contains(tempId));
    _failedMessageIds
        .removeWhere((tempId) => tempId.isNotEmpty && !ids.contains(tempId));
    _failureReasons
        .removeWhere((key, value) => key.isNotEmpty && !ids.contains(key));
  }

  Future<void> _sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _isSending) return;

    final tempId = 'local_${DateTime.now().microsecondsSinceEpoch}';
    final tempMessage = ChatModel(
      id: tempId,
      message: trimmed,
      channel: widget.channel,
      senderId: widget.userId,
      receiverId: widget.recipientId,
      createdAt: DateTime.now(),
    );

    chatController.chatModel.add(tempMessage);
    _pendingMessageIds.add(tempId);
    _failedMessageIds.remove(tempId);
    _failureReasons.remove(tempId);
    _messageController.clear();
    Future.delayed(const Duration(milliseconds: 50), _scrollToBottom);

    setState(() => _isSending = true);
    try {
      final saved = await chatController.sendMessage(
        recipientId: widget.recipientId,
        channel: widget.channel,
        message: trimmed,
        isUrl: false,
        userId: widget.userId,
      );

      if (saved != null) {
        final index =
            chatController.chatModel.indexWhere((msg) => msg.id == tempId);
        if (index != -1) {
          chatController.chatModel[index] = saved;
        } else {
          chatController.chatModel.add(saved);
        }
        _pendingMessageIds.remove(tempId);
        _failedMessageIds.remove(tempId);
        _failureReasons.remove(tempId);
        await chatBadgeController.markChannelAsRead(widget.channel);
        Future.delayed(const Duration(milliseconds: 150), _scrollToBottom);
      }
    } catch (e) {
      final errorMessage = e.toString().replaceFirst('Exception: ', '');
      log("Failed to send message: $errorMessage");
      _pendingMessageIds.remove(tempId);
      _failedMessageIds.add(tempId);
      _failureReasons[tempId] = errorMessage;
      ErrorSnackbar.show(Get.context!, errorMessage);
      setState(() {});
    } finally {
      setState(() => _isSending = false);
    }
  }

  Future<void> _retryMessage(Message message) async {
    if (!message.isFailed) return;
    final index =
        chatController.chatModel.indexWhere((chat) => chat.id == message.id);
    if (index != -1) {
      chatController.chatModel.removeAt(index);
    }
    _pendingMessageIds.remove(message.id);
    _failedMessageIds.remove(message.id);
    final reason = _failureReasons.remove(message.id);
    await _sendMessage(message.text);
    if (reason != null) {
      SuccessSnackbar.show(Get.context!, "Retrying message...");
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
              minLines: 1,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: "Type a message...",
                hintStyle: const TextStyle(
                  color: Color(0xFF9AA0A6),
                  fontSize: 14,
                ),
                filled: true,
                fillColor: const Color(0xFFF4F5F7),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30.0),
                  borderSide: BorderSide.none,
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),
          const SizedBox(width: 8),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _messageController,
            builder: (context, value, _) {
              final hasText = value.text.trim().isNotEmpty && !_isSending;
              return GestureDetector(
                onTap: hasText ? () => _sendMessage(value.text) : null,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: hasText
                        ? const LinearGradient(
                            colors: [Color(0xff2EB872), Color(0xff178154)],
                          )
                        : null,
                    color: hasText ? null : Colors.grey.withOpacity(0.4),
                  ),
                  child: const Icon(
                    Icons.send,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              );
            },
          )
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
      backgroundColor: const Color(0xffF1F1F1),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xff1A1A1A)),
          onPressed: () => Get.back(),
        ),
        title: Text(
          "Chat",
          style: GoogleFonts.montserrat(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: const Color(0xff1A1A1A),
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
          child: Column(
            children: [
              Expanded(
                child: Obx(() {
                  if (_isLoadingHistory && chatController.chatModel.isEmpty) {
                    return const Center(
                      child: CircularProgressIndicator(color: greenColor),
                    );
                  } else if (chatController.chatModel.isEmpty) {
                    return const Center(
                        child: Text(
                      "No messages yet",
                      style: TextStyle(color: Color(0xFF7D828B), fontSize: 15),
                    ));
                  } else {
                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8.0, vertical: 12.0),
                      controller: _scrollController,
                      physics: const BouncingScrollPhysics(),
                      itemCount: chatController.chatModel.length,
                      itemBuilder: (context, index) {
                        final messageData = chatController.chatModel[index];
                        final messageText = messageData.message;
                        final timestamp =
                            messageData.createdAt ?? messageData.updatedAt;
                        final isSentByUser =
                            widget.userId == messageData.senderId;
                        final messageId = messageData.id ?? '';
                        final isPending =
                            _pendingMessageIds.contains(messageId);
                        final isFailed = _failedMessageIds.contains(messageId);
                        final showDateHeader =
                            _shouldShowDateHeader(index, timestamp);

                        final message = Message(
                          id: messageId,
                          text: messageText ?? "",
                          isSentByUser: isSentByUser,
                          timestamp: timestamp,
                          isPending: isPending,
                          isFailed: isFailed,
                        );

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (showDateHeader) _buildDateChip(timestamp),
                            _buildMessageBubble(message),
                          ],
                        );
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

  bool _shouldShowDateHeader(int index, DateTime? timestamp) {
    if (timestamp == null) return false;
    if (index == 0) return true;
    final previous = chatController.chatModel[index - 1];
    final prevTime = previous.createdAt ?? previous.updatedAt;
    if (prevTime == null) return true;
    return !_isSameDay(timestamp, prevTime);
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  Widget _buildDateChip(DateTime? timestamp) {
    if (timestamp == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
          decoration: BoxDecoration(
            color: const Color(0xffE4F5EC),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            _dateLabelFormat.format(timestamp.toLocal()),
            style: const TextStyle(
              color: Color(0xff178154),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMessageBubble(Message message) {
    final isSentByUser = message.isSentByUser;
    final bubble = Container(
      margin: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 8.0),
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
      constraints: const BoxConstraints(maxWidth: 280),
      decoration: BoxDecoration(
        color: isSentByUser ? null : Colors.white,
        gradient: isSentByUser
            ? const LinearGradient(
                colors: [Color(0xff2EB872), Color(0xff178154)],
              )
            : null,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(18),
          topRight: const Radius.circular(18),
          bottomLeft: Radius.circular(isSentByUser ? 18 : 6),
          bottomRight: Radius.circular(isSentByUser ? 6 : 18),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment:
            isSentByUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Text(
            message.text,
            style: TextStyle(
              color: isSentByUser ? Colors.white : const Color(0xff1A1A1A),
              fontSize: 15,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                message.timestamp != null
                    ? DateFormat('hh:mm a').format(message.timestamp!.toLocal())
                    : '--:--',
                style: TextStyle(
                  color: isSentByUser
                      ? Colors.white.withOpacity(0.85)
                      : const Color(0xff8A8F99),
                  fontSize: 11,
                ),
              ),
              if (isSentByUser) ...[
                const SizedBox(width: 6),
                _buildStatusIcon(
                  isPending: message.isPending,
                  isFailed: message.isFailed,
                  isBubbleLight: !isSentByUser,
                ),
              ],
            ],
          ),
          if (message.isFailed) ...[
            const SizedBox(height: 6),
            Text(
              _failureReasons[message.id] ?? "Message failed. Tap to retry.",
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );

    return GestureDetector(
      onTap: message.isFailed ? () => _retryMessage(message) : null,
      child: Align(
        alignment: isSentByUser ? Alignment.centerRight : Alignment.centerLeft,
        child: bubble,
      ),
    );
  }

  Widget _buildStatusIcon({
    required bool isPending,
    required bool isFailed,
    required bool isBubbleLight,
  }) {
    IconData icon;
    Color color;

    if (isFailed) {
      icon = Icons.error;
      color = Colors.redAccent;
    } else if (isPending) {
      icon = Icons.access_time;
      color = isBubbleLight ? const Color(0xff8A8F99) : Colors.white70;
    } else {
      icon = Icons.check_circle;
      color = isBubbleLight ? const Color(0xff2EB872) : Colors.white70;
    }

    return Icon(
      icon,
      size: 14,
      color: color,
    );
  }
}
