import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:gonana/features/controllers/auth/sign_in_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SessionTimeoutListener extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final VoidCallback onTimeout;

  const SessionTimeoutListener({
    super.key,
      required this.child,
      required this.duration,
    required this.onTimeout,
  });

  @override
  State<SessionTimeoutListener> createState() => _SessionTimeoutListenerState();
}

class _SessionTimeoutListenerState extends State<SessionTimeoutListener> {
  final SignInController signInController = Get.find<SignInController>();
  Timer? _timer;
  Timer? _checkTokenTimer;
  bool _hasToken = false;
  bool _isDialogShown = false; // Track if timeout dialog is already shown

  Future<void> _checkToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      final newHasToken = token != null && token.isNotEmpty;
      
      if (newHasToken != _hasToken) {
        debugPrint('SessionTimeout: Token state changed - hasToken: $newHasToken');
        setState(() {
          _hasToken = newHasToken;
          // Reset dialog flag when token changes (user logged in/out)
          if (!newHasToken) {
            _isDialogShown = false;
          }
        });
        
        if (_hasToken) {
          debugPrint('SessionTimeout: Token detected, starting timer');
          _isDialogShown = false; // Reset flag on new login
          _startTimer();
        } else {
          debugPrint('SessionTimeout: Token removed, canceling timer');
          _cancelTimer();
          _isDialogShown = false; // Reset flag when logged out
        }
      } else if (_hasToken && !_isDialogShown) {
        // Token still exists and dialog not shown, ensure timer is running
        if (_timer == null || !_timer!.isActive) {
          debugPrint('SessionTimeout: Token exists but timer not active, restarting');
          _startTimer();
        }
      }
    } catch (e) {
      debugPrint('SessionTimeout: Error checking token: $e');
    }
  }

  void _startTimer() {
    if (!_hasToken) {
      debugPrint('SessionTimeout: Cannot start timer - no token');
      return;
    }
    
    // Don't start timer if dialog is already shown
    if (_isDialogShown) {
      debugPrint('SessionTimeout: Timer not started - dialog already shown');
      return;
    }
    
    _timer?.cancel();
    debugPrint('SessionTimeout: Timer reset for ${widget.duration.inMinutes} minutes');
    _timer = Timer(widget.duration, () {
      debugPrint('SessionTimeout: Timer expired, checking token...');
      if (_hasToken && !_isDialogShown) {
        debugPrint('SessionTimeout: Token still present, calling onTimeout');
        _isDialogShown = true; // Mark dialog as shown to prevent multiple dialogs
        widget.onTimeout();
      } else {
        debugPrint('SessionTimeout: Token no longer present or dialog already shown, skipping timeout');
      }
    });
  }

  void _cancelTimer() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void initState() {
    super.initState();
    // Check token immediately
    _checkToken();
    // Check token periodically to catch login/logout events
    _checkTokenTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      _checkToken();
    });
  }

  @override
  void dispose() {
    _cancelTimer();
    _checkTokenTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) {
        if (_hasToken) {
          debugPrint('SessionTimeout: User interaction detected (pointer down), resetting timer');
          _startTimer();
        }
      },
      onPointerMove: (_) {
        if (_hasToken) {
          debugPrint('SessionTimeout: User interaction detected (pointer move), resetting timer');
          _startTimer();
        }
      },
      onPointerSignal: (_) {
        if (_hasToken) {
          debugPrint('SessionTimeout: User interaction detected (pointer signal), resetting timer');
          _startTimer();
        }
      },
      onPointerHover: (_) {
        if (_hasToken) {
          debugPrint('SessionTimeout: User interaction detected (pointer hover), resetting timer');
          _startTimer();
        }
      },
      child: widget.child,
    );
  }
}
