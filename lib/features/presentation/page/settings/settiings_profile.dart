import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:gonana/consts.dart';
import 'package:gonana/features/controllers/user/user_controller.dart';
import 'package:gonana/features/data/models/user_model.dart';
import 'package:gonana/features/presentation/page/settings/edit_profile.dart';
import 'package:gonana/features/presentation/widgets/custom_tab_bar.dart';
import 'package:image_picker/image_picker.dart';
import 'package:gonana/core/widgets/cached_image.dart';
import 'package:gonana/core/storage/storage_service.dart';

class SettingsProfile extends StatefulWidget {
  const SettingsProfile({super.key});

  @override
  State<SettingsProfile> createState() => _SettingsProfileState();
}

class _SettingsProfileState extends State<SettingsProfile> {
  UserController userController = Get.find<UserController>();
  UserModel userModel = UserModel();
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    getUserDetails();
  }

  Future<void> getUserDetails() async {
    if (mounted) {
      setState(() {
        isLoading = true;
      });
    }
    await userController.fetchUserByEmail();
    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    super.dispose();
    // _tabController.dispose();
  }

  final picker = ImagePicker();
  File? imageFile;
  String? imageFilePath;

  Future<void> pickImage() async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        imageFile = File(pickedFile.path);
        imageFilePath = pickedFile.path;
      });
    }
    if (imageFile != null) {
      if (mounted) {
        setState(() {
          isLoading = true;
        });
      }
      final storage = StorageService.instance;
      var userEmailAdd = storage.getUserEmail();
      final created = await userController.uploadProfilePhoto(userEmailAdd, imageFile);
      if (created) {
        await userController.fetchUserByEmail();
      }
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // String imageUrl =
  // '${userController.userModel.value.profilePhoto}'; // Replace with your image URL
  String placeholderAssetName =
      'assets/images/gonanas_profile.png'; // Replace with your placeholder asset

  Widget getImageWidget(String imageUrl) {
    try {
      if (imageUrl.isNotEmpty && Uri.parse(imageUrl).isAbsolute) {
        return CachedImage(
          imageUrl: imageUrl,
          fit: BoxFit.cover,
          placeholder: Image.asset(placeholderAssetName),
        );
      } else {
        return Image.asset(placeholderAssetName);
      }
    } catch (e) {
      // Handle the exception (e.g., log it) and return the placeholder image
      print("Error loading image: $e");
      return Image.asset(placeholderAssetName);
    }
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
          actions: [
            Padding(
              padding: const EdgeInsets.only(top: 20.0, right: 20),
              child: GestureDetector(
                onTap: () {
                  Get.to(() => const EditProfile());
                },
                child: Text(
                  'Edit',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 14,
                    fontFamily: 'Proxima Nova',
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            )
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(8.0),
          child: SafeArea(
            child: ListView(children: [
              Container(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 8),
                          Obx(() {
                            final user = userController.userModel.value;
                            final hasPhoto = user != null &&
                                user.profilePhoto != null &&
                                user.profilePhoto!.isNotEmpty;
                            
                            return Stack(
                              alignment: AlignmentDirectional.bottomEnd,
                              children: [
                                Container(
                                  height: 100,
                                  width: 100,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: greenColor.withOpacity(0.3),
                                      width: 3,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.1),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: ClipOval(
                                    child: hasPhoto
                                        ? CachedImage(
                                            imageUrl: user.profilePhoto!,
                                            fit: BoxFit.cover,
                                            borderRadius: 50,
                                            placeholder: Image.asset(
                                              placeholderAssetName,
                                              fit: BoxFit.cover,
                                            ),
                                          )
                                        : Image.asset(
                                            placeholderAssetName,
                                            fit: BoxFit.cover,
                                          ),
                                  ),
                                ),
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: GestureDetector(
                                    onTap: pickImage,
                                    child: Container(
                                      width: 32,
                                      height: 32,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: greenColor,
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 2.5,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(0.2),
                                            blurRadius: 4,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: const Icon(
                                        Icons.camera_alt,
                                        color: Colors.white,
                                        size: 16,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          }),
                          const SizedBox(height: 16),
                          Obx(() {
                            final user = userController.userModel.value;
                            if (user != null &&
                                user.firstName != null &&
                                user.firstName!.isNotEmpty &&
                                user.lastName != null &&
                                user.lastName!.isNotEmpty) {
                              return Container(
                                constraints: BoxConstraints(
                                  maxWidth: MediaQuery.of(context).size.width * 0.6,
                                ),
                                child: Text(
                                  '${user.firstName ?? ""} ${user.lastName ?? ""}',
                                  style: const TextStyle(
                                    overflow: TextOverflow.ellipsis,
                                    fontSize: 24,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xff292D32),
                                  ),
                                ),
                              );
                            }
                            return const SizedBox.shrink();
                          }),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20),
                child: CustomTabBar(),
              )
            ]),
          ),
        ));
  }
}
