import 'package:flutter/material.dart';

import 'core/widgets/app_bottomnavbar.dart';
import 'features/homepage/views/homepage_view.dart'; // Tổng quan
import 'features/finance/views/finance_view.dart'; // Tài chính
import 'features/health_score/views/health_score_view.dart'; // Đánh giá
import 'features/profile/views/profile_view.dart';
import 'features/health_score/controllers/health_score_controller.dart';
import 'features/profile/controllers/profile_controller.dart';
import 'features/auth/controllers/credit_score_controller.dart';
import 'features/auth/views/credit_score_view.dart';

class MainScreen extends StatefulWidget {
  final String token;

  const MainScreen({super.key, required this.token});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  late final CreditScoreController _healthScoreController;
  late final ProfileController _profileController;
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();

    _healthScoreController = CreditScoreController();

    _profileController = ProfileController(token: widget.token);

    _pages = [
      const FinanceView(),
      const FinanceView(),
      CreditScoreView(controller: _healthScoreController),
      ProfileView(profileController: _profileController),
    ];
  }

  @override
  void dispose() {
    _profileController.dispose();

    super.dispose();
  }

  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }
}
