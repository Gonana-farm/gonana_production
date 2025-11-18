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

import 'package:gonana/core/di/app_bindings.dart';
import 'package:gonana/core/storage/storage_service.dart';
import 'package:gonana/features/controllers/auth/get_details.dart';

late Future<bool> fetchData;
GetDetailsController? detailsController;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize GetX with bindings
  Get.config(
    enableLog: true,
    defaultPopGesture: true,
    defaultTransition: Transition.cupertino,
  );
  
  // Initialize dependencies
  final bindings = AppBindings();
  bindings.dependencies();
  
  // Initialize storage service
  await StorageService.instance.init();
  
  // Initialize push notifications
  PushNotifier().initPlatform();
  
  // Initialize details controller after bindings
  detailsController = Get.find<GetDetailsController>();
  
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
  // Use Get.find() instead of Get.put() - controllers are already registered in bindings
  late final UserController userController = Get.find<UserController>();
  late final SignInController signInController = Get.find<SignInController>();
  
  @override
  void initState() {
    super.initState();
    getToken();
    setState(() {
      fetchData = detailsController?.getUserDetails() ?? Future.value(false);
    });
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
    final storage = StorageService.instance;
    registrationStage = storage.getRegistrationStage();
    bool? BVNisSubmited = storage.getBool('bvnSubmission');
    print("BVN status $BVNisSubmited");
  }

  void getToken() async {
    // StorageService is already initialized in main()
    // Token is now accessed via StorageService.instance.getToken()
  }

  bool showLoading = true;

  int minutes = 5;

  // final _navKey = GlobalKey<NavigatorSate>();
  @override
  Widget build(BuildContext context) {
    final storage = StorageService.instance;
    final token = storage.getToken();

    return SessionTimeoutListener(
      duration: Duration(minutes: minutes),
      onTimeout: () {
        print(signInController.isSignedIn.value);
        print("Time out");
        signInController.logout(context);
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
