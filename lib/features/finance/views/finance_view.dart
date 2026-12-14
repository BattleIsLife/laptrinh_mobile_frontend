import 'package:flutter/material.dart';

import 'components/monthly_summary_card.dart';
import 'components/category_list_card.dart';
import 'components/policy.dart';
import '../controllers/finance_controller.dart';

class FinanceView extends StatefulWidget {
  final FinanceController financeController;
  const FinanceView({super.key, required this.financeController});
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
        leading: Padding(padding: const EdgeInsets.all(8)), //căn trái
        title: const Text('Quản lý tài chính'),
        actions: [
          //căn phải
          IconButton(
            onPressed: () => {},
            icon: const Icon(Icons.notifications_outlined),
          ),
          Padding(
            padding: const EdgeInsets.only(
              right: 8,
            ), // giúp tách padding bên phải một khoảng 8
            child: CircleAvatar(radius: 16),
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
