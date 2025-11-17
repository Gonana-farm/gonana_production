import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:gonana/features/controllers/auth/sign_in_controller.dart';

class SessionTimeoutListener extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final VoidCallback onTimeout;
  final bool enabled;

  const SessionTimeoutListener(
      {super.key,
      required this.child,
      required this.duration,
      required this.onTimeout,
      this.enabled = true});

  @override
  State<SessionTimeoutListener> createState() => _SessionTimeoutListenerState();
}

class _SessionTimeoutListenerState extends State<SessionTimeoutListener> {
  final SignInController signInController = Get.put(SignInController());
  Timer? _timer;

  void _startTimer() {
    if (!widget.enabled) return;
    _timer?.cancel();
    _timer = Timer(widget.duration, () {
      if (widget.enabled) {
        widget.onTimeout();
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
    if (widget.enabled) {
      _startTimer();
    }
  }

  @override
  void didUpdateWidget(covariant SessionTimeoutListener oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enabled != widget.enabled) {
      if (widget.enabled) {
        _startTimer();
      } else {
        _cancelTimer();
      }
    } else if (oldWidget.duration != widget.duration && widget.enabled) {
      _startTimer();
    }
  }

  @override
  void dispose() {
    _cancelTimer();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _startTimer(),
      onPointerMove: (_) => _startTimer(),
      onPointerSignal: (_) => _startTimer(),
      onPointerHover: (_) => _startTimer(),
      child: widget.child,
    );
  }
}
