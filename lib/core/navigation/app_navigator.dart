import 'package:flutter/material.dart';
import '../../features/auth/views/login_view.dart';

class AppNavigator {
  static final GlobalKey<NavigatorState> navigatorKey =
  GlobalKey<NavigatorState>();

  static bool _isRedirectingToLogin = false;

  /// Điều hướng về Login và xóa toàn bộ stack màn hình trước đó.
  static void toLogin({String? message}) {
    if (_isRedirectingToLogin) return;
    final navigator = navigatorKey.currentState;
    if (navigator == null) return;

    _isRedirectingToLogin = true;

    navigator.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginView()),
          (route) => false,
    );

    if (message != null && navigatorKey.currentContext != null) {
      ScaffoldMessenger.of(navigatorKey.currentContext!).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }

    // Reset cờ sau khi điều hướng xong để các lần sau vẫn hoạt động
    Future.microtask(() => _isRedirectingToLogin = false);
  }
}