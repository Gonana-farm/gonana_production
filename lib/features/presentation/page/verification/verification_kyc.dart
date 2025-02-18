import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:gonana/features/controllers/fiat_wallet/transaction_controller.dart';
import 'package:gonana/features/presentation/page/home.dart';
import 'package:gonana/features/presentation/page/verification/reverify_bvn.dart';
import 'package:gonana/features/presentation/widgets/custom_dropdown.dart';
import 'package:gonana/features/presentation/widgets/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../consts.dart';

class KYCVerification extends StatefulWidget {
  KYCVerification({super.key});

  @override
  State<KYCVerification> createState() => _VerificationBvnState();
}

class _VerificationBvnState extends State<KYCVerification> {
  final TextEditingController _bvn = TextEditingController();
  final TextEditingController _address = TextEditingController();
  final TextEditingController _dob = TextEditingController();

  List<String> genderOptions = ['Male', 'Female'];
  String selectedOption = "";

  String get kyc => _bvn.text;
  String get address => _address.text;
  String get bvn => _dob.text;

  final _kycKey = GlobalKey<FormState>();

  TransactionController transactionController =
      Get.put(TransactionController());

  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: const Color(0xffF1F1F1),
        appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
                icon: const Icon(
                  Icons.arrow_back,
                  color: Colors.black,
                ),
                onPressed: () {
                  Navigator.pop(context);
                })),
        body: SafeArea(
          child: Padding(
              padding: const EdgeInsets.fromLTRB(24.0, 8.0, 24.0, 10.0),
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Create Virtual Account',
                            style: TextStyle(
                                fontSize: 24, fontWeight: FontWeight.w600),
                            textAlign: TextAlign.left,
                          ),
                          const Text(
                            'Enter your the details below to be able to enjoy Gonana better',
                            style: TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w400),
                            textAlign: TextAlign.left,
                          ),
                          // sizeVer(10),
                          // const SizedBox(
                          //   width: double.infinity,
                          //   child: Text(
                          //     'Dial the USSD code *565*0# to check your BVN',
                          //     style: TextStyle(
                          //         fontSize: 10, fontWeight: FontWeight.w600),
                          //   ),
                          // ),
                          Form(
                            key: _kycKey,
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // sizeVer(10),
                                // Padding(
                                //   padding:
                                //       const EdgeInsets.fromLTRB(0, 10, 0, 8.0),
                                //   child: SizedBox(
                                //     child: EnterFormText(
                                //         controller: _bvn,
                                //         validator: bvnValidator,
                                //         label: 'BVN',
                                //         hint:
                                //             'Enter your Bank Verification Number'),
                                //   ),
                                // ),
                                Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(0, 10, 0, 8.0),
                                  child: SizedBox(
                                    child: EnterFormText(
                                        controller: _address,
                                        validator: inputValidator,
                                        label: 'Address',
                                        hint:
                                            'eg: no 4 penguin close zoo estate'),
                                  ),
                                ),
                                // Padding(
                                //   padding:
                                //       const EdgeInsets.fromLTRB(0, 10, 0, 8.0),
                                //   child: SizedBox(
                                //     child: EnterFormText(
                                //         controller: _dob,
                                //         validator: inputValidator,
                                //         label: 'Date of birth',
                                //         hint: 'E.g 30/01/1995'),
                                //   ),
                                // ),
                                Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                        0, 10, 0, 8.0),
                                    child: CustomDropDown(
                                        initialOption: "Select your gender",
                                        hintText: "Select your gender",
                                        options: genderOptions,
                                        fillColor: Colors.transparent,
                                        onChanged: (value) {
                                          setState(() {
                                            selectedOption = value;
                                          });
                                        },
                                        elevation: 2,
                                        margin:
                                            EdgeInsets.fromLTRB(10, 10, 10, 10),
                                        labelText: "Gender")),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    LongGradientButton(
                        isLoading: isLoading,
                        title: 'Proceed',
                        onPressed: () async {
                          if (selectedOption == "") {
                            ErrorSnackbar.show(context, "Select a gender");
                            return;
                          }
                          bool isValid = _kycKey.currentState!.validate();
                          if (isValid) {
                            setState(() {
                              isLoading = true;
                            });
                            bool created =
                                await transactionController.verifyKYC(
                                    // _bvn.text.trim(),
                                    _address.text.trim(),
                                    // _dob.text.trim(),
                                    selectedOption.trim(),
                                    context);
                            if (created) {
                              Get.offAll(() => HomePage(navIndex: 3));
                              SharedPreferences prefs =
                                  await SharedPreferences.getInstance();
                              prefs.setBool('bvnSubmission', true);
                              isLoading = false;
                            } else {
                              setState(() {
                                isLoading = false;
                              });
                            }
                          }
                        })
                  ])),
        ));
  }
}
