import 'dart:convert';

UserModel userModelFromJson(String str) => UserModel.fromJson(json.decode(str));

String userModelToJson(UserModel data) => json.encode(data.toJson());

class UserModel {
  String? id;
  String? email;
  String? firstName;
  String? lastName;
  String? profilePhoto;
  String? coverPhoto;
  String? accountType;
  String? accountStatus;
  String? bio;
  String? phone;
  bool? emailActivated;
  String? virtualAccountNumber;
  String? virtualAccountBankName;
  String? virtualAccountName;
  List<Address>? address; // Changed to List<Address>
  String? ccdWallet;
  String? arbitrumWallet;
  String? arbitrumWalletBalanceInNgn;
  String? arbitrumWalletAddress;
  String? ccdWalletAddress;
  String? ccdWalletBalanceInNgn;
  String? country;
  String? versionIOS;
  String? versionAndroid;

  UserModel({
    this.id,
    this.email,
    this.firstName,
    this.lastName,
    this.accountType,
    this.profilePhoto,
    this.coverPhoto,
    this.accountStatus,
    this.bio,
    this.phone,
    this.emailActivated,
    this.virtualAccountNumber,
    this.virtualAccountBankName,
    this.virtualAccountName,
    this.address,
    this.ccdWallet,
    this.arbitrumWallet,
    this.arbitrumWalletBalanceInNgn,
    this.arbitrumWalletAddress,
    this.ccdWalletAddress,
    this.ccdWalletBalanceInNgn,
    this.country,
    this.versionIOS,
    this.versionAndroid,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json["id"],
        email: json["email"],
        firstName: json["first_name"],
        lastName: json["last_name"],
        accountType: json["account_type"],
        profilePhoto: json["profile_photo"],
        coverPhoto: json["cover_photo"],
        accountStatus: json["account_status"],
        bio: json["bio"],
        phone: json["phone"],
        emailActivated: json["email_activated"],
        virtualAccountNumber: json["virtual_account_number"],
        virtualAccountBankName: json["virtual_account_bank_name"],
        virtualAccountName: json["virtual_account_name"],
        // Fixed address parsing
        address: json["address"] == null
            ? []
            : List<Address>.from(
                json["address"]!.map((x) => Address.fromJson(x))),
        ccdWallet: json["ccd_wallet"],
        arbitrumWallet: json["arbitrum_wallet"],
        arbitrumWalletBalanceInNgn: json["arbitrumWalletBalanceInNgn"],
        arbitrumWalletAddress: json["arbitrum_wallet_address"],
        ccdWalletAddress: json["ccd_wallet_address"],
        ccdWalletBalanceInNgn: json["ccdWalletBalanceInNgn"],
        country: json["country"],
        versionIOS: json["versionIOS"],
        versionAndroid: json["versionAndroid"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "email": email,
        "first_name": firstName,
        "last_name": lastName,
        "account_type": accountType,
        "profile_photo": profilePhoto,
        "cover_photo": coverPhoto,
        "account_status": accountStatus,
        "bio": bio,
        "phone": phone,
        "email_activated": emailActivated,
        "virtual_account_number": virtualAccountNumber,
        "virtual_account_bank_name": virtualAccountBankName,
        "virtual_account_name": virtualAccountName,
        // Fixed address serialization
        "address": address == null
            ? []
            : List<dynamic>.from(address!.map((x) => x.toJson())),
        "ccd_wallet": ccdWallet,
        "arbitrum_wallet": arbitrumWallet,
        "arbitrumWalletBalanceInNgn": arbitrumWalletBalanceInNgn,
        "arbitrum_wallet_address": arbitrumWalletAddress,
        "ccd_wallet_address": ccdWalletAddress,
        "ccdWalletBalanceInNgn": ccdWalletBalanceInNgn,
        "country": country,
        "versionIOS": versionIOS,
        "versionAndroid": versionAndroid,
      };
}

// Address model to handle address objects
class Address {
  String? address;
  int? code;

  Address({
    this.address,
    this.code,
  });

  factory Address.fromJson(Map<String, dynamic> json) => Address(
        address: json["address"],
        code: json["code"],
      );

  Map<String, dynamic> toJson() => {
        "address": address,
        "code": code,
      };

  @override
  String toString() => address ?? '';
}
