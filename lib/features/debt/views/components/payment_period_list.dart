import 'package:flutter/material.dart';

import '../../models/payment.dart';
import '../../../../core/theme/app_theme.dart';

class PaymentPeriodList extends StatelessWidget {
  final List<DebtPayment> payments;
  final DebtPayment? selectedPayment;
  final ValueChanged<DebtPayment> onPeriodTap;
  const PaymentPeriodList({
    super.key,
    required this.payments,
    required this.selectedPayment,
    required this.onPeriodTap,
  });
  Widget _buildStatusBadge(DebtPayment payment) {
    if (payment.dayLate > 0) {
      final color = payment.dayLate <= 7
          ? const Color(0xFFF59E0B) // vàng nếu nhỏ hơn 7 ngày
          : const Color(0xFFDC2626);
      final icon = payment.dayLate <= 7
          ? Icons.warning_amber_rounded
          : Icons.error_outline;
      return Row(
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 4),
          Text(
            'Quá hạn ${payment.dayLate} ngày',
            style: TextStyle(fontSize: 10, color: color),
          ),
        ],
      );
    }
    return const SizedBox.shrink(); //để ẩn đi không chiếm diện tích gì
  }

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: payments.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final payment = payments[index];
        final isSelected = payment.id == selectedPayment?.id;
        return GestureDetector(
          onTap: () => onPeriodTap(payment),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? const Color(0xFF2563EB) // xanh khi chọn
                    : const Color(0xFFE2E8F0), // xám khi chưa chọn
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isSelected
                        ? const Color(0xFF2563EB)
                        : const Color(0xFFCBD5E1),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFF2563EB)
                          : const Color(0xFFCBD5E1),
                      width: 2,
                    ),
                  ),
                  child: isSelected
                      ? const Icon(Icons.check, size: 12, color: Colors.white)
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Kỳ ${payment.dueDate.month.toString().padLeft(2, '0')}/${payment.dueDate.year}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          _buildStatusBadge(payment),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Số tiền đến hạn',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.textMuted,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${payment.amountDue.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}đ',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          Row(
                            children: [
                              const Icon(
                                Icons.calendar_today_outlined,
                                size: 12,
                                color: AppTheme.textMuted,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${payment.dueDate.day.toString().padLeft(2, '0')}/${payment.dueDate.month.toString().padLeft(2, '0')}/${payment.dueDate.year}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
