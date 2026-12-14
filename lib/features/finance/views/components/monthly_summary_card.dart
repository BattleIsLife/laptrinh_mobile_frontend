import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../models/finance.dart';

class MonthlySummaryCard extends StatelessWidget {
  final Finance finance;
  const MonthlySummaryCard({super.key, required this.finance});

  String _formatVnd(double amount) {
    final isNegative = amount < 0;
    final formatted = amount.abs().round().toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    );
    return isNegative ? '-$formatted' : formatted;
  }

  @override
  Widget build(BuildContext context) {
    final netCashFlow = finance.net_cash_flow;
    final statusText = netCashFlow > 0
        ? 'Dòng tiền dương'
        : (netCashFlow < 0 ? 'Dòng tiền âm' : 'Cân bằng');
    final statusColor = netCashFlow > 0
        ? Colors.blue
        : (netCashFlow < 0 ? Colors.red : Colors.grey);
    final hasDebt = finance.total_remaining_amount > 0;
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 17),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'TỔNG QUAN THÁNG',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: statusColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      statusText,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Dòng tiền ròng',
                style: TextStyle(fontSize: 12, color: AppTheme.textPrimary),
              ),
              Text(
                'Tỷ lệ tiết kiệm',
                style: TextStyle(fontSize: 12, color: AppTheme.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${_formatVnd(finance.net_cash_flow)} đ',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: netCashFlow < 0 ? Colors.red : AppTheme.primaryDark,
                ),
              ),
              Text(
                '${finance.saving_rate}%',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: (finance.saving_rate / 100).clamp(0.0, 1.0).toDouble(),
              minHeight: 7,
              backgroundColor: const Color(0xFFDBEAFE),
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFF2563EB),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.arrow_downward,
                          size: 10,
                          color: AppTheme.primaryDark,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Tổng thu nhập',
                          style: TextStyle(
                            fontSize: 10,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_formatVnd(finance.total_income)} đ',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.arrow_upward,
                          size: 10,
                          color: AppTheme.primaryDark,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Tổng chi tiêu',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_formatVnd(finance.total_expense)} đ',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: hasDebt
                  ? Colors.red.withValues(alpha: 0.05)
                  : Colors.green.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: hasDebt
                    ? Colors.red.withValues(alpha: 0.2)
                    : Colors.green.withValues(alpha: 0.25),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  hasDebt
                      ? Icons.warning_amber_rounded
                      : Icons.check_circle_outline,
                  color: hasDebt ? Colors.red : Colors.green,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hasDebt
                            ? 'Tổng dư nợ cần theo dõi'
                            : 'Tình trạng dư nợ',
                        style: TextStyle(
                          fontSize: 10,
                          color: hasDebt ? Colors.red : Colors.green.shade700,
                        ),
                      ),
                      Text(
                        hasDebt
                            ? '${_formatVnd(finance.total_remaining_amount)} đ'
                            : 'Không có dư nợ',
                        style: TextStyle(
                          fontSize: hasDebt ? 18 : 14,
                          fontWeight: FontWeight.bold,
                          color: hasDebt ? Colors.red : Colors.green.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
                if (hasDebt)
                  const Icon(Icons.priority_high, color: Colors.red, size: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
