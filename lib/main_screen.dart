import 'package:flutter/material.dart';

import 'core/widgets/app_bottomnavbar.dart';
import 'features/homepage/controllers/dashboard_controller.dart';
import 'features/homepage/views/homepage_view.dart';
import 'features/finance/views/finance_view.dart';
import 'features/auth/views/credit_score_view.dart'; // ← đúng folder
import 'features/health_score/views/health_score_view.dart';
import 'features/profile/views/profile_view.dart';
import 'features/health_score/controllers/health_score_controller.dart';
import 'features/profile/controllers/profile_controller.dart';
import 'features/finance/controllers/finance_controller.dart';

class MainScreen extends StatefulWidget {
  final String token;

  const MainScreen({super.key, required this.token});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  late final DashboardController _dashboardController;
  late final HealthScoreController _healthScoreController;
  late final ProfileController _profileController;
  late final FinanceController _financeController;
  late final List<Widget> _pages;

  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();

    _dashboardController = DashboardController(token: widget.token);
    _healthScoreController = HealthScoreController(token: widget.token);
    _profileController = ProfileController(token: widget.token);
    _financeController = FinanceController(token: widget.token);
    _pages = [
      HomepageView(
        controller: _dashboardController,
        onProfileTap: _openProfile,
      ), // 0 - Tổng quan
      FinanceView(
        financeController: _financeController,
        onProfileTap: _openProfile,
      ), // 1 - Tài chính
      CreditScoreView(), // 2 - Tín dụng
      HealthScoreView(controller: _healthScoreController), // 3 - Sức khỏe
      ProfileView(profileController: _profileController), // 4 - Cá nhân
    ];
  }

  void _openProfile() {
    setState(() => _currentIndex = 4);
    _profileController.loadprofile();
  }

  @override
  void dispose() {
    _dashboardController.dispose();
    _profileController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() => _currentIndex = index);
          if (index == 0) {
            _dashboardController.loadDashboard();
          } else if (index == 1) {
            _financeController.loadfinance();
          } else if (index == 4) {
            _profileController.loadprofile();
          }
        },
      ),
    );
  }
}
