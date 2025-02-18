import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:gonana/features/controllers/fiat_wallet/transaction_controller.dart';
import 'package:gonana/features/presentation/page/home.dart';
import 'package:gonana/features/presentation/page/verification/reverify_bvn.dart';
import 'package:gonana/features/presentation/widgets/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../consts.dart';
import '../../../controllers/user/user_controller.dart';
import '../../../data/models/user_model.dart';

class VerificationBvn extends StatefulWidget {
  VerificationBvn({super.key});

  @override
  State<VerificationBvn> createState() => _VerificationBvnState();
}

class _VerificationBvnState extends State<VerificationBvn> {
  final TextEditingController _bvn = TextEditingController();
  final TextEditingController _phoneNumber = TextEditingController();
  final TextEditingController _otp = TextEditingController();

  final _bvnKey = GlobalKey<FormState>();
  final _otpKey = GlobalKey<FormState>();

  TransactionController transactionController =
      Get.put(TransactionController());
  UserController userController = Get.put(UserController());

  bool showOtpSection = false;
  bool showMethodSelection = false;
  final _methodFormKey = GlobalKey<FormState>();
  final TextEditingController _dob = TextEditingController();

  @override
  void initState() {
    getUserDetails();
    super.initState();
  }

  void getUserDetails() async {
    await userController.fetchUserByEmail();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF1F1F1),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24.0, 8.0, 24.0, 10.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'BVN Verification',
                        style: TextStyle(
                            fontSize: 24, fontWeight: FontWeight.w600),
                      ),
                      const Text(
                        'Verify yourself to be able to enjoy the best of Gonana',
                        style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w400),
                      ),
                      sizeVer(10),
                      const Text(
                        'Dial the USSD code *565*0# to check your BVN',
                        style: TextStyle(
                            fontSize: 10, fontWeight: FontWeight.w600),
                      ),
                      const Text(
                        'Ensure this is the same BVN connected to your NIN',
                        style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: redColor),
                      ),
                      Form(
                        key: _bvnKey,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(0, 20, 0, 8.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              EnterFormText(
                                  controller: _bvn,
                                  validator: bvnValidator,
                                  label: 'BVN',
                                  hint: 'Enter your Bank Verification Number'),
                              sizeVer(10),
                              if (!showMethodSelection) sizeVer(10),
                              ElevatedButton(
                                onPressed: () async {
                                  if (_bvnKey.currentState!.validate()) {
                                    bool success = await transactionController
                                        .initiateVerifyBVN(_bvn.text, context);
                                    if (success) {
                                      setState(() {
                                        showMethodSelection = true;
                                      });
                                    }
                                  }
                                },
                                child: const Text(
                                  'Verify BVN',
                                  style: TextStyle(color: greenColor),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      sizeVer(10),
                      if (showMethodSelection)
                        Obx(() {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Select Verification Method',
                                style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.w600),
                              ),
                              // Add this to your _VerificationBvnState class
                              sizeVer(10),
                              Form(
                                  key: _methodFormKey,
                                  child: DropdownButtonFormField<String>(
                                    value: transactionController
                                            .selectedMethod.value.isEmpty
                                        ? null
                                        : transactionController
                                            .selectedMethod.value,
                                    decoration: InputDecoration(
                                      labelText: 'Verification Method*',
                                      labelStyle: const TextStyle(fontSize: 14),
                                      border: OutlineInputBorder(
                                        borderSide: BorderSide(
                                          color: transactionController
                                                  .selectedMethod
                                                  .value
                                                  .isNotEmpty
                                              ? Colors.green
                                              : Colors
                                                  .grey, // Change border color when selected
                                        ),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                          color: transactionController
                                                  .selectedMethod
                                                  .value
                                                  .isNotEmpty
                                              ? Colors.green
                                              : Colors
                                                  .grey, // Change border color when selected
                                        ),
                                      ),
                                      focusedBorder: const OutlineInputBorder(
                                        borderSide: BorderSide(
                                            color: Colors.green,
                                            width:
                                                2), // Always green when focused
                                      ),
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 16),
                                    ),
                                    items: transactionController
                                        .verificationMethods
                                        .map((method) =>
                                            DropdownMenuItem<String>(
                                              value: method['method'],
                                              child: Text(
                                                method['hint'] ?? '',
                                                style: const TextStyle(
                                                    fontSize: 14),
                                              ),
                                            ))
                                        .toList(),
                                    onChanged: (value) {
                                      setState(() {
                                        transactionController
                                            .selectedMethod.value = value ?? '';
                                        if (value == 'alternate_phone') {
                                          _phoneNumber.clear();
                                        }
                                      });
                                    },
                                    validator: (value) => value == null ||
                                            value.isEmpty
                                        ? 'Please select a verification method'
                                        : null,
                                    isExpanded: true,
                                  )),

                              sizeVer(10),
                              ElevatedButton(
                                onPressed: () async {
                                  if (_methodFormKey.currentState!.validate()) {
                                    bool success =
                                        await transactionController.sendBvnOtp(
                                      transactionController
                                          .selectedMethod.value,
                                      transactionController
                                                  .selectedMethod.value ==
                                              'alternate_phone'
                                          ? _phoneNumber.text
                                          : null,
                                      context,
                                    );
                                    if (success) {
                                      setState(() {
                                        showOtpSection = true;
                                      });
                                    }
                                  }
                                },
                                child: const Text(
                                  'Send OTP',
                                  style: TextStyle(color: greenColor),
                                ),
                              ),
                            ],
                          );
                        }),
                      if (showOtpSection)
                        Form(
                          key: _otpKey,
                          child: Column(
                            children: [
                              sizeVer(10),
                              EnterFormText(
                                controller: _otp,
                                label: 'OTP',
                                hint: 'Enter the OTP sent to you',
                              ),
                              sizeVer(10),
                              Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(0, 10, 0, 8.0),
                                child: SizedBox(
                                  child: EnterFormText(
                                      controller: _dob,
                                      validator: inputValidator,
                                      label: 'Date of birth',
                                      hint: 'E.g 1995-01-30'),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Opacity(
                opacity: userController.userModel.value.bvnVerified ?? false
                    ? 0.5
                    : 1,
                child: Obx(
                  () => LongGradientButton(
                    isLoading: transactionController.isLoading.value,
                    title: 'Complete Verification',
                    onPressed: () async {
                      if (userController.userModel.value.bvnVerified != null &&
                          userController.userModel.value.bvnVerified!) {
                        ErrorSnackbar.show(context, "BVN already verified");
                        return;
                      }

                      if (!showOtpSection) {
                        ErrorSnackbar.show(
                            context, "Please complete previous steps first");
                        return;
                      }

                      if (_otpKey.currentState!.validate()) {
                        bool verified =
                            await transactionController.verifyBVNOtp(
                          _otp.text.trim(),
                          _dob.text.trim(),
                          context,
                        );
                        if (verified) {
                          Get.to(() => HomePage(navIndex: 3));
                        }
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
