import 'package:flutter/foundation.dart';

import '../models/income_model.dart';
import '../services/income_service.dart';

class IncomeController extends ChangeNotifier {
  final IncomeService _incomeService;

  IncomeController({IncomeService? incomeService})
      : _incomeService = incomeService ?? IncomeService();

  static const int _pageSize = 10;

  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  bool _isSubmitting = false;

  int _currentPage = 0;
  int _activeMonth = DateTime.now().month;
  int _activeYear = DateTime.now().year;

  String _searchQuery = '';
  final Set<String> _selectedCategories = {}; // Rỗng = Tất cả danh mục
  double? _minAmount;
  double? _maxAmount;
  String _sortOrder = 'newest'; // 'newest' | 'oldest'

  String? _errorMessage;
  Map<String, String> _fieldErrors = {};

  List<String> _categories = [];
  List<IncomeModel> _incomes = [];
  int _totalItems = 0;
  IncomeStatisticModel? _statistic;
  IncomeStatisticModel? _previousMonthStatistic;

  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _hasMore;
  bool get isSubmitting => _isSubmitting;


  String get searchQuery => _searchQuery;
  Set<String> get selectedCategories => Set.unmodifiable(_selectedCategories);
  double? get minAmount => _minAmount;
  double? get maxAmount => _maxAmount;
  String get sortOrder => _sortOrder;

  String? get errorMessage => _errorMessage;
  Map<String, String> get fieldErrors => _fieldErrors;

  List<String> get categories => _categories;
  List<IncomeModel> get incomes => _incomes;
  int get totalItems => _totalItems;
  IncomeStatisticModel? get statistic => _statistic;
  IncomeStatisticModel? get previousMonthStatistic => _previousMonthStatistic;

  /// Danh sách giao dịch sau khi áp dụng tìm kiếm, lọc danh mục, khoảng tiền và sắp xếp.
  List<IncomeModel> get filteredIncomes {
    final q = _searchQuery.trim().toLowerCase();

    final list = _incomes.where((item) {
      final matchesCategory = _selectedCategories.isEmpty ||
          _selectedCategories.contains(item.incomeType.trim());

      final haystack =
          '${item.source} ${item.description ?? ''} ${item.incomeType}'
              .toLowerCase();
      final matchesQuery = q.isEmpty || haystack.contains(q);

      final amt = double.tryParse(item.amount.replaceAll(',', '').trim()) ?? 0.0;
      final matchesMin = _minAmount == null || amt >= _minAmount!;
      final matchesMax = _maxAmount == null || amt <= _maxAmount!;

      return matchesCategory && matchesQuery && matchesMin && matchesMax;
    }).toList();

    list.sort((a, b) {
      final dA = DateTime.tryParse(a.transactionDate) ?? DateTime(1970);
      final dB = DateTime.tryParse(b.transactionDate) ?? DateTime(1970);
      final cmp = dA.compareTo(dB);
      if (cmp != 0) {
        return _sortOrder == 'newest' ? -cmp : cmp;
      }
      return _sortOrder == 'newest' ? b.id.compareTo(a.id) : a.id.compareTo(b.id);
    });

    return list;
  }

  /// Tổng thu nhập tháng hiện tại
  double get totalIncomeValue {
    return double.tryParse(
          (_statistic?.totalIncome ?? '0').replaceAll(',', '').trim(),
        ) ??
        0.0;
  }

  /// Tổng thu nhập tháng trước
  double get previousMonthIncomeValue {
    if (_statistic?.previousMonthTotal != null) {
      return _statistic!.previousMonthTotal!;
    }
    return double.tryParse(
          (_previousMonthStatistic?.totalIncome ?? '0')
              .replaceAll(',', '')
              .trim(),
        ) ??
        0.0;
  }

  /// Chênh lệch so với tháng trước
  double get diffFromPreviousMonth =>
      totalIncomeValue - previousMonthIncomeValue;

  double? get diffPercentFromPreviousMonth {
    if (previousMonthIncomeValue <= 0) return null;
    return (diffFromPreviousMonth / previousMonthIncomeValue) * 100;
  }

  /// Giao dịch thu nhập lớn nhất trong danh sách đang lọc
  IncomeModel? get largestIncome {
    final target = filteredIncomes;
    if (target.isEmpty) return null;
    return target.reduce((a, b) {
      final amtA = double.tryParse(a.amount.replaceAll(',', '').trim()) ?? 0.0;
      final amtB = double.tryParse(b.amount.replaceAll(',', '').trim()) ?? 0.0;
      return amtA >= amtB ? a : b;
    });
  }

  /// Trung bình thu nhập trên mỗi giao dịch đang lọc
  double get averageIncomeAmount {
    final target = filteredIncomes;
    if (target.isEmpty) return 0.0;
    final sum = target.fold<double>(0.0, (acc, item) {
      return acc +
          (double.tryParse(item.amount.replaceAll(',', '').trim()) ?? 0.0);
    });
    return sum / target.length;
  }

  void clearFormErrors() {
    _errorMessage = null;
    _fieldErrors = {};
    notifyListeners();
  }

  String _normalizeAmount(String rawAmount) {
    final cleaned = rawAmount.replaceAll(RegExp(r'[^0-9.]'), '').trim();
    if (cleaned.isEmpty) return '';

    final parsedDouble = double.tryParse(cleaned);
    if (parsedDouble != null) {
      return parsedDouble.truncate().toString();
    }

    return cleaned.split('.').first;
  }

  Future<void> setSearchQuery(String query) async {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> toggleCategory(String category) async {
    final trimmed = category.trim();
    if (trimmed.isEmpty) {
      _selectedCategories.clear();
    } else if (_selectedCategories.contains(trimmed)) {
      _selectedCategories.remove(trimmed);
    } else {
      _selectedCategories.add(trimmed);
    }
    notifyListeners();
  }

  Future<void> setSortOrder(String order) async {
    _sortOrder = order;
    notifyListeners();
  }

  Future<void> setAmountRange({double? minAmount, double? maxAmount}) async {
    _minAmount = minAmount;
    _maxAmount = maxAmount;
    notifyListeners();
  }

  Future<void> resetFilters() async {
    _searchQuery = '';
    _selectedCategories.clear();
    _minAmount = null;
    _maxAmount = null;
    _sortOrder = 'newest';
    notifyListeners();
  }

  /// Tải lại dữ liệu từ trang đầu tiên.
  Future<void> loadIncomeData({
    int? month,
    int? year,
    int page = 0,
  }) async {
    final now = DateTime.now();
    final selectedMonth = month ?? now.month;
    final selectedYear = year ?? now.year;

    _activeMonth = selectedMonth;
    _activeYear = selectedYear;

    _isLoading = true;
    _isLoadingMore = false;
    _errorMessage = null;
    _currentPage = page;
    _hasMore = true;

    if (page == 0) {
      _incomes = [];
      _totalItems = 0;
    }

    notifyListeners();

    try {
      final listResult = await _incomeService.getIncomes(
        page: page,
        month: selectedMonth,
        year: selectedYear,
      );

      final newIncomes =
          (listResult['incomes'] as List<IncomeModel>?) ?? [];

      _incomes = newIncomes;
      _totalItems = (listResult['total_items'] as int?) ?? _incomes.length;
      _currentPage = page;
      _hasMore = newIncomes.length >= _pageSize;

      final prevDate = DateTime(selectedYear, selectedMonth - 1, 1);

      final statResults = await Future.wait([
        _incomeService.getIncomeStatistic(
          month: selectedMonth,
          year: selectedYear,
        ),
        _incomeService
            .getIncomeStatistic(
              month: prevDate.month,
              year: prevDate.year,
            )
            .catchError((_) => IncomeStatisticModel(
                  totalIncome: '0',
                  chartData: const [],
                  structure: const {},
                )),
      ]);

      _statistic = statResults[0];
      _previousMonthStatistic = statResults[1];

      // Gom danh mục động từ cơ cấu thống kê + danh sách giao dịch
      final Set<String> catSet = {..._categories};
      if (_statistic != null) {
        for (final s in _statistic!.structureItems) {
          if (s.categoryName.isNotEmpty) catSet.add(s.categoryName);
        }
        for (final key in _statistic!.structure.keys) {
          if (key.trim().isNotEmpty) catSet.add(key.trim());
        }
      }
      for (final inc in _incomes) {
        if (inc.incomeType.trim().isNotEmpty) {
          catSet.add(inc.incomeType.trim());
        }
      }
      _categories = catSet.toList();
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Tải thêm giao dịch khi người dùng cuộn gần cuối danh sách.
  Future<void> loadMoreIncomes({
    required int month,
    required int year,
  }) async {
    if (_isLoading || _isLoadingMore || !_hasMore) {
      return;
    }

    _isLoadingMore = true;
    _errorMessage = null;
    notifyListeners();

    final nextPage = _currentPage + 1;
    await Future.delayed(const Duration(milliseconds: 1500));

    try {
      final listResult = await _incomeService.getIncomes(
        page: nextPage,
        month: month,
        year: year,
      );

      final newIncomes =
          (listResult['incomes'] as List<IncomeModel>?) ?? [];

      _incomes = [..._incomes, ...newIncomes];
      _currentPage = nextPage;
      _hasMore = newIncomes.length >= _pageSize;

      final totalItems = listResult['total_items'];
      if (totalItems is int) {
        _totalItems = totalItems;
      } else {
        _totalItems = _incomes.length;
      }

      final catSet = {..._categories};
      for (final inc in newIncomes) {
        if (inc.incomeType.trim().isNotEmpty) {
          catSet.add(inc.incomeType.trim());
        }
      }
      _categories = catSet.toList();
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<bool> createIncome({
    required String amount,
    required String source,
    required String incomeType,
    required String transactionDate,
    String? description,
    int? refreshMonth,
    int? refreshYear,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    _fieldErrors = {};
    notifyListeners();

    try {
      final normalizedAmount = _normalizeAmount(amount);
      final trimmedDesc = description?.trim();

      final payload = IncomeModel(
        id: 0,
        amount: normalizedAmount,
        source: source.trim(),
        incomeType: incomeType.trim(),
        transactionDate: transactionDate.trim(),
        description: (trimmedDesc == null || trimmedDesc.isEmpty)
            ? null
            : trimmedDesc,
      );

      await _incomeService.createIncome(payload);

      if (refreshMonth != null && refreshYear != null) {
        await loadIncomeData(
          month: refreshMonth,
          year: refreshYear,
        );
      }

      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<bool> addIncome(
    IncomeModel income, {
    int? currentMonth,
    int? currentYear,
  }) async {
    return createIncome(
      amount: income.amount,
      source: income.source,
      incomeType: income.incomeType,
      transactionDate: income.transactionDate,
      description: income.description,
      refreshMonth: currentMonth ?? _activeMonth,
      refreshYear: currentYear ?? _activeYear,
    );
  }

  Future<bool> removeIncome(
    int id, {
    int? currentMonth,
    int? currentYear,
  }) async {
    _errorMessage = null;
    notifyListeners();

    try {
      await _incomeService.deleteIncome(id);

      await loadIncomeData(
        month: currentMonth ?? _activeMonth,
        year: currentYear ?? _activeYear,
      );

      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateIncome(
    int id, {
    required String amount,
    required String source,
    required String incomeType,
    required String transactionDate,
    String? description,
    int? refreshMonth,
    int? refreshYear,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    _fieldErrors = {};
    notifyListeners();

    try {
      final normalizedAmount = _normalizeAmount(amount);
      final trimmedDesc = description?.trim();

      final updatedModel = IncomeModel(
        id: id,
        amount: normalizedAmount,
        source: source.trim(),
        incomeType: incomeType.trim(),
        transactionDate: transactionDate.trim(),
        description: (trimmedDesc == null || trimmedDesc.isEmpty)
            ? null
            : trimmedDesc,
      );

      await _incomeService.updateIncome(id, updatedModel);

      if (refreshMonth != null && refreshYear != null) {
        await loadIncomeData(
          month: refreshMonth,
          year: refreshYear,
        );
      }

      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }
}