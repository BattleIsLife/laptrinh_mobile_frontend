import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_button.dart';
import '../controllers/income_controller.dart';
import '../models/income_model.dart';
import 'add_income_view.dart';
import 'edit_income_view.dart';

class IncomeListView extends StatefulWidget {
  const IncomeListView({super.key});

  @override
  State<IncomeListView> createState() => _IncomeListViewState();
}

class _IncomeListViewState extends State<IncomeListView> {
  final IncomeController _controller = IncomeController();
  final DateTime _now = DateTime.now();

  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  late int _selectedMonth;
  late int _selectedYear;

  static const int _collapsedCount = 3;
  bool _showAllStructure = false;

  static const List<Color> _categoryPalette = [
    Color(0xFFF97316), // cam
    Color(0xFF3B82F6), // xanh dương
    Color(0xFF10B981), // xanh lá
    Color(0xFF8B5CF6), // tím
    Color(0xFFEC4899), // hồng
    Color(0xFF06B6D4), // xanh ngọc
    Color(0xFFEAB308), // vàng
    Color(0xFF64748B), // xám
  ];

  @override
  void initState() {
    super.initState();

    _selectedMonth = _now.month;
    _selectedYear = _now.year;

    _scrollController.addListener(_onScroll);
    _controller.loadIncomeData(month: _selectedMonth, year: _selectedYear);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final position = _scrollController.position;
    if (position.userScrollDirection == ScrollDirection.reverse &&
        position.extentAfter < 200) {
      _controller.loadMoreIncomes(month: _selectedMonth, year: _selectedYear);
    }
  }

  double _parseAmount(dynamic raw) {
    if (raw == null) return 0.0;
    if (raw is num) return raw.toDouble();
    final clean = raw.toString().replaceAll(',', '').trim();
    return double.tryParse(clean) ?? 0.0;
  }

  String _formatMoney(dynamic raw) {
    final val = _parseAmount(raw);
    final intVal = val.truncate().abs();

    final formatted = intVal.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    );

   return '${val.truncate() < 0 ? '-' : ''}$formatted đ';
  }

  String _getPeakIncomeDate(List<IncomeChartPoint> chartData) {
    if (chartData.isEmpty) return 'Chưa có dữ liệu';

    IncomeChartPoint? peakPoint;
    double maxAmount = 0;

    for (final point in chartData) {
      final amount = _parseAmount(point.amount);
      if (peakPoint == null || amount > maxAmount) {
        maxAmount = amount;
        peakPoint = point;
      }
    }

    if (peakPoint == null || maxAmount <= 0) {
      return 'Chưa có thu nhập';
    }

    final date = DateTime.tryParse(peakPoint.date);
    if (date == null) return 'Chưa có dữ liệu';

    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}';
  }

  String _formatDisplayDate(String rawDate) {
    final trimmed = rawDate.trim();
    final parts = trimmed.split('-');

    if (parts.length == 3 && parts[0].length == 4) {
      return '${parts[2]}/${parts[1]}/${parts[0]}';
    }

    return trimmed;
  }

  String _typeLabel(String type) {
    final trimmed = type.trim();
    if (trimmed.isEmpty) return 'Khác';

    switch (trimmed.toUpperCase()) {
      case 'SALARY':
        return 'Lương';
      case 'BONUS':
        return 'Thưởng';
      case 'INTEREST':
        return 'Tiền lãi';
      case 'BUSINESS':
        return 'Kinh doanh';
      case 'INVESTMENT':
        return 'Đầu tư';
      case 'OTHER':
        return 'Khác';
      default:
        return trimmed;
    }
  }

  Color _typeColor(String type) {
    final label = _typeLabel(type).toLowerCase();
    if (label.contains('lương')) return _categoryPalette[1];
    if (label.contains('thưởng')) return _categoryPalette[0];
    if (label.contains('lãi')) return _categoryPalette[2];
    if (label.contains('đầu tư')) return _categoryPalette[3];
    if (label.contains('kinh doanh')) return _categoryPalette[4];

    return _categoryPalette[label.hashCode.abs() % _categoryPalette.length];
  }

  IconData _typeIcon(String type) {
    final label = _typeLabel(type).toLowerCase();
    if (label.contains('lương')) return Icons.payments_outlined;
    if (label.contains('thưởng')) return Icons.card_giftcard_outlined;
    if (label.contains('lãi')) return Icons.savings_outlined;
    if (label.contains('kinh doanh')) return Icons.laptop_mac_outlined;
    if (label.contains('đầu tư')) return Icons.show_chart;
    return Icons.workspace_premium_outlined;
  }

  List<IncomeStructureItem> _buildStructureItems(
    IncomeStatisticModel? stat,
    List<IncomeModel> items,
    double totalIncome,
  ) {
    if (stat != null && stat.structureItems.isNotEmpty) {
      return stat.structureItems
          .map(
            (e) => IncomeStructureItem(
              categoryName: _typeLabel(e.categoryName),
              rate: e.rate,
              amount: e.amount,
            ),
          )
          .toList();
    }

    if (stat != null && stat.structure.isNotEmpty) {
      return stat.structure.entries.map((entry) {
        final name = _typeLabel(entry.key);
        final rawVal = entry.value;
        final rate = _parseAmount(rawVal);
        final amt = totalIncome > 0 ? totalIncome * rate / 100 : 0.0;
        return IncomeStructureItem(categoryName: name, rate: rate, amount: amt);
      }).toList();
    }

    if (items.isEmpty) return const [];
    final Map<String, double> grouped = {};
    for (final item in items) {
      final cat = _typeLabel(item.incomeType);
      grouped[cat] = (grouped[cat] ?? 0) + _parseAmount(item.amount);
    }
    final sum = grouped.values.fold<double>(0, (a, b) => a + b);
    return grouped.entries.map((e) {
      final pct = sum > 0 ? (e.value / sum) * 100 : 0.0;
      return IncomeStructureItem(categoryName: e.key, rate: pct, amount: e.value);
    }).toList();
  }

  Future<void> _onPickMonthYear() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(_selectedYear, _selectedMonth, 1),
      firstDate: DateTime(1901, 1, 1),
      lastDate: DateTime(2100, 12, 31),
      helpText: 'Chọn tháng/năm xem thu nhập',
      cancelText: 'Hủy',
      confirmText: 'OK',
    );

    if (picked == null || !mounted) return;

    setState(() {
      _selectedMonth = picked.month;
      _selectedYear = picked.year;
    });

    await _controller.loadIncomeData(
      month: _selectedMonth,
      year: _selectedYear,
    );
  }

  Widget _buildStructureRow(IncomeStructureItem item) {
    final color = _typeColor(item.categoryName);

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
              _typeIcon(item.categoryName),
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
                      _formatMoney(item.amount),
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

  Widget _buildStatBox(String label, double amount, Color color) {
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
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              _formatMoney(amount),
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

  Future<void> _openFilterSheet() async {
    final result = await showModalBottomSheet<_FilterResult>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _FilterSheet(
        initial: _FilterResult(
          _controller.minAmount?.toInt(),
          _controller.maxAmount?.toInt(),
        ),
      ),
    );

    if (result == null || !mounted) return;

    await _controller.setAmountRange(
      minAmount: result.minAmount?.toDouble(),
      maxAmount: result.maxAmount?.toDouble(),
    );
  }

  Future<void> _onItemAction(IncomeModel item) async {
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
              title: const Text('Sửa giao dịch thu nhập'),
              onTap: () => Navigator.of(ctx).pop('edit'),
            ),
            ListTile(
              leading: const Icon(
                Icons.delete_outline,
                color: AppTheme.errorColor,
              ),
              title: const Text(
                'Xóa giao dịch thu nhập',
                style: TextStyle(color: AppTheme.errorColor),
              ),
              onTap: () => Navigator.of(ctx).pop('delete'),
            ),
          ],
        ),
      ),
    );

    if (!mounted || action == null) return;

    if (action == 'edit') {
      await _openEditIncome(item);
      return;
    }

    final ok = await _controller.removeIncome(
      item.id,
      currentMonth: _selectedMonth,
      currentYear: _selectedYear,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Xóa giao dịch thu nhập thành công'
              : _controller.errorMessage ?? 'Xóa thất bại',
        ),
        backgroundColor: ok ? AppTheme.successColor : AppTheme.errorColor,
      ),
    );
  }

  /// Ô tìm kiếm, nút lọc, sắp xếp và chip danh mục.
  Widget _buildSearchAndFilter(Iterable<String> categories) {
    final selected = _controller.selectedCategories;
    final filterCount = [_controller.minAmount, _controller.maxAmount]
        .where((e) => e != null)
        .length;

    Widget chip(String label, bool isSelected, VoidCallback onTap) {
      return Padding(
        padding: const EdgeInsets.only(right: 8),
        child: FilterChip(
          label: Text(label, style: const TextStyle(fontSize: 12)),
          selected: isSelected,
          onSelected: (_) => onTap(),
        ),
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
                  hintText: 'Tìm nguồn thu hoặc mô tả...',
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
                child: const Icon(Icons.tune, color: AppTheme.primaryDark),
              ),
            ),
            IconButton(
              tooltip: _controller.sortOrder == 'newest' ? 'Mới nhất' : 'Cũ nhất',
              onPressed: () => _controller.setSortOrder(
                _controller.sortOrder == 'newest' ? 'oldest' : 'newest',
              ),
              icon: Icon(
                _controller.sortOrder == 'newest'
                    ? Icons.arrow_downward
                    : Icons.arrow_upward,
                color: AppTheme.primaryDark,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              chip(
                'Tất cả',
                selected.isEmpty,
                () => _controller.toggleCategory(''),
              ),
              for (final c in categories)
                chip(
                  c,
                  selected.contains(c),
                  () => _controller.toggleCategory(c),
                ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.textPrimary),
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            }
          },
        ),
        title: const Text('Danh Sách Thu Nhập'),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert, color: AppTheme.textPrimary),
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
          final items = _controller.filteredIncomes;
          final chartData = stat?.chartData ?? const <IncomeChartPoint>[];
          final totalIncomeVal = _controller.totalIncomeValue;
          final totalIncomeText = _formatMoney(totalIncomeVal);

          final structureList = _buildStructureItems(
            stat,
            _controller.incomes,
            totalIncomeVal,
          ).toList()..sort((a, b) => b.amount.compareTo(a.amount));

          final Set<String> categoryChips = {
            ..._controller.categories.map(_typeLabel),
            ...structureList.map((e) => e.categoryName),
          }..removeWhere((e) => e.trim().isEmpty);

          final diff = _controller.diffFromPreviousMonth;
          final diffPct = _controller.diffPercentFromPreviousMonth;
          final maxItem = _controller.largestIncome;
          final avgAmount = _controller.averageIncomeAmount;

          return SingleChildScrollView(
            controller: _scrollController,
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
                          color: AppTheme.primaryColor.withValues(alpha: 0.1),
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
                        onPressed: _openAddIncome,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // Card Tổng thu nhập + Biểu đồ xu hướng + Biểu đồ tròn + Thống kê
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
                            'Tổng thu nhập tháng',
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
                              color: AppTheme.primaryColor,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        totalIncomeText,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primaryDark,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Xu hướng thu nhập (Tháng $_selectedMonth)',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                          Text(
                            'Cao điểm: ${_getPeakIncomeDate(chartData)}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppTheme.errorColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 115,
                        width: double.infinity,
                        child: chartData.isEmpty
                            ? const Center(
                                child: Text(
                                  'Chưa có dữ liệu biểu đồ trong tháng này',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              )
                            : CustomPaint(
                                painter: _IncomeChartPainter(
                                  lineColor: AppTheme.primaryColor,
                                  peakColor: AppTheme.errorColor,
                                  points: chartData,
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
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 20, color: AppTheme.borderColor),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Cơ cấu thu nhập',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                          Text(
                            '${structureList.length} nhóm',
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
                              ? structureList
                              : structureList.take(_collapsedCount))
                          .map(_buildStructureRow),

                      if (structureList.length > _collapsedCount)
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
                                  : 'Xem thêm ${structureList.length - _collapsedCount} nhóm',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ),

                      const Divider(height: 20, color: AppTheme.borderColor),

                      // So sánh 2 tháng
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppTheme.backgroundColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'So sánh với tháng trước:',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                            Text(
                              diffPct != null
                                  ? '${diff >= 0 ? '+' : ''}${_formatMoney(diff)} (${diffPct >= 0 ? '+' : ''}${diffPct.toStringAsFixed(1)}%)'
                                  : '${diff >= 0 ? '+' : ''}${_formatMoney(diff)}',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: diff >= 0
                                    ? AppTheme.successColor
                                    : AppTheme.errorColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),

                      Row(
                        children: [
                          _buildStatBox(
                            'Giao dịch lớn nhất',
                            _parseAmount(maxItem?.amount),
                            const Color(0xFF10B981),
                          ),
                          const SizedBox(width: 10),
                          _buildStatBox(
                            'Trung bình thu nhập',
                            avgAmount,
                            const Color(0xFFF59E0B),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Text(
                      'Lịch sử thu nhập',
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

                _buildSearchAndFilter(categoryChips),

                const SizedBox(height: 10),

                if (_controller.isLoading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (_controller.errorMessage != null &&
                    _controller.incomes.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      _controller.errorMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.errorColor,
                      ),
                    ),
                  )
                else if (items.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Text(
                      'Chưa có giao dịch thu nhập nào phù hợp.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  )
                else
                  ...items.map((item) {
                    final title = item.description?.isNotEmpty == true
                        ? '${item.source} • ${item.description}'
                        : item.source;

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
                                color: _typeColor(item.incomeType)
                                    .withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                _typeIcon(item.incomeType),
                                color: _typeColor(item.incomeType),
                                size: 21,
                              ),
                            ),

                            const SizedBox(width: 12),

                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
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
                                        padding:
                                            const EdgeInsets.symmetric(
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
                                          _typeLabel(item.incomeType),
                                          style: const TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                            color: AppTheme.primaryDark,
                                          ),
                                        ),
                                      ),

                                      const SizedBox(width: 8),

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
                                  '+${_formatMoney(item.amount)}',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.successColor,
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
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Column(
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 10),
                        Text(
                          'Đang tải thêm giao dịch...',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  )
                else if (_controller.hasMore && !_controller.isLoading)
                  TextButton(
                    onPressed: () => _controller.loadMoreIncomes(
                      month: _selectedMonth,
                      year: _selectedYear,
                    ),
                    child: const Text('Tải thêm giao dịch'),
                  ),

                if (_controller.errorMessage != null &&
                    items.isNotEmpty &&
                    !_controller.isLoading)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      _controller.errorMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.errorColor,
                      ),
                    ),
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
            text: 'Thêm khoản thu nhập mới',
            icon: Icons.add_circle_outline,
            height: 46,
            onPressed: _openAddIncome,
          ),
        ),
      ),
    );
  }

  Future<void> _openAddIncome() async {
    final result = await Navigator.of(
      context,
    ).push<dynamic>(MaterialPageRoute(builder: (_) => const AddIncomeView()));

    if (!mounted || result == null) return;

    await _controller.loadIncomeData(
      month: _selectedMonth,
      year: _selectedYear,
    );
  }

  Future<void> _openEditIncome(IncomeModel item) async {
    final result = await Navigator.of(context).push<dynamic>(
      MaterialPageRoute(builder: (_) => EditIncomeView(income: item)),
    );

    if (!mounted || result == null) return;

    await _controller.loadIncomeData(
      month: _selectedMonth,
      year: _selectedYear,
    );
  }
}

class _FilterResult {
  final int? minAmount;
  final int? maxAmount;

  const _FilterResult(this.minAmount, this.maxAmount);
}

class _FilterSheet extends StatefulWidget {
  final _FilterResult initial;

  const _FilterSheet({required this.initial});

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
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
      setState(() => _error = 'Số tiền từ phải nhỏ hơn hoặc bằng số tiền đến');
      return;
    }
    Navigator.of(context).pop(_FilterResult(min, max));
  }

  Widget _amountField(String label, TextEditingController controller) =>
      Expanded(
        child: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(13),
          ],
          decoration: InputDecoration(labelText: label, suffixText: 'đ'),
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
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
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
                style: const TextStyle(color: AppTheme.errorColor),
              ),
            ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(
                  const _FilterResult(null, null),
                ),
                child: const Text('Xóa lọc'),
              ),
              const SizedBox(width: 8),
              FilledButton(onPressed: _apply, child: const Text('Áp dụng')),
            ],
          ),
        ],
      ),
    );
  }
}

class _IncomeChartPainter extends CustomPainter {
  final Color lineColor;
  final Color peakColor;
  final List<IncomeChartPoint> points;

  _IncomeChartPainter({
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

      final normalizedValue =
          (values[i] - minValue) / effectiveRange;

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

    // Tìm điểm thu nhập cao nhất.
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
  bool shouldRepaint(covariant _IncomeChartPainter oldDelegate) {
    return oldDelegate.lineColor != lineColor ||
        oldDelegate.peakColor != peakColor ||
        oldDelegate.points != points;
  }
}
