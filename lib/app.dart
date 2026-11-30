import 'package:flutter/material.dart';

import 'core/navigation/app_navigator.dart';
import 'core/network/api_client.dart';
import 'core/theme/app_theme.dart';
import 'features/asset/controllers/asset_controller.dart';
import 'features/asset/services/mock_asset_service.dart';
import 'features/asset/views/assets_view.dart';
import 'features/auth/views/login_view.dart';
import 'features/auth/views/income_list_view.dart';
import 'features/auth/views/expense_list_view.dart';

import 'features/credit_account/views/credit_account_form_view.dart';
import 'features/debt/views/debt_view.dart';
import 'features/debt/controllers/debt_controller.dart';
import 'features/credit_account/controllers/credit_controller.dart';
import 'features/credit_account/services/mock_credit_service.dart';
import 'features/credit_account/views/credit_accounts_view.dart';
import 'features/health_score/controllers/health_score_controller.dart';
import 'features/health_score/services/mock_health_score_service.dart';
import 'features/health_score/views/health_score_view.dart';
import 'features/homepage/views/components/credit_score_card.dart';
import 'features/saving/controllers/saving_controller.dart';
import 'features/saving/services/mock_saving_service.dart';
import 'features/saving/views/savings_view.dart';
/// Root Application Widget configuring theme and home route.
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: AppNavigator.navigatorKey,
      title: 'Flutter Auth MVC',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const AuthGate(),
    );
  }
}


class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    if (!ApiClient.isTokenValid()) {
      return const LoginView();
    }
    return const CreditAccountsView();
  }
}
