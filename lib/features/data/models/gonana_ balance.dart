// To parse this JSON data, do
//
//     final gonaTokenModel = gonaTokenModelFromJson(jsonString);

import 'dart:convert';

GonaTokenModel gonaTokenModelFromJson(String str) => GonaTokenModel.fromJson(json.decode(str));

String gonaTokenModelToJson(GonaTokenModel data) => json.encode(data.toJson());

class GonaTokenModel {
  int? balance;

  GonaTokenModel({
    this.balance,
  });

  factory GonaTokenModel.fromJson(Map<String, dynamic> json) => GonaTokenModel(
    balance: json["balance"],
  );

  Map<String, dynamic> toJson() => {
    "balance": balance,
  };
}
