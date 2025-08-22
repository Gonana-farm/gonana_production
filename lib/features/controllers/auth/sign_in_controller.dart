import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:gonana/consts.dart';
import 'package:gonana/features/controllers/user/user_controller.dart';
import 'package:gonana/features/data/models/user_model.dart';
import 'package:gonana/features/utilities/api_routes.dart';
<<<<<<< Updated upstream
import 'package:package_info_plus/package_info_plus.dart';
=======
import 'package:gonana/features/utilities/network.dart';
>>>>>>> Stashed changes
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../presentation/page/auth/auth_splash4.dart';
import '../../presentation/page/home.dart';
import '../../presentation/widgets/widgets.dart';

class SignInController extends GetxController {
  String token = '';
  String userEmail = '';
  String tier = '';
  UserController userController = Get.put(UserController());
  UserModel userModel = UserModel();
  var isSignedIn = false.obs;

  String iosVersion = "0.0.0";
  String androidVersion = "0.0.0";
  Future<bool> signIn(
      String email, String password, BuildContext context) async {
    try {
      print("🔵 signIn() started...");

      var data = {
        'email': email,
        'password': password,
        'account_type': "FARMER"
      };

      print("🟡 Sending login request...");
      var res = await NetworkApi().postData(data, ApiRoute.login);
      print("🟡 Response received!");

      final result = jsonDecode(res.body);
      log("🟢 Result: $result");
      print("🟢 Status Code: ${res.statusCode}");

      if (res.statusCode == 201) {
        print("✅ Login successful!");

        token = result["token"];
        // iosVersion = result["versionIOS"];
        // androidVersion = result["versionAndroid"];
        userEmail = email;

        SharedPreferences prefs = await SharedPreferences.getInstance();
        prefs.setString("token", token);
        userController.updateEmail(email);
        prefs.setString('userEmail', userEmail);

        print("🟢 Email stored in SharedPreferences.");

        await userController.fetchUserByEmail();
        print("🟢 User data fetched: ${userController.userModel.value.email}");

        isSignedIn = true.obs;
        print("🟢 isSignedIn set to true.");

        print("✅ Navigating to HomePage...");
        await Future.delayed(Duration(milliseconds: 300), () {
          Get.offAll(() => HomePage(navIndex: 0));
        });
        print("✅ Navigation to HomePage complete!");

        print("✅ Attempting to show modal...");
        WidgetsBinding.instance.addPostFrameCallback((_) {
          print("✅ Inside addPostFrameCallback!");
          checkVersionAndShowModal(Get.context!);
        });

        return true;
      } else {
        print("🚨 Login failed: ${result['message']}");
        ErrorSnackbar.show(context, result['message']);
        log(result.toString());
        log("Failed ${res.statusCode}");
        return false;
      }
    } catch (e, s) {
      print("🚨 Exception caught: $e $s");
      log("SignIn Error=> $e");
      return false;
    }
  }

  void checkVersionAndShowModal(BuildContext context) async {
    try {
      // Get the actual app version from package info
      PackageInfo packageInfo = await PackageInfo.fromPlatform();
      String currentVersion = packageInfo.version;

      // Get version from your user model
      String userVersion = Platform.isIOS
          ? userController.userModel.value.versionIOS ?? iosVersion
          : userController.userModel.value.versionAndroid ?? androidVersion;

      print("App Version from Package: $currentVersion");
      print("Version from User Model: $userVersion");

      // Calculate version differences
      double versionDifference = compareVersions(userVersion, currentVersion);
      bool requiresUpdate = versionDifference > 0;
      bool isForcedUpdate = versionDifference >= 0.05;

      print("versionDifference: $versionDifference");

      if (requiresUpdate) {
        showDialog(
          context: context,
          barrierDismissible: !isForcedUpdate,
          builder: (BuildContext context) {
            return WillPopScope(
              onWillPop: () async => !isForcedUpdate,
              child: AlertDialog(
                title: Text('Update Required'),
                content: Text(isForcedUpdate
                    ? 'Your app version is no longer supported. Please update to continue using the app.'
                    : 'A new version of the app is available. Please update to access new features.'),
                actions: [
                  if (!isForcedUpdate)
                    TextButton(
                      child: Text('Later'),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ElevatedButton(
                    child: Text('Update Now'),
                    onPressed: () {
                      launchStore();
                    },
                  ),
                ],
              ),
            );
          },
        );
      }
    } catch (e) {
      print("Error checking version: $e");
    }
  }

  double compareVersions(String version1, String version2) {
    try {
      List<int> v1Parts = version1.split('.').map(int.parse).toList();
      List<int> v2Parts = version2.split('.').map(int.parse).toList();

      // Ensure both lists have same length
      while (v1Parts.length < 3) v1Parts.add(0);
      while (v2Parts.length < 3) v2Parts.add(0);

      // Calculate the difference as a decimal number
      double difference = 0;
      for (int i = 0; i < 3; i++) {
        difference += (v1Parts[i] - v2Parts[i]) / math.pow(10, i);
      }

      return difference;
    } catch (e) {
      print("Error comparing versions: $e");
      return 0;
    }
  }

// Function to launch appropriate store
  void launchStore() async {
    try {
      if (Platform.isIOS) {
        await launchUrl(
            Uri.parse('https://apps.apple.com/ng/app/gonana/id6736833379'));
      } else {
        await launchUrl(Uri.parse(
            'https://play.google.com/store/apps/details?id=farm.gonana.gonana'));
      }
    } catch (e) {
      // If store URL fails, open web URL
      if (Platform.isIOS) {
        await launchUrl(
            Uri.parse('https://apps.apple.com/ng/app/gonana/id6736833379'));
      } else {
        await launchUrl(Uri.parse(
            'https://play.google.com/store/apps/details?id=farm.gonana.gonana'));
      }
    }
  }

  Future<bool> signInWithBiometrics(String email, var context
      //String accountType,
      ) async {
    var result;
    try {
      var data = {'email': email, 'account_type': "FARMER"};
      var res = await NetworkApi().getData("api/user/generate-token/$email");
      result = jsonDecode(res.body);
      print("Result = $result");
      if (res.statusCode == 200) {
        token = result["token"];
        userEmail = email;
        SharedPreferences prefs = await SharedPreferences.getInstance();
        prefs.setString("token", token);
        userController.updateEmail(email);
        prefs.setString('userEmail', userEmail);
        //print("Success $token");
        print("Email: $userEmail");
        await userController.fetchUserByEmail();
        print("model email: ${userController.userModel.value.email}");
        print("email: ${userController.userModel.value.virtualAccountNumber}");
        // SuccessSnackbar.show(context, result['message']);
        // startLogoutTimer(context);
        await Get.to(() => HomePage(navIndex: 0));
        // log(jsonDecode(res.body));
        // Version check and modal display
        WidgetsBinding.instance.addPostFrameCallback((_) {
          checkVersionAndShowModal(context);
        });
        return true;
      } else {
        ErrorSnackbar.show(context, "User not found");
        log(result.toString());
        log("Failed ${res.statusCode}");
        return false;
      }
    } catch (e) {
      log("SignIn Error=> $e");
      return false;
    }
  }

  Timer? _timer;
  static const int _minutesRemaining = 5;

  // Method to start the logout timer
  void startLogoutTimer(var context) {
    // Cancel the previous timer if it exists
    // Start a new timer for logout
    if (_timer != null) {
      _timer!.cancel();
    }
    _timer = Timer(const Duration(minutes: _minutesRemaining), () {
      // Automatically log out the user after timer expiry
      logout(context);
    });
  }

  // Method to handle user logout
  void logout(BuildContext context) {
    // Cancel the timer when the user logs out
    // _timer!.cancel();
    showDialog(
      context: context,
      barrierDismissible:
          false, // Set to true if you want to allow dismissing the dialog by tapping outside it
      builder: (BuildContext context) {
        return BackdropFilter(
          filter: ImageFilter.blur(
              sigmaX: 20, sigmaY: 20), // Adjust the blur intensity as needed
          child: Container(
            height: 100,
            child: AlertDialog(
              title: const Center(
                child: Icon(
                  size: 60,
                  Icons.logout_outlined,
                  color: greenColor,
                ),
              ),
              content: Padding(
                padding: EdgeInsets.only(left: 0.0),
                child: Container(
                  height: 50,
                  child: Column(
                    // crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Center(
                        child: Text(
                          'Login again to continue using Gonana',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                Center(
                  child: DialogGradientButton(
                    title: 'Login',
                    onPressed: () async {
                      bool cleared = false;
                      SharedPreferences preferences =
                          await SharedPreferences.getInstance();
                      cleared = await preferences.remove("token");
                      if (cleared) {
                        print("cleared");
                        Get.offAll(() => const Splash4());
                        Navigator.pop(context);
                      }
                    },
                  ),
                ),
                // Padding(
                //   padding: const EdgeInsets.only(bottom: 10, top: 20),
                //   child: Center(
                //     child: DialogWhiteButton(
                //       title: 'No, go back',
                //       onPressed: () {
                //         Get.back();
                //       },
                //     ),
                //   ),
                // ),
              ],
            ),
          ),
        );
      },
    );
    // Other logout logic
  }
}

class VersionUtil {
  static Future<String> getCurrentVersion() async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    return packageInfo.version;
  }
}
