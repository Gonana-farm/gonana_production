import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:gonana/consts.dart';
import 'package:gonana/features/controllers/auth/get_details.dart';
import 'package:gonana/features/controllers/auth/sign_in_controller.dart';
import 'package:gonana/features/controllers/cart/cart_controller.dart';
import 'package:gonana/features/presentation/page/auth/sign_in_page.dart';
import 'package:gonana/features/presentation/page/home.dart';
import 'package:gonana/services/push_notifier.dart';
import 'package:gonana/services/session_listener.dart';
import 'package:shared_preferences/shared_preferences.dart';
// import 'package:uni_links/uni_links.dart';
import 'package:upgrader/upgrader.dart';
import 'features/controllers/user/user_controller.dart';
import 'features/presentation/page/auth/auth_passcode.dart';
import 'features/presentation/page/auth/emailverification.dart';
import 'features/presentation/page/auth/auth_splash1.dart';
import 'features/presentation/page/auth/sign_up_page.dart';
import 'features/presentation/page/profile_photo/add_profile_photo1.dart';
// import 'features/utilities/page_routes.dart';
// import 'package:flutter/services.dart' show PlatformException;

late Future<bool> fetchData;
GetDetailsController detailsController = Get.put(GetDetailsController());
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Get.put(CartController());
  PushNotifier().initPlatform();
    runApp(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: greenColor,
        scaffoldBackgroundColor: const Color(0xffF1F1F1),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 0,
          iconTheme: IconThemeData(color: Color(0xff292D32)),
        ),
        colorScheme: ColorScheme.light(
          primary: greenColor,
          secondary: greenColor,
          surface: Colors.white,
          error: redColor,
        ),
      ),
      home: const MyApp(),
    ));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  UserController userController = Get.put(UserController());
  SignInController signInController = Get.put(SignInController());
  @override
  void initState() {
    super.initState();
    getToken();
    setState(() {
      // postController.getPosts();
      fetchData = detailsController.getUserDetails();
    });
    // initUniLinks();
    setStage();
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) {
        setState(() {
          showLoading = false;
        });
      }
    });
  }


  int? registrationStage;
  setStage() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    registrationStage = prefs.getInt('registrationStage');
    bool? BVNisSubmited = prefs.getBool('bvnSubmission');
    print("BVN status $BVNisSubmited");
  }

  void getToken() async {
    prefs = await SharedPreferences.getInstance();
  }

  bool showLoading = true;

  var token;
  SharedPreferences? prefs;

  int minutes = 5;

  // final _navKey = GlobalKey<NavigatorSate>();
  @override
  Widget build(BuildContext context) {
    token = prefs?.getString('token') ?? null;
    return SessionTimeoutListener(
      duration: Duration(minutes: minutes),
      onTimeout: () {
        print(signInController.isSignedIn.value);
        print("Time out");
        signInController.logout(context);
        // if (signInController.isSignedIn.value) {
        //   print(signInController.isSignedIn.value);
        //   print("Time out");
        //   signInController.logout(context);
        // } else {
        //   print("Time out ??");
        //   setState(() {
        //     minutes = 5;
        //   });
        // }
        // Get.to(() => const Login());
      },
      // child: Directionality(
      //   textDirection: TextDirection.ltr,
      //   child: FutureBuilder<bool>(
      //     future: fetchData,
      //     builder: (context, snapshot) {
      //       if (snapshot.connectionState == ConnectionState.waiting) {
      child: showLoading
          ? Container(
              decoration: const BoxDecoration(
                  gradient: LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: [Color(0xff29844B), Color(0xff003633)])),
              child: Center(
                child: Container(
                  // height: 150,
                  // width: 150,
                  child: Stack(
                    alignment: AlignmentDirectional.center,
                    children: [
                      Center(child: Image.asset('assets/images/whit1.png')),
                    ],
                  ),
                  // CircularProgressIndicator(
                  //   color: Color.fromRGBO(41, 132, 75, 1),
                  // )),
                ),
              ))
          : GetMaterialApp(
              debugShowCheckedModeBanner: false,
              theme: ThemeData(
                primaryColor: greenColor,
                scaffoldBackgroundColor: const Color(0xffF1F1F1),
                appBarTheme: const AppBarTheme(
                  backgroundColor: Colors.white,
                  elevation: 0,
                  iconTheme: IconThemeData(color: Color(0xff292D32)),
                ),
                colorScheme: ColorScheme.light(
                  primary: greenColor,
                  secondary: greenColor,
                  surface: Colors.white,
                  error: redColor,
                ),
              ),
              home: token != null && registrationStage == 5
                  ? UpgradeAlert(child: const Login())
                  // ? UpgradeAlert(child:  HomePage(navIndex: 0))
                  : token != null && registrationStage == 4
                      ? const SetPasscode()
                      : token != null && registrationStage == 3
                          ? const AddProfilePhoto()
                          : token != null && registrationStage == 2
                              ? const Verification()
                              : token != null && registrationStage == 1
                                  ? const SignUp()
                                  : const Splash1(),
            ),
    );
  }
}
