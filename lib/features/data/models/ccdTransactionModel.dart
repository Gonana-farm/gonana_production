// To parse this JSON data, do
//
//     final ccdTransactions = ccdTransactionsFromJson(jsonString);

import 'dart:convert';

CcdTransactions ccdTransactionsFromJson(String str) =>
    CcdTransactions.fromJson(json.decode(str));

String ccdTransactionsToJson(CcdTransactions data) =>
    json.encode(data.toJson());

class CcdTransactions {
  bool? success;
  List<Transaction>? transactions;

  CcdTransactions({
    this.success,
    this.transactions,
  });

  factory CcdTransactions.fromJson(Map<String, dynamic> json) =>
      CcdTransactions(
        success: json["success"],
        transactions: json["transactions"] == null
            ? []
            : List<Transaction>.from(
                json["transactions"]!.map((x) => Transaction.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "transactions": transactions == null
            ? []
            : List<dynamic>.from(transactions!.map((x) => x.toJson())),
      };
}

class Transaction {
  String? type;
  dynamic? amountSent;
  dynamic? amountSettled;
  String? currency;
  String? recipientWallet;
  DateTime? time;
  String? id;

  Transaction({
    this.type,
    this.amountSent,
    this.amountSettled,
    this.currency,
    this.recipientWallet,
    this.time,
    this.id,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) => Transaction(
        type: json["Type"],
        amountSent: json["AmountSent"],
        amountSettled: json["AmountSettled"],
        currency: json["currency"],
        recipientWallet: json["recipientWallet"],
        time: json["Time"] == null ? null : DateTime.parse(json["Time"]),
        id: json["_id"],
      );

  Map<String, dynamic> toJson() => {
        "Type": type,
        "AmountSent": amountSent,
        "AmountSettled": amountSettled,
        "currency": currency,
        "recipientWallet": recipientWallet,
        "Time": time?.toIso8601String(),
        "_id": id,
      };
}
