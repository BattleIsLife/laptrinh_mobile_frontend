import 'package:flutter/material.dart';

import '../../debt/views/add_debt_sheet.dart';
import '../../debt/models/debt.dart';

import '../../debt/views/components/debt_list_body.dart';
import '../../debt/views/components/debt_summary_header.dart';
import '../../debt/views/debt_detail_view.dart';
import '../../debt/controllers/debt_controller.dart';
import '../../debt/controllers/debt_payment_controller.dart';

class DebtView extends StatefulWidget {
  final DebtController? debtController;
  const DebtView({super.key, this.debtController});

  @override
  State<DebtView> createState() => _DebtViewState();
}

class _DebtViewState extends State<DebtView> {
  late final DebtController _debtController;
  Future<void> _openDebtDetail(Debt debt) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DebtDetailView(
          debtId: debt.id,
          debtController: _debtController,
          debtPaymentController: DebtPaymentController(),
        ),
      ),
    );
    if (mounted) {
      await _debtController.loaddebt();
    }
  }

  @override
  void initState() {
    super.initState();
    _debtController = widget.debtController ?? DebtController();
    _debtController.loaddebt();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 60,
        backgroundColor: const Color(0xFFF7F8FC),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleSpacing: 8,
        title: const Text('Quản lý khoản nợ'),
        titleTextStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: Color(0xFF0F172A),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: Color(0xFF1E40AF),
              child: Icon(Icons.person_outline, color: Colors.white, size: 18),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => AddDebtSheet(debtController: _debtController),
            ),
          );
        },
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text(
          'Thêm khoản nợ',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: ListenableBuilder(
        listenable: _debtController,
        builder: (context, _) {
          if (_debtController.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          final debt = _debtController.debt;
          if (debt.isEmpty) {
            return Center(
              child: Text(_debtController.errorMessage ?? 'Chưa có khoản nợ'),
            );
          }
          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DebtSummaryHeader(
                    debts: debt,
                    debtController: _debtController,
                  ),
                  const SizedBox(height: 16),
                  DebtListBody(onDebtTap: _openDebtDetail, debts: debt),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
