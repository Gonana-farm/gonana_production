import 'dart:convert';
import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:gonana/features/data/models/ccdTransactionModel.dart';
import 'package:gonana/features/data/models/get_balance_model.dart';
import 'package:gonana/features/data/models/get_transaction_model.dart'
    as Transaction;
import 'package:gonana/features/data/models/gona_transactions.dart';

import '../../data/models/CryptoBalanceModel.dart';
import '../../data/models/gonana_ balance.dart';
import '../../presentation/page/wallet/wallet_page.dart';
import '../../presentation/widgets/widgets.dart';
import '../../utilities/api_routes.dart';
import '../../utilities/network.dart';

class TransactionController extends GetxController {
  Future<bool> verifyKYC(String address, String gender, var context) async {
    try {
      var data = {
        // 'bvn': bvn,
        'address': address,
        // 'dob': "06/01/2020",
        'gender': gender == "Male" ? 0 : 1
      };
      print(data);
      var responseBody =
          await NetworkApi().authPostData(data, ApiRoute.createVirtualAccount);
      var response = jsonDecode(responseBody.body);
      // log("added cart items || $responseBody");
      log("virtual account verification|| $response");
      if (responseBody.statusCode == 201) {
        print(responseBody.statusCode);
        SuccessSnackbar.show(context, "User verified successfully");
        // SuccessSnackbar.show(context, "${response['responseMessage']}");
        return true;
      } else {
        print('res');
        ErrorSnackbar.show(context, "${response['message']}");
        return false;
      }
    } catch (e) {
      print(e);
      return false;
    }
  }

  RxString sessionId = ''.obs;
  RxList<Map<String, String>> verificationMethods = <Map<String, String>>[].obs;
  RxBool isLoading = false.obs;
  RxString selectedMethod = ''.obs;

  Future<bool> initiateVerifyBVN(String bvn, var context) async {
    try {
      isLoading.value = true;
      var data = {'bvn': bvn};
      var responseBody =
          await NetworkApi().authPostData(data, ApiRoute.verifyBVN);
      var response = jsonDecode(responseBody.body);
      log("BVN verification initiation || $response");

      if (response['status'] == 'successful') {
        // Changed from checking statusCode
        sessionId.value = response['data']['session_id'];

        // Convert the methods array properly
        verificationMethods.value = (response['data']['methods'] as List)
            .map((method) => {
                  'method': method['method'] as String,
                  'hint': method['hint'] as String
                })
            .toList();

        SuccessSnackbar.show(context, response['message']);
        return true;
      } else {
        ErrorSnackbar.show(
            context, response['message'] ?? "Verification failed");
        return false;
      }
    } catch (e) {
      log("Error in BVN verification: $e"); // Added logging for debugging
      ErrorSnackbar.show(context, "An error occurred during verification");
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> sendBvnOtp(
      String method, String? phoneNumber, var context) async {
    try {
      isLoading.value = true;
      var data = {
        'method': method,
        'sessionId': sessionId.value,
      };
      if (method == 'alternate_phone' && phoneNumber != null) {
        data['phone_number'] = phoneNumber;
      }

      var responseBody =
          await NetworkApi().authPostData(data, ApiRoute.sendBvnOtp);
      var response = jsonDecode(responseBody.body);
      log("Send BVN OTP || $response");

      if (responseBody.statusCode == 201) {
        SuccessSnackbar.show(context, "OTP sent successfully");
        return true;
      } else {
        ErrorSnackbar.show(context, "${response['message']}");
        return false;
      }
    } catch (e) {
      ErrorSnackbar.show(context, "An error occurred");
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> verifyBVNOtp(String otp, String dob, var context) async {
    try {
      isLoading.value = true;
      var data = {
        'otp': otp,
        'dob': dob,
        'sessionId': sessionId.value,
      };

      var responseBody =
          await NetworkApi().authPostData(data, ApiRoute.verifyBvnOtp);
      var response = jsonDecode(responseBody.body);
      log("Verify BVN OTP || $response");
      if (responseBody.statusCode == 201) {
        SuccessSnackbar.show(context, "BVN verified successfully");
        return true;
      } else {
        ErrorSnackbar.show(context, "${response['message']}");
        return false;
      }
    } catch (e) {
      ErrorSnackbar.show(context, "An error occurred");
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> verifyNIN(String nin, var context) async {
    try {
      var data = {
        'nin': nin,
      };
      print(data);
      var responseBody =
          await NetworkApi().authPostData(data, ApiRoute.verifyNIN);
      var response = jsonDecode(responseBody.body);
      // log("added cart items || $responseBody");
      log("NIN verification|| $response");
      if (responseBody.statusCode == 201) {
        print(responseBody.statusCode);
        SuccessSnackbar.show(context, "NIN verified successfully");
        // SuccessSnackbar.show(context, "${response['responseMessage']}");
        return true;
      } else {
        print('res');
        ErrorSnackbar.show(context, "${response['message']}");
        return false;
      }
    } catch (e) {
      print(e);
      return false;
    }
  }

  Future<bool> recoverBvn(String bvn, var context) async {
    try {
      var data = {
        'bvn': bvn,
      };
      print(data);
      var responseBody =
          await NetworkApi().authPostData(data, ApiRoute.recoverBvn);
      var response = jsonDecode(responseBody.body);
      // log("added cart items || $responseBody");
      log("BVN verification|| $response");
      if (responseBody.statusCode == 201) {
        print(responseBody.statusCode);
        SuccessSnackbar.show(context, "Virtual account recovered");
        // SuccessSnackbar.show(context, "${response['responseMessage']}");
        return true;
      } else {
        ErrorSnackbar.show(context, "${response['message']}");
        return false;
      }
    } catch (e) {
      print(e);
      return false;
    }
  }

  Future tokenToDolls(String token, Coin tokenType) async {
    try {
      var data = {
        tokenType == Coin.ETH ? 'eth' : "ccd": token,
      };
      print(data);
      var responseBody = await NetworkApi().authPostData(data,
          tokenType == Coin.ETH ? ApiRoute.ethToDolls : ApiRoute.ccdToDolls);
      var response = jsonDecode(responseBody.body);
      // log("added cart items || $responseBody");
      log("Conversion verification|| $response");
      if (responseBody.statusCode == 201) {
        print(responseBody.statusCode);
        // SuccessSnackbar.show(context, "${response['responseMessage']}");
        return response;
      } else {
        return 0.0;
      }
    } catch (e) {
      print(e);
      return false;
    }
  }

  Future ngnToToken(String ngn, Coin coin) async {
    try {
      var data = {
        'ngn': coin == Coin.CCD ? ngn : int.tryParse(ngn),
      };
      print(data);
      var responseBody = await NetworkApi().authPostData(
          data, coin == Coin.CCD ? ApiRoute.ngnToCCD : ApiRoute.ngnToETH);
      var response = jsonDecode(responseBody.body);
      // log("added cart items || $responseBody");
      log("Conversion verification|| ${response}");
      if (responseBody.statusCode == 201) {
        print(responseBody.statusCode);
        // SuccessSnackbar.show(context, "${response['responseMessage']}");
        return response;
      } else {
        return 0.0;
      }
    } catch (e) {
      print(e);
      return false;
    }
  }

  var balanceModel = GetBalanceModel().obs;

  Future<bool> fetchBalance() async {
    try {
      var responseBody =
          await NetworkApi().authGetData(ApiRoute.getWalletBalance);
      final response = jsonDecode(responseBody.body);
      print("wallet balance got here");
      if (responseBody.statusCode == 200) {
        balanceModel.value = getBalanceModelFromJson(responseBody.body);
        log("Wallet balance || $response");
        log("Wallet balance || ${balanceModel.value.balance}");
        return true;
      } else {
        log(response);
        return false;
      }
    } catch (e) {
      print(e);
      return false;
    }
  }

  var ccdBalanceModel = GetCcdBalance();
  var ethBalanceModel = GetEthBalance();
  var gnBalanceModel = GonaTokenModel();

  Future<bool> fetchCryptoBalance() async {
    try {
      var responseBody1 =
          await NetworkApi().authGetData(ApiRoute.getCcdWalletBalance);
      var responseBody2 =
          await NetworkApi().authGetData(ApiRoute.getEthWalletBalance);
      var responseBody3 =
          await NetworkApi().authGetData(ApiRoute.getGonaWalletBalance);
      final response1 = jsonDecode(responseBody1.body);
      final response2 = jsonDecode(responseBody2.body);
      final response3 = jsonDecode(responseBody3.body);
      print("crypto wallet balance");
      if (responseBody1.statusCode == 200 &&
          responseBody2.statusCode == 200 &&
          responseBody3.statusCode == 200) {
        ccdBalanceModel = getCcdBalanceFromJson(responseBody1.body);
        ethBalanceModel = getEthBalanceFromJson(responseBody2.body);
        gnBalanceModel = gonaTokenModelFromJson(responseBody3.body);
        log("Crypto wallet balance || $response1");
        log("Crypto wallet balance || $response2");
        log("Crypto wallet balance || $response3");
        log("Crypto wallet balance || ${ccdBalanceModel.cryptoWalletBalanceInNgn}");
        log("Crypto wallet balance || ${ethBalanceModel.cryptoWalletBalanceInNgn}");
        log("Crypto wallet balance || ${gnBalanceModel.balance}");
        return true;
      } else {
        log(response1);
        log(response2);
        return false;
      }
    } catch (e) {
      print(e);
      return false;
    }
  }

  Rx<Transaction.GetTransactionModel> transactionModel =
      Rx<Transaction.GetTransactionModel>(Transaction.GetTransactionModel());
  int transactionLimit = 15;
  int transactionPage = 1;

  Future<bool> fetchTransactions() async {
    transactionPage = 1;
    try {
      var responseBody = await NetworkApi().authGetData(
          "api/transaction/user-transactions?limit=$transactionLimit&page=$transactionPage");
      final response = jsonDecode(responseBody.body);
      print("Wallet transactions got here");
      if (responseBody.statusCode == 200) {
        print(response);
        transactionModel.value =
            Transaction.getTransactionModelFromJson(responseBody.body);
        // print(
        //     "Wallet transactions | || ${transactionModel!.value.transactions![0].transactions!.amountSettled}");
        //
        return true;
      } else {
        print("Wallet transactions got here again (error)");
        print(response);
        return false;
      }
    } catch (e) {
      print(e);
      return false;
    }
  }

  Rx<CcdTransactions> ccdTransactionModel =
      Rx<CcdTransactions>(CcdTransactions());

  Future<bool> ccdTransactions() async {
    transactionPage = 1;
    try {
      var responseBody = await NetworkApi().authGetData("api/transaction/ccd");
      final response = jsonDecode(responseBody.body);
      print("ccd transactions got here");
      if (responseBody.statusCode == 200) {
        print(response);
        ccdTransactionModel.value = ccdTransactionsFromJson(responseBody.body);
        // print(
        //     "Wallet transactions | || ${transactionModel!.value.transactions![0].transactions!.amountSettled}");
        //
        return true;
      } else {
        print("ccd transactions got here again (error)");
        print(response);
        return false;
      }
    } catch (e) {
      print(e);
      return false;
    }
  }

  Rx<GnTransactions> gnTransactionModel = Rx<GnTransactions>(GnTransactions());

  Future<bool> gnTransactions() async {
    transactionPage = 1;
    try {
      var responseBody = await NetworkApi().authGetData("api/transaction/GONA");
      final response = jsonDecode(responseBody.body);
      print("gona transactions got here");
      if (responseBody.statusCode == 200) {
        print(response);
        gnTransactionModel.value = gnTransactionsFromJson(responseBody.body);
        // print(
        //     "Wallet transactions | || ${transactionModel!.value.transactions![0].transactions!.amountSettled}");
        //
        return true;
      } else {
        print("Gona transactions got here again (error)");
        print(response);
        return false;
      }
    } catch (e) {
      print(e);
      return false;
    }
  }

  Future fetchMoreTransactions() async {
    await transactionPage++;
    try {
      print("page test 1 $transactionPage");
      var responseBody = await NetworkApi().authGetData(
          "api/transaction/user-transactions?limit=$transactionLimit&page=$transactionPage");
      var response = jsonDecode(responseBody.body);
      if (response != null &&
          transactionModel.value != null &&
          transactionModel.value!.transactions != null &&
          transactionModel.value!.transactions!.isNotEmpty) {
        final dataToAdd =
            (response["transactions"] as List<dynamic>?)?.map((item) {
                  return Transaction.Transaction.fromJson(item);
                })?.toList() ??
                [];
        // if (dataToAdd.length < limit) {
        //   updateHasMore(false);
        // }
        if (dataToAdd.isNotEmpty) {
          transactionModel.value.transactions!.addAll(dataToAdd);
          update();
          print("pagination got here $transactionPage");
          print(
              "New data body: ${transactionModel.value.transactions!.length}");
          print(
              "New data body: ${transactionModel.value.transactions![0].transactions!.amountSettled}");
        }
        print(response);
      }
    } catch (e, s) {
      print(e);
      print(s);
    }
  }

  Future<bool> transferFunds(double amount, String accountNumber,
      String bankName, String narration, String accountName) async {
    try {
      var data = {
        'amount': amount,
        'accountNumber': accountNumber,
        'bankName': bankName,
        'narration': narration,
        "accountName": accountName
      };
      print(data);
      var responseBody =
          await NetworkApi().authPostData(data, ApiRoute.transferFunds);
      var response = jsonDecode(responseBody.body);
      // log("added cart items || $responseBody");
      log("funds transfer || $response");
      if (responseBody.statusCode == 201) {
        print(responseBody.statusCode);
        return true;
      } else {
        ErrorSnackbar.show(Get.context!, response['message']);
        return false;
      }
    } catch (e) {
      print(e);
      return false;
    }
  }

  Future<bool> sendToken(
    String amount,
    String walletAddress,
    bool withdraw,
    Coin coin,
    BuildContext context,
  ) async {
    var responseBody;
    try {
      var data = withdraw
          ? {
              'amount': amount,
              'recipient': walletAddress,
            }
          : !withdraw && coin == Coin.GN
              ? {
                  'amount': int.tryParse(amount),
                  'recipient': walletAddress,
                }
              : withdraw && coin == Coin.GN
                  ? {
                      'amount': int.tryParse(amount),
                      'recipient': walletAddress,
                    }
                  : {
                      'amount': amount,
                      'recipientId': walletAddress,
                    };
      print(data);
      responseBody = await NetworkApi().authPostData(
          data,
          withdraw && coin == Coin.CCD
              ? ApiRoute.withdrawCCD
              : coin == Coin.ETH && !withdraw
                  ? ApiRoute.transferETH
                  : coin == Coin.ETH && withdraw
                      ? ApiRoute.withdrawETH
                      : coin == Coin.GN && !withdraw
                          ? ApiRoute.sendGn
                          : coin == Coin.GN && withdraw
                              ? ApiRoute.sendGn
                              : ApiRoute.transferCCD);
      var response = jsonDecode(responseBody.body);
      // log("added cart items || $responseBody");
      // log("crypto transfer || $response");
      if (responseBody.statusCode == 201 || responseBody.statusCode == 200) {
        print(responseBody.statusCode);
        return true;
      } else {
        ErrorSnackbar.show(context, response["message"]);
        return false;
      }
    } catch (e) {
      print(e);
      ErrorSnackbar.show(context, "An Error occurred");
      return false;
    }
  }

  Future<bool> gonanaTransfer(
      String email, int amount, String narration) async {
    try {
      var data = {"email": email, "amount": amount, "narration": narration};
      var res = await NetworkApi().authPostData(data, ApiRoute.gonanaTransfer);
      var response = jsonDecode(res.body);
      log("data: $data || response: $response");
      if (res.statusCode == 200) {
        print("success");
        return true;
      } else {
        ErrorSnackbar.show(Get.context!, response['message']);
        return false;
      }
    } catch (e, s) {
      log('gonanatransfererror: $e');
      log('gonanatransfestack: $s');
      return false;
    }
  }
}
