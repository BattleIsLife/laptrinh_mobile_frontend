import 'package:flutter/material.dart';

import 'components/monthly_summary_card.dart';
import 'components/category_list_card.dart';
import 'components/policy.dart';
import '../controllers/finance_controller.dart';

class FinanceView extends StatefulWidget {
  final FinanceController financeController;
  final VoidCallback? onProfileTap;

  const FinanceView({
    super.key,
    required this.financeController,
    this.onProfileTap,
  });
  @override
  State<FinanceView> createState() => _FinanceViewState();
}

class _FinanceViewState extends State<FinanceView> {
  @override
  void initState() {
    super.initState();
    widget.financeController.loadfinance();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        toolbarHeight: 64,
        backgroundColor: const Color(0xFFF7F8FC),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        leadingWidth: 56,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16, top: 10, bottom: 10),
          child: DecoratedBox(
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
        ),
        titleSpacing: 8,
        title: const Text('Quản lý tài chính'),
        titleTextStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: Color(0xFF0F172A),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: IconButton(
              tooltip: 'Trang cá nhân',
              onPressed: widget.onProfileTap,
              icon: const CircleAvatar(
                radius: 16,
                backgroundColor: Color(0xFF1E40AF),
                child: Icon(
                  Icons.person_outline,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: widget.financeController,
        builder: (context, child) {
          return _buildBody();
        },
      ),
    );
  }

  Widget _buildBody() {
    if (widget.financeController.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    final finance = widget.financeController.finance;
    if (finance == null) {
      return const Center(child: Text('Không có dữ liệu tài chính'));
    }
    return RefreshIndicator(
      onRefresh: widget.financeController.loadfinance,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          children: [
            SizedBox(height: 8),
            MonthlySummaryCard(finance: finance),
            SizedBox(height: 8),
            CategoryListCard(
              finance: finance,
              onRefresh: () => widget.financeController.loadfinance(),
            ),
            SizedBox(height: 8),
            Policy(),
          ],
        ),
      ),
    ); //để có thanh trượt khi dài quá
  }
}
