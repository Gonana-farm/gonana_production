import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:gonana/consts.dart';
import 'package:gonana/core/base/base_controller.dart';
import 'package:gonana/core/storage/storage_service.dart';
import 'package:gonana/features/controllers/user/user_controller.dart';
import 'package:gonana/features/data/models/user_model.dart';
import 'package:gonana/features/utilities/api_routes.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../presentation/page/auth/auth_splash4.dart';
import '../../presentation/page/home.dart';
import '../../presentation/widgets/widgets.dart';

class SignInController extends BaseController {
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
    return _loginWithCredentials(
      email: email,
      password: password,
      context: context,
      persistPassword: true,
    );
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
      double versionDifference = compareVersions(currentVersion, userVersion);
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

  Future<bool> signInWithBiometrics(String email, BuildContext context) async {
    final storage = StorageService.instance;
    final savedPassword = await storage.getPasswordForEmail(email);

    if (savedPassword == null || savedPassword.isEmpty) {
      ErrorSnackbar.show(
        context,
        'Biometric login unavailable. Please login with your password once to enable it.',
      );
      return false;
    }

    return _loginWithCredentials(
      email: email,
      password: savedPassword,
      context: context,
      persistPassword: false,
    );
  }

  Future<bool> _loginWithCredentials({
    required String email,
    required String password,
    required BuildContext context,
    required bool persistPassword,
  }) async {
    try {
      print("🔵 Authentication started...");

      final data = {
        'email': email,
        'password': password,
        'account_type': "FARMER"
      };

      print("🟡 Sending login request...");
      final res = await apiRepository.post(data, ApiRoute.login);
      print("🟡 Response received!");

      final result = jsonDecode(res.body);
      log("🟢 Result: $result");
      print("🟢 Status Code: ${res.statusCode}");

      if (res.statusCode == 201) {
        print("✅ Login successful!");

        token = result["token"];
        userEmail = email;

        final storage = StorageService.instance;
        await storage.setToken(token);
        userController.updateEmail(email);
        await storage.setUserEmail(userEmail);
        if (persistPassword) {
          await storage.savePasswordForEmail(email, password);
          print("🟢 Password stored securely for biometrics.");
        }

        print("🟢 Session stored locally.");

        await userController.fetchUserByEmail();
        print("🟢 User data fetched: ${userController.userModel.value.email}");

        isSignedIn = true.obs;
        print("🟢 isSignedIn set to true.");

        print("✅ Navigating to HomePage...");
        await Future.delayed(const Duration(milliseconds: 300), () {
          Get.offAll(() => HomePage(navIndex: 0));
        });
        print("✅ Navigation to HomePage complete!");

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
  void logout(BuildContext? context) {
    // Cancel timer immediately - stop it from running while dialog is shown
    _timer?.cancel();
    _timer = null;

    final storage = StorageService.instance;

    // Use showDialog to get the dialog context for proper closing
    showDialog(
      context: context ?? Get.context!,
      barrierDismissible: false,
      barrierColor: Colors.black54,
      builder: (dialogContext) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Center(
              child: Icon(
                size: 60,
                Icons.logout_outlined,
                color: greenColor,
              ),
            ),
            content: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.0),
              child: Text(
                'Login again to continue using Gonana',
                textAlign: TextAlign.center,
              ),
            ),
            actions: [
              Center(
                child: DialogGradientButton(
                  title: 'Login',
                  onPressed: () async {
                    // STEP 1: Close dialog FIRST using Navigator.pop with dialog's context
                    Navigator.of(dialogContext, rootNavigator: true).pop();

                    // STEP 2: Wait for dialog to fully close before proceeding
                    await Future.delayed(const Duration(milliseconds: 300));

                    // STEP 3: Now clear session data and navigate
                    try {
                      await storage.removeToken();
                      await storage.setRegistrationStage(1);
                      // Keep email for next login - don't clear it
                    } catch (e) {
                      log('Error clearing storage during logout: $e');
                    }

                    // STEP 4: Navigate to splash screen (dialog should be closed by now)
                    Get.offAll(() => const Splash4());
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class VersionUtil {
  static Future<String> getCurrentVersion() async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    return packageInfo.version;
  }
}
