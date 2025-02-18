import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:gonana/features/presentation/widgets/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../consts.dart';
import '../../../controllers/fiat_wallet/transaction_controller.dart';
import '../../../controllers/user/user_controller.dart';
import '../../../data/models/user_model.dart';
import '../home.dart';

class VerificationNin extends StatefulWidget {
  VerificationNin({super.key});

  @override
  State<VerificationNin> createState() => _VerificationNinState();
}

class _VerificationNinState extends State<VerificationNin> {
  final TextEditingController _nin = TextEditingController();

  String get nin => _nin.text;

  final _ninKey = GlobalKey<FormState>();

  TransactionController transactionController =
      Get.put(TransactionController());

  bool isLoading = false;

  UserController userController = Get.put(UserController());
  UserModel userModel = UserModel();
  // late TabController  _tabController;

  @override
  void initState() {
    getUserDetails();
    super.initState();
  }

  void getUserDetails() async {
    await userController.fetchUserByEmail();
    print("User details gotten");
  }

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
                          Text(
                            'NIN',
                            style: TextStyle(
                                fontSize: 24, fontWeight: FontWeight.w600),
                            textAlign: TextAlign.left,
                          ),
                          const SizedBox(
                            width: double.infinity,
                            child: Text(
                              'Ensure this is the same NIN connected to your BVN',
                              style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: redColor),
                            ),
                          ),
                          Form(
                            key: _ninKey,
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 20),
                              child: SizedBox(
                                  child: EnterFormText(
                                      validator: inputValidator,
                                      controller: _nin,
                                      label: 'NIN Number',
                                      hint: 'Enter you NIN Number here')),
                            ),
                          )
                        ],
                      ),
                    ),
                    Opacity(
                      opacity:
                          userController.userModel.value.ninVerified ?? false
                              ? 0.5
                              : 1,
                      child: LongGradientButton(
                          isLoading: isLoading,
                          title: 'Proceed',
                          onPressed: () async {
                            if (userController.userModel.value.ninVerified !=
                                    null &&
                                userController.userModel.value.ninVerified!) {
                              ErrorSnackbar.show(
                                  context, "NIN already verified");
                              return;
                            }
                            setState(() {
                              isLoading = true;
                            });
                            bool isValid = _ninKey.currentState!.validate();
                            if (isValid) {
                              bool created = await transactionController
                                  .verifyNIN(_nin.text, context);
                              if (created) {
                                SharedPreferences prefs =
                                    await SharedPreferences.getInstance();
                                prefs.setBool('bvnSubmission', true);
                                Get.to(() => HomePage(navIndex: 3));
                                isLoading = false;
                              } else {
                                setState(() {
                                  isLoading = false;
                                });
                              }
                            }
                          }),
                    )
                  ])),
        ));
  }
}
