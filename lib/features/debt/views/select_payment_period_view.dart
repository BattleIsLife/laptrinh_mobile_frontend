import 'package:flutter/material.dart';
import 'package:frontend/features/debt/models/debt.dart';

import '../views/components/payment_period_list.dart';
import '../controllers/debt_payment_controller.dart';
import '../models/payment.dart';
import '../../debt/views/record_payment_view.dart';

import '../../../core/theme/app_theme.dart';

class SelectPaymentPeriodView extends StatefulWidget {
  final Debt debt;
  final DebtPaymentController debtPaymentController;
  const SelectPaymentPeriodView({
    super.key,
    required this.debt,
    required this.debtPaymentController,
  });
  @override
  State<SelectPaymentPeriodView> createState() =>
      _SelectPaymentPeriodViewState();
}

class _SelectPaymentPeriodViewState extends State<SelectPaymentPeriodView> {
  DebtPayment? _selectedPayment;
  @override
  void initState() {
    super.initState();
    widget.debtPaymentController.loadUnpayment();
  }

  void _onPeriodTap(DebtPayment payment) {
    setState(() {
      _selectedPayment = payment; // user bấm vào kỳ nào → lưu lại
    });
  }

  String formatVnd(double amount) {
    return amount.round().toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    );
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
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: Color(0xFF0F172A)),
        ),
        title: const Text('Chọn Kỳ Thanh Toán'),
        titleTextStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: Color(0xFF0F172A),
        ),
      ),
      body: ListenableBuilder(
        listenable: widget.debtPaymentController,
        builder: (context, _) {
          if (widget.debtPaymentController.isLoadingUnpaid) {
            return const Center(child: CircularProgressIndicator());
          }
          final payments = widget.debtPaymentController.unPayment
              .where((p) => p.debtId == widget.debt.id)
              .toList();

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.account_balance_outlined,
                                  color: Color(0xFF1E40AF),
                                  size: 22,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Flexible(
                                            child: Text(
                                              widget.debt.lenderName,
                                              style: const TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.bold,
                                                color: AppTheme.textPrimary,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          const Icon(
                                            Icons.check_circle,
                                            color: Color(
                                              0xFF2563EB,
                                            ), // xanh dương
                                            size: 20,
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        widget.debt.debtType,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppTheme.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Dự nợ hiện tại',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.textMuted,
                              ),
                            ),
                            Text(
                              '${formatVnd(widget.debt.remainingAmount)} đ',
                              style: TextStyle(
                                fontSize: 32,
                                color: AppTheme.primaryDark,
                              ),
                            ),
                            Text(
                              'Vui lòng chọn 1 kỳ cần ghi nhận thanh toán dưới đây',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 5),
                      PaymentPeriodList(
                        payments: payments,
                        selectedPayment: _selectedPayment,
                        onPeriodTap: _onPeriodTap,
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _selectedPayment == null
                              ? null
                              : () async {
                                  final paid = await Navigator.push<bool>(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => RecordPaymentView(
                                        debt: widget.debt,
                                        payment: _selectedPayment!,
                                        debtPaymentController:
                                            widget.debtPaymentController,
                                      ),
                                    ),
                                  );
                                  if (paid == true && context.mounted) {
                                    Navigator.pop(context, true);
                                  }
                                },
                          child: const Text('Tiếp tục →'),
                        ),
                      ),
                      Center(
                        child: TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Quay lại Chi tiết khoản nợ'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
