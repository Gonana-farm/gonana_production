import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:gonana/features/presentation/page/home.dart';
import 'package:gonana/features/presentation/page/market/cart_page.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

import '../../../../consts.dart';
import '../../../controllers/auth/passcode_controller.dart';
import '../../../controllers/cart/cart_controller.dart';
import '../../../controllers/crypto/cryptoController.dart';
import '../../widgets/numpad.dart';
import '../../widgets/widgets.dart';
import '../wallet/wallet_page.dart';

class CryptoPasscode extends StatefulWidget {
  const CryptoPasscode({Key? key}) : super(key: key);

  @override
  State<CryptoPasscode> createState() => _CryptoPasscodeState();
}

class _CryptoPasscodeState extends State<CryptoPasscode> {
  PasscodeController passcodeController = Get.put(PasscodeController());
  TextEditingController _passCodeController = TextEditingController();
  final cartController = Get.find<CartController>();
  dynamic argument = Get.arguments;
  late String courier = argument['courier'];
  late String totalPrice = argument['productPrice'];
  late Coin coin = argument['coin'];
  bool isLoading = false;
  CryptoPayController cryptoPayController = Get.put(CryptoPayController());
  String get passCode => _passCodeController.text;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: const Color(0xffF1F1F1),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
              onPressed: () {
                Get.back();
              },
              icon: const Icon(
                Icons.arrow_back,
                size: 20,
                color: Color(0xff292D32),
              )),
        ),
        body: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: ListView(
                  children: [
                    Padding(
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 0.0),
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                // crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Four Digit Passcode',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                          fontSize: 26,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF1A1A1A))),
                                  const SizedBox(height: 12),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                                    child: const Text(
                                        'Enter your four digit password to confirm this transaction',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w400,
                                            color: Color(0xFF444444),
                                            height: 1.5)),
                                  ),
                                  const SizedBox(height: 40),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 40.0),
                                    child: PinCodeTextField(
                                      controller: _passCodeController,
                                      obscureText: true,
                                      pinTheme: PinTheme(
                                        shape: PinCodeFieldShape.box,
                                        borderRadius: BorderRadius.circular(5),
                                        borderWidth: 1,
                                        fieldHeight: 60.0,
                                        fieldWidth: 52.0,
                                        activeColor: greenColor,
                                        selectedColor: greenColor,
                                        inactiveColor: const Color(0xff444444),
                                        disabledColor: const Color(0xff444444),
                                      ),
                                      appContext: context,
                                      length: 4,
                                      onChanged: (String value) {
                                        print(value);
                                      },
                                    ),
                                  ),
                                  SizedBox(
                                      // height: 400,
                                      // width: 310,
                                      child: NumPad(
                                    controller: _passCodeController,
                                    delete: () {},
                                  )),
                                ],
                              ),
                            ),
                          ],
                        )),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: LongGradientButton(
                  isLoading: isLoading,
                  onPressed: () async {
                    setState(() {
                      isLoading = true;
                    });
                    try {
                      print("passcode: $passCode");
                      bool created = await passcodeController.verifyPasscode(
                          passCode, context);
                      if (created) {
                        bool isSuccess = await cryptoPayController
                            .cryptoPlaceOrder(orderList, courier, context, coin);
                        // bool isSuccess = true;
                        if (isSuccess) {
                          if (mounted) {
                            setState(() {
                              isLoading = false;
                            });
                          }
                        showDialog(
                          context: context,
                          barrierDismissible:
                              false, // Set to true if you want to allow dismissing the dialog by tapping outside it
                          builder: (BuildContext context) {
                            return BackdropFilter(
                              filter: ImageFilter.blur(
                                  sigmaX: 20,
                                  sigmaY:
                                      20), // Adjust the blur intensity as needed
                              child: Container(
                                height: 100,
                                child: AlertDialog(
                                  title: Center(
                                    child: Icon(
                                      size: 60,
                                      Icons.check_circle_outlined,
                                    ),
                                  ),
                                  content: Padding(
                                    padding: const EdgeInsets.only(left: 60.0),
                                    child: Text('Transaction Succesful'),
                                  ),
                                  actions: [
                                    Padding(
                                      padding:
                                          const EdgeInsets.only(right: 30.0),
                                      child: DialogGradientButton(
                                        title: 'Proceed',
                                        onPressed: () async {
                                          Navigator.pop(context);
                                          Future.delayed(
                                              const Duration(milliseconds: 500),
                                              () {
                                            Get.offAll(
                                                () => HomePage(navIndex: 0));
                                          });
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      } else {
                        if (mounted) {
                          setState(() {
                            isLoading = false;
                          });
                        }
                        ErrorSnackbar.show(context, 'Order failed');
                      }
                    } else {
                      if (mounted) {
                        setState(() {
                          isLoading = false;
                        });
                      }
                      ErrorSnackbar.show(context, 'Incorrect passcode');
                    }
                    } catch (e) {
                      debugPrint("Crypto order error: $e");
                      if (mounted) {
                        setState(() {
                          isLoading = false;
                        });
                      }
                      ErrorSnackbar.show(context, 'An error occurred');
                    }
                  },
                  title: 'Proceed',
                ),
              )
            ],
          ),
        ));
  }
}
