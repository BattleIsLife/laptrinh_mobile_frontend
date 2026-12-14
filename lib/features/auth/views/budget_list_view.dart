import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_theme.dart';

import '../models/expense_model.dart';
import '../services/expense_service.dart';

import '../models/budget_model.dart';
import '../services/budget_service.dart';
import '../controllers/budget_controller.dart';

class BudgetListView extends StatefulWidget {
  const BudgetListView({super.key});

  @override
  State<BudgetListView> createState() => _BudgetListViewState();
}

class _BudgetListViewState extends State<BudgetListView> {
  late final BudgetController _controller;
  late final BudgetService _budgetService;

  List<ExpenseCategoryModel> _categories = [];
  bool _loadingCategories = false;

  // Bảng màu đồng bộ với màn hình Danh Sách Chi Tiêu
  static const Color _navyAccent = Color(0xFF1E40AF);
  static const Color _softBlueTint = Color(0xFFEFF6FF);
  static const Color _softBlueBorder = Color(0xFFBFDBFE);
  static const Color _amberWarm = Color(0xFFD97706);

  @override
  void initState() {
    super.initState();

    _controller = BudgetController();
    _budgetService = BudgetService();

    _controller.loadBudgets();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    if (_loadingCategories) return;

    setState(() => _loadingCategories = true);

    try {
      final result = await ExpenseService().getCategories();

      if (!mounted) return;

      setState(() => _categories = result);
    } catch (e) {
      debugPrint('Lỗi tải danh mục chi tiêu: $e');
    } finally {
      if (mounted) {
        setState(() => _loadingCategories = false);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // ==================== THÔNG BÁO SNACKBAR ====================

  void _showSnackBar(
    BuildContext targetContext,
    String message, {
    bool isError = false,
  }) {
    final messenger = ScaffoldMessenger.of(targetContext);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.fixed,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        backgroundColor: isError ? AppTheme.errorColor : AppTheme.successColor,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.zero,
        ),
        content: Text(
          message,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w500,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  // ==================== FORMAT TIỀN ====================

  String _money(num value) {
    final text = value.round().toString();

    return '${text.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    )} đ';
  }

  double? _dailyAllowance(BudgetModel budget) {
    if (budget.dailySafeAllowance == null) return null;

    return double.tryParse(budget.dailySafeAllowance!);
  }

  // ==================== TRẠNG THÁI NGÂN SÁCH ====================

  Color _statusColor(String status) {
    final value = status.toLowerCase();

    if (value.contains('vượt') ||
        value.contains('exceeded') ||
        value.contains('over')) {
      return AppTheme.errorColor;
    }

    if (value.contains('cảnh báo') || value.contains('warning')) {
      return _amberWarm;
    }

    return AppTheme.successColor;
  }

  IconData _statusIcon(String status) {
    final value = status.toLowerCase();

    if (value.contains('vượt') ||
        value.contains('exceeded') ||
        value.contains('over')) {
      return Icons.warning_amber_rounded;
    }

    if (value.contains('cảnh báo') || value.contains('warning')) {
      return Icons.error_outline_rounded;
    }

    return Icons.check_circle_outline_rounded;
  }

  // ==================== CHUYỂN THÁNG ====================

  Future<void> _changeMonth(int offset) async {
    final date = DateTime(
      _controller.year,
      _controller.month + offset,
    );

    await _controller.loadBudgets(
      month: date.month,
      year: date.year,
    );
  }

  // ==================== TẠO / CHỈNH SỬA NGÂN SÁCH ====================

  Future<void> _openBudgetForm({BudgetModel? budget}) async {
    if (_categories.isEmpty && !_loadingCategories) {
      await _loadCategories();
    }

    if (!mounted) return;

    if (_categories.isEmpty) {
      _showSnackBar(
        context,
        'Không tải được danh mục chi tiêu',
        isError: true,
      );
      return;
    }

    final amountController = TextEditingController(
      text: budget == null ? '' : budget.budgetValue.round().toString(),
    );

    String? categoryId = budget?.categoryId;
    categoryId ??= _categories.first.id.toString();

    var selectedMonth = _controller.month;
    var selectedYear = _controller.year;

    final formKey = GlobalKey<FormState>();

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: AppTheme.cardColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: AppTheme.borderColor),
              ),
              title: Text(
                budget == null ? 'Tạo ngân sách' : 'Sửa ngân sách',
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Danh mục chi tiêu',
                        style: TextStyle(
                          color: AppTheme.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: categoryId,
                        isExpanded: true,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: AppTheme.surfaceColor,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: AppTheme.borderColor,
                            ),
                          ),
                        ),
                        items: _categories.map((category) {
                          return DropdownMenuItem<String>(
                            value: category.id.toString(),
                            child: Text(category.name),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setDialogState(() {
                            categoryId = value;
                          });
                        },
                        validator: (value) {
                          if (value == null) {
                            return 'Vui lòng chọn danh mục';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Số tiền ngân sách',
                        style: TextStyle(
                          color: AppTheme.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: amountController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(13),
                        ],
                        decoration: InputDecoration(
                          hintText: 'Ví dụ: 3000000',
                          suffixText: 'VNĐ',
                          filled: true,
                          fillColor: AppTheme.surfaceColor,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: AppTheme.borderColor,
                            ),
                          ),
                        ),
                        validator: (value) {
                          final amount = int.tryParse(value ?? '');

                          if (amount == null || amount < 1) {
                            return 'Số tiền phải lớn hơn 0';
                          }

                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Thời gian áp dụng',
                        style: TextStyle(
                          color: AppTheme.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<int>(
                              value: selectedMonth,
                              decoration: InputDecoration(
                                labelText: 'Tháng',
                                filled: true,
                                fillColor: AppTheme.surfaceColor,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              items: List.generate(12, (i) => i + 1)
                                  .map(
                                    (month) => DropdownMenuItem(
                                      value: month,
                                      child: Text('Tháng $month'),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  setDialogState(() {
                                    selectedMonth = value;
                                  });
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: DropdownButtonFormField<int>(
                              value: selectedYear,
                              decoration: InputDecoration(
                                labelText: 'Năm',
                                filled: true,
                                fillColor: AppTheme.surfaceColor,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              items: List.generate(
                                7,
                                (i) => DateTime.now().year - 2 + i,
                              )
                                  .map(
                                    (year) => DropdownMenuItem(
                                      value: year,
                                      child: Text('$year'),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  setDialogState(() {
                                    selectedYear = value;
                                  });
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  style: TextButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () {
                    Navigator.pop(dialogContext, false);
                  },
                  child: const Text(
                    'Hủy',
                    style: TextStyle(color: AppTheme.textSecondary),
                  ),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: _controller.isSubmitting
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) return;
                          if (categoryId == null) return;

                          final amount = amountController.text.trim();

                          final success = budget == null
                              ? await _controller.createBudget(
                                  categoryId: categoryId!,
                                  amount: amount,
                                  month: selectedMonth,
                                  year: selectedYear,
                                )
                              : await _controller.updateBudget(
                                  budget.id,
                                  categoryId: categoryId!,
                                  amount: amount,
                                  month: selectedMonth,
                                  year: selectedYear,
                                );

                          if (!dialogContext.mounted) return;

                          if (success) {
                            Navigator.pop(dialogContext, true);
                          } else {
                            _showSnackBar(
                              dialogContext,
                              _controller.errorMessage ??
                                  'Không thể lưu ngân sách',
                              isError: true,
                            );
                          }
                        },
                  child: _controller.isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          budget == null ? 'Tạo ngân sách' : 'Lưu thay đổi',
                        ),
                ),
              ],
            );
          },
        );
      },
    );

    amountController.dispose();

    if (result == true && mounted) {
      _showSnackBar(
        context,
        budget == null
            ? 'Tạo ngân sách thành công'
            : 'Cập nhật ngân sách thành công',
      );
    }
  }

  // ==================== XÓA NGÂN SÁCH ====================

  Future<void> _deleteBudget(BudgetModel budget) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppTheme.cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: AppTheme.borderColor),
          ),
          title: const Text('Xóa ngân sách?'),
          content: Text(
            'Bạn có chắc muốn xóa ngân sách "${budget.categoryName}"?',
          ),
          actions: [
            TextButton(
              style: TextButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Hủy'),
            ),
            TextButton(
              style: TextButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text(
                'Xóa',
                style: TextStyle(color: AppTheme.errorColor),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    final success = await _controller.deleteBudget(budget.id);

    if (!mounted) return;

    _showSnackBar(
      context,
      success
          ? 'Đã xóa ngân sách'
          : _controller.errorMessage ?? 'Không thể xóa ngân sách',
      isError: !success,
    );
  }

  // ==================== XEM CHI TIẾT NGÂN SÁCH ====================

  Future<void> _showDetail(BudgetModel budget) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          content: const Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 16),
              Expanded(
                child: Text('Đang tải chi tiết ngân sách...'),
              ),
            ],
          ),
        );
      },
    );

    BudgetModel? detail;

    try {
      detail = await _budgetService.getBudgetById(budget.id);
    } catch (e) {
      debugPrint('Lỗi tải chi tiết ngân sách: $e');
    }

    if (!mounted) return;

    Navigator.of(context, rootNavigator: true).pop();

    if (detail == null) {
      _showSnackBar(
        context,
        'Không thể tải chi tiết ngân sách',
        isError: true,
      );
      return;
    }

    final color = _statusColor(detail.status);
    final dailyAllowance = _dailyAllowance(detail);

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppTheme.cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: AppTheme.borderColor),
          ),
          title: Text(
            detail!.categoryName,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _detailRow(
                  'Ngân sách',
                  _money(detail.budgetValue),
                ),
                _detailRow(
                  'Đã chi',
                  _money(detail.spentValue),
                ),
                _detailRow(
                  'Còn lại',
                  _money(detail.remainingValue),
                  valueColor: detail.remainingValue < 0
                      ? AppTheme.errorColor
                      : AppTheme.successColor,
                ),
                _detailRow(
                  'Số giao dịch',
                  '${detail.transactionCount}',
                ),
                _detailRow(
                  'Mức sử dụng',
                  '${detail.usagePercentage.toStringAsFixed(1)}%',
                ),
                _detailRow(
                  'Chi tiêu an toàn/ngày',
                  dailyAllowance == null
                      ? 'Không áp dụng'
                      : _money(dailyAllowance),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _statusIcon(detail.status),
                        color: color,
                        size: 17,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        detail.status,
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              style: TextButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Đóng'),
            ),
          ],
        );
      },
    );
  }

  // ==================== DÒNG THÔNG TIN CHI TIẾT ====================

  Widget _detailRow(
    String label,
    String value, {
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: AppTheme.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: valueColor ?? AppTheme.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==================== THẺ TỔNG QUAN ====================

  Widget _summaryCard({
    required String title,
    required String value,
    required IconData icon,
    required Color iconColor,
    Color? valueColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _softBlueTint,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: iconColor,
              size: 19,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: valueColor ?? AppTheme.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  // ==================== THẺ NGÂN SÁCH THEO DANH MỤC ====================

  Widget _budgetCard(BudgetModel budget) {
    final color = _statusColor(budget.status);
    final progress = (budget.usagePercentage / 100).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _softBlueTint,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.account_balance_wallet_outlined,
                  size: 18,
                  color: AppTheme.primaryColor,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  budget.categoryName,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _statusIcon(budget.status),
                      size: 13,
                      color: color,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      budget.status,
                      style: TextStyle(
                        color: color,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              PopupMenuButton<String>(
                tooltip: 'Thao tác',
                color: AppTheme.cardColor,
                elevation: 3,
                offset: const Offset(0, 38),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: const BorderSide(color: AppTheme.borderColor),
                ),
                onSelected: (value) {
                  if (value == 'edit') {
                    _openBudgetForm(budget: budget);
                  }

                  if (value == 'delete') {
                    _deleteBudget(budget);
                  }

                  if (value == 'detail') {
                    _showDetail(budget);
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'detail',
                    height: 40,
                    child: Row(
                      children: [
                        Icon(
                          Icons.visibility_outlined,
                          size: 17,
                          color: AppTheme.primaryColor,
                        ),
                        SizedBox(width: 10),
                        Text(
                          'Xem chi tiết',
                          style: TextStyle(fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'edit',
                    height: 40,
                    child: Row(
                      children: [
                        Icon(
                          Icons.edit_outlined,
                          size: 17,
                          color: _navyAccent,
                        ),
                        SizedBox(width: 10),
                        Text(
                          'Chỉnh sửa',
                          style: TextStyle(fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    height: 40,
                    child: Row(
                      children: [
                        Icon(
                          Icons.delete_outline_rounded,
                          size: 17,
                          color: AppTheme.errorColor,
                        ),
                        SizedBox(width: 10),
                        Text(
                          'Xóa ngân sách',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppTheme.errorColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceColor,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.borderColor),
                  ),
                  child: const Icon(
                    Icons.more_horiz_rounded,
                    size: 18,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _money(budget.spentValue),
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              Text(
                '/ ${_money(budget.budgetValue)}',
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: AppTheme.surfaceColor,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${budget.usagePercentage.toStringAsFixed(1)}% đã sử dụng',
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Flexible(
                child: Text(
                  budget.remainingValue < 0
                      ? 'Vượt ${_money(budget.remainingValue.abs())}'
                      : 'Còn ${_money(budget.remainingValue)}',
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    color: budget.remainingValue < 0
                        ? AppTheme.errorColor
                        : AppTheme.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==================== SỐ LƯỢNG THEO TRẠNG THÁI ====================

  Widget _statusCount(
    String label,
    int count,
    Color color,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.22)),
      ),
      child: Column(
        children: [
          Text(
            '$count',
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // ==================== GIAO DIỆN CHÍNH ====================

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final summary = _controller.summary;

        return Scaffold(
          backgroundColor: AppTheme.backgroundColor,
          appBar: AppBar(
            backgroundColor: AppTheme.backgroundColor,
            elevation: 0,
            title: const Text(
              'Ngân sách chi tiêu',
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            iconTheme: const IconThemeData(
              color: AppTheme.textPrimary,
            ),
            actions: [
              IconButton(
                onPressed: () {
                  _controller.loadBudgets();
                },
                icon: const Icon(
                  Icons.refresh_rounded,
                  color: AppTheme.primaryColor,
                ),
                tooltip: 'Tải lại',
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openBudgetForm(),
            backgroundColor: AppTheme.primaryColor,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            icon: const Icon(Icons.add_rounded),
            label: const Text(
              'Tạo ngân sách',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          body: _controller.isLoading && _controller.budgets.isEmpty
              ? const Center(
                  child: CircularProgressIndicator(),
                )
              : RefreshIndicator(
                  onRefresh: () => _controller.loadBudgets(),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(
                      16,
                      8,
                      16,
                      100,
                    ),
                    children: [
                      // Chọn tháng đồng bộ kiểu pill xanh nhạt + nút chuyển tháng xanh đậm
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: _softBlueTint,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: _softBlueBorder),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.calendar_today_outlined,
                                  size: 15,
                                  color: AppTheme.primaryColor,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Tháng ${_controller.month}/${_controller.year}',
                                  style: const TextStyle(
                                    color: AppTheme.primaryColor,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          Material(
                            color: _navyAccent,
                            borderRadius: BorderRadius.circular(8),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: () => _changeMonth(-1),
                              child: const Padding(
                                padding: EdgeInsets.all(6),
                                child: Icon(
                                  Icons.chevron_left_rounded,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Material(
                            color: _navyAccent,
                            borderRadius: BorderRadius.circular(8),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: () => _changeMonth(1),
                              child: const Padding(
                                padding: EdgeInsets.all(6),
                                child: Icon(
                                  Icons.chevron_right_rounded,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      // Tổng quan ngân sách
                      LayoutBuilder(
                        builder: (context, constraints) {
                          const spacing = 12.0;
                          final columns = constraints.maxWidth >= 700 ? 4 : 2;
                          final itemWidth =
                              (constraints.maxWidth - spacing * (columns - 1)) /
                                  columns;

                          return Wrap(
                            spacing: spacing,
                            runSpacing: spacing,
                            children: [
                              SizedBox(
                                width: itemWidth,
                                child: _summaryCard(
                                  title: 'Tổng ngân sách',
                                  value: _money(summary.totalBudget),
                                  icon: Icons.account_balance_wallet_outlined,
                                  iconColor: AppTheme.primaryColor,
                                  valueColor: AppTheme.primaryColor,
                                ),
                              ),
                              SizedBox(
                                width: itemWidth,
                                child: _summaryCard(
                                  title: 'Đã chi tiêu',
                                  value: _money(summary.totalSpent),
                                  icon: Icons.payments_outlined,
                                  iconColor: _amberWarm,
                                ),
                              ),
                              SizedBox(
                                width: itemWidth,
                                child: _summaryCard(
                                  title: 'Còn lại',
                                  value: _money(summary.totalRemaining),
                                  icon: Icons.savings_outlined,
                                  iconColor: AppTheme.successColor,
                                  valueColor: summary.totalRemaining < 0
                                      ? AppTheme.errorColor
                                      : AppTheme.successColor,
                                ),
                              ),
                              SizedBox(
                                width: itemWidth,
                                child: _summaryCard(
                                  title: 'Mức sử dụng',
                                  value:
                                      '${summary.usagePercentage.toStringAsFixed(1)}%',
                                  icon: Icons.pie_chart_outline_rounded,
                                  iconColor: _navyAccent,
                                ),
                              ),
                            ],
                          );
                        },
                      ),

                      const SizedBox(height: 16),

                      // Tình trạng ngân sách
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.cardColor,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppTheme.borderColor),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Tình trạng ngân sách',
                              style: TextStyle(
                                color: AppTheme.textPrimary,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: _statusCount(
                                    'An toàn',
                                    summary.normalCount,
                                    AppTheme.successColor,
                                  ),
                                ),
                                Expanded(
                                  child: _statusCount(
                                    'Cảnh báo',
                                    summary.warningCount,
                                    _amberWarm,
                                  ),
                                ),
                                Expanded(
                                  child: _statusCount(
                                    'Vượt mức',
                                    summary.exceededCount,
                                    AppTheme.errorColor,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Danh sách ngân sách
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Ngân sách theo danh mục',
                            style: TextStyle(
                              color: AppTheme.textPrimary,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            '${_controller.budgets.length} ngân sách',
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      if (_controller.errorMessage != null)
                        Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.errorColor.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            _controller.errorMessage!,
                            style: const TextStyle(
                              color: AppTheme.errorColor,
                            ),
                          ),
                        ),

                      if (_controller.budgets.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(28),
                          decoration: BoxDecoration(
                            color: AppTheme.cardColor,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppTheme.borderColor),
                          ),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.account_balance_wallet_outlined,
                                size: 42,
                                color: AppTheme.textMuted,
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Chưa có ngân sách trong tháng này',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 12),
                              OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                onPressed: () => _openBudgetForm(),
                                icon: const Icon(Icons.add),
                                label: const Text(
                                  'Tạo ngân sách đầu tiên',
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        LayoutBuilder(
                          builder: (context, constraints) {
                            const spacing = 12.0;
                            final columns = constraints.maxWidth >= 820 ? 2 : 1;
                            final itemWidth = columns == 2
                                ? (constraints.maxWidth - spacing) / 2
                                : constraints.maxWidth;

                            return Wrap(
                              spacing: spacing,
                              runSpacing: spacing,
                              children: _controller.budgets
                                  .map(
                                    (b) => SizedBox(
                                      width: itemWidth,
                                      child: _budgetCard(b),
                                    ),
                                  )
                                  .toList(),
                            );
                          },
                        ),

                      if (_controller.isLoading)
                        const Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(
                            child: CircularProgressIndicator(),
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