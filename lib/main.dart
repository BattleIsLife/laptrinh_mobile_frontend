import 'package:flutter/material.dart';

import 'app.dart';
import 'core/network/api_client.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  ApiClient.setAuthToken(
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6MSwiaWF0IjoxNzk2MDM5NDgxLCJleHAiOjE3OTg2MzE0ODF9.JbyNUGiGEyoPB6xZRQXklwBNFLCbmkB71IuUDgcLHIM',
  );
  runApp(const App());
}
   