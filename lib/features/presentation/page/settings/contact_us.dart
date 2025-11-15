import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../consts.dart';
import '../../../controllers/user/user_controller.dart';
import '../../../data/models/user_model.dart';
import '../../widgets/widgets.dart';
import '../home.dart';

class ContactUs extends StatefulWidget {
  const ContactUs({super.key});

  @override
  State<ContactUs> createState() => _ContactUsState();
}

class _ContactUsState extends State<ContactUs> {
  final TextEditingController _body = TextEditingController();
  final TextEditingController _title = TextEditingController();

  final _contactKey = GlobalKey<FormState>();

  UserController userController = Get.put(UserController());
  UserModel userModel = UserModel();

  @override
  void initState() {
    getUserDetails();
    super.initState();
  }

  void getUserDetails() async {
    await userController.fetchUserByEmail();
    print("User details gotten");
  }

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
                            'Contact us',
                            style: TextStyle(
                                fontSize: 24, fontWeight: FontWeight.w600),
                            textAlign: TextAlign.left,
                          ),
                          const Text(
                            'Send us a feedback or complaint',
                            style: TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w400),
                            textAlign: TextAlign.left,
                          ),
                          sizeVer(10),
                          Form(
                            key: _contactKey,
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(0, 20, 0, 8.0),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    child: EnterFormText(
                                        controller: _title,
                                        validator: inputValidator,
                                        label: 'Title',
                                        hint:
                                            'Enter the title of your message'),
                                  ),
                                  SizedBox(
                                    child: EnterLargeText(
                                        controller: _body,
                                        validator: inputValidator,
                                        label: 'Message',
                                        hint:
                                            'Enter your complaint or message'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    LongGradientButton(
                        isLoading: isLoading,
                        title: 'Proceed',
                        onPressed: () async {
                          setState(() {
                            isLoading = true;
                          });
                          try {
                            bool isValid = _contactKey.currentState!.validate();
                            if (isValid) {
                              bool created = await userController.contactUs(
                                _title.text.trim(),
                                _body.text.trim(),
                                userController.userModel.value.email ?? "",
                                "${userController.userModel.value.firstName ?? ""} ${userController.userModel.value.lastName ?? ""}"
                                    .trim(),
                                context,
                              );

                              if (created) {
                                // Navigation happens, loading will stop when widget unmounts
                                if (mounted) {
                                  setState(() {
                                    isLoading = false;
                                  });
                                }
                                Get.offAll(() => HomePage(navIndex: 3));
                              } else {
                                if (mounted) {
                                  setState(() {
                                    isLoading = false;
                                  });
                                }
                              }
                            } else {
                              if (mounted) {
                                setState(() {
                                  isLoading = false;
                                });
                              }
                            }
                          } catch (e) {
                            debugPrint("Contact us error: $e");
                            if (mounted) {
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
