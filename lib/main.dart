import 'package:flutter/material.dart';

import 'app.dart';
import 'core/navigation/app_navigator.dart';
import 'core/network/api_client.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  ApiClient.onUnauthorized = () {
    AppNavigator.toLogin(
      message: 'Phiên đăng nhập không hợp lệ hoặc đã hết hạn. Vui lòng đăng nhập lại.',
    );
  };

  // ApiClient.setAuthToken(
  //   'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6MiwiaWF0IjoxNzk2MDY0NDMxLCJleHAiOjE3OTg2NTY0MzF9.fPQA8qnsYw3KryFkw3q3vnu4c5JO5jisz7JqkkPopyw',
  // );
  runApp(const App());
}
   