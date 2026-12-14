import 'package:flutter/material.dart';

import '../../../auth/views/income_list_view.dart';
import '../../../auth/views/expense_list_view.dart';
import '../../../debt/views/debt_view.dart';
import '../../../saving/views/savings_view.dart';
import '../../../asset/views/assets_view.dart';
import '../../../credit_account/views/credit_accounts_view.dart';
import '../../../../core/theme/app_theme.dart';
import '../../models/finance.dart';

class CategoryItem {
  final IconData icon;
  final Color iconBgColor;
  final String label;
  final String? badge;
  final String? amount;
  final Color? amountColor;
  final bool hasArrow;
  final VoidCallback? onTap; //không trả về dữ liệu không kèm tham số khai báo lớp con và lớp cha sử dụng
  const CategoryItem({
    required this.icon,
    required this.iconBgColor,
    required this.label,
    this.badge,
    this.amount,
    this.amountColor,
    this.hasArrow = false,
    this.onTap,
  });
}

class CategoryListCard extends StatelessWidget {
  final Finance finance;
  final VoidCallback? onRefresh;
  const CategoryListCard({super.key, required this.finance, this.onRefresh});

  String _formatVnd(double amount) {
    return amount.round().toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    );
  }

  String _formatAmountOrEmpty(double amount) {
    if (amount <= 0) return 'Chưa có';
    return '${_formatVnd(amount)} đ';
  }

  Future<void> _openPage(BuildContext context, Widget page) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
    onRefresh?.call();
  }

  List<CategoryItem> _buildItems(BuildContext context) {
    return [
      CategoryItem(
        icon: Icons.arrow_downward,
        iconBgColor: const Color(0xFFE8F5E9),
        label: 'Thu nhập',
        amount: _formatAmountOrEmpty(finance.total_income),
        amountColor: finance.total_income <= 0 ? Colors.grey.shade500 : null,
        onTap: () => _openPage(context, const IncomeListView()),
      ),
      CategoryItem(
        icon: Icons.shopping_cart_outlined,
        iconBgColor: const Color(0xFFFFF3E0),
        label: 'Chi tiêu',
        amount: _formatAmountOrEmpty(finance.total_expense),
        amountColor: finance.total_expense <= 0 ? Colors.grey.shade500 : null,
        onTap: () => _openPage(context, const ExpenseListView()),
      ),
      CategoryItem(
        icon: Icons.credit_card_outlined,
        iconBgColor: const Color(0xFFFFEBEE),
        label: 'Khoản',
        badge: finance.debt_active > 0
            ? '${finance.debt_active.toInt()} khoản'
            : null,
        amount: _formatAmountOrEmpty(finance.total_remaining_amount),
        amountColor: finance.total_remaining_amount > 0
            ? Colors.red
            : Colors.grey.shade500,
        onTap: () => _openPage(context, const DebtView()),
      ),
      CategoryItem(
        icon: Icons.savings_outlined,
        iconBgColor: const Color(0xFFE3F2FD),
        label: 'Tiết kiệm',
        badge: finance.saving > 0
            ? '${finance.saving.toInt()} mục tiêu'
            : null,
        amount: _formatAmountOrEmpty(finance.total_saving),
        amountColor: finance.total_saving <= 0 ? Colors.grey.shade500 : null,
        onTap: () => _openPage(context, const SavingsView()),
      ),
      CategoryItem(
        icon: Icons.inventory_2_outlined,
        iconBgColor: const Color(0xFFF3E5F5),
        label: 'Tài sản',
        badge: finance.asset > 0 ? '${finance.asset.toInt()} loại' : null,
        amount: _formatAmountOrEmpty(finance.total_asset),
        amountColor: finance.total_asset <= 0 ? Colors.grey.shade500 : null,
        onTap: () => _openPage(context, const AssetsView()),
      ),
      CategoryItem(
        icon: Icons.credit_score_outlined,
        iconBgColor: const Color(0xFFE8EAF6),
        label: 'Tài khoản tín dụng',
        hasArrow: true,
        onTap: () => _openPage(context, const CreditAccountsView()),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final items = _buildItems(context);
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Danh mục quản lý',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  '${items.length} phần mục',
                  style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ListView.separated(
            shrinkWrap: true, //dùng để core list phân tử lại khít vs số phần tử
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) => _buildItem(items[index]),
          ),
        ],
      ),
    );
  }

  Widget _buildItem(CategoryItem item) {
    return InkWell(
      onTap: item.onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: item.iconBgColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(item.icon, size: 20),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Row(
                children: [
                  Text(
                    item.label,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (item.badge != null)
                    Container(
                      margin: EdgeInsets.only(left: 4),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.blue.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        item.badge!,
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Row(
              children: [
                if (item.amount != null)
                  Text(
                    item.amount.toString(),
                    style: TextStyle(
                      fontSize: 14,
                      color: item.amountColor ?? AppTheme.textPrimary,
                    ),
                  ),
                const SizedBox(height: 4),
                Icon(Icons.chevron_right, color: Colors.grey.shade400),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
