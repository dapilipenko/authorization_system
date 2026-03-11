import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../core/constants/api_constants.dart';

/// Service that tracks user inactivity and triggers a callback
/// when the user has been inactive for a specified duration.
class InactivityService {
  Timer? _timer;
  final Duration timeout;
  final VoidCallback onTimeout;

  InactivityService({Duration? timeout, required this.onTimeout})
    : timeout = timeout ?? ApiConstants.inactivityTimeout;

  void startTimer() {
    _timer?.cancel();
    _timer = Timer(timeout, () {
      onTimeout();
    });
  }

  void resetTimer() {
    _timer?.cancel();
    startTimer();
  }

  void stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void dispose() {
    stopTimer();
  }
}

/// Widget that wraps the app and detects user inactivity.
/// Resets the timer on any user interaction.
class InactivityDetector extends StatefulWidget {
  final Widget child;
  final InactivityService inactivityService;

  const InactivityDetector({
    super.key,
    required this.child,
    required this.inactivityService,
  });

  @override
  State<InactivityDetector> createState() => _InactivityDetectorState();
}

class _InactivityDetectorState extends State<InactivityDetector> {
  @override
  void initState() {
    super.initState();
    widget.inactivityService.startTimer();
  }

  @override
  void dispose() {
    widget.inactivityService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => widget.inactivityService.resetTimer(),
      onPointerMove: (_) => widget.inactivityService.resetTimer(),
      onPointerUp: (_) => widget.inactivityService.resetTimer(),
      behavior: HitTestBehavior.translucent,
      child: widget.child,
    );
  }
}
