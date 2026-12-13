import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../homepage/controllers/dashboard_controller.dart';
import '../../homepage/models/dashboard_model.dart';
import 'components/alerts_section.dart';
import 'components/credit_score_card.dart';
import 'components/financial_health_card.dart';
import 'components/monthly_finance_card.dart';

class HomepageView extends StatefulWidget {
  final String? token;
  final DashboardController? controller;

  const HomepageView({super.key, this.token, this.controller});

  @override
  State<HomepageView> createState() => _HomepageViewState();
}

class _HomepageViewState extends State<HomepageView> {
  late final DashboardController _controller;
  bool _ownsController = false;

  @override
  void initState() {
    super.initState();
    if (widget.controller != null) {
      _controller = widget.controller!;
    } else {
      _controller = DashboardController(token: widget.token);
      _ownsController = true;
    }
    _controller.loadDashboard();
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _controller,
          builder: (context, _) {
            if (_controller.isLoading && _controller.data == null) {
              return const Center(child: CircularProgressIndicator());
            }

            if (_controller.errorMessage != null && _controller.data == null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _controller.errorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppTheme.textPrimary),
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed: () => _controller.loadDashboard(),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Thử lại'),
                      ),
                    ],
                  ),
                ),
              );
            }

            final data = _controller.data;
            final userInfo = data?.userInfo;

            return RefreshIndicator(
              onRefresh: _controller.loadDashboard,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    _buildTopBar(userInfo),
                    _buildGreeting(userInfo),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          FinancialHealthCard(summary: data?.financialHealth),
                          const SizedBox(height: 16),
                          MonthlyFinanceCard(summary: data?.monthlyFinance),
                          const SizedBox(height: 16),
                          CreditScoreCard(summary: data?.creditScore),
                          const SizedBox(height: 20),
                          AlertsSection(alerts: data?.alerts ?? const []),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTopBar(DashboardUserInfo? userInfo) {
    final unread = userInfo?.unreadNotifications ?? 0;
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF1E40AF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.account_balance_outlined,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          const Text(
            'Tổng quan',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const Spacer(),
          Stack(
            children: [
              IconButton(
                icon: const Icon(
                  Icons.notifications_outlined,
                  color: AppTheme.textPrimary,
                ),
                onPressed: () {},
              ),
              if (unread > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Color(0xFFEF4444),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      unread > 99 ? '99+' : '$unread',
                      style: const TextStyle(
                        fontSize: 9,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          _buildAvatar(userInfo?.fullName, radius: 18),
        ],
      ),
    );
  }

  Widget _buildGreeting(DashboardUserInfo? userInfo) {
    final fullName = (userInfo?.fullName.trim().isNotEmpty ?? false)
        ? userInfo!.fullName
        : 'Người dùng';
    return Container(
      color: Colors.white,
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Row(
        children: [
          _buildAvatar(userInfo?.fullName, radius: 22),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Chào buổi sáng,',
                style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
              ),
              Text(
                fullName,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar(String? fullName, {required double radius}) {
    final name = (fullName ?? '').trim();
    final nameParts = name.split(RegExp(r'\s+'));
    final initial = name.isEmpty ? '?' : nameParts.last[0].toUpperCase();
    const colors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.red,
      Colors.teal,
      Colors.indigo,
      Colors.pink,
    ];

    return CircleAvatar(
      radius: radius,
      backgroundColor: colors[name.length % colors.length],
      child: Text(
        initial,
        style: TextStyle(
          fontSize: radius * 0.64,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }
}
