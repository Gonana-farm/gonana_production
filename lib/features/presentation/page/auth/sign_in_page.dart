import 'dart:async';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:gonana/consts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../services/local_auth_service.dart';
import 'package:local_auth/local_auth.dart';
import '../../../controllers/auth/get_details.dart';
import '../../../controllers/auth/password_controller.dart';
import '../../../controllers/auth/sign_in_controller.dart';
import '../home.dart';
import '../market/market_page.dart';
import '/features/presentation/widgets/widgets.dart';
import 'package:get/get.dart';

import 'forgotpassword.dart';
import 'sign_up_page.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  String get email => _email.text;
  String get password => _password.text;
  final _signInkey = GlobalKey<FormState>();

  bool visibility = false;
  bool isLoading = false;

  bool authenticate = false;
  bool isBiometricAvailable = false;
  
  Future<void> checkBiometricAvailability() async {
    try {
      final auth = LocalAuthentication();
      isBiometricAvailable = await auth.canCheckBiometrics || await auth.isDeviceSupported();
    } catch (e) {
      isBiometricAvailable = false;
    }
  }
  
  Future<bool> getBiometrics() async {
    try {
      final result = await LocalAuth.authenticate();
      authenticate = result;
      return result;
    } catch (e) {
      debugPrint("Biometric error: $e");
      authenticate = false;
      return false;
    }
  }

  String userEmail = "";
  bool _emailMatchesCached = true;
  
  Future<void> getEmail() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      final email = prefs.getString("userEmail") ?? "";
      print("🔍 Retrieved userEmail from SharedPreferences: '$email'");
      if (mounted) {
        setState(() {
          userEmail = email;
          // Pre-fill email field if available
          if (email.isNotEmpty && _email.text.isEmpty) {
            _email.text = email;
            _emailMatchesCached = true;
          } else if (_email.text.isNotEmpty) {
            // Check if current email matches cached
            _emailMatchesCached = _email.text.trim() == email.trim();
          }
        });
      }
      print("✅ userEmail state updated: '$userEmail'");
    } catch (e) {
      debugPrint("❌ Error retrieving userEmail: $e");
    }
  }
  
  void _checkEmailMatch() {
    final currentEmail = _email.text.trim();
    final matches = currentEmail == userEmail.trim();
    if (_emailMatchesCached != matches) {
      setState(() {
        _emailMatchesCached = matches;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _initializeData();
    // Listen to email field changes to check if it matches cached email
    _email.addListener(_checkEmailMatch);
  }
  
  @override
  void dispose() {
    _email.removeListener(_checkEmailMatch);
    _email.dispose();
    _password.dispose();
    super.dispose();
  }
  
  Future<void> _initializeData() async {
    await getEmail();
    await checkBiometricAvailability();
    if (mounted) {
      setState(() {}); // Trigger rebuild to show/hide biometric button
    }
  }

  @override
  Widget build(BuildContext context) {
    // Always check for email when widget builds (e.g., after navigation from logout)
    // This ensures the biometric button shows even after logout/restart
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (mounted) {
        // Re-check email and biometric availability to ensure UI is up-to-date
        // This is especially important after logout or app restart
        final prefs = await SharedPreferences.getInstance();
        final email = prefs.getString("userEmail") ?? "";
        // If email exists in storage but not in state, or if state is empty, refresh
        if (email.isNotEmpty && (userEmail.isEmpty || userEmail != email)) {
          await getEmail();
          await checkBiometricAvailability();
        }
      }
    });
    
    SignInController signInController = Get.put(SignInController());
    return Scaffold(
        backgroundColor: const Color(0xffF1F1F1),
        // appBar: AppBar(
        //   backgroundColor: Colors.transparent,
        //   elevation: 0,
        //   leading: IconButton(
        //       onPressed: () {
        //         Navigator.pop(context);
        //       },
        //       icon: const Icon(
        //         Icons.arrow_back,
        //         color: Colors.black,
        //       )),
        // ),
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 50, 20, 10),
              child: ListView(children: [
                Container(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        'Hey There,',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1A1A1A),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'The Gonana universe is here.',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xFF444444),
                        ),
                      )
                    ],
                  ),
                ),
                const SizedBox(height: 50),
                SizedBox(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 15.0),
                          child: Form(
                            key: _signInkey,
                            //autovalidateMode: AutovalidateMode.onUserInteraction,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // const Text(
                                //   'Email',
                                //   textAlign: TextAlign.left,
                                // ),
                                EnterFormText(
                                    controller: _email,
                                    validator: emailValidator,
                                    label: 'Email',
                                    hint: 'Enter your email address',
                                    onChanged: (value) {
                                      _checkEmailMatch();
                                    }),
                                const SizedBox(height: 20),
                                const Padding(
                                  padding: EdgeInsets.only(left: 4.0, bottom: 8.0),
                                  child: Text(
                                    'Password',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                TextFormField(
                                  controller: _password,
                                  obscureText: visibility,
                                  validator: inputValidator,
                                  decoration: InputDecoration(
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      borderSide: BorderSide(
                                        color: greenColor,
                                        width: 2,
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      borderSide: const BorderSide(
                                        color: Color(0xFF444444),
                                      ),
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 16,
                                    ),
                                    suffixIcon: IconButton(
                                      onPressed: () {
                                        visibility == true
                                            ? setState(() {
                                                visibility = false;
                                              })
                                            : setState(() {
                                                visibility = true;
                                              });
                                      },
                                      icon: visibility == true
                                          ? Icon(
                                              Icons.visibility_outlined,
                                              color: greenColor,
                                            )
                                          : const Icon(
                                              Icons.visibility_off_outlined,
                                              color: Color(0xFF444444),
                                            ),
                                    ),
                                    hintText: 'Enter your password',
                                    hintStyle: const TextStyle(
                                      color: Color(0xFF444444),
                                      fontSize: 14,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(
                          height: 15,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 15.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              InkWell(
                                onTap: () {
                                  Get.to(() => ForgotPassword());
                                },
                                borderRadius: BorderRadius.circular(4),
                                child: const Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 8.0,
                                    vertical: 4.0,
                                  ),
                                  child: Text(
                                    'Forgot Password?',
                                    style: TextStyle(
                                      color: Color(0xFF29844B),
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                              if (userEmail.isNotEmpty && 
                                  isBiometricAvailable && 
                                  _emailMatchesCached)
                                InkWell(
                                  onTap: () async {
                                    try {
                                      final success = await getBiometrics();
                                      if (success) {
                                        setState(() {
                                          isLoading = true;
                                        });
                                        bool isSuccess = await signInController
                                            .signInWithBiometrics(
                                                userEmail, context);
                                        if (isSuccess) {
                                          // Navigation happens in controller, loading will stop when widget unmounts
                                          if (mounted) {
                                            setState(() {
                                              isLoading = false;
                                            });
                                          }
                                        } else {
                                          if (mounted) {
                                            setState(() {
                                              isLoading = false;
                                            });
                                          }
                                        }
                                      } else {
                                        // User cancelled biometric authentication
                                        if (mounted) {
                                          setState(() {
                                            isLoading = false;
                                          });
                                        }
                                      }
                                    } catch (e) {
                                      debugPrint("Biometric login error: $e");
                                      if (mounted) {
                                        setState(() {
                                          isLoading = false;
                                        });
                                      }
                                    }
                                  },
                                  borderRadius: BorderRadius.circular(4),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8.0,
                                      vertical: 4.0,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.fingerprint,
                                          color: greenColor,
                                          size: 20,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          'Login with biometrics',
                                          style: TextStyle(
                                            color: greenColor,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(
                          height: 20,
                        ),
                        Center(
                            child: LongGradientButton(
                                isLoading: isLoading,
                                title: 'Login',
                                onPressed: () async {
                                  setState(() {
                                    isLoading = true;
                                  });
                                  try {
                                    bool isValid =
                                        _signInkey.currentState!.validate();
                                    if (isValid) {
                                      bool isSuccess = await signInController
                                          .signIn(email, password, context);
                                      log('isSuccess: $isSuccess');
                                      if (isSuccess == true) {
                                        // Navigation happens in controller, loading will stop when widget unmounts
                                        if (mounted) {
                                          setState(() {
                                            isLoading = false;
                                          });
                                        }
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
                                    debugPrint("Login error: $e");
                                    if (mounted) {
                                      setState(() {
                                        isLoading = false;
                                      });
                                    }
                                  }
                                })),
                        const SizedBox(
                          height: 15,
                        ),
                        Center(
                          child: InkWell(
                            onTap: () {
                              Get.offAll(() => const SignUp());
                            },
                            borderRadius: BorderRadius.circular(4),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8.0,
                                vertical: 8.0,
                              ),
                              child: RichText(
                                text: TextSpan(
                                  style: const TextStyle(
                                    color: Color(0xFF444444),
                                    fontSize: 14,
                                  ),
                                  children: [
                                    const TextSpan(text: "Don't have an account? "),
                                    TextSpan(
                                      text: 'Sign up',
                                      style: TextStyle(
                                        color: greenColor,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ]),
                )
              ]),
            ),
          ),
        ));
  }
}
