import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:gonana/services/local_auth_service.dart';

/// A reusable mixin for biometric authentication
/// When biometrics succeeds, it directly executes the action without passcode verification
mixin BiometricAuthMixin<T extends StatefulWidget> on State<T> {
  bool _isBiometricAvailable = false;
  bool get isBiometricAvailable => _isBiometricAvailable;

  /// Check if biometric authentication is available
  Future<void> checkBiometricAvailability() async {
    try {
      final auth = LocalAuthentication();
      final canCheck = await auth.canCheckBiometrics;
      final isSupported = await auth.isDeviceSupported();
      final availableBiometrics = await auth.getAvailableBiometrics();
      
      _isBiometricAvailable = (canCheck || isSupported) && availableBiometrics.isNotEmpty;
      
      // If still false, try one more time after a short delay (sometimes needs time to initialize)
      if (!_isBiometricAvailable) {
        await Future.delayed(const Duration(milliseconds: 300));
        final retryCanCheck = await auth.canCheckBiometrics;
        final retryIsSupported = await auth.isDeviceSupported();
        final retryAvailableBiometrics = await auth.getAvailableBiometrics();
        _isBiometricAvailable = (retryCanCheck || retryIsSupported) && retryAvailableBiometrics.isNotEmpty;
      }
    } catch (e) {
      debugPrint("Biometric availability check error: $e");
      _isBiometricAvailable = false;
    }
  }

  /// Handle biometric authentication and execute the action directly if successful
  /// [onSuccess] is the callback to execute when biometric authentication succeeds
  /// [onError] is optional callback for error handling
  Future<void> handleBiometricAuth({
    required Future<void> Function() onSuccess,
    Function(String)? onError,
  }) async {
    try {
      final authenticated = await LocalAuth.authenticate();
      if (authenticated && mounted) {
        // Biometric authentication successful - skip passcode and execute action directly
        await onSuccess();
      } else if (mounted) {
        // User cancelled or authentication failed
        if (onError != null) {
          onError('Biometric authentication cancelled or failed');
        }
      }
    } catch (e) {
      debugPrint("Biometric error: $e");
      if (mounted && onError != null) {
        onError('Biometric authentication error: $e');
      }
    }
  }
}

