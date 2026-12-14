import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';

/// Logs the user out after [timeout] without any interaction.
///
/// - Every tap/scroll anywhere in the app calls [touch] (see the Listener
///   in main.dart), which restarts the countdown.
/// - If the app goes to the background, the countdown is checked again on
///   return: after [timeout] or more away, the session is closed.
/// - Only active between [start] (successful login) and [stop] (logout).
class SessionTimeout with WidgetsBindingObserver {
  SessionTimeout._();
  static final SessionTimeout instance = SessionTimeout._();

  static const Duration timeout = Duration(minutes: 2);

  Timer? _timer;
  DateTime _lastActivity = DateTime.now();
  bool _active = false;
  bool _observing = false;

  bool get isActive => _active;

  /// Call right after a successful login.
  void start() {
    _active = true;
    if (!_observing) {
      WidgetsBinding.instance.addObserver(this);
      _observing = true;
    }
    touch();
  }

  /// Call on logout: the countdown stops until the next login.
  void stop() {
    _active = false;
    _timer?.cancel();
    _timer = null;
  }

  /// Registers user activity and restarts the countdown.
  void touch() {
    if (!_active) return;
    _lastActivity = DateTime.now();
    _schedule(timeout);
  }

  void _schedule(Duration delay) {
    _timer?.cancel();
    _timer = Timer(delay, _expire);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_active || state != AppLifecycleState.resumed) return;
    // Timers may not fire while the app is in the background:
    // check the real elapsed time when the user comes back.
    final elapsed = DateTime.now().difference(_lastActivity);
    if (elapsed >= timeout) {
      _expire();
    } else {
      _schedule(timeout - elapsed);
    }
  }

  Future<void> _expire() async {
    if (!_active) return;
    stop();
    if (Get.isRegistered<AuthentificationController>()) {
      await Get.find<AuthentificationController>().logout(expired: true);
    }
  }
}
