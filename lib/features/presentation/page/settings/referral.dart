import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';

import '../../../../consts.dart';
import '../../../controllers/user/user_controller.dart';
import '../home.dart';

class Referral extends StatefulWidget {
  const Referral({super.key});

  @override
  State<Referral> createState() => _ReferralState();
}

class _ReferralState extends State<Referral> {

  UserController userController = Get.put(UserController());


  @override
  void initState() {
    getUserDetails();
    // print("name: ${userController.userModel.value.user!.firstName}");
    // _tabController = TabController(length: 2, vsync: this);
    super.initState();
  }

  void getUserDetails() async {
    await userController.fetchUserByEmail();
    print("User details gotten");
  }
  @override
  Widget build(BuildContext context) {
    return  Scaffold(
      backgroundColor: const Color(0xffF1F1F1),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
            onPressed: () {
              Get.to(() => HomePage(navIndex: 3));
            },
            icon: const Icon(
              Icons.arrow_back,
              size: 20,
              color: Color(0xff292D32),
            )),
      ),
        body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Expanded(
                    child: ListView(
                      children: [
                        const SizedBox(
                            width: double.infinity,
                            child: Text("Referral Code",
                                style: TextStyle(
                                    fontSize: 24, fontWeight: FontWeight.w600))),

                        sizeVer(50),
                        Container(
                          // height: 235,
                          decoration: BoxDecoration(
                              color: const Color(0xffC8E5D3),
                              borderRadius: BorderRadius.circular(7)),
                          child: Padding(
                            padding: const EdgeInsets.all(30.0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text("Referral Code:",
                                        style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w400,
                                            color: Color(0xff444444))),
                                    Text(
                                        "${userController.userModel.value.referral_code}",
                                        style: const TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xff444444))),
                                  ],
                                ),

                                                             sizeVer(20),
                                const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      "NOTE:  ",
                                      style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600),
                                    ),
                                    Flexible(
                                      child: Text(
                                        textAlign: TextAlign.left,
                                        "Send this to users you want to refer to join Gonana",
                                        style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500),
                                      ),
                                    ),
                                  ],
                                ),
                                sizeVer(40),
                                Center(
                                  child: Container(
                                    height: 40,
                                    // width: 114,
                                    decoration: BoxDecoration(
                                        gradient: const LinearGradient(colors: [
                                          Color(0xff29844B),
                                          Color(0xff072C27)
                                        ]),
                                        borderRadius: BorderRadius.circular(5)),
                                    child: ElevatedButton(
                                        onPressed: () {
                                          String textToCopy =
                                              "${userController.userModel.value.referral_code}";

                                          // Use the Clipboard.setData method to copy text to the clipboard.
                                          Clipboard.setData(
                                              ClipboardData(text: textToCopy));

                                          // Show a message indicating that the text was copied.
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                  "Referral code copied"),
                                            ),
                                          );
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.transparent,
                                          shadowColor: Colors.transparent,
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                            BorderRadius.circular(5.0),
                                          ),
                                          minimumSize: const Size(185, 60),
                                        ),
                                        child: const Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Flexible(
                                                child: Text(
                                                  'Copy',
                                                  style: TextStyle(color: Colors.white),
                                                )),
                                            const SizedBox(width: 10.0),
                                            const Icon(Icons.content_copy_outlined,
                                                color: Colors.white),
                                          ],
                                        )),
                                  ),
                                )
                              ],
                            ),
                          ),
                        ),

                      ],
                    ),
                  ),

                ],
              ),
            )));
  }
}
