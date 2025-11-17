// To parse this JSON data, do
//
//     final chatModel = chatModelFromJson(jsonString);

import 'dart:convert';

List<ChatModel> chatModelFromJson(String str) =>
    List<ChatModel>.from(json.decode(str).map((x) => ChatModel.fromJson(x)));

String chatModelToJson(List<ChatModel> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class ChatModel {
  String? id;
  String? message;
  String? channel;
  bool? isUrl;
  String? receiverId;
  String? senderId;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;
  String? chatModelId;

  ChatModel({
    this.id,
    this.message,
    this.channel,
    this.isUrl,
    this.receiverId,
    this.senderId,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.chatModelId,
  });

  factory ChatModel.fromJson(Map<String, dynamic> json) => ChatModel(
        id: json["_id"],
        message: json["message"],
        channel: json["channel"],
        isUrl: json["isUrl"],
        receiverId: json["receiverId"],
        senderId: json["senderId"],
        createdAt: json["created_at"] == null
            ? null
            : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null
            ? null
            : DateTime.parse(json["updated_at"]),
        v: json["__v"],
        chatModelId: json["id"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "message": message,
        "channel": channel,
        "isUrl": isUrl,
        "receiverId": receiverId,
        "senderId": senderId,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "__v": v,
        "id": chatModelId,
      };
}
