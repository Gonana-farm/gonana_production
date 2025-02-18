import '../../services/local_auth_service.dart';

class Helper {
  static bool checkForLowerCase(String? password) {
    if (password!.contains(RegExp('[a-z]'))) {
      return true;
    }
    return false;
  }

  static Future<bool> getBiometrics() async {
    bool authenticate = await LocalAuth.authenticate();
    return authenticate;
  }

}