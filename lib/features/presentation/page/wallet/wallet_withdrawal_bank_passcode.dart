import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:gonana/core/mixins/biometric_auth_mixin.dart';
import 'package:gonana/features/presentation/page/wallet/wallet_withdrawal.dart';
import 'package:gonana/features/presentation/widgets/numpad.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

import '/features/presentation/widgets/widgets.dart';
import '../../../../consts.dart';
import '../../../controllers/auth/passcode_controller.dart';

class WithdrawalBankPasscode extends StatefulWidget {
  const WithdrawalBankPasscode({Key? key}) : super(key: key);
  
  @override
  State<WithdrawalBankPasscode> createState() => _WithdrawalBankPasscodeState();
}

class _WithdrawalBankPasscodeState extends State<WithdrawalBankPasscode> with BiometricAuthMixin {
  PasscodeController passcodeController = Get.put(PasscodeController());
  final TextEditingController _passCodeController = TextEditingController();
  bool isLoading = false;
  bool _biometricAvailable = false;
  
  String get passCode => _passCodeController.text;
  
  @override
  void initState() {
    super.initState();
    // Check biometric availability asynchronously and update state
    _checkBiometricAvailability();
  }
  
  Future<void> _checkBiometricAvailability() async {
    await checkBiometricAvailability();
    if (mounted) {
      setState(() {
        _biometricAvailable = isBiometricAvailable;
      });
    }
    
    // If still not available, try one more time after a delay
    if (!_biometricAvailable && mounted) {
      await Future.delayed(const Duration(milliseconds: 500));
      await checkBiometricAvailability();
      if (mounted) {
        setState(() {
          _biometricAvailable = isBiometricAvailable;
        });
      }
    }
  }
  
  Future<void> _executeAction() async {
    setState(() {
      isLoading = true;
    });
    
    // Show success dialog
    if (mounted) {
      setState(() {
        isLoading = false;
      });
      showDialog(
        context: context,
        barrierDismissible: true,
        builder: (BuildContext context) {
          return BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              height: 100,
              child: AlertDialog(
                title: const Center(
                  child: Icon(
                    size: 60,
                    Icons.check_circle_outlined,
                  ),
                ),
                content: const Padding(
                  padding: EdgeInsets.only(left: 60.0),
                  child: Text('Transaction Successful'),
                ),
                actions: [
                  Padding(
                    padding: const EdgeInsets.only(right: 30.0),
                    child: DialogGradientButton(
                      title: 'Proceed',
                      onPressed: () async {
                        Navigator.pop(context);
                        Get.to(() => const WalletWithdrawal());
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    }
  }
  
  Future<void> _handleBiometricAuth() async {
    await handleBiometricAuth(
      onSuccess: _executeAction,
      onError: (error) {
        if (mounted) {
          ErrorSnackbar.show(context, error);
        }
      },
    );
  }
  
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
                                    MainAxisAlignment.spaceBetween,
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
                                    faceIdFunction: _biometricAvailable ? _handleBiometricAuth : null,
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
                      bool isPasscode = await passcodeController.verifyPasscode(
                          passCode, context);
                      if (isPasscode) {
                        await _executeAction();
                      } else {
                        if (mounted) {
                          setState(() {
                            isLoading = false;
                          });
                        }
                        ErrorSnackbar.show(context, 'Incorrect passcode');
                      }
                    } catch (e) {
                      debugPrint("Action error: $e");
                      if (mounted) {
                        setState(() {
                          isLoading = false;
                        });
                      }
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
