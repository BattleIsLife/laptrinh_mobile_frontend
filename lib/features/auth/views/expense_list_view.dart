import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_button.dart';
import '../controllers/expense_controller.dart';
import '../models/expense_model.dart';
import 'add_expense_view.dart';
import 'edit_expense_view.dart';
import 'budget_list_view.dart';

class ExpenseListView extends StatefulWidget {
  const ExpenseListView({super.key});

  @override
  State<ExpenseListView> createState() => _ExpenseListViewState();
}

class _ExpenseListViewState extends State<ExpenseListView> {
  final ExpenseController _controller = ExpenseController();
  final TextEditingController _searchController = TextEditingController();

  int _selectedMonth = DateTime.now().month;
  int _selectedYear = DateTime.now().year;

  static const int _collapsedCount = 3;
  bool _showAllStructure = false;

  static const int _collapsedCategoryCount = 4;
  bool _showAllCategories = false;

  static const List<Color> _categoryPalette = [
    Color(0xFFF97316),
    Color(0xFF3B82F6),
    Color(0xFF10B981),
    Color(0xFF8B5CF6),
    Color(0xFFEC4899),
    Color(0xFF06B6D4),
    Color(0xFFEAB308),
    Color(0xFF64748B),
  ];

  static const Color _essentialColor = Color(0xFF10B981);
  static const Color _discretionaryColor = Color(0xFFF59E0B);

  @override
  void initState() {
    super.initState();

    _controller.loadCategories();
    _controller.loadExpenseData(
      month: _selectedMonth,
      year: _selectedYear,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _controller.dispose();
    super.dispose();
  }

  // Điều hướng đến trang ngân sách chi tiêu.
  void _openBudget() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const BudgetListView(),
      ),
    );
  }

  String _formatMoney(String raw) {
    final clean = raw.replaceAll(',', '').trim();
    final val = double.tryParse(clean) ?? 0;
    final intVal = val.truncate().abs();

    final formatted = intVal.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]}.',
        );

    return '$formatted đ';
  }

  String _formatDisplayDate(String rawDate) {
    final trimmed = rawDate.trim();
    final parts = trimmed.split('-');

    if (parts.length == 3 && parts[0].length == 4) {
      return '${parts[2]}/${parts[1]}/${parts[0]}';
    }

    return trimmed;
  }

  String _getPeakExpenseDate(List<ExpenseChartPoint> points) {
    if (points.isEmpty) return 'Chưa có dữ liệu';

    ExpenseChartPoint? peakPoint;
    double maxAmount = -1;

    for (final point in points) {
      final amount = double.tryParse(
            point.amount.replaceAll(',', '').trim(),
          ) ??
          0;

      if (amount > maxAmount) {
        maxAmount = amount;
        peakPoint = point;
      }
    }

    if (peakPoint == null || maxAmount <= 0) {
      return 'Chưa có chi tiêu';
    }

    final date = DateTime.tryParse(peakPoint.date);

    if (date == null) return 'Chưa có dữ liệu';

    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}';
  }

  Color _categoryColor(String categoryName) {
    final index =
        _controller.categories.indexWhere((c) => c.name == categoryName);

    return _categoryPalette[
        (index < 0 ? categoryName.hashCode.abs() : index) %
            _categoryPalette.length];
  }

  Widget _buildStructureRow(ExpenseStructureItem item) {
    final color = _categoryColor(item.categoryName);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              _categoryIcon(item.categoryName),
              size: 18,
              color: color,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.categoryName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _formatMoney(item.amount.toString()),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: (item.rate / 100).clamp(0.0, 1.0),
                          minHeight: 5,
                          color: color,
                          backgroundColor: color.withValues(alpha: 0.12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 44,
                      child: Text(
                        '${item.rate.toStringAsFixed(1)}%',
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEssentialBox(
    String label,
    int percent,
    double amount,
    Color color,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$label · $percent%',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              _formatMoney(amount.toString()),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _categoryIcon(String categoryName) {
    final lower = categoryName.toLowerCase();

    if (lower.contains('nhà') || lower.contains('điện')) {
      return Icons.apartment_outlined;
    }

    if (lower.contains('ăn') ||
        lower.contains('phở') ||
        lower.contains('cafe')) {
      return Icons.restaurant_outlined;
    }

    if (lower.contains('đi lại') ||
        lower.contains('di chuyển') ||
        lower.contains('xe')) {
      return Icons.directions_car_outlined;
    }

    if (lower.contains('mua sắm')) {
      return Icons.shopping_bag_outlined;
    }

    if (lower.contains('giải trí')) {
      return Icons.sports_esports_outlined;
    }

    return Icons.receipt_long_outlined;
  }

  Future<void> _onPickMonthYear() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(_selectedYear, _selectedMonth, 1),
      firstDate: DateTime(1901, 1, 1),
      lastDate: DateTime(2100, 12, 31),
      helpText: 'Chọn tháng/năm xem chi tiêu',
    );

    if (picked != null && mounted) {
      setState(() {
        _selectedMonth = picked.month;
        _selectedYear = picked.year;
      });

      await _controller.loadExpenseData(
        month: _selectedMonth,
        year: _selectedYear,
      );
    }
  }

  Future<void> _reload() => _controller.loadExpenseData(
        month: _selectedMonth,
        year: _selectedYear,
      );

  Future<void> _openAddExpense() async {
    final result = await Navigator.of(context).push<dynamic>(
      MaterialPageRoute(
        builder: (_) => AddExpenseView(controller: _controller),
      ),
    );

    if (!mounted || result == null) return;

    await _reload();
  }

  Future<void> _openEditExpense(ExpenseModel item) async {
    // API danh sách không trả đủ trường nên lấy chi tiết trước khi sửa.
    final detail = await _controller.getExpenseById(item.id);

    if (!mounted || detail == null) return;

    final result = await Navigator.of(context).push<dynamic>(
      MaterialPageRoute(
        builder: (_) => EditExpenseView(
          expense: detail,
          controller: _controller,
        ),
      ),
    );

    if (!mounted || result == null) return;

    await _reload();
  }

  Future<void> _openFilterSheet() async {
    final result = await showModalBottomSheet<_FilterResult>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _FilterSheet(
        initial: _FilterResult(
          _controller.essentialFilter,
          _controller.minAmount,
          _controller.maxAmount,
        ),
      ),
    );

    if (result == null || !mounted) return;

    await _controller.setAdvancedFilters(
      isEssential: result.isEssential,
      minAmount: result.minAmount,
      maxAmount: result.maxAmount,
    );
  }

  /// Ô tìm kiếm, nút lọc, sắp xếp và chip danh mục có thể thu gọn / mở rộng.
  Widget _buildSearchAndFilter() {
    final selected = _controller.selectedCategoryIds;
    final filterCount = _controller.advancedFilterCount;
    final categories = _controller.categories;
    final hasMoreCategories = categories.length > _collapsedCategoryCount;
    final visibleCategories = _showAllCategories
        ? categories
        : categories.take(_collapsedCategoryCount).toList();

    Widget chip(String label, bool isSelected, VoidCallback onTap) {
      return FilterChip(
        label: Text(label, style: const TextStyle(fontSize: 12)),
        selected: isSelected,
        onSelected: (_) => onTap(),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _searchController,
                onChanged: _controller.setSearchQuery,
                decoration: InputDecoration(
                  hintText: 'Tìm tên giao dịch hoặc mô tả...',
                  prefixIcon: const Icon(Icons.search, size: 20),
                  suffixIcon: _controller.searchQuery.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            _controller.setSearchQuery('');
                          },
                        ),
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 4),
            IconButton(
              tooltip: 'Bộ lọc',
              onPressed: _openFilterSheet,
              icon: Badge(
                isLabelVisible: filterCount > 0,
                label: Text('$filterCount'),
                child: const Icon(
                  Icons.tune,
                  color: AppTheme.primaryDark,
                ),
              ),
            ),
            IconButton(
              tooltip: _controller.sort == 'DESC' ? 'Mới nhất' : 'Cũ nhất',
              onPressed: () => _controller.setSort(
                _controller.sort == 'DESC' ? 'ASC' : 'DESC',
              ),
              icon: Icon(
                _controller.sort == 'DESC'
                    ? Icons.arrow_downward
                    : Icons.arrow_upward,
                color: AppTheme.primaryDark,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: _showAllCategories
                  ? Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        chip(
                          'Tất cả',
                          selected.isEmpty,
                          () => _controller.toggleCategory(null),
                        ),
                        for (final c in visibleCategories)
                          chip(
                            c.name,
                            selected.contains(c.id),
                            () => _controller.toggleCategory(c.id),
                          ),
                      ],
                    )
                  : SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          chip(
                            'Tất cả',
                            selected.isEmpty,
                            () => _controller.toggleCategory(null),
                          ),
                          for (final c in visibleCategories) ...[
                            const SizedBox(width: 8),
                            chip(
                              c.name,
                              selected.contains(c.id),
                              () => _controller.toggleCategory(c.id),
                            ),
                          ],
                        ],
                      ),
                    ),
            ),
            if (hasMoreCategories) ...[
              const SizedBox(width: 6),
              TextButton.icon(
                onPressed: () => setState(
                  () => _showAllCategories = !_showAllCategories,
                ),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                ),
                icon: Icon(
                  _showAllCategories
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  size: 16,
                ),
                label: Text(
                  _showAllCategories
                      ? 'Thu gọn'
                      : '+${categories.length - _collapsedCategoryCount}',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Future<void> _onItemAction(ExpenseModel item) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(
                Icons.edit_outlined,
                color: AppTheme.primaryDark,
              ),
              title: const Text('Sửa giao dịch chi tiêu'),
              onTap: () => Navigator.of(ctx).pop('edit'),
            ),
            ListTile(
              leading: const Icon(
                Icons.delete_outline,
                color: AppTheme.errorColor,
              ),
              title: const Text(
                'Xóa giao dịch chi tiêu',
                style: TextStyle(color: AppTheme.errorColor),
              ),
              onTap: () => Navigator.of(ctx).pop('delete'),
            ),
          ],
        ),
      ),
    );

    if (!mounted || action == null) return;

    if (action == 'delete') {
      final ok = await _controller.deleteExpense(
        item.id,
        month: _selectedMonth,
        year: _selectedYear,
      );

      if (!mounted) return;

      if (ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Xóa giao dịch chi tiêu thành công'),
            backgroundColor: AppTheme.successColor,
          ),
        );
      } else if (_controller.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_controller.errorMessage!),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    } else if (action == 'edit') {
      await _openEditExpense(item);
    }
  }

  // Thẻ điều hướng ngân sách chi tiêu.
  Widget _buildBudgetNavigation() {
    return Material(
      color: AppTheme.cardColor,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: _openBudget,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 13,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: AppTheme.primaryColor.withValues(alpha: 0.25),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.account_balance_wallet_outlined,
                  color: AppTheme.primaryColor,
                  size: 21,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ngân sách chi tiêu',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Quản lý hạn mức chi tiêu theo danh mục',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 15,
                color: AppTheme.primaryDark,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: AppTheme.textPrimary,
          ),
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            }
          },
        ),
        title: const Text('Danh Sách Chi Tiêu'),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.more_vert,
              color: AppTheme.textPrimary,
            ),
            onPressed: () {},
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: AppTheme.primaryDark,
              child: const Icon(
                Icons.person_outline,
                size: 18,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          final stat = _controller.statistic;

          final essentialRate =
              stat.essentialRate.clamp(0.0, 100.0) / 100;

          final discretionaryPercent =
              (100 - (essentialRate * 100)).round().clamp(0, 100);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Hàng chọn tháng + nút Thêm mới.
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    InkWell(
                      onTap: _onPickMonthYear,
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withValues(
                            alpha: 0.1,
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.calendar_today_outlined,
                              size: 15,
                              color: AppTheme.primaryDark,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Tháng $_selectedMonth/$_selectedYear',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.primaryDark,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.keyboard_arrow_down,
                              size: 18,
                              color: AppTheme.primaryDark,
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 124,
                      height: 38,
                      child: AppButton(
                        text: 'Thêm mới',
                        icon: Icons.add,
                        height: 38,
                        onPressed: _openAddExpense,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Nút điều hướng đến trang ngân sách.
                _buildBudgetNavigation(),

                const SizedBox(height: 14),

                // Card thống kê chi tiêu.
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.cardColor,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppTheme.borderColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Tổng chi tiêu tháng',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryColor.withValues(
                                alpha: 0.1,
                              ),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.account_balance_wallet_outlined,
                              size: 18,
                              color: AppTheme.primaryDark,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 2),

                      Text(
                        _formatMoney(stat.totalExpense),
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primaryDark,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Xu hướng chi tiêu (Tháng $_selectedMonth)',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                          Text(
                            'Cao điểm: ${_getPeakExpenseDate(stat.points)}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppTheme.errorColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      // Biểu đồ lấy dữ liệu thật từ API.
                      SizedBox(
                        height: 115,
                        width: double.infinity,
                        child: stat.points.isEmpty
                            ? const Center(
                                child: Text(
                                  'Chưa có dữ liệu biểu đồ',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              )
                            : CustomPaint(
                                painter: _ExpenseChartPainter(
                                  lineColor: AppTheme.primaryColor,
                                  peakColor: AppTheme.errorColor,
                                  points: stat.points,
                                ),
                              ),
                      ),

                      const SizedBox(height: 10),

                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppTheme.primaryColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Số giao dịch: ${_controller.totalItems} giao dịch',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),

                      const Divider(
                        height: 20,
                        color: AppTheme.borderColor,
                      ),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Cơ cấu chi tiêu',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                          Text(
                            '${stat.structure.length} nhóm',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      // Chỉ hiện vài nhóm lớn nhất, còn lại bấm để mở.
                      ...(_showAllStructure
                              ? stat.structure
                              : stat.structure.take(_collapsedCount))
                          .map(_buildStructureRow),

                      if (stat.structure.length > _collapsedCount)
                        Center(
                          child: TextButton.icon(
                            onPressed: () => setState(
                              () => _showAllStructure = !_showAllStructure,
                            ),
                            icon: Icon(
                              _showAllStructure
                                  ? Icons.keyboard_arrow_up
                                  : Icons.keyboard_arrow_down,
                              size: 18,
                            ),
                            label: Text(
                              _showAllStructure
                                  ? 'Thu gọn'
                                  : 'Xem thêm ${stat.structure.length - _collapsedCount} nhóm',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ),

                      const SizedBox(height: 4),

                      Row(
                        children: [
                          _buildEssentialBox(
                            'Thiết yếu',
                            (essentialRate * 100).round(),
                            stat.essentialAmount,
                            _essentialColor,
                          ),
                          const SizedBox(width: 10),
                          _buildEssentialBox(
                            'Tùy ý',
                            discretionaryPercent,
                            ((double.tryParse(stat.totalExpense) ?? 0) -
                                    stat.essentialAmount)
                                .clamp(0.0, double.infinity),
                            _discretionaryColor,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // Tiêu đề danh sách.
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Text(
                      'Danh sách chi tiêu',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Text(
                      'Nhấn để Sửa / Xóa',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                _buildSearchAndFilter(),

                const SizedBox(height: 10),

                if (_controller.isLoading || _controller.isListLoading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (_controller.errorMessage != null &&
                    _controller.expenses.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text(
                        _controller.errorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.errorColor,
                        ),
                      ),
                    ),
                  )
                else if (_controller.expenses.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text(
                        _controller.hasFilters
                            ? 'Không có giao dịch nào khớp với bộ lọc'
                            : 'Chưa có giao dịch chi tiêu trong tháng này',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ),
                  )
                else
                  ..._controller.expenses.map((item) {
                    final title = item.name.isNotEmpty
                        ? item.name
                        : (item.description?.isNotEmpty == true)
                            ? item.description!
                            : item.categoryName;

                    return InkWell(
                      onTap: () => _onItemAction(item),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppTheme.cardColor,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppTheme.borderColor,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: _categoryColor(item.categoryName)
                                    .withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                _categoryIcon(item.categoryName),
                                color: _categoryColor(item.categoryName),
                                size: 21,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppTheme.primaryColor
                                              .withValues(alpha: 0.12),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          item.categoryName,
                                          style: const TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                            color: AppTheme.primaryDark,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      if (item.isEssential == true) ...[
                                        const Text(
                                          'Thiết yếu',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                            color: AppTheme.successColor,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                      ],
                                      Text(
                                        _formatDisplayDate(
                                          item.transactionDate,
                                        ),
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: AppTheme.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '-${_formatMoney(item.amount)}',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.errorColor,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Icon(
                                  Icons.more_horiz,
                                  size: 16,
                                  color: AppTheme.textMuted,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }),

                if (_controller.isLoadingMore)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (_controller.hasMore &&
                    !_controller.isLoading &&
                    !_controller.isListLoading)
                  TextButton(
                    onPressed: _controller.loadMore,
                    child: const Text('Tải thêm giao dịch'),
                  ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          color: AppTheme.surfaceColor,
          child: AppButton(
            text: 'Thêm chi tiêu mới',
            icon: Icons.add_circle_outline,
            height: 46,
            onPressed: _openAddExpense,
          ),
        ),
      ),
    );
  }
}

class _FilterResult {
  final bool? isEssential;
  final int? minAmount;
  final int? maxAmount;

  const _FilterResult(this.isEssential, this.minAmount, this.maxAmount);
}

class _FilterSheet extends StatefulWidget {
  final _FilterResult initial;

  const _FilterSheet({required this.initial});

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late bool? _isEssential = widget.initial.isEssential;
  late final _min = TextEditingController(
    text: widget.initial.minAmount?.toString() ?? '',
  );
  late final _max = TextEditingController(
    text: widget.initial.maxAmount?.toString() ?? '',
  );
  String? _error;

  @override
  void dispose() {
    _min.dispose();
    _max.dispose();
    super.dispose();
  }

  void _apply() {
    final min = int.tryParse(_min.text);
    final max = int.tryParse(_max.text);

    if (min != null && max != null && min > max) {
      setState(() {
        _error = 'Số tiền từ phải nhỏ hơn hoặc bằng số tiền đến';
      });
      return;
    }

    Navigator.of(context).pop(
      _FilterResult(_isEssential, min, max),
    );
  }

  Widget _choice(String label, bool? value) => ChoiceChip(
        label: Text(label),
        selected: _isEssential == value,
        onSelected: (_) => setState(() => _isEssential = value),
      );

  Widget _amountField(String label, TextEditingController controller) =>
      Expanded(
        child: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(13),
          ],
          decoration: InputDecoration(
            labelText: label,
            suffixText: 'đ',
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Bộ lọc',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              _choice('Tất cả', null),
              _choice('Thiết yếu', true),
              _choice('Tùy ý', false),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _amountField('Số tiền từ', _min),
              const SizedBox(width: 12),
              _amountField('Đến', _max),
            ],
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                _error!,
                style: const TextStyle(
                  color: AppTheme.errorColor,
                ),
              ),
            ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(
                  const _FilterResult(null, null, null),
                ),
                child: const Text('Xóa lọc'),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: _apply,
                child: const Text('Áp dụng'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ExpenseChartPainter extends CustomPainter {
  final Color lineColor;
  final Color peakColor;
  final List<ExpenseChartPoint> points;

  _ExpenseChartPainter({
    required this.lineColor,
    required this.peakColor,
    required this.points,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty || size.width <= 0 || size.height <= 0) {
      return;
    }

    const topPad = 12.0;
    const bottomPad = 22.0;

    final chartHeight = size.height - topPad - bottomPad;

    if (chartHeight <= 0) return;

    // Chuyển dữ liệu API thành số.
    final values = points.map((point) {
      return double.tryParse(
            point.amount.replaceAll(',', '').trim(),
          ) ??
          0.0;
    }).toList();

    final maxValue = values.reduce(
      (a, b) => a > b ? a : b,
    );

    final minValue = values.reduce(
      (a, b) => a < b ? a : b,
    );

    final valueRange = maxValue - minValue;
    final effectiveRange = valueRange == 0 ? 1.0 : valueRange;

    // Vẽ các đường lưới ngang.
    final gridPaint = Paint()
      ..color = AppTheme.borderColor.withValues(alpha: 0.6)
      ..strokeWidth = 1;

    for (int i = 0; i < 3; i++) {
      final y = topPad + (chartHeight / 2) * i;

      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        gridPaint,
      );
    }

    // Tạo tọa độ từ dữ liệu thật.
    final rawPoints = <Offset>[];

    for (int i = 0; i < values.length; i++) {
      final x = values.length == 1
          ? size.width / 2
          : i * size.width / (values.length - 1);

      final normalizedValue = (values[i] - minValue) / effectiveRange;

      final y = topPad + chartHeight * (1 - normalizedValue);

      rawPoints.add(Offset(x, y));
    }

    // Vẽ đường biểu đồ.
    final path = Path()
      ..moveTo(
        rawPoints.first.dx,
        rawPoints.first.dy,
      );

    for (int i = 1; i < rawPoints.length; i++) {
      final previous = rawPoints[i - 1];
      final current = rawPoints[i];

      final midX = (previous.dx + current.dx) / 2;

      path.cubicTo(
        midX,
        previous.dy,
        midX,
        current.dy,
        current.dx,
        current.dy,
      );
    }

    // Vẽ vùng màu phía dưới đường biểu đồ.
    final fillPath = Path.from(path)
      ..lineTo(
        rawPoints.last.dx,
        topPad + chartHeight,
      )
      ..lineTo(
        rawPoints.first.dx,
        topPad + chartHeight,
      )
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          lineColor.withValues(alpha: 0.16),
          lineColor.withValues(alpha: 0),
        ],
      ).createShader(
        Rect.fromLTWH(
          0,
          topPad,
          size.width,
          chartHeight,
        ),
      );

    canvas.drawPath(fillPath, fillPaint);

    // Vẽ đường chính.
    canvas.drawPath(
      path,
      Paint()
        ..color = lineColor
        ..strokeWidth = 2.2
        ..style = PaintingStyle.stroke,
    );

    // Tìm điểm chi tiêu cao nhất.
    int peakIndex = 0;

    for (int i = 1; i < values.length; i++) {
      if (values[i] > values[peakIndex]) {
        peakIndex = i;
      }
    }

    // Vẽ các điểm dữ liệu.
    for (int i = 0; i < rawPoints.length; i++) {
      final point = rawPoints[i];
      final isPeak = i == peakIndex;

      canvas.drawCircle(
        point,
        isPeak ? 5 : 3.5,
        Paint()..color = isPeak ? peakColor : lineColor,
      );

      canvas.drawCircle(
        point,
        1.8,
        Paint()..color = Colors.white,
      );
    }

    // Hiển thị nhãn ngày lấy từ API.
    final labelIndexes = <int>{0};

    if (points.length > 2) {
      labelIndexes.add(points.length ~/ 2);
    }

    if (points.length > 1) {
      labelIndexes.add(points.length - 1);
    }

    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
    );

    for (final index in labelIndexes) {
      final date = DateTime.tryParse(points[index].date);

      if (date == null) continue;

      final label =
          '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}';

      textPainter.text = TextSpan(
        text: label,
        style: const TextStyle(
          fontSize: 10,
          color: AppTheme.textSecondary,
        ),
      );

      textPainter.layout();

      final dx = (rawPoints[index].dx - textPainter.width / 2)
          .clamp(0.0, size.width - textPainter.width);

      textPainter.paint(
        canvas,
        Offset(dx, size.height - 14),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ExpenseChartPainter oldDelegate) {
    return oldDelegate.lineColor != lineColor ||
        oldDelegate.peakColor != peakColor ||
        oldDelegate.points != points;
  }
}